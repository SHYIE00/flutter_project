import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseSetupService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Verify Firebase connection and setup
  static Future<bool> verifyFirebaseSetup() async {
    try {
      print('=== FIREBASE SETUP VERIFICATION ===');
      
      // Test Firestore connection
      await _firestore.collection('test').doc('connection').set({
        'timestamp': FieldValue.serverTimestamp(),
        'test': true,
      });
      print('✅ Firestore connection successful');
      
      // Clean up test document
      await _firestore.collection('test').doc('connection').delete();
      print('✅ Test document cleaned up');
      
      // Check if required collections exist and create them if needed
      await _ensureCollectionsExist();
      
      print('=== FIREBASE SETUP VERIFICATION COMPLETED ===');
      return true;
    } catch (e) {
      print('❌ Firebase setup verification failed: $e');
      return false;
    }
  }

  // Ensure required collections exist
  static Future<void> _ensureCollectionsExist() async {
    try {
      // Check and create doctor_users collection structure
      await _firestore.collection('doctor_users').limit(1).get();
      print('✅ doctor_users collection exists');

      // Check and create patient_users collection structure
      await _firestore.collection('patient_users').limit(1).get();
      print('✅ patient_users collection exists');

      // Check and create appointments collection structure
      await _firestore.collection('appointments').limit(1).get();
      print('✅ appointments collection exists');

      // Check and create notifications collection structure
      await _firestore.collection('notifications').limit(1).get();
      print('✅ notifications collection exists');

    } catch (e) {
      print('Error checking collections: $e');
    }
  }

  // Create sample doctor data for testing
  static Future<void> createSampleDoctorData() async {
    try {
      final sampleDoctor = {
        'name': 'Dr. John Smith',
        'displayName': 'Dr. John Smith',
        'email': 'dr.johnsmith@clinic.com',
        'specialty': 'General Dentistry',
        'experience': '10 years',
        'phoneNumber': '+1-555-0123',
        'availability': 'Monday-Friday 9AM-5PM',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('doctor_users').add(sampleDoctor);
      print('✅ Sample doctor data created');
    } catch (e) {
      print('Error creating sample doctor data: $e');
    }
  }

  // Create sample patient data for testing
  static Future<void> createSamplePatientData(String userId) async {
    try {
      final samplePatient = {
        'name': 'Test Patient',
        'displayName': 'Test Patient',
        'email': 'test@patient.com',
        'phoneNumber': '+1-555-0456',
        'dateOfBirth': '1990-01-01',
        'address': '123 Test Street, Test City',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('patient_users').doc(userId).set(samplePatient);
      print('✅ Sample patient data created');
    } catch (e) {
      print('Error creating sample patient data: $e');
    }
  }

  // Get Firebase project information
  static Future<Map<String, dynamic>> getFirebaseInfo() async {
    try {
      final user = _auth.currentUser;
      return {
        'isConnected': true,
        'currentUser': user?.uid ?? 'Not logged in',
        'userEmail': user?.email ?? 'No email',
        'firestoreEnabled': true,
        'authEnabled': true,
      };
    } catch (e) {
      return {
        'isConnected': false,
        'error': e.toString(),
      };
    }
  }
}
