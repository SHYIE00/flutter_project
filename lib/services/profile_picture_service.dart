import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePictureService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final ImagePicker _picker = ImagePicker();

  /// Pick an image from gallery or camera
  static Future<File?> pickImage({ImageSource source = ImageSource.gallery}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('Error picking image: $e');
      return null;
    }
  }

  /// Upload profile picture to Firebase Storage
  static Future<String?> uploadProfilePicture(File imageFile, String userId) async {
    try {
      // Create a reference to the location you want to upload to in Firebase Storage
      final ref = _storage.ref().child('profile_pictures/$userId.jpg');
      
      // Upload the file to Firebase Storage
      final uploadTask = await ref.putFile(imageFile);
      
      // Get the download URL
      final downloadURL = await uploadTask.ref.getDownloadURL();
      
      return downloadURL;
    } catch (e) {
      print('Error uploading profile picture: $e');
      return null;
    }
  }

  /// Update user profile with new profile picture URL
  static Future<bool> updateUserProfilePicture(String userId, String imageUrl) async {
    try {
      // Update Firestore document
      await _firestore.collection('users').doc(userId).update({
        'profilePicture': imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update Firebase Auth profile
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.updatePhotoURL(imageUrl);
      }

      return true;
    } catch (e) {
      print('Error updating user profile: $e');
      return false;
    }
  }

  /// Get user profile data from Firestore
  static Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }

  /// Complete profile picture update process
  static Future<bool> updateProfilePicture({ImageSource source = ImageSource.gallery}) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return false;

      // Pick image
      final imageFile = await pickImage(source: source);
      if (imageFile == null) return false;

      // Upload to Firebase Storage
      final imageUrl = await uploadProfilePicture(imageFile, user.uid);
      if (imageUrl == null) return false;

      // Update user profile
      final success = await updateUserProfilePicture(user.uid, imageUrl);
      return success;
    } catch (e) {
      print('Error in complete profile picture update: $e');
      return false;
    }
  }

  /// Delete profile picture
  static Future<bool> deleteProfilePicture(String userId) async {
    try {
      // Delete from Firebase Storage
      final ref = _storage.ref().child('profile_pictures/$userId.jpg');
      await ref.delete();

      // Update Firestore document
      await _firestore.collection('users').doc(userId).update({
        'profilePicture': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update Firebase Auth profile
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.updatePhotoURL(null);
      }

      return true;
    } catch (e) {
      print('Error deleting profile picture: $e');
      return false;
    }
  }
}
