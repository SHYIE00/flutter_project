# Profile Picture Setup Guide

This guide explains how to set up and use the profile picture functionality in your Flutter dental clinic app.

## Features Added

### 1. Profile Picture Service (`lib/services/profile_picture_service.dart`)
- **Image Picking**: Choose from gallery or camera
- **Firebase Storage Integration**: Upload and store profile pictures
- **Firebase Auth Integration**: Update user profile with photo URL
- **Firestore Integration**: Store profile picture URLs in user documents
- **Error Handling**: Comprehensive error handling for all operations

### 2. Enhanced Profile Page (`lib/patient/widgets/patient_profile_page.dart`)
- **Interactive Avatar**: Tap to change profile picture
- **Loading States**: Shows loading indicator during upload
- **Image Source Selection**: Choose between gallery and camera
- **Remove Picture**: Option to remove existing profile picture
- **Real-time Updates**: Profile picture updates immediately

### 3. Edit Profile Page (`lib/patient/widgets/patient_edit_profile_page.dart`)
- **Form Validation**: Validates name and email inputs
- **Firebase Integration**: Updates both Auth and Firestore
- **User-friendly Interface**: Clean, modern design
- **Error Handling**: Shows success/error messages

## Dependencies Added

```yaml
dependencies:
  firebase_storage: ^13.0.1
  image_picker: ^1.1.2
```

## Setup Instructions

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Firebase Storage Setup
Make sure your Firebase project has Storage enabled:
1. Go to Firebase Console
2. Navigate to Storage
3. Enable Firebase Storage if not already enabled
4. Set up security rules (see below)

### 3. Firebase Storage Security Rules
Add these rules to your `storage.rules` file:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Allow users to upload their own profile pictures
    match /profile_pictures/{userId}.jpg {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### 4. Firestore Security Rules
Update your Firestore rules to allow profile updates:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Usage

### For Users:
1. **View Profile**: Navigate to the Profile tab in the app
2. **Change Profile Picture**: Tap on the avatar in the purple header
3. **Choose Source**: Select "Choose from Gallery" or "Take Photo"
4. **Edit Profile**: Tap "Edit Profile" to update name and email

### For Developers:

#### Upload Profile Picture:
```dart
final success = await ProfilePictureService.updateProfilePicture(
  source: ImageSource.gallery, // or ImageSource.camera
);
```

#### Get User Profile:
```dart
final profileData = await ProfilePictureService.getUserProfile(userId);
final profilePictureUrl = profileData?['profilePicture'];
```

#### Delete Profile Picture:
```dart
final success = await ProfilePictureService.deleteProfilePicture(userId);
```

## File Structure

```
lib/
├── services/
│   └── profile_picture_service.dart
├── patient/
│   └── widgets/
│       ├── patient_profile_page.dart (updated)
│       └── patient_edit_profile_page.dart (new)
└── patient_dashboard.dart (updated)
```

## Features

### Profile Picture Service Features:
- ✅ Image picking from gallery/camera
- ✅ Firebase Storage upload
- ✅ Firebase Auth profile update
- ✅ Firestore document update
- ✅ Error handling
- ✅ Image compression (1024x1024, 85% quality)

### Profile Page Features:
- ✅ Interactive avatar with camera icon
- ✅ Loading states during upload
- ✅ Bottom sheet for image source selection
- ✅ Remove picture option
- ✅ Real-time UI updates
- ✅ Error/success notifications

### Edit Profile Page Features:
- ✅ Form validation
- ✅ Firebase Auth integration
- ✅ Firestore integration
- ✅ Loading states
- ✅ Success/error feedback
- ✅ Modern UI design

## Troubleshooting

### Common Issues:

1. **Permission Denied**: Make sure Firebase Storage rules allow user uploads
2. **Image Not Loading**: Check Firebase Storage security rules
3. **Upload Fails**: Verify Firebase Storage is enabled in your project
4. **Profile Not Updating**: Check Firestore security rules

### Debug Tips:
- Check Firebase Console for upload errors
- Verify user authentication status
- Check network connectivity
- Review Firebase Storage and Firestore logs

## Security Considerations

- Profile pictures are stored with user ID as filename
- Users can only access their own profile pictures
- Images are compressed to reduce storage costs
- Proper error handling prevents data leaks

## Performance Optimizations

- Images are compressed to 1024x1024 pixels
- Quality is set to 85% to balance size and quality
- Loading states provide user feedback
- Efficient Firebase Storage structure
