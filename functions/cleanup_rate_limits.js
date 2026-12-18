const functions = require("firebase-functions/v2/scheduler");
const functions = require("firebase-functions/v2/variables");
const admin = require("firebase-admin");
const logger = require("firebase-functions/logger");

admin.initializeApp();

// Runs daily at 3:00 AM UTC
exports.cleanupRateLimits = onSchedule("0 3 * * *", async (event) => {
  try {
    const db = admin.firestore();
    const batch = db.batch();

    const cutoff = Date.now() - (24 * 60 * 60 * 1000); // 24 hours

    const snapshot = await db
      .collection("rate_limits")
      .where("updatedAt", "<", new Date(cutoff))
      .limit(500)
      .get();

    if (snapshot.empty) {
      logger.info("Rate limit cleanup: No old documents found");
      return;
    }

    logger.info(`Rate limit cleanup: Found ${snapshot.size} old documents to delete`);

    snapshot.docs.forEach(doc => {
      batch.delete(doc.ref);
    });

    await batch.commit();
    logger.info(`Rate limit cleanup: deleted ${snapshot.size} documents`);
  } catch (error) {
    logger.error("Rate limit cleanup failed", error);
    throw error;
  }
});