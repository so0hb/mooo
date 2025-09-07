const admin = require('firebase-admin');
const serviceAccount = require('../service-account-key.json');
const fs = require('fs');

// Initialize Firebase Admin SDK
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  projectId: 'oasy-f7d16'
});

const db = admin.firestore();

// Read and parse the JSON data
const jsonData = JSON.parse(fs.readFileSync('d:/Flutter_kh/moooo/assets/data/sample_data.json', 'utf8'));

console.log('Starting Firestore data upload...');

async function uploadData() {
  try {
    // Upload users
    if (jsonData.users) {
      await uploadCollection('users', jsonData.users);
    }

    // Upload courses
    if (jsonData.courses) {
      await uploadCollection('courses', jsonData.courses);
    }

    // Upload enrollments
    if (jsonData.enrollments) {
      await uploadCollection('enrollments', jsonData.enrollments);
    }

    // Upload appointments
    if (jsonData.appointments) {
      await uploadCollection('appointments', jsonData.appointments);
    }

    // Upload tasks
    if (jsonData.tasks) {
      await uploadCollection('tasks', jsonData.tasks);
    }

    // Upload service_providers
    if (jsonData.service_providers) {
      await uploadCollection('service_providers', jsonData.service_providers);
    }

    console.log('All data uploaded successfully!');
  } catch (error) {
    console.error('Error during data upload:', error);
  }
}

async function uploadCollection(collectionName, data) {
  console.log(`Uploading ${collectionName}...`);
  
  let count = 0;
  
  for (const [docId, docData] of Object.entries(data)) {
    // Process the document data
    const processedData = processData(docData);
    
    await db.collection(collectionName).doc(docId).set(processedData);
    count++;
  }
  
  console.log(`Uploaded ${count} documents to ${collectionName} collection`);
}

function processData(data) {
  if (typeof data === 'object' && data !== null) {
    const processed = {};
    
    for (const [key, value] of Object.entries(data)) {
      if (typeof value === 'string' && isIsoDateString(value)) {
        // Convert ISO date string to Firestore Timestamp
        try {
          processed[key] = admin.firestore.Timestamp.fromDate(new Date(value));
        } catch (e) {
          // If parsing fails, keep original value
          processed[key] = value;
        }
      } else if (typeof value === 'object' && value !== null) {
        // Recursively process nested objects
        processed[key] = processData(value);
      } else if (Array.isArray(value)) {
        // Process array items
        processed[key] = value.map(item => processData(item));
      } else {
        // Keep other values as is
        processed[key] = value;
      }
    }
    
    return processed;
  } else if (Array.isArray(data)) {
    return data.map(item => processData(item));
  } else {
    return data;
  }
}

function isIsoDateString(str) {
  try {
    // Check if it matches ISO date format
    const isoDateRegex = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d{3})?Z$/;
    return isoDateRegex.test(str);
  } catch (e) {
    return false;
  }
}

// Run the upload
uploadData();