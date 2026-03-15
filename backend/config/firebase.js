const admin = require('firebase-admin');

let firebaseApp;

function initFirebase() {
  if (firebaseApp) {
    return firebaseApp;
  }

  if (!process.env.FCM_PROJECT_ID || !process.env.FCM_CLIENT_EMAIL || !process.env.FCM_PRIVATE_KEY) {
    return null;
  }

  firebaseApp = admin.initializeApp({
    credential: admin.credential.cert({
      projectId: process.env.FCM_PROJECT_ID,
      clientEmail: process.env.FCM_CLIENT_EMAIL,
      privateKey: process.env.FCM_PRIVATE_KEY.replace(/\\n/g, '\n')
    })
  });

  return firebaseApp;
}

module.exports = { initFirebase, admin };
