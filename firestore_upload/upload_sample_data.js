// Script to upload sample_data.json to Firestore
const admin = require('firebase-admin');
const serviceAccount = require('../service-account-key.json');
const fs = require('fs');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  projectId: 'oasy-f7d16'
});

const db = admin.firestore();

// Read and parse the JSON data
const jsonData = JSON.parse(fs.readFileSync('d:/Flutter_kh/moooo/sample_data.json', 'utf8'));

console.log('Starting Firestore data upload...');

async function uploadData() {
  try {
    // Upload users
    if (jsonData.users) {
      await uploadCollection('users', jsonData.users, 'id');
    }
    // Upload courses
    if (jsonData.courses) {
      await uploadCollection('courses', jsonData.courses, 'id');
    }
    // Upload appointments
    if (jsonData.appointments) {
      await uploadCollection('appointments', jsonData.appointments, 'id');
    }
    // Upload notifications
    if (jsonData.notifications) {
      await uploadCollection('notifications', jsonData.notifications, 'id');
    }
    console.log('All data uploaded successfully!');
  } catch (error) {
    console.error('Error during data upload:', error);
  }
}

async function uploadCollection(collectionName, data, idField) {
  console.log(`Uploading ${collectionName}...`);
  let count = 0;
  for (const item of data) {
    const docId = item[idField] || undefined;
    const processedData = processData(item);
    if (docId) {
      await db.collection(collectionName).doc(docId).set(processedData);
    } else {
      await db.collection(collectionName).add(processedData);
    }
    count++;
  }
  console.log(`Uploaded ${count} documents to ${collectionName} collection`);
}

function processData(data) {
  if (typeof data === 'object' && data !== null) {
    const processed = {};
    for (const [key, value] of Object.entries(data)) {
      if (typeof value === 'string' && isIsoDateString(value)) {
        try {
          processed[key] = admin.firestore.Timestamp.fromDate(new Date(value));
        } catch (e) {
          processed[key] = value;
        }
      } else if (Array.isArray(value)) {
        processed[key] = value.map(item => processData(item));
      } else if (typeof value === 'object' && value !== null) {
        processed[key] = processData(value);
      } else {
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
    const isoDateRegex = /^\d{4}-\d{2}-\d{2}$/;
    return isoDateRegex.test(str);
  } catch (e) {
    return false;
  }
}

uploadData();
