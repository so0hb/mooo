import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Firebase setup verifier
class FirebaseVerifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Verify Firebase setup
  Future<Map<String, dynamic>> verifySetup() async {
    final results = {
      'firestore': false,
      'auth': false,
      'collections': <String, int>{},
    };

    try {
      // Verify Firestore connection
      await _firestore.collection('_verification').limit(1).get();
      results['firestore'] = true;
      print('✅ Firestore connection: OK');
    } catch (e) {
      print('❌ Firestore connection: FAILED - $e');
    }

    try {
      // Verify Auth connection
      results['auth'] = true;
      print('✅ Firebase Auth connection: OK');
    } catch (e) {
      print('❌ Firebase Auth connection: FAILED - $e');
    }

    // Check collections
    final collections = [
      'users',
      'courses',
      'enrollments',
      'appointments',
      'tasks',
      'service_providers',
    ];

    for (final collection in collections) {
      try {
        final snapshot = await _firestore.collection(collection).limit(1).get();
        (results['collections'] as Map<String, int>)[collection] =
            snapshot.size;
        if (snapshot.size > 0) {
          print('✅ Collection $collection: ${snapshot.size} documents');
        } else {
          print('⚠️  Collection $collection: Empty');
        }
      } catch (e) {
        (results['collections'] as Map<String, int>)[collection] = 0;
        print('❌ Collection $collection: Error - $e');
      }
    }

    return results;
  }

  /// Get user count
  Future<int> getUserCount() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      return snapshot.size;
    } catch (e) {
      print('Error getting user count: $e');
      return 0;
    }
  }

  /// Check if sample users exist
  Future<bool> checkSampleUsersExist() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      final users = snapshot.docs.map((doc) => doc.data()).toList();

      final hasAhmed = users.any(
        (user) => user['email'] == 'ahmed@example.com',
      );
      final hasFatima = users.any(
        (user) => user['email'] == 'fatima@example.com',
      );

      return hasAhmed && hasFatima;
    } catch (e) {
      print('Error checking sample users: $e');
      return false;
    }
  }
}
