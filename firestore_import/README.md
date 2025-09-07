# Firestore Data Import Script

This directory contains scripts and instructions for importing sample data to Firebase Firestore.

## Important Notice

The data import process has been simplified. The converted data files are already available in the `firestore_export` directory in the project root.

## Quick Import

To import the data to Firestore:

1. Make sure you have Firebase CLI installed
2. Run the import script from the project root:
   - Windows: `import_firestore_data.bat`
   - macOS/Linux: `import_firestore_data.sh`

Or manually run:
```bash
firebase firestore:import firestore_export --project=oasy-f7d16
```

## Detailed Instructions

For detailed instructions, please refer to the main import guide:
[FIRESTORE_IMPORT_INSTRUCTIONS.md](../FIRESTORE_IMPORT_INSTRUCTIONS.md)

## Files in this directory

- `convert_json_for_firestore.dart`: Dart script to convert JSON data to Firestore format (already run)
- `import_data.bat`: Windows batch script for manual conversion
- `import_data.sh`: Unix/Linux bash script for manual conversion
- `pubspec.yaml`: Dependencies for the Dart script
- `README.md`: This file

The actual data files are in the `firestore_export` directory in the project root.
