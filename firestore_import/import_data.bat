@echo off
echo Firestore Data Import Script
echo ==========================

echo.
echo Step 1: Converting JSON data to Firestore format...
dart firestore_import/convert_json_for_firestore.dart

if %errorlevel% neq 0 (
    echo Error: Failed to convert JSON data
    exit /b %errorlevel%
)

echo.
echo Step 2: Please import the data using Firebase CLI:
echo    firebase firestore:import firestore_export --project=your-project-id
echo.
echo Replace 'your-project-id' with your actual Firebase project ID.
echo Make sure you're logged in to Firebase CLI first:
echo    firebase login