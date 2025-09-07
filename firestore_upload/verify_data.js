const admin = require('firebase-admin');
const serviceAccount = require('../service-account-key.json');

// Initialize Firebase Admin SDK
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  projectId: 'oasy-f7d16'
});

const db = admin.firestore();

async function verifyData() {
  try {
    console.log('Verifying Firestore data...');
    
    // Check courses collection
    const coursesSnapshot = await db.collection('courses').get();
    console.log(`Found ${coursesSnapshot.size} courses in Firestore`);
    
    coursesSnapshot.forEach(doc => {
      console.log(`- Course: ${doc.data().title} (ID: ${doc.id})`);
    });
    
    // Check service_providers collection
    const providersSnapshot = await db.collection('service_providers').get();
    console.log(`Found ${providersSnapshot.size} service providers in Firestore`);
    
    providersSnapshot.forEach(doc => {
      console.log(`- Provider: ${doc.data().name} (ID: ${doc.id})`);
    });
    
    console.log('Data verification completed!');
  } catch (error) {
    console.error('Error during data verification:', error);
  }
}

// Run the verification
verifyData();