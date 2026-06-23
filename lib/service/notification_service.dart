import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Send a notification to a specific patient
  static Future<void> sendNotificationToPatient({
    required String patientId,
    required String type, // 'appointment', 'message', 'announcement', 'promotion'
    required String title,
    required String message,
    String? doctorId,
    String? doctorName,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      await _firestore.collection('notifications').add({
        'patientId': patientId,
        'type': type,
        'title': title,
        'message': message,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
        'readAt': null,
        ...?additionalData,
      });
    } catch (e) {
      throw Exception('Failed to send notification: $e');
    }
  }

  /// Send a notification to all patients (for announcements and promotions)
  static Future<void> sendNotificationToAllPatients({
    required String type,
    required String title,
    required String message,
    String? doctorId,
    String? doctorName,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      // Get all patient IDs
      final patientsSnapshot = await _firestore.collection('users').get();
      
      // Send notification to each patient
      final batch = _firestore.batch();
      
      for (final patientDoc in patientsSnapshot.docs) {
        final notificationRef = _firestore.collection('notifications').doc();
        batch.set(notificationRef, {
          'patientId': patientDoc.id,
          'type': type,
          'title': title,
          'message': message,
          'doctorId': doctorId,
          'doctorName': doctorName,
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
          'readAt': null,
          ...?additionalData,
        });
      }
      
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to send notifications to all patients: $e');
    }
  }

  /// Send appointment-related notification
  static Future<void> sendAppointmentNotification({
    required String patientId,
    required String title,
    required String message,
    String? doctorId,
    String? doctorName,
    String? appointmentId,
  }) async {
    await sendNotificationToPatient(
      patientId: patientId,
      type: 'appointment',
      title: title,
      message: message,
      doctorId: doctorId,
      doctorName: doctorName,
      additionalData: {
        'appointmentId': appointmentId,
      },
    );
  }

  /// Send message notification from doctor to patient
  static Future<void> sendMessageNotification({
    required String patientId,
    required String title,
    required String message,
    required String doctorId,
    required String doctorName,
  }) async {
    await sendNotificationToPatient(
      patientId: patientId,
      type: 'message',
      title: title,
      message: message,
      doctorId: doctorId,
      doctorName: doctorName,
    );
  }

  /// Send announcement notification to all patients
  static Future<void> sendAnnouncementNotification({
    required String title,
    required String message,
    required String doctorId,
    required String doctorName,
  }) async {
    await sendNotificationToAllPatients(
      type: 'announcement',
      title: title,
      message: message,
      doctorId: doctorId,
      doctorName: doctorName,
    );
  }

  /// Send promotion notification to all patients
  static Future<void> sendPromotionNotification({
    required String title,
    required String message,
    required String doctorId,
    required String doctorName,
    String? actionUrl,
    String? discountCode,
    DateTime? expiryDate,
  }) async {
    await sendNotificationToAllPatients(
      type: 'promotion',
      title: title,
      message: message,
      doctorId: doctorId,
      doctorName: doctorName,
      additionalData: {
        'actionUrl': actionUrl,
        'discountCode': discountCode,
        'expiryDate': expiryDate != null ? Timestamp.fromDate(expiryDate) : null,
      },
    );
  }

  /// Mark notification as read
  static Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({
        'isRead': true,
        'readAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to mark notification as read: $e');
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
      throw Exception('Failed to get unread notification count: $e');
    }
  }

  /// Delete old notifications (older than 30 days)
  static Future<void> deleteOldNotifications() async {
    try {
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      final snapshot = await _firestore
          .collection('notifications')
          .where('createdAt', isLessThan: Timestamp.fromDate(thirtyDaysAgo))
          .get();
      
      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to delete old notifications: $e');
    }
  }
}
