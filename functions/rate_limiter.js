/**
 * Distributed Rate Limiter for LifeDrop Cloud Functions
 *
 * Uses Firestore as a centralized, distributed store so that rate limits
 * are enforced across all Cloud Function instances, not just a single process.
 *
 * Two algorithms are supported:
 *
 * 1. Sliding Window Counter (default) - Tracks request timestamps in a
 *    rolling time window. More accurate but stores more documents.
 *
 * 2. Token Bucket - Allows short bursts up to a bucket capacity, then
 *    enforces a steady refill rate. Good for APIs where occasional bursts
 *    are acceptable.
 *
 * Usage:
 *
 *   const { rateLimit } = require('./rate_limiter');
 *
 *   // 5 requests per minute per user
 *   const result = await rateLimit({
 *     key: 'user_123',
 *     windowMs: 60_000,
 *     maxRequests: 5,
 *   });
 *
 *   if (!result.allowed) {
 *     throw new HttpsError('resource-exhausted', result.message);
 *   }
 */

const {
  getFirestore,
  FieldValue,
  Timestamp,
} = require("firebase-admin/firestore");

const db = getFirestore();

const RATE_LIMIT_COLLECTION = "rate_limits";
const CLEANUP_OLDER_THAN_MS = 24 * 60 * 60 * 1000; // 24 hours

/**
 * Atomic rate limit check using Firestore transactions.
 *
 * @param {Object} options
 * @param {string} options.key Unique identifier for the rate limit bucket
 *   (e.g. "user:uid:action" or "ip:1.2.3.4")
 * @param {number} options.windowMs Time window in milliseconds
 * @param {number} options.maxRequests Maximum requests allowed in the window
 * @param {string} options.algorithm "sliding-window" (default) or "token-bucket"
 * @param {number} [options.burstCapacity] For token bucket: max burst capacity
 * @returns {Promise<{allowed: boolean, remaining: number, resetAt: Date|null, retryAfter: number|null, message: string}>}
 */
async function rateLimit({
  key,
  windowMs,
  maxRequests,
  algorithm = "sliding-window",
  burstCapacity,
}) {
  if (!key || typeof key !== "string") {
    throw new Error("rateLimit: key is required and must be a string");
  }

  if (!windowMs || windowMs <= 0) {
    throw new Error("rateLimit: windowMs must be a positive number");
  }

  if (!maxRequests || maxRequests <= 0) {
    throw new Error("rateLimit: maxRequests must be a positive number");
  }

  const now = Date.now();
  const nowTimestamp = Timestamp.fromMillis(now);
  const sanitizedKey = key.replace(/[.*\[\]~\\/]/g, "_"); // Firestore-safe doc ID
  const docRef = db.collection(RATE_LIMIT_COLLECTION).doc(sanitizedKey);

  let result;

  try {
    result = await db.runTransaction(async (transaction) => {
      const doc = await transaction.get(docRef);
      const data = doc.exists ? doc.data() : {};

      const windowStart = now - windowMs;

      if (algorithm === "token-bucket") {
        const capacity = burstCapacity ?? maxRequests;
        const refillRate = maxRequests / windowMs; // tokens per ms

        const lastRefill = data.lastRefill ?? now;
        const tokens = Math.min(
          capacity,
          (data.tokens ?? capacity) +
            (now - lastRefill) * refillRate
        );

        if (tokens >= 1) {
          transaction.set(
            docRef,
            {
              tokens: tokens - 1,
              lastRefill: now,
              updatedAt: nowTimestamp,
            },
            { merge: true }
          );

          const retryAfter = tokens < 1 ? Math.ceil((1 - tokens) / refillRate) : null;

          return {
            allowed: true,
            remaining: Math.floor(tokens - 1),
            resetAt: null,
            retryAfter: null,
            message: null,
          };
        } else {
          const retryAfterMs = Math.ceil((1 - tokens) / refillRate);
          return {
            allowed: false,
            remaining: 0,
            resetAt: new Date(now + retryAfterMs),
            retryAfter: retryAfterMs,
            message: `Rate limit exceeded. Try again in ${retryAfterMs}ms.`,
          };
        }
      } else {
        // Default: sliding window counter
        const timestamps = Array.isArray(data.timestamps)
          ? data.timestamps.filter((t) => t > windowStart)
          : [];

        if (timestamps.length >= maxRequests) {
          const oldest = Math.min(...timestamps);
          const retryAfterMs = oldest + windowMs - now;

          return {
            allowed: false,
            remaining: 0,
            resetAt: new Date(oldest + windowMs),
            retryAfter: Math.max(0, retryAfterMs),
            message: `Rate limit exceeded. Try again in ${Math.max(0, Math.ceil(retryAfterMs / 1000))}s.`,
          };
        }

        timestamps.push(now);

        transaction.set(
          docRef,
          {
            timestamps,
            updatedAt: nowTimestamp,
          },
          { merge: true }
        );

        return {
          allowed: true,
          remaining: Math.max(0, maxRequests - timestamps.length),
          resetAt: new Date(now + windowMs),
          retryAfter: null,
          message: null,
        };
      }
    });
  } catch (error) {
    // If the transaction fails (e.g. conflict), fail open to avoid
    // blocking legitimate users during transient issues.
    console.error("Rate limiter transaction failed:", error);
    return {
      allowed: true,
      remaining: null,
      resetAt: null,
      retryAfter: null,
      message: null,
    };
  }

  return result;
}

