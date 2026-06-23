import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PatientAppointmentService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get all appointments for the current patient
  static Stream<List<Map<String, dynamic>>> getPatientAppointments() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collection('appointments')
        .where('patientId', isEqualTo: user.uid)
        .orderBy('appointmentDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {
                  'id': doc.id,
                  ...doc.data(),
                })
            .toList());
  }

  // Get upcoming appointments for the current patient
  static Stream<List<Map<String, dynamic>>> getUpcomingAppointments() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    final now = DateTime.now();
    return _firestore
        .collection('appointments')
        .where('patientId', isEqualTo: user.uid)
        .where('appointmentDate', isGreaterThan: now)
        .where('status', whereIn: ['pending', 'approved'])
        .orderBy('appointmentDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {
                  'id': doc.id,
                  ...doc.data(),
                })
            .toList());
  }

  // Get today's appointments for the current patient
  static Stream<List<Map<String, dynamic>>> getTodayAppointments() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

    return _firestore
        .collection('appointments')
        .where('patientId', isEqualTo: user.uid)
        .where('appointmentDate', isGreaterThanOrEqualTo: startOfDay)
        .where('appointmentDate', isLessThanOrEqualTo: endOfDay)
        .orderBy('appointmentDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {
                  'id': doc.id,
                  ...doc.data(),
                })
            .toList());
  }

  // Get appointments that can be rescheduled (approved and future)
  static Stream<List<Map<String, dynamic>>> getReschedulableAppointments() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    final now = DateTime.now();
    return _firestore
        .collection('appointments')
        .where('patientId', isEqualTo: user.uid)
        .where('status', isEqualTo: 'approved')
        .where('appointmentDate', isGreaterThan: now)
        .orderBy('appointmentDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {
                  'id': doc.id,
                  ...doc.data(),
                })
            .toList());
  }

  // Get appointments that can be cancelled (pending or approved and future)
  static Stream<List<Map<String, dynamic>>> getCancellableAppointments() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    final now = DateTime.now();
    return _firestore
        .collection('appointments')
        .where('patientId', isEqualTo: user.uid)
        .where('status', whereIn: ['pending', 'approved'])
        .where('appointmentDate', isGreaterThan: now)
        .orderBy('appointmentDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {
                  'id': doc.id,
                  ...doc.data(),
                })
            .toList());
  }

  // Reschedule an appointment
  static Future<void> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTime,
  }) async {
    try {
      await _firestore.collection('appointments').doc(appointmentId).update({
        'appointmentDate': Timestamp.fromDate(newDate),
        'appointmentTime': newTime,
        'status': 'pending', // Reset to pending for doctor approval
        'updatedAt': FieldValue.serverTimestamp(),
        'rescheduledAt': FieldValue.serverTimestamp(),
        'rescheduledBy': 'patient',
      });

      // Create notification for doctor about reschedule
      final appointmentDoc = await _firestore.collection('appointments').doc(appointmentId).get();
      final appointmentData = appointmentDoc.data();
      
      if (appointmentData != null) {
        await _firestore.collection('notifications').add({
          'userId': appointmentData['doctorId'],
          'type': 'appointment_rescheduled',
          'title': 'Appointment Rescheduled',
          'message': '${appointmentData['patientName']} has rescheduled their appointment to ${newDate.day}/${newDate.month}/${newDate.year} at $newTime',
          'appointmentId': appointmentId,
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      throw Exception('Failed to reschedule appointment: $e');
    }
  }

  // Cancel an appointment
  static Future<void> cancelAppointment({
    required String appointmentId,
    String? reason,
  }) async {
    try {
      await _firestore.collection('appointments').doc(appointmentId).update({
        'status': 'cancelled',
        'cancelledAt': FieldValue.serverTimestamp(),
        'cancelledBy': 'patient',
        'cancellationReason': reason,
      });

      // Create notification for doctor about cancellation
      final appointmentDoc = await _firestore.collection('appointments').doc(appointmentId).get();
      final appointmentData = appointmentDoc.data();
      
      if (appointmentData != null) {
        await _firestore.collection('notifications').add({
          'userId': appointmentData['doctorId'],
          'type': 'appointment_cancelled',
          'title': 'Appointment Cancelled',
          'message': '${appointmentData['patientName']} has cancelled their appointment scheduled for ${appointmentData['appointmentDate']}',
          'appointmentId': appointmentId,
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      throw Exception('Failed to cancel appointment: $e');
    }
  }

  // Get appointment statistics for the current patient
  static Future<Map<String, int>> getAppointmentStats() async {
    final user = _auth.currentUser;
    if (user == null) return {};

    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final weekStart = today.subtract(Duration(days: today.weekday - 1));

      // Get all appointments
      final allAppointments = await _firestore
          .collection('appointments')
          .where('patientId', isEqualTo: user.uid)
          .get();

      // Get today's appointments
      final todayAppointments = await _firestore
          .collection('appointments')
          .where('patientId', isEqualTo: user.uid)
          .where('appointmentDate', isGreaterThanOrEqualTo: today)
          .where('appointmentDate', isLessThan: today.add(const Duration(days: 1)))
          .get();

      // Get this week's appointments
      final weekAppointments = await _firestore
          .collection('appointments')
          .where('patientId', isEqualTo: user.uid)
          .where('appointmentDate', isGreaterThanOrEqualTo: weekStart)
          .where('appointmentDate', isLessThan: weekStart.add(const Duration(days: 7)))
          .get();

      return {
        'total': allAppointments.docs.length,
        'today': todayAppointments.docs.length,
        'thisWeek': weekAppointments.docs.length,
        'pending': allAppointments.docs.where((doc) => doc.data()['status'] == 'pending').length,
        'approved': allAppointments.docs.where((doc) => doc.data()['status'] == 'approved').length,
        'completed': allAppointments.docs.where((doc) => doc.data()['status'] == 'completed').length,
        'cancelled': allAppointments.docs.where((doc) => doc.data()['status'] == 'cancelled').length,
      };
    } catch (e) {
      print('Error getting appointment stats: $e');
      return {};
    }
  }

  // Format appointment date for display
  static String formatAppointmentDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final appointmentDate = DateTime(date.year, date.month, date.day);

    if (appointmentDate == today) {
      return 'Today';
    } else if (appointmentDate == today.add(const Duration(days: 1))) {
      return 'Tomorrow';
    } else if (appointmentDate.isBefore(today)) {
      return '${date.day}/${date.month}/${date.year}';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  // Format appointment time for display
  static String formatAppointmentTime(String time) {
    // If time is already in 12-hour format, return as is
    if (time.contains('AM') || time.contains('PM')) {
      return time;
    }
    
    // If time is in 24-hour format, convert to 12-hour
    try {
      final parts = time.split(':');
      final hour = int.parse(parts[0]);
      final minute = parts[1];
      
      if (hour == 0) {
        return '12:$minute AM';
      } else if (hour < 12) {
        return '$hour:$minute AM';
      } else if (hour == 12) {
        return '12:$minute PM';
      } else {
        return '${hour - 12}:$minute PM';
      }
    } catch (e) {
      return time; // Return original if parsing fails
    }
  }

  // Get status color for appointment
  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      case 'declined':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Get status icon for appointment
  static IconData getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Icons.check_circle;
      case 'pending':
        return Icons.schedule;
      case 'completed':
        return Icons.medical_services;
      case 'cancelled':
        return Icons.cancel;
      case 'declined':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }
}
