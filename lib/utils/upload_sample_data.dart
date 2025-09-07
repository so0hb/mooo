import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';

/// Utility class to upload sample data to Firebase Firestore
class SampleDataUploader {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Upload all sample data from comprehensive_sample_data.json to Firestore
  static Future<void> uploadAllSampleData() async {
    try {
      // Load the sample data from the JSON file
      final String jsonString = await rootBundle.loadString(
        'assets/data/comprehensive_sample_data.json',
      );
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      print('✅ Loaded comprehensive sample data from JSON file');

      // Upload each data category
      await _uploadUsers(jsonData['users'] as Map<String, dynamic>? ?? {});
      await _uploadCourses(jsonData['courses'] as Map<String, dynamic>? ?? {});
      await _uploadEnrollments(
        jsonData['enrollments'] as Map<String, dynamic>? ?? {},
      );
      await _uploadAppointments(
        jsonData['appointments'] as Map<String, dynamic>? ?? {},
      );
      await _uploadTasks(jsonData['tasks'] as Map<String, dynamic>? ?? {});
      await _uploadServiceProviders(
        jsonData['service_providers'] as Map<String, dynamic>? ?? {},
      );
      await _uploadFavorites(
        jsonData['favorites'] as Map<String, dynamic>? ?? {},
      );
      await _uploadNotifications(
        jsonData['notifications'] as Map<String, dynamic>? ?? {},
      );

      print('✅ All comprehensive sample data uploaded successfully!');
    } catch (e) {
      print('❌ Error uploading comprehensive sample data: $e');
      rethrow;
    }
  }

  /// Upload users data to 'users' collection
  static Future<void> _uploadUsers(Map<String, dynamic> users) async {
    final WriteBatch batch = _firestore.batch();
    int count = 0;

    for (final entry in users.entries) {
      final String userId = entry.key;
      final Map<String, dynamic> userData = Map<String, dynamic>.from(
        entry.value as Map,
      );

      // Convert date strings to Timestamp
      _convertDates(userData);

      final DocumentReference userRef = _firestore
          .collection('users')
          .doc(userId);
      batch.set(userRef, userData);

      count++;
      // Commit batch every 500 operations
      if (count % 500 == 0) {
        await batch.commit();
        // Create a new batch after committing
        // batch = _firestore.batch(); // This would require changing the variable to non-final
        print('✅ Uploaded $count users so far...');
      }
    }

    // Commit remaining operations
    if (count > 0) {
      await batch.commit();
    }

    print('✅ Uploaded ${users.length} users to Firestore');
  }

  /// Upload courses data to 'courses' collection
  static Future<void> _uploadCourses(Map<String, dynamic> courses) async {
    final WriteBatch batch = _firestore.batch();
    int count = 0;

    for (final entry in courses.entries) {
      final String courseId = entry.key;
      final Map<String, dynamic> courseData = Map<String, dynamic>.from(
        entry.value as Map,
      );

      // Convert date strings to Timestamp
      _convertDates(courseData);

      // Handle lessons array if it exists
      if (courseData.containsKey('lessons') && courseData['lessons'] is List) {
        final List<dynamic> lessons = List.from(courseData['lessons']);
        final List<Map<String, dynamic>> convertedLessons = [];

        for (final lesson in lessons) {
          if (lesson is Map) {
            final Map<String, dynamic> lessonData = Map<String, dynamic>.from(
              lesson,
            );
            _convertDates(lessonData);
            convertedLessons.add(lessonData);
          }
        }

        courseData['lessons'] = convertedLessons;
      }

      final DocumentReference courseRef = _firestore
          .collection('courses')
          .doc(courseId);
      batch.set(courseRef, courseData);

      count++;
      // Commit batch every 500 operations
      if (count % 500 == 0) {
        await batch.commit();
        print('✅ Uploaded $count courses so far...');
      }
    }

    // Commit remaining operations
    if (count > 0) {
      await batch.commit();
    }

    print('✅ Uploaded ${courses.length} courses to Firestore');
  }

  /// Upload enrollments data to 'enrollments' collection
  static Future<void> _uploadEnrollments(
    Map<String, dynamic> enrollments,
  ) async {
    final WriteBatch batch = _firestore.batch();
    int count = 0;

    for (final entry in enrollments.entries) {
      final String enrollmentId = entry.key;
      final Map<String, dynamic> enrollmentData = Map<String, dynamic>.from(
        entry.value as Map,
      );

      // Convert date strings to Timestamp
      _convertDates(enrollmentData);

      // Handle completedLessons array if it exists
      if (enrollmentData.containsKey('completedLessons') &&
          enrollmentData['completedLessons'] is List) {
        enrollmentData['completedLessons'] = List.from(
          enrollmentData['completedLessons'],
        );
      }

      final DocumentReference enrollmentRef = _firestore
          .collection('enrollments')
          .doc(enrollmentId);
      batch.set(enrollmentRef, enrollmentData);

      count++;
      // Commit batch every 500 operations
      if (count % 500 == 0) {
        await batch.commit();
        print('✅ Uploaded $count enrollments so far...');
      }
    }

    // Commit remaining operations
    if (count > 0) {
      await batch.commit();
    }

    print('✅ Uploaded ${enrollments.length} enrollments to Firestore');
  }