/**
 * Convenience wrapper that throws a Firebase HttpsError when rate limited.
 *
 * @param {Object} options Same options as rateLimit()
 * @param {import('firebase-functions/v2/https').HttpsError} [errorClass] Error class to throw
 * @throws {HttpsError} With code 'resource-exhausted' when rate limited
 */
async function enforceRateLimit(options, errorClass) {
  const result = await rateLimit(options);

  if (!result.allowed) {
    const error = new errorClass
      ? new errorClass("resource-exhausted", result.message)
      : new Error(result.message);

    error.retryAfter = result.retryAfter;
    throw error;
  }

  return result;
}

/**
 * Predefined rate limit configurations for common LifeDrop actions.
 *
 * These are the recommended limits for a blood donation app:
 *
 * - Emergency blood request: 1 per 10 minutes per user
 * - Blood request submission: 3 per hour per user
 * - Notification send: 5 per minute per user
 * - Donor registration: 1 per day per user
 * - General API: 60 per minute per user
 * - Login attempts: 5 per 10 minutes per user
 */
const RATE_LIMIT_POLICIES = {
  emergency_request: {
    windowMs: 10 * 60 * 1000, // 10 minutes
    maxRequests: 1,
  },
  blood_request: {
    windowMs: 60 * 60 * 1000, // 1 hour
    maxRequests: 3,
  },
  notification_send: {
    windowMs: 60 * 1000, // 1 minute
    maxRequests: 5,
  },
  donor_registration: {
    windowMs: 24 * 60 * 60 * 1000, // 24 hours
    maxRequests: 1,
  },
  general_api: {
    windowMs: 60 * 1000, // 1 minute
    maxRequests: 60,
  },
  login_attempts: {
    windowMs: 10 * 60 * 1000, // 10 minutes
    maxRequests: 5,
  },
};

/**
 * Apply a named rate limit policy to a key.
 *
 * @param {string} policyName One of the keys in RATE_LIMIT_POLICIES
 * @param {string} key Unique identifier (user ID, IP, etc.)
 * @returns {Promise<{allowed: boolean, remaining: number, resetAt: Date|null, retryAfter: number|null, message: string}>}
 */
async function applyPolicy(policyName, key) {
  const policy = RATE_LIMIT_POLICIES[policyName];

  if (!policy) {
    throw new Error(
      `Unknown rate limit policy: ${policyName}. Available: ${Object.keys(RATE_LIMIT_POLICIES).join(", ")}`
    );
  }

  return rateLimit({
    ...policy,
    key,
  });
}

/**
 * Clean up old rate limit documents.
 *
 * Call this periodically (e.g. via a scheduled Cloud Function) to prevent
 * unbounded growth of the rate_limits collection.
 *
 * @returns {Promise<{deleted: number}>}
 */
async function cleanupOldRateLimits() {
  const cutoff = Timestamp.fromMillis(Date.now() - CLEANUP_OLDER_THAN_MS);

  const snapshot = await db
    .collection(RATE_LIMIT_COLLECTION)
    .where("updatedAt", "<", cutoff)
    .limit(500)
    .get();

  const batch = db.batch();

  for (const doc of snapshot.docs) {
    batch.delete(doc.ref);
  }

  if (snapshot.docs.length > 0) {
    await batch.commit();
  }

  return { deleted: snapshot.docs.length };
}

module.exports = {
  rateLimit,
  enforceRateLimit,
  applyPolicy,
  cleanupOldRateLimits,
  RATE_LIMIT_COLLECTION,
  RATE_LIMIT_POLICIES,
};