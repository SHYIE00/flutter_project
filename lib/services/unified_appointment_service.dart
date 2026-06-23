import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/appointment_model.dart';

class UnifiedAppointmentService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Create a new appointment with comprehensive validation
  static Future<String> createAppointment({
    required String doctorId,
    required String doctorName,
    required String appointmentType,
    required DateTime appointmentDate,
    required String appointmentTime,
    required String reason,
  }) async {
    try {
      print('=== APPOINTMENT CREATION STARTED ===');
      
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not logged in');
      }
      print('User authenticated: ${user.uid}');

      // Validate all required parameters
      if (doctorId.isEmpty || doctorId == 'unknown') {
        throw Exception('Valid doctor ID is required');
      }
      if (doctorName.isEmpty || doctorName == 'Dr. Unknown') {
        throw Exception('Valid doctor name is required');
      }
      if (appointmentType.isEmpty) {
        throw Exception('Appointment type is required');
      }
      if (appointmentTime.isEmpty) {
        throw Exception('Appointment time is required');
      }
      if (reason.trim().isEmpty) {
        throw Exception('Reason for visit is required');
      }

      print('All parameters validated successfully');

      // Get patient information with multiple fallbacks
      String patientName = 'Unknown';
      String patientEmail = user.email ?? '';

      try {
        // Try patient_users collection first
        final patientDoc = await _firestore.collection('patient_users').doc(user.uid).get();
        if (patientDoc.exists && patientDoc.data() != null) {
          final patientData = patientDoc.data()!;
          patientName = patientData['name']?.toString() ?? 
                       patientData['displayName']?.toString() ?? 
                       user.displayName?.toString() ?? 
                       'Unknown';
          print('Patient data found in patient_users: $patientName');
        } else {
          // Try users collection as fallback
          final userDoc = await _firestore.collection('users').doc(user.uid).get();
          if (userDoc.exists && userDoc.data() != null) {
            final userData = userDoc.data()!;
            patientName = userData['name']?.toString() ?? 
                         userData['displayName']?.toString() ?? 
                         user.displayName?.toString() ?? 
                         'Unknown';
            print('Patient data found in users: $patientName');
          } else {
            // Use Firebase Auth data as final fallback
            patientName = user.displayName?.toString() ?? 'Unknown';
            print('Using Firebase Auth data: $patientName');
          }
        }
      } catch (e) {
        print('Error fetching patient data: $e');
        patientName = user.displayName?.toString() ?? 'Unknown';
      }

      // Create appointment ID
      final appointmentId = _firestore.collection('appointments').doc().id;
      print('Generated appointment ID: $appointmentId');

      // Final validation to ensure no null values
      final finalPatientName = patientName.isEmpty ? 'Unknown' : patientName;
      final finalPatientEmail = patientEmail.isEmpty ? '' : patientEmail;
      final finalDoctorId = doctorId.isEmpty ? 'unknown' : doctorId;
      final finalDoctorName = doctorName.isEmpty ? 'Dr. Unknown' : doctorName;
      final finalAppointmentType = appointmentType.isEmpty ? 'onsite' : appointmentType;
      final finalAppointmentTime = appointmentTime.isEmpty ? '09:00' : appointmentTime;
      final finalReason = reason.trim().isEmpty ? 'General consultation' : reason.trim();

      print('Final values before creating appointment:');
      print('  patientName: $finalPatientName');
      print('  patientEmail: $finalPatientEmail');
      print('  doctorId: $finalDoctorId');
      print('  doctorName: $finalDoctorName');
      print('  appointmentType: $finalAppointmentType');
      print('  appointmentTime: $finalAppointmentTime');
      print('  reason: $finalReason');

      // Create appointment object with all validated data
      final appointment = Appointment(
        id: appointmentId,
        patientId: user.uid,
        patientName: finalPatientName,
        patientEmail: finalPatientEmail,
        doctorId: finalDoctorId,
        doctorName: finalDoctorName,
        appointmentType: finalAppointmentType,
        appointmentDate: appointmentDate,
        appointmentTime: finalAppointmentTime,
        reason: finalReason,
        status: 'pending',
        createdAt: DateTime.now(),
      );

      print('Appointment object created successfully');

      // Save to Firestore
      await _firestore.collection('appointments').doc(appointmentId).set(appointment.toMap());
      print('Appointment saved to Firestore successfully');

      // Create notification for doctor
      await _createDoctorNotification(appointmentId, finalDoctorId, finalPatientName, appointmentDate, finalAppointmentTime);
      print('Doctor notification created');

      print('=== APPOINTMENT CREATION COMPLETED ===');
      return appointmentId;
    } catch (e) {
      print('=== APPOINTMENT CREATION FAILED ===');
      print('Error: $e');
      throw Exception('Failed to create appointment: $e');
    }
  }

  // Create notification for doctor about new appointment
  static Future<void> _createDoctorNotification(
    String appointmentId,
    String doctorId,
    String patientName,
    DateTime appointmentDate,
    String appointmentTime,
  ) async {
    try {
      await _firestore.collection('notifications').add({
        'userId': doctorId,
        'type': 'new_appointment',
        'title': 'New Appointment Request',
        'message': '$patientName has requested an appointment on ${appointmentDate.day}/${appointmentDate.month}/${appointmentDate.year} at $appointmentTime',
        'appointmentId': appointmentId,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Failed to create doctor notification: $e');
      // Don't throw error for notification failure
    }
  }

  // Get appointments for a specific doctor
  static Stream<List<Appointment>> getDoctorAppointments(String doctorId) {
    return _firestore
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)
        .snapshots()
        .map((snapshot) {
          final appointments = snapshot.docs
              .map((doc) => Appointment.fromFirestore(doc))
              .toList();
          // Sort in memory to avoid index requirement
          appointments.sort((a, b) => a.appointmentDate.compareTo(b.appointmentDate));
          return appointments;
        });
  }

  // Get appointments for a specific patient
  static Stream<List<Appointment>> getPatientAppointments(String patientId) {
    return _firestore
        .collection('appointments')
        .where('patientId', isEqualTo: patientId)
        .snapshots()
        .map((snapshot) {
          final appointments = snapshot.docs
              .map((doc) => Appointment.fromFirestore(doc))
              .toList();
          // Sort in memory to avoid index requirement
          appointments.sort((a, b) => a.appointmentDate.compareTo(b.appointmentDate));
          return appointments;
        });
  }

  // Update appointment status
  static Future<void> updateAppointmentStatus(String appointmentId, String status) async {
    try {
      await _firestore.collection('appointments').doc(appointmentId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update appointment status: $e');
    }
  }

  // Update appointment with notes and prescription
  static Future<void> updateAppointmentNotes(String appointmentId, {
    String? notes,
    String? prescription,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (notes != null) updateData['notes'] = notes;
      if (prescription != null) updateData['prescription'] = prescription;
      
      await _firestore.collection('appointments').doc(appointmentId).update(updateData);
    } catch (e) {
      throw Exception('Failed to update appointment notes: $e');
    }
  }

  // Get today's appointments for a doctor
  static Stream<List<Appointment>> getTodayAppointments(String doctorId) {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

    return _firestore
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)
        .snapshots()
        .map((snapshot) {
          final appointments = snapshot.docs
              .map((doc) => Appointment.fromFirestore(doc))
              .where((appointment) {
                // Filter for today's appointments in memory
                final appointmentDate = appointment.appointmentDate;
                return appointmentDate.isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
                       appointmentDate.isBefore(endOfDay.add(const Duration(seconds: 1)));
              })
              .toList();
          // Sort in memory to avoid index requirement
          appointments.sort((a, b) => a.appointmentDate.compareTo(b.appointmentDate));
          return appointments;
        });
  }

  // Get pending appointments for a doctor
  static Stream<List<Appointment>> getPendingAppointments(String doctorId) {
    return _firestore
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)
        .snapshots()
        .map((snapshot) {
          final appointments = snapshot.docs
              .map((doc) => Appointment.fromFirestore(doc))
              .where((appointment) => appointment.status == 'pending')
              .toList();
          // Sort in memory to avoid index requirement
          appointments.sort((a, b) => a.appointmentDate.compareTo(b.appointmentDate));
          return appointments;
        });
  }
}
