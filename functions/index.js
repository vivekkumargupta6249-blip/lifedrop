const { onDocumentCreated } = require(
  "firebase-functions/v2/firestore"
);

const { logger } = require("firebase-functions");

const { initializeApp } = require(
  "firebase-admin/app"
);

const {
  getFirestore,
  FieldValue,
} = require("firebase-admin/firestore");

const {
  getMessaging,
} = require("firebase-admin/messaging");

const {
  rateLimit,
  enforceRateLimit,
  applyPolicy,
  RATE_LIMIT_POLICIES,
} = require("./rate_limiter");

initializeApp();

const db = getFirestore();
const messaging = getMessaging();

/**
 * Convert all FCM data values to strings.
 *
 * FCM data payload values must be strings.
 */
function normalizeData(data) {
  if (!data || typeof data !== "object") {
    return {};
  }

  const normalized = {};

  for (const [key, value] of Object.entries(data)) {
    if (value === null || value === undefined) {
      continue;
    }

    if (
      typeof value === "object"
    ) {
      normalized[key] = JSON.stringify(value);
    } else {
      normalized[key] = String(value);
    }
  }

  return normalized;
}

/**
 * Get all known FCM tokens belonging to a LifeDrop user.
 *
 * Supports:
 *
 * users/{uid}.fcmToken
 * users/{uid}.fcmTokens[]
 *
 * and
 *
 * device_tokens/{uid}/tokens/{token}
 */
async function getUserTokens(userId) {
  const tokens = new Set();

  // ------------------------------------------------
  // Check users/{uid}
  // ------------------------------------------------

  const userSnapshot = await db
    .collection("users")
    .doc(userId)
    .get();

  if (userSnapshot.exists) {
    const user = userSnapshot.data();

    if (
      typeof user.fcmToken === "string" &&
      user.fcmToken.trim().length > 0
    ) {
      tokens.add(user.fcmToken.trim());
    }

    if (Array.isArray(user.fcmTokens)) {
      for (const token of user.fcmTokens) {
        if (
          typeof token === "string" &&
          token.trim().length > 0
        ) {
          tokens.add(token.trim());
        }
      }
    }
  }

  // ------------------------------------------------
  // Check device_tokens/{uid}/tokens
  // ------------------------------------------------

  const tokenSnapshot = await db
    .collection("device_tokens")
    .doc(userId)
    .collection("tokens")
    .get();

  for (const document of tokenSnapshot.docs) {
    const tokenData = document.data();

    if (
      typeof tokenData.token === "string" &&
      tokenData.token.trim().length > 0
    ) {
      tokens.add(tokenData.token.trim());
    } else {
      /*
       * Also support projects where the token itself
       * is being used as the Firestore document ID.
       */
      const documentToken = document.id.trim();

      if (documentToken.length > 20) {
        tokens.add(documentToken);
      }
    }
  }

  return [...tokens];
}

/**
 * Send push notification to a single LifeDrop user.
 */
async function sendToUser({
  userId,
  title,
  body,
  data,
}) {
  const tokens = await getUserTokens(userId);

  if (tokens.length === 0) {
    throw new Error(
      `No notification tokens found for user ${userId}`
    );
  }

  const response =
    await messaging.sendEachForMulticast({
      tokens,

      notification: {
        title,
        body,
      },

      data: normalizeData(data),

      android: {
        priority: "high",

        notification: {
          sound: "default",
        },
      },

      apns: {
        headers: {
          "apns-priority": "10",
        },

        payload: {
          aps: {
            sound: "default",
          },
        },
      },
    });

  return {
    successCount: response.successCount,
    failureCount: response.failureCount,
  };
}

/**
 * Send push notification to an FCM topic.
 *
 * Examples:
 *
 * emergency
 * donors_A_positive
 * donors_O_negative
 */
async function sendToTopic({
  topic,
  title,
  body,
  data,
}) {
  const messageId = await messaging.send({
    topic,

    notification: {
      title,
      body,
    },

    data: normalizeData(data),

    android: {
      priority: "high",

      notification: {
        sound: "default",
      },
    },

    apns: {
      headers: {
        "apns-priority": "10",
      },

      payload: {
        aps: {
          sound: "default",
        },
      },
    },
  });

  return {
    messageId,
  };
}