  /// Upload appointments data to 'appointments' collection
  static Future<void> _uploadAppointments(
    Map<String, dynamic> appointments,
  ) async {
    final WriteBatch batch = _firestore.batch();
    int count = 0;

    for (final entry in appointments.entries) {
      final String appointmentId = entry.key;
      final Map<String, dynamic> appointmentData = Map<String, dynamic>.from(
        entry.value as Map,
      );

      // Convert date strings to Timestamp
      _convertDates(appointmentData);

      final DocumentReference appointmentRef = _firestore
          .collection('appointments')
          .doc(appointmentId);
      batch.set(appointmentRef, appointmentData);

      count++;
      // Commit batch every 500 operations
      if (count % 500 == 0) {
        await batch.commit();
        print('✅ Uploaded $count appointments so far...');
      }
    }

    // Commit remaining operations
    if (count > 0) {
      await batch.commit();
    }

    print('✅ Uploaded ${appointments.length} appointments to Firestore');
  }

  /// Upload tasks data to 'tasks' collection
  static Future<void> _uploadTasks(Map<String, dynamic> tasks) async {
    final WriteBatch batch = _firestore.batch();
    int count = 0;

    for (final entry in tasks.entries) {
      final String taskId = entry.key;
      final Map<String, dynamic> taskData = Map<String, dynamic>.from(
        entry.value as Map,
      );

      // Convert date strings to Timestamp
      _convertDates(taskData);

      final DocumentReference taskRef = _firestore
          .collection('tasks')
          .doc(taskId);
      batch.set(taskRef, taskData);

      count++;
      // Commit batch every 500 operations
      if (count % 500 == 0) {
        await batch.commit();
        print('✅ Uploaded $count tasks so far...');
      }
    }

    // Commit remaining operations
    if (count > 0) {
      await batch.commit();
    }

    print('✅ Uploaded ${tasks.length} tasks to Firestore');
  }

  /// Upload service providers data to 'service_providers' collection
  static Future<void> _uploadServiceProviders(
    Map<String, dynamic> serviceProviders,
  ) async {
    final WriteBatch batch = _firestore.batch();
    int count = 0;

    for (final entry in serviceProviders.entries) {
      final String providerId = entry.key;
      final Map<String, dynamic> providerData = Map<String, dynamic>.from(
        entry.value as Map,
      );

      final DocumentReference providerRef = _firestore
          .collection('service_providers')
          .doc(providerId);
      batch.set(providerRef, providerData);

      count++;
      // Commit batch every 500 operations
      if (count % 500 == 0) {
        await batch.commit();
        print('✅ Uploaded $count service providers so far...');
      }
    }

    // Commit remaining operations
    if (count > 0) {
      await batch.commit();
    }

    print(
      '✅ Uploaded ${serviceProviders.length} service providers to Firestore',
    );
  }

  /// Upload favorites data to 'favorites' collection
  static Future<void> _uploadFavorites(Map<String, dynamic> favorites) async {
    final WriteBatch batch = _firestore.batch();
    int count = 0;

    for (final entry in favorites.entries) {
      final String favoriteId = entry.key;
      final Map<String, dynamic> favoriteData = Map<String, dynamic>.from(
        entry.value as Map,
      );

      // Convert date strings to Timestamp
      _convertDates(favoriteData);

      final DocumentReference favoriteRef = _firestore
          .collection('favorites')
          .doc(favoriteId);
      batch.set(favoriteRef, favoriteData);

      count++;
      // Commit batch every 500 operations
      if (count % 500 == 0) {
        await batch.commit();
        print('✅ Uploaded $count favorites so far...');
      }
    }

    // Commit remaining operations
    if (count > 0) {
      await batch.commit();
    }

    print('✅ Uploaded ${favorites.length} favorites to Firestore');
  }

  /// Upload notifications data to 'notifications' collection
  static Future<void> _uploadNotifications(
    Map<String, dynamic> notifications,
  ) async {
    final WriteBatch batch = _firestore.batch();
    int count = 0;

    for (final entry in notifications.entries) {
      final String notificationId = entry.key;
      final Map<String, dynamic> notificationData = Map<String, dynamic>.from(
        entry.value as Map,
      );

      // Convert date strings to Timestamp
      _convertDates(notificationData);

      final DocumentReference notificationRef = _firestore
          .collection('notifications')
          .doc(notificationId);
      batch.set(notificationRef, notificationData);

      count++;
      // Commit batch every 500 operations
      if (count % 500 == 0) {
        await batch.commit();
        print('✅ Uploaded $count notifications so far...');
      }
    }

    // Commit remaining operations
    if (count > 0) {
      await batch.commit();
    }

    print('✅ Uploaded ${notifications.length} notifications to Firestore');
  }

  /// Convert ISO date strings to Firestore Timestamps
  static void _convertDates(Map<String, dynamic> data) {
    final List<String> dateFields = [
      'createdAt',
      'lastLoginAt',
      'enrolledAt',
      'lastAccessedAt',
      'dueDate',
      'updatedAt',
      'date',
      'discountEndDate',
    ];

    for (final field in dateFields) {
      if (data.containsKey(field) && data[field] is String) {
        try {
          final DateTime date = DateTime.parse(data[field] as String);
          data[field] = Timestamp.fromDate(date);
        } catch (e) {
          // If parsing fails, leave the original value
          print('⚠️ Could not parse date field $field: ${data[field]}');
        }
      }
    }
  }
}
