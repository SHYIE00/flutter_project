import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/appointment_model.dart';

class AppointmentService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Create a new appointment
  static Future<String> createAppointment({
    required String doctorId,
    required String doctorName,
    required String appointmentType,
    required DateTime appointmentDate,
    required String appointmentTime,
    required String reason,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      // Validate required parameters
      if (doctorId.isEmpty) throw Exception('Doctor ID is required');
      if (doctorName.isEmpty) throw Exception('Doctor name is required');
      if (appointmentType.isEmpty) throw Exception('Appointment type is required');
      if (appointmentTime.isEmpty) throw Exception('Appointment time is required');
      if (reason.isEmpty) throw Exception('Reason is required');

      // Get patient information from patient_users collection
      final patientDoc = await _firestore.collection('patient_users').doc(user.uid).get();
      final patientData = patientDoc.data();
      
      // If patient data not found in patient_users, try users collection as fallback
      final fallbackPatientData = patientData ?? 
          (await _firestore.collection('users').doc(user.uid).get()).data();

      final appointmentId = _firestore.collection('appointments').doc().id;
      
      // Ensure all string values are not null
      final patientName = fallbackPatientData?['name']?.toString() ?? 
                         fallbackPatientData?['displayName']?.toString() ?? 
                         user.displayName?.toString() ?? 
                         'Unknown';
      
      final patientEmail = user.email?.toString() ?? '';
      
      // Debug logging
      print('Creating appointment with:');
      print('  doctorId: $doctorId');
      print('  doctorName: $doctorName');
      print('  patientName: $patientName');
      print('  patientEmail: $patientEmail');
      print('  appointmentType: $appointmentType');
      print('  appointmentTime: $appointmentTime');
      print('  reason: $reason');
      
      final appointment = Appointment(
        id: appointmentId,
        patientId: user.uid,
        patientName: patientName,
        patientEmail: patientEmail,
        doctorId: doctorId,
        doctorName: doctorName,
        appointmentType: appointmentType,
        appointmentDate: appointmentDate,
        appointmentTime: appointmentTime,
        reason: reason,
        status: 'pending',
        createdAt: DateTime.now(),
      );

      await _firestore.collection('appointments').doc(appointmentId).set(appointment.toMap());
      
      return appointmentId;
    } catch (e) {
      throw Exception('Failed to create appointment: $e');
    }
  }

  // Get appointments for a specific doctor
  static Stream<List<Appointment>> getDoctorAppointments(String doctorId) {
    return _firestore
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)
        .orderBy('appointmentDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Appointment.fromFirestore(doc))
            .toList());
  }

  // Get appointments for a specific patient
  static Stream<List<Appointment>> getPatientAppointments(String patientId) {
    return _firestore
        .collection('appointments')
        .where('patientId', isEqualTo: patientId)
        .orderBy('appointmentDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Appointment.fromFirestore(doc))
            .toList());
  }

  // Update appointment status
  static Future<void> updateAppointmentStatus(String appointmentId, String status) async {
    try {
      await _firestore.collection('appointments').doc(appointmentId).update({
        'status': status,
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
      final updateData = <String, dynamic>{};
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
        .where('appointmentDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('appointmentDate', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
        .orderBy('appointmentDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Appointment.fromFirestore(doc))
            .toList());
  }

  // Get pending appointments for a doctor
  static Stream<List<Appointment>> getPendingAppointments(String doctorId) {
    return _firestore
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)
        .where('status', isEqualTo: 'pending')
        .orderBy('appointmentDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Appointment.fromFirestore(doc))
            .toList());
  }
}