/**
 * Firestore notification worker.
 *
 * Watches:
 *
 * notification_queue/{notificationId}
 */
exports.processNotificationQueue =
  onDocumentCreated(
    "notification_queue/{notificationId}",
    async (event) => {
      if (!event.data) {
        return;
      }

      const reference = event.data.ref;

      const notification = event.data.data();

      const notificationId =
        event.params.notificationId;

      // Extract target user ID for rate limiting
      const targetType = String(notification.targetType || "").trim();
      const userId = targetType === "user" ? String(notification.userId || "").trim() : null;
      const topic = targetType === "topic" ? String(notification.topic || "").trim() : null;

      // Enforce rate limits before processing
      if (userId) {
        try {
          const policyName = "emergency_request"; // All user notifications are emergency-related
          await applyPolicy(policyName, `user:${userId}`);
        } catch (error) {
          logger.warn(`Rate limit check failed for user ${userId}: ${error.message}`);
        }
      } else if (topic) {
        // Per-topic rate limit (e.g. per blood group)
        try {
          await applyPolicy("notification_send", `topic:${topic}`);
        } catch (error) {
          logger.warn(`Rate limit check failed for topic ${topic}: ${error.message}`);
        }
      }

      logger.info(
        `Processing LifeDrop notification ${notificationId}`
      );

      const title =
        String(notification.title || "").trim();

      const body =
        String(notification.body || "").trim();

      const data =
        notification.data || {};

      // ------------------------------------------------
      // Validate notification
      // ------------------------------------------------

      if (!title || !body) {
        await reference.update({
          status: "failed",
          error:
            "Notification title or body is missing.",
          processedAt:
            FieldValue.serverTimestamp(),
        });

        return;
      }

      try {
        await reference.update({
          status: "processing",
          startedAt: FieldValue.serverTimestamp(),
          error: null,
        });

        // Local development: simulate notification delivery.
        // No real FCM message is sent in this mode.
        if (process.env.FUNCTIONS_EMULATOR === "true") {
          const preview = {
            mode: "emulator",
            targetType,
            title,
            body,
            data: normalizeData(data),
          };

          if (targetType === "user") {
            preview.userId = String(notification.userId || "");
          } else if (targetType === "topic") {
            preview.topic = String(notification.topic || "");
          } else {
            throw new Error(
              `Unsupported notification target: ${targetType}`
            );
          }

          if (
            targetType === "user" &&
            !preview.userId.trim()
          ) {
            throw new Error("Notification userId is missing.");
          }

          if (
            targetType === "topic" &&
            !preview.topic.trim()
          ) {
            throw new Error("Notification topic is missing.");
          }

          await reference.update({
            status: "simulated",
            processedAt: FieldValue.serverTimestamp(),
            result: preview,
            error: null,
          });

          logger.info("LifeDrop notification simulated", preview);
          return;
        }

        let result;

        // ------------------------------------------------
        // USER NOTIFICATION
        // ------------------------------------------------

        if (targetType === "user") {
          const userId =
            String(
              notification.userId || ""
            ).trim();

          if (!userId) {
            throw new Error(
              "Notification userId is missing."
            );
          }

          result = await sendToUser({
            userId,
            title,
            body,
            data,
          });
        }

        // ------------------------------------------------
        // TOPIC NOTIFICATION
        // ------------------------------------------------

        else if (targetType === "topic") {
          const topic =
            String(
              notification.topic || ""
            ).trim();

          if (!topic) {
            throw new Error(
              "Notification topic is missing."
            );
          }

          result = await sendToTopic({
            topic,
            title,
            body,
            data,
          });
        }

        // ------------------------------------------------
        // UNKNOWN TARGET
        // ------------------------------------------------

        else {
          throw new Error(
            `Unsupported notification target: ${targetType}`
          );
        }

        // ------------------------------------------------
        // SUCCESS
        // ------------------------------------------------

        await reference.update({
          status: "sent",

          sentAt:
            FieldValue.serverTimestamp(),

          result,

          error: null,
        });

        logger.info(
          `Notification ${notificationId} sent successfully`,
          result
        );
      } catch (error) {
        logger.error(
          `Notification ${notificationId} failed`,
          error
        );

        await reference.update({
          status: "failed",

          failedAt:
            FieldValue.serverTimestamp(),

          error:
            error instanceof Error
              ? error.message
              : String(error),
        });
      }
    }
  );

