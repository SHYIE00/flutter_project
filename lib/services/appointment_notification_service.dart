import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AppointmentNotificationService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Send notification to patient when appointment is completed
  static Future<void> sendAppointmentCompletedNotification(
    String patientId,
    String doctorName,
    String appointmentId,
    bool hasPrescription,
  ) async {
    try {
      final notificationData = {
        'patientId': patientId,
        'type': 'appointment_completed',
        'title': 'Appointment Completed',
        'message': hasPrescription 
            ? 'Your appointment with $doctorName has been completed. A prescription has been added to your account.'
            : 'Your appointment with $doctorName has been completed.',
        'appointmentId': appointmentId,
        'doctorName': doctorName,
        'hasPrescription': hasPrescription,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': _auth.currentUser?.uid,
        'createdByName': _auth.currentUser?.displayName ?? 'Dr. Unknown',
      };

      await _firestore.collection('notifications').add(notificationData);
    } catch (e) {
      print('Error sending appointment completed notification: $e');
      rethrow;
    }
  }

  /// Send notification to patient when prescription is added
  static Future<void> sendPrescriptionAddedNotification(
    String patientId,
    String doctorName,
    String appointmentId,
  ) async {
    try {
      final notificationData = {
        'patientId': patientId,
        'type': 'prescription_added',
        'title': 'Prescription Added',
        'message': 'Dr. $doctorName has added a prescription to your appointment. You can view it in your appointments.',
        'appointmentId': appointmentId,
        'doctorName': doctorName,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': _auth.currentUser?.uid,
        'createdByName': _auth.currentUser?.displayName ?? 'Dr. Unknown',
      };

      await _firestore.collection('notifications').add(notificationData);
    } catch (e) {
      print('Error sending prescription added notification: $e');
      rethrow;
    }
  }

  /// Send notification to patient when appointment status changes
  static Future<void> sendAppointmentStatusNotification(
    String patientId,
    String doctorName,
    String appointmentId,
    String status,
  ) async {
    try {
      String title;
      String message;

      switch (status.toLowerCase()) {
        case 'approved':
          title = 'Appointment Approved';
          message = 'Your appointment with $doctorName has been approved.';
          break;
        case 'declined':
          title = 'Appointment Declined';
          message = 'Your appointment with $doctorName has been declined. Please contact the clinic for more information.';
          break;
        case 'completed':
          title = 'Appointment Completed';
          message = 'Your appointment with $doctorName has been completed.';
          break;
        case 'cancelled':
          title = 'Appointment Cancelled';
          message = 'Your appointment with $doctorName has been cancelled.';
          break;
        default:
          title = 'Appointment Update';
          message = 'Your appointment with $doctorName status has been updated to $status.';
      }

      final notificationData = {
        'patientId': patientId,
        'type': 'appointment_status',
        'title': title,
        'message': message,
        'appointmentId': appointmentId,
        'doctorName': doctorName,
        'status': status,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': _auth.currentUser?.uid,
        'createdByName': _auth.currentUser?.displayName ?? 'Dr. Unknown',
      };

      await _firestore.collection('notifications').add(notificationData);
    } catch (e) {
      print('Error sending appointment status notification: $e');
      rethrow;
    }
  }

  /// Mark notification as read
  static Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({
        'isRead': true,
        'readAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error marking notification as read: $e');
      rethrow;
    }
  }

  /// Mark all notifications as read for a patient
  static Future<void> markAllNotificationsAsRead(String patientId) async {
    try {
      final batch = _firestore.batch();
      final notifications = await _firestore
          .collection('notifications')
          .where('patientId', isEqualTo: patientId)
          .where('isRead', isEqualTo: false)
          .get();

      for (final doc in notifications.docs) {
        batch.update(doc.reference, {
          'isRead': true,
          'readAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
    } catch (e) {
      print('Error marking all notifications as read: $e');
      rethrow;
    }
  }

  /// Get unread notification count for a patient
  static Future<int> getUnreadNotificationCount(String patientId) async {
    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('patientId', isEqualTo: patientId)
          .where('isRead', isEqualTo: false)
          .get();

      return snapshot.docs.length;
    } catch (e) {
      print('Error getting unread notification count: $e');
      return 0;
    }
  }

  /// Get notifications for a patient
  static Stream<QuerySnapshot> getPatientNotifications(String patientId) {
    return _firestore
        .collection('notifications')
        .where('patientId', isEqualTo: patientId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}
