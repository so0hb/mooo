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
const jsonData = JSON.parse(fs.readFileSync('d:/Flutter_kh/moooo/assets/data/comprehensive_sample_data.json', 'utf8'));

console.log('Starting Firestore data upload...');

// Function to parse duration string (e.g., "15:30" or "30 يوم")
function parseDuration(durationStr) {
  if (!durationStr) return 0;
  
  // If it's in format "MM:SS" or "HH:MM:SS"
  if (durationStr.includes(':')) {
    const parts = durationStr.split(':');
    if (parts.length === 2) {
      // MM:SS
      return parseInt(parts[0]) * 60 + parseInt(parts[1]);
    } else if (parts.length === 3) {
      // HH:MM:SS
      return parseInt(parts[0]) * 3600 + parseInt(parts[1]) * 60 + parseInt(parts[2]);
    }
  } else if (durationStr.includes('يوم')) {
    // If it's in format "X يوم"
    const days = parseInt(durationStr);
    return days * 24 * 60 * 60; // Convert days to seconds
  }
  
  return 0;
}

async function uploadData() {
  try {
    // Upload users
    if (jsonData.users) {
      await uploadCollection('users', jsonData.users);
    }

    // Upload courses with proper structure
    if (jsonData.courses) {
      const processedCourses = {};
      for (const [courseId, courseData] of Object.entries(jsonData.courses)) {
        // Transform the course data to match the expected structure
        const transformedCourse = {
          ...courseData,
          // Convert duration from string to number if needed
          duration: typeof courseData.duration === 'string' ? 
            parseInt(courseData.duration) : courseData.duration,
        };
        
        processedCourses[courseId] = transformedCourse;
      }
      await uploadCollection('courses', processedCourses);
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

    // Upload favorites
    if (jsonData.favorites) {
      await uploadCollection('favorites', jsonData.favorites);
    }

    // Upload notifications
    if (jsonData.notifications) {
      await uploadCollection('notifications', jsonData.notifications);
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
  // Check if it's an array-like object (with numeric keys)
  if (typeof data === 'object' && data !== null && !Array.isArray(data)) {
    // Check if it's an array-like object
    const keys = Object.keys(data);
    const isNumericArray = keys.length > 0 && keys.every(key => /^\d+$/.test(key));
    
    if (isNumericArray) {
      // Convert to real array
      const array = [];
      for (let i = 0; i < keys.length; i++) {
        if (data.hasOwnProperty(i.toString())) {
          array.push(processData(data[i.toString()]));
        }
      }
      return array;
    }
    
    // Process as regular object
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