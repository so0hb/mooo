const admin = require('firebase-admin');
const serviceAccount = require('../service-account-key.json');

// Initialize Firebase Admin SDK
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  projectId: 'oasy-f7d16'
});

async function createTestUser() {
  try {
    console.log('Creating test user...');
    
    // Create a test user
    const userRecord = await admin.auth().createUser({
      email: 'test@example.com',
      password: '123456',
      displayName: 'مستخدم تجريبي'
    });
    
    console.log('Successfully created test user:', userRecord.uid);
    
    // Also create a user document in Firestore
    const db = admin.firestore();
    await db.collection('users').doc(userRecord.uid).set({
      uid: userRecord.uid,
      email: 'test@example.com',
      displayName: 'مستخدم تجريبي',
      phoneNumber: '+967771234567',
      photoURL: '',
      emailVerified: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      lastLoginAt: admin.firestore.FieldValue.serverTimestamp(),
      isActive: true,
      role: 'user',
      preferences: {
        language: 'ar',
        notifications: true,
        theme: 'light'
      }
    });
    
    console.log('Successfully created user document in Firestore');
    console.log('Test user credentials:');
    console.log('Email: test@example.com');
    console.log('Password: 123456');
  } catch (error) {
    console.error('Error creating test user:', error);
  }
}

createTestUser();