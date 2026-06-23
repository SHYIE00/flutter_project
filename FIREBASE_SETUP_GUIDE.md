# Firebase Setup Guide for Dental Clinic App

## 🚨 IMPORTANT: Complete Firebase Setup Required

Your appointment booking is failing because Firebase is not properly configured. Follow these steps to fix it:

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click "Create a project"
3. Enter project name: `dental-clinic-app` (or your preferred name)
4. Enable Google Analytics (optional)
5. Click "Create project"

## Step 2: Add Flutter App to Firebase

1. In Firebase Console, click "Add app" → Flutter icon
2. Enter package name: `com.example.flutter_project` (or your package name)
3. Enter app nickname: `Dental Clinic App`
4. Click "Register app"

## Step 3: Download Configuration Files

### For Android:
1. Download `google-services.json`
2. Place it in `android/app/` directory

### For iOS:
1. Download `GoogleService-Info.plist`
2. Place it in `ios/Runner/` directory

## Step 4: Update Firebase Options

1. Open `firebase_options.dart` in your project
2. Replace all placeholder values with your actual Firebase config:

```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_ACTUAL_API_KEY',
  appId: 'YOUR_ACTUAL_APP_ID',
  messagingSenderId: 'YOUR_ACTUAL_SENDER_ID',
  projectId: 'YOUR_ACTUAL_PROJECT_ID',
  storageBucket: 'YOUR_ACTUAL_STORAGE_BUCKET',
);
```

## Step 5: Enable Firebase Services

### Enable Authentication:
1. Go to Firebase Console → Authentication
2. Click "Get started"
3. Go to "Sign-in method" tab
4. Enable "Email/Password"

### Enable Firestore Database:
1. Go to Firebase Console → Firestore Database
2. Click "Create database"
3. Choose "Start in test mode" (for development)
4. Select a location close to your users

## Step 6: Set Up Firestore Collections

Create these collections in Firestore:

### 1. `doctor_users` Collection
```json
{
  "name": "Dr. John Smith",
  "displayName": "Dr. John Smith",
  "email": "dr.johnsmith@clinic.com",
  "specialty": "General Dentistry",
  "experience": "10 years",
  "phoneNumber": "+1-555-0123",
  "availability": "Monday-Friday 9AM-5PM"
}
```

### 2. `patient_users` Collection
```json
{
  "name": "Patient Name",
  "displayName": "Patient Name",
  "email": "patient@email.com",
  "phoneNumber": "+1-555-0456",
  "dateOfBirth": "1990-01-01",
  "address": "123 Patient Street"
}
```

### 3. `appointments` Collection
```json
{
  "id": "appointment_id",
  "patientId": "patient_uid",
  "patientName": "Patient Name",
  "patientEmail": "patient@email.com",
  "doctorId": "doctor_uid",
  "doctorName": "Dr. John Smith",
  "appointmentType": "onsite",
  "appointmentDate": "2024-01-15T10:00:00Z",
  "appointmentTime": "10:00 AM",
  "reason": "Regular checkup",
  "status": "pending",
  "createdAt": "2024-01-10T10:00:00Z"
}
```

### 4. `notifications` Collection
```json
{
  "userId": "doctor_uid",
  "type": "new_appointment",
  "title": "New Appointment Request",
  "message": "Patient has requested an appointment",
  "appointmentId": "appointment_id",
  "isRead": false,
  "createdAt": "2024-01-10T10:00:00Z"
}
```

## Step 7: Set Up Firestore Security Rules

Go to Firestore Database → Rules and replace with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow users to read and write their own user documents
    match /doctor_users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /patient_users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Allow doctors to read and write appointments where they are the doctor
    match /appointments/{appointmentId} {
      allow read, write: if request.auth != null && 
        (request.auth.uid == resource.data.doctorId || 
         request.auth.uid == resource.data.patientId);
      allow create: if request.auth != null && 
        (request.auth.uid == request.resource.data.doctorId || 
         request.auth.uid == request.resource.data.patientId);
    }
    
    // Allow users to read notifications sent to them
    match /notifications/{notificationId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.userId;
      allow create: if request.auth != null && 
        request.auth.uid == request.resource.data.userId;
    }
  }
}
```

## Step 8: Create Firestore Indexes

Go to Firestore Database → Indexes and create these composite indexes:

### Index 1: Doctor Appointments
- Collection: `appointments`
- Fields: `doctorId` (Ascending), `appointmentDate` (Ascending)

### Index 2: Doctor Appointments (Descending)
- Collection: `appointments`
- Fields: `doctorId` (Ascending), `appointmentDate` (Descending)

### Index 3: Doctor Appointments with Status
- Collection: `appointments`
- Fields: `doctorId` (Ascending), `status` (Ascending), `appointmentDate` (Ascending)

### Index 4: Patient Appointments
- Collection: `appointments`
- Fields: `patientId` (Ascending), `appointmentDate` (Ascending)

## Step 9: Test the Setup

1. Run your Flutter app
2. Check the console for Firebase initialization messages
3. Try to book an appointment
4. Check Firestore to see if the appointment was created

## Step 10: Troubleshooting

### If you get "Firebase not initialized" error:
- Make sure `google-services.json` is in the correct location
- Check that `firebase_options.dart` has correct values
- Restart your app completely

### If you get "Permission denied" error:
- Check Firestore security rules
- Make sure user is authenticated
- Verify collection names match exactly

### If you get "Index required" error:
- Create the required Firestore indexes
- Wait 2-5 minutes for indexes to build

## Step 11: Create Sample Data

Run this code to create sample doctor data:

```dart
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> createSampleDoctor() async {
  await FirebaseFirestore.instance.collection('doctor_users').add({
    'name': 'Dr. John Smith',
    'displayName': 'Dr. John Smith',
    'email': 'dr.johnsmith@clinic.com',
    'specialty': 'General Dentistry',
    'experience': '10 years',
    'phoneNumber': '+1-555-0123',
    'availability': 'Monday-Friday 9AM-5PM',
    'createdAt': FieldValue.serverTimestamp(),
  });
}
```

## ✅ Verification Checklist

- [ ] Firebase project created
- [ ] Flutter app added to Firebase
- [ ] Configuration files downloaded and placed correctly
- [ ] `firebase_options.dart` updated with real values
- [ ] Authentication enabled
- [ ] Firestore database created
- [ ] Security rules set up
- [ ] Required indexes created
- [ ] Sample data created
- [ ] App tested and working

## 🆘 Need Help?

If you're still having issues:

1. Check the Flutter console for error messages
2. Verify all configuration files are in the correct locations
3. Make sure your Firebase project is active
4. Check that all required services are enabled

The appointment booking should work once Firebase is properly configured!
