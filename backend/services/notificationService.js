const { initFirebase, admin } = require('../config/firebase');

async function sendPushNotification({ fcmToken, title, body, data = {} }) {
  const firebaseApp = initFirebase();
  if (!firebaseApp || !fcmToken) {
    return { sent: false, reason: 'Firebase not configured or token missing' };
  }

  const message = {
    token: fcmToken,
    notification: { title, body },
    data
  };

  await admin.messaging().send(message);
  return { sent: true };
}

module.exports = { sendPushNotification };
