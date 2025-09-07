import 'dart:convert';
import 'dart:io';

/// This script converts the sample JSON data to Firestore import format
///
/// To run this script:
/// 1. Run: dart convert_json_for_firestore.dart

Future<void> main() async {
  print('Converting JSON data to Firestore format...');

  try {
    // Read JSON file
    final String jsonString = await File(
      'assets/data/sample_data.json',
    ).readAsString();
    final Map<String, dynamic> jsonData = json.decode(jsonString);

    print('JSON data loaded successfully');

    // Create output directory if it doesn't exist
    final Directory outputDir = Directory('firestore_export');
    if (!await outputDir.exists()) {
      await outputDir.create(recursive: true);
    }

    // Convert each collection
    for (MapEntry<String, dynamic> collectionEntry in jsonData.entries) {
      final String collectionName = collectionEntry.key;
      final Map<String, dynamic> collectionData = collectionEntry.value;

      await _convertCollection(collectionName, collectionData, outputDir);
    }

    print('All data converted successfully!');
    print('Firestore import files created in firestore_export directory');
    print('');
    print('To import data to Firestore, use the Firebase CLI:');
    print(
      'firebase firestore:import firestore_export --project=your-project-id',
    );
  } catch (e) {
    print('Error during data conversion: $e');
    rethrow;
  }
}

/// Convert a collection to Firestore import format
Future<void> _convertCollection(
  String collectionName,
  Map<String, dynamic> data,
  Directory outputDir,
) async {
  print('Converting $collectionName...');

  final List<Map<String, dynamic>> documents = [];

  for (MapEntry<String, dynamic> docEntry in data.entries) {
    final String docId = docEntry.key;
    final dynamic docData = docEntry.value;

    // Process the document data
    final Map<String, dynamic> processedData =
        _processData(docData) as Map<String, dynamic>;

    // Create Firestore document format
    final Map<String, dynamic> firestoreDoc = {
      '__collections__': <String, dynamic>{},
      ...processedData,
    };

    documents.add({'__documentId__': docId, ...firestoreDoc});
  }

  // Write collection data to file
  final File collectionFile = File('${outputDir.path}/$collectionName.json');
  await collectionFile.writeAsString(
    JsonEncoder.withIndent('  ').convert({
      '__collections__': {collectionName: documents},
    }),
  );

  print(
    'Converted ${documents.length} documents to $collectionName collection',
  );
}

/// Process data to convert date strings to Firestore timestamps
dynamic _processData(dynamic data) {
  if (data is Map<String, dynamic>) {
    final Map<String, dynamic> processed = <String, dynamic>{};

    data.forEach((key, value) {
      if (value is String && _isIsoDateString(value)) {
        // Convert ISO date string to Firestore timestamp format
        try {
          final DateTime dateTime = DateTime.parse(value);
          processed[key] = {
            '_seconds': dateTime.millisecondsSinceEpoch ~/ 1000,
            '_nanoseconds': (dateTime.millisecondsSinceEpoch % 1000) * 1000000,
          };
        } catch (e) {
          // If parsing fails, keep original value
          processed[key] = value;
        }
      } else if (value is Map<String, dynamic>) {
        // Recursively process nested objects
        processed[key] = _processData(value);
      } else if (value is List) {
        // Process list items
        processed[key] = value
            .map<dynamic>((item) => _processData(item))
            .toList();
      } else {
        // Keep other values as is
        processed[key] = value;
      }
    });

    return processed;
  } else if (data is List) {
    return data.map<dynamic>((item) => _processData(item)).toList();
  } else {
    return data;
  }
}

/// Check if a string is an ISO date string
bool _isIsoDateString(String str) {
  try {
    // Check if it matches ISO date format
    final RegExp isoDateRegex = RegExp(
      r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d{3})?Z$',
    );
    return isoDateRegex.hasMatch(str);
  } catch (e) {
    return false;
  }
}
