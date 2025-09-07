const admin = require('firebase-admin');
const serviceAccount = require('../service-account-key.json');

// Initialize Firebase Admin SDK
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  projectId: 'oasy-f7d16'
});

const db = admin.firestore();

async function verifyData() {
  console.log('🔍 Verifying Firestore data...\n');
  
  try {
    // Verify users collection
    console.log('📋 Checking users collection...');
    const usersSnapshot = await db.collection('users').get();
    console.log(`✅ Found ${usersSnapshot.size} users\n`);
    
    // Verify courses collection
    console.log('📚 Checking courses collection...');
    const coursesSnapshot = await db.collection('courses').get();
    console.log(`✅ Found ${coursesSnapshot.size} courses\n`);
    
    // Verify enrollments collection
    console.log('📝 Checking enrollments collection...');
    const enrollmentsSnapshot = await db.collection('enrollments').get();
    console.log(`✅ Found ${enrollmentsSnapshot.size} enrollments\n`);
    
    // Verify appointments collection
    console.log('📅 Checking appointments collection...');
    const appointmentsSnapshot = await db.collection('appointments').get();
    console.log(`✅ Found ${appointmentsSnapshot.size} appointments\n`);
    
    // Verify tasks collection
    console.log('✅ Checking tasks collection...');
    const tasksSnapshot = await db.collection('tasks').get();
    console.log(`✅ Found ${tasksSnapshot.size} tasks\n`);
    
    // Verify service_providers collection
    console.log('👨‍🏫 Checking service providers collection...');
    const providersSnapshot = await db.collection('service_providers').get();
    console.log(`✅ Found ${providersSnapshot.size} service providers\n`);
    
    // Verify favorites collection
    console.log('❤️ Checking favorites collection...');
    const favoritesSnapshot = await db.collection('favorites').get();
    console.log(`✅ Found ${favoritesSnapshot.size} favorites\n`);
    
    // Verify notifications collection
    console.log('🔔 Checking notifications collection...');
    const notificationsSnapshot = await db.collection('notifications').get();
    console.log(`✅ Found ${notificationsSnapshot.size} notifications\n`);
    
    console.log('🎉 All data verification completed successfully!');
    console.log('\n📊 Summary:');
    console.log(`   Users: ${usersSnapshot.size}`);
    console.log(`   Courses: ${coursesSnapshot.size}`);
    console.log(`   Enrollments: ${enrollmentsSnapshot.size}`);
    console.log(`   Appointments: ${appointmentsSnapshot.size}`);
    console.log(`   Tasks: ${tasksSnapshot.size}`);
    console.log(`   Service Providers: ${providersSnapshot.size}`);
    console.log(`   Favorites: ${favoritesSnapshot.size}`);
    console.log(`   Notifications: ${notificationsSnapshot.size}`);
    
  } catch (error) {
    console.error('❌ Error during data verification:', error);
  }
}

// Run the verification
verifyData();