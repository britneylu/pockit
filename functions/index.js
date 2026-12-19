const { initializeApp } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { getFirestore } = require('firebase-admin/firestore');
const { https, runWith } = require('firebase-functions/v1');

initializeApp();

// use the verified session uid and require a recent sign in
exports.deleteAccount = runWith({ timeoutSeconds: 540 }).https.onCall(
  async (_data, context) => {
    if (!context.auth) {
      throw new https.HttpsError('unauthenticated', 'Sign in first.');
    }
    const token = context.rawRequest.get('authorization')?.split(' ')[1];
    if (!token) {
      throw new https.HttpsError('unauthenticated', 'Sign in first.');
    }
    const auth = getAuth();
    let session;
    // reject revoked tokens before deleting any data
    try {
      session = await auth.verifyIdToken(token, true);
    } catch (_) {
      throw new https.HttpsError('unauthenticated', 'Sign in again.');
    }
    if (Date.now() / 1000 - session.auth_time > 300) {
      throw new https.HttpsError('failed-precondition', 'Sign in again.');
    }
    const firestore = getFirestore();
    // delete nested data before removing the sign in account
    await firestore.recursiveDelete(
      firestore.collection('users').doc(session.uid),
    );
    await auth.deleteUser(session.uid);
    return true;
  },
);

// clean up any remaining data after auth deletion and retry on failure
exports.purgeDeletedAccount = runWith({
  failurePolicy: true,
  timeoutSeconds: 540,
}).auth.user().onDelete((user) => {
  const firestore = getFirestore();
  return firestore.recursiveDelete(firestore.collection('users').doc(user.uid));
});
