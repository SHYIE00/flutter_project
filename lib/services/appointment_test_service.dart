import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'unified_appointment_service.dart';

class AppointmentTestService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Test appointment booking functionality
  static Future<void> testAppointmentBooking() async {
    try {
      print('=== TESTING APPOINTMENT BOOKING ===');
      
      // Check if user is logged in
      final user = _auth.currentUser;
      if (user == null) {
        print('❌ No user logged in. Please log in first.');
        return;
      }
      print('✅ User logged in: ${user.email}');

      // Create a test doctor if none exists
      await _createTestDoctor();
      
      // Get a test doctor
      final doctorsSnapshot = await _firestore.collection('doctor_users').limit(1).get();
      if (doctorsSnapshot.docs.isEmpty) {
        print('❌ No doctors found. Please create a doctor first.');
        return;
      }
      
      final doctorDoc = doctorsSnapshot.docs.first;
      final doctorData = doctorDoc.data();
      print('✅ Found test doctor: ${doctorData['name']}');

      // Test appointment creation
      final appointmentId = await UnifiedAppointmentService.createAppointment(
        doctorId: doctorDoc.id,
        doctorName: doctorData['name'] ?? 'Test Doctor',
        appointmentType: 'onsite',
        appointmentDate: DateTime.now().add(const Duration(days: 1)),
        appointmentTime: '10:00 AM',
        reason: 'Test appointment booking',
      );

      print('✅ Appointment created successfully with ID: $appointmentId');

      // Verify appointment was saved
      final appointmentDoc = await _firestore.collection('appointments').doc(appointmentId).get();
      if (appointmentDoc.exists) {
        print('✅ Appointment verified in database');
        print('Appointment data: ${appointmentDoc.data()}');
      } else {
        print('❌ Appointment not found in database');
      }

      print('=== APPOINTMENT BOOKING TEST COMPLETED ===');
    } catch (e) {
      print('❌ Appointment booking test failed: $e');
    }
  }

  // Create a test doctor for testing
  static Future<void> _createTestDoctor() async {
    try {
      final testDoctor = {
        'name': 'Dr. Test Smith',
        'displayName': 'Dr. Test Smith',
        'email': 'dr.test@clinic.com',
        'specialty': 'General Dentistry',
        'experience': '5 years',
        'phoneNumber': '+1-555-9999',
        'availability': 'Monday-Friday 9AM-5PM',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('doctor_users').add(testDoctor);
      print('✅ Test doctor created');
    } catch (e) {
      print('Test doctor creation failed (may already exist): $e');
    }
  }

  // Test Firebase connection
  static Future<void> testFirebaseConnection() async {
    try {
      print('=== TESTING FIREBASE CONNECTION ===');
      
      // Test Firestore
      await _firestore.collection('test').doc('connection').set({
        'timestamp': FieldValue.serverTimestamp(),
        'test': true,
      });
      print('✅ Firestore write successful');
      
      final doc = await _firestore.collection('test').doc('connection').get();
      if (doc.exists) {
        print('✅ Firestore read successful');
      }
      
      // Clean up
      await _firestore.collection('test').doc('connection').delete();
      print('✅ Test document cleaned up');
      
      // Test Auth
      final user = _auth.currentUser;
      if (user != null) {
        print('✅ Firebase Auth working: ${user.email}');
      } else {
        print('⚠️ No user logged in (this is normal if not logged in)');
      }
      
      print('=== FIREBASE CONNECTION TEST COMPLETED ===');
    } catch (e) {
      print('❌ Firebase connection test failed: $e');
    }
  }

  // Get system status
  static Future<Map<String, dynamic>> getSystemStatus() async {
    try {
      final user = _auth.currentUser;
      final doctorsCount = await _firestore.collection('doctor_users').count().get();
      final appointmentsCount = await _firestore.collection('appointments').count().get();
      
      return {
        'firebaseConnected': true,
        'userLoggedIn': user != null,
        'userEmail': user?.email ?? 'Not logged in',
        'doctorsCount': doctorsCount.count,
        'appointmentsCount': appointmentsCount.count,
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      return {
        'firebaseConnected': false,
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }
}
