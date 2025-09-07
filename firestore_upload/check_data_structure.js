const admin = require('firebase-admin');
const serviceAccount = require('../service-account-key.json');

// Initialize Firebase Admin SDK
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  projectId: 'oasy-f7d16'
});

const db = admin.firestore();

async function checkDataStructure() {
  try {
    console.log('Checking Firestore data structure...');
    
    // Check a sample course document
    const courseDoc = await db.collection('courses').doc('course1').get();
    if (courseDoc.exists) {
      console.log('Course document structure:');
      console.log(JSON.stringify(courseDoc.data(), null, 2));
    } else {
      console.log('Course document not found');
    }
    
    // Check a sample service provider document
    const providerDoc = await db.collection('service_providers').doc('provider1').get();
    if (providerDoc.exists) {
      console.log('\nService provider document structure:');
      console.log(JSON.stringify(providerDoc.data(), null, 2));
    } else {
      console.log('Service provider document not found');
    }
    
    console.log('Data structure check completed!');
  } catch (error) {
    console.error('Error during data structure check:', error);
  }
}

// Run the check
checkDataStructure();