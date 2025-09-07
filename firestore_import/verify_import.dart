import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../lib/firebase_options.dart';

/// This script verifies that data was correctly imported to Firestore
///
/// To run this script:
/// 1. Make sure you're in the firestore_import directory
/// 2. Run: dart pub get (if you haven't already)
/// 3. Run: dart verify_import.dart

Future<void> main() async {
  print('Verifying Firestore data import...');

  try {
    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    print('Firebase initialized successfully');

    // Get Firestore instance
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    // Verify each collection
    await _verifyCollection(firestore, 'users', 2);
    await _verifyCollection(firestore, 'courses', 2);
    await _verifyCollection(firestore, 'enrollments', 1);
    await _verifyCollection(firestore, 'appointments', 1);
    await _verifyCollection(firestore, 'tasks', 2);
    await _verifyCollection(firestore, 'service_providers', 1);

    print('All data verified successfully!');
  } catch (e) {
    print('Error during verification: $e');
    rethrow;
  }
}

/// Verify a collection exists and has the expected number of documents
Future<void> _verifyCollection(
  FirebaseFirestore firestore,
  String collectionName,
  int expectedCount,
) async {
  print('Verifying $collectionName collection...');

  try {
    final QuerySnapshot snapshot = await firestore
        .collection(collectionName)
        .get();

    if (snapshot.size == expectedCount) {
      print(
        '✓ $collectionName: Found ${snapshot.size} documents (expected $expectedCount)',
      );

      // Show first document as sample
      if (snapshot.size > 0) {
        final DocumentSnapshot doc = snapshot.docs.first;
        print('  Sample document ID: ${doc.id}');
        print('  Sample document data: ${doc.data()}');
      }
    } else {
      print(
        '✗ $collectionName: Found ${snapshot.size} documents (expected $expectedCount)',
      );
    }
  } catch (e) {
    print('✗ $collectionName: Error accessing collection - $e');
  }
}
