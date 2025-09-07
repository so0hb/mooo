// Script to update all courses in Firestore to have isPublished: true
const admin = require('firebase-admin');
const serviceAccount = require('../service-account-key.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  projectId: 'oasy-f7d16'
});

const db = admin.firestore();

async function updateCourses() {
  const snapshot = await db.collection('courses').get();
  let count = 0;
  for (const doc of snapshot.docs) {
    await doc.ref.update({ isPublished: true });
    count++;
  }
  console.log(`Updated ${count} courses with isPublished: true`);
}

updateCourses();