// ==========================================
// Rate-limited callable functions
// ==========================================

const { onCall } = require("firebase-functions/v2/https");
const { HttpsError } = require("firebase-functions/v2/https");

/**
 * Create an emergency blood request with rate limiting.
 *
 * Limits: 1 request per 10 minutes per authenticated user.
 * Called from client via:
 *   const createRequest = httpsCallable(functions, 'createBloodRequest');
 *   await createRequest({ patientName, hospital, bloodGroup, units, phone });
 */
exports.createBloodRequest = onCall(
  async (request) => {
    // Ensure user is authenticated
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "You must be logged in to create a blood request.");
    }

    const userId = request.auth.uid;

    // Enforce rate limit: 1 emergency request per 10 minutes
    const rateLimitResult = await applyPolicy("emergency_request", `user:${userId}`);

    if (!rateLimitResult.allowed) {
      throw new HttpsError(
        "resource-exhausted",
        rateLimitResult.message,
        { retryAfter: rateLimitResult.retryAfter }
      );
    }

    // Validate input
    const data = request.data || {};

    const requiredFields = ["patientName", "hospital", "bloodGroup", "phone", "units"];
    for (const field of requiredFields) {
      if (!data[field] || String(data[field]).trim() === "") {
        throw new HttpsError("invalid-argument", `Missing required field: ${field}`);
      }
    }

    // Validate blood group
    const validGroups = ["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"];
    if (!validGroups.includes(data.bloodGroup.trim().toUpperCase())) {
      throw new HttpsError("invalid-argument", "Invalid blood group");
    }

    // Create the request document
    const requestDoc = {
      patientName: data.patientName.trim(),
      hospital: data.hospital.trim(),
      bloodGroup: data.bloodGroup.trim().toUpperCase(),
      phone: data.phone.trim(),
      units: String(data.units).trim(),
      status: "pending",
      userId: userId,
      createdAt: FieldValue.serverTimestamp(),
    };

    const docRef = await db.collection("blood_requests").add(requestDoc);

    // Queue notification to matching donors
    const notificationSender = require("./notification_sender");
    await notificationSender.sendEmergencyToBloodGroup(
      data.bloodGroup.trim().toUpperCase(),
      docRef.id,
      data.hospital.trim(),
      parseInt(data.units)
    );

    logger.info(`Created blood request ${docRef.id} for user ${userId}`);

    return {
      success: true,
      requestId: docRef.id,
      rateLimit: {
        remaining: rateLimitResult.remaining,
        resetAt: rateLimitResult.resetAt?.toISOString() ?? null,
      },
    };
  }
);

/**
 * Check login attempt rate limit before authenticating.
 *
 * Limits: 5 attempts per 10 minutes per email address.
 * Called from client BEFORE Firebase Auth signInWithEmailAndPassword:
 *   const checkLogin = httpsCallable(functions, 'checkLoginAttempt');
 *   const result = await checkLogin({ email: 'user@example.com' });
 *   if (!result.allowed) { show error; return; }
 */
exports.checkLoginAttempt = onCall(
  async (request) => {
    const data = request.data || {};

    if (!data.email || String(data.email).trim() === "") {
      throw new HttpsError("invalid-argument", "Email is required.");
    }

    const email = String(data.email).trim().toLowerCase();

    // Rate limit per email address (not per user ID, since user may not be logged in yet)
    const rateLimitResult = await applyPolicy("login_attempts", `email:${email}`);

    if (!rateLimitResult.allowed) {
      throw new HttpsError(
        "resource-exhausted",
        rateLimitResult.message,
        { retryAfter: rateLimitResult.retryAfter }
      );
    }

    return {
      allowed: true,
      remaining: rateLimitResult.remaining,
      resetAt: rateLimitResult.resetAt?.toISOString() ?? null,
    };
  }
);

