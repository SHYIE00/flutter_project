import 'package:cloud_firestore/cloud_firestore.dart';

class Appointment {
  final String id;
  final String patientId;
  final String patientName;
  final String patientEmail;
  final String doctorId;
  final String doctorName;
  final String appointmentType; // 'onsite' or 'online'
  final DateTime appointmentDate;
  final String appointmentTime;
  final String reason;
  final String status; // 'pending', 'approved', 'declined', 'completed'
  final DateTime createdAt;
  final String? notes;
  final String? prescription;

  Appointment({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.patientEmail,
    required this.doctorId,
    required this.doctorName,
    required this.appointmentType,
    required this.appointmentDate,
    required this.appointmentTime,
    required this.reason,
    required this.status,
    required this.createdAt,
    this.notes,
    this.prescription,
  });

  // Convert to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'patientName': patientName,
      'patientEmail': patientEmail,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'appointmentType': appointmentType,
      'appointmentDate': Timestamp.fromDate(appointmentDate),
      'appointmentTime': appointmentTime,
      'reason': reason,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'notes': notes,
      'prescription': prescription,
    };
  }

  // Create from Firebase document
  factory Appointment.fromMap(Map<String, dynamic> map) {
    return Appointment(
      id: map['id']?.toString() ?? '',
      patientId: map['patientId']?.toString() ?? '',
      patientName: map['patientName']?.toString() ?? 'Unknown',
      patientEmail: map['patientEmail']?.toString() ?? '',
      doctorId: map['doctorId']?.toString() ?? '',
      doctorName: map['doctorName']?.toString() ?? 'Dr. Unknown',
      appointmentType: map['appointmentType']?.toString() ?? 'onsite',
      appointmentDate: map['appointmentDate'] != null 
          ? (map['appointmentDate'] as Timestamp).toDate()
          : DateTime.now(),
      appointmentTime: map['appointmentTime']?.toString() ?? '09:00',
      reason: map['reason']?.toString() ?? 'General consultation',
      status: map['status']?.toString() ?? 'pending',
      createdAt: map['createdAt'] != null 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      notes: map['notes']?.toString(),
      prescription: map['prescription']?.toString(),
    );
  }

  // Create from Firebase document snapshot
  factory Appointment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Appointment.fromMap(data);
  }

  // Copy with method for updates
  Appointment copyWith({
    String? id,
    String? patientId,
    String? patientName,
    String? patientEmail,
    String? doctorId,
    String? doctorName,
    String? appointmentType,
    DateTime? appointmentDate,
    String? appointmentTime,
    String? reason,
    String? status,
    DateTime? createdAt,
    String? notes,
    String? prescription,
  }) {
    return Appointment(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      patientEmail: patientEmail ?? this.patientEmail,
      doctorId: doctorId ?? this.doctorId,
      doctorName: doctorName ?? this.doctorName,
      appointmentType: appointmentType ?? this.appointmentType,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      appointmentTime: appointmentTime ?? this.appointmentTime,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
      prescription: prescription ?? this.prescription,
    );
  }
}