/**
 * Get current rate limit status for the authenticated user.
 * Useful for showing "requests remaining" in the UI.
 */
exports.getRateLimitStatus = onCall(
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "You must be logged in.");
    }

    const userId = request.auth.uid;

    const policies = ["emergency_request", "blood_request", "notification_send"];

    const results = {};
    for (const policyName of policies) {
      const result = await rateLimit({
        ...RATE_LIMIT_POLICIES[policyName],
        key: `user:${userId}:${policyName}`,
      });
      results[policyName] = {
        allowed: result.allowed,
        remaining: result.remaining,
        resetAt: result.resetAt?.toISOString() ?? null,
      };
    }

    return { userId, policies: results };
  }
);

// ==========================================
// Scheduled maintenance
// ==========================================

const { onSchedule } = require("firebase-functions/v2/scheduler");

/**
 * Daily cleanup of old rate limit documents.
 * Runs at 3:00 AM UTC.
 */
exports.cleanupRateLimits = onSchedule(
  "0 3 * * *",
  async (event) => {
    const result = await cleanupOldRateLimits();
    logger.info(`Rate limit cleanup: deleted ${result.deleted} documents`);
    return result;
  }
);

/**
 * Weekly Security & Data Health Check.
 * Runs every Sunday at 4:00 AM UTC.
 * Scans for common security misconfigurations or data drift.
 */
exports.weeklySecurityAudit = onSchedule(
  "0 4 * * 0",
  async (event) => {
    logger.info("Starting LifeDrop Weekly Security Audit...");

    const auditResults = {
      timestamp: FieldValue.serverTimestamp(),
      issuesFound: 0,
      details: []
    };

    try {
      // 1. Check for users with missing privacy settings (safety net)
      const nonPrivateUsers = await db.collection("users")
        .where("isLocationVisible", "==", null)
        .limit(100)
        .get();

      if (!nonPrivateUsers.empty) {
        auditResults.issuesFound += nonPrivateUsers.size;
        auditResults.details.push(`${nonPrivateUsers.size} users found with missing privacy settings. Defaulting to private.`);

        const batch = db.batch();
        nonPrivateUsers.docs.forEach(doc => {
          batch.update(doc.ref, { isLocationVisible: false });
        });
        await batch.commit();
      }

      // 2. Check for stale emergency requests (older than 7 days) that are still "pending"
      const sevenDaysAgo = new Date();
      sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 7);

      const staleRequests = await db.collection("blood_requests")
        .where("status", "==", "pending")
        .where("createdAt", "<", sevenDaysAgo)
        .limit(100)
        .get();

      if (!staleRequests.empty) {
        auditResults.issuesFound += staleRequests.size;
        auditResults.details.push(`Closed ${staleRequests.size} stale emergency requests.`);

        const batch = db.batch();
        staleRequests.docs.forEach(doc => {
          batch.update(doc.ref, { status: "expired", closedAt: FieldValue.serverTimestamp() });
        });
        await batch.commit();
      }

      // Log audit summary to Firestore for persistence
      await db.collection("maintenance_logs").add({
        type: "security_audit",
        ...auditResults
      });

      logger.info(`Security audit completed. Issues addressed: ${auditResults.issuesFound}`);
    } catch (error) {
      logger.error("Security audit failed", error);
      throw error;
    }
  }
);

/**
 * Helper for Rate Limit Cleanup
 */
async function cleanupOldRateLimits() {
  const oneDayAgo = new Date();
  oneDayAgo.setDate(oneDayAgo.getDate() - 1);

  const snapshot = await db.collection("rate_limits")
    .where("resetAt", "<", oneDayAgo)
    .limit(500)
    .get();

  if (snapshot.empty) return { deleted: 0 };

  const batch = db.batch();
  snapshot.docs.forEach(doc => batch.delete(doc.ref));
  await batch.commit();

  return { deleted: snapshot.size };
}