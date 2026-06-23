class PatientAppointmentModel {
  final String id;
  final String patientId;
  final String doctorId;
  final String doctorName;
  final DateTime dateTime;
  final String type; // 'onsite' or 'online'
  final String status; // 'pending', 'confirmed', 'cancelled', 'completed'
  final String? notes;
  final String? reason;
  final DateTime createdAt;
  final DateTime updatedAt;

  PatientAppointmentModel({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.doctorName,
    required this.dateTime,
    required this.type,
    required this.status,
    this.notes,
    this.reason,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PatientAppointmentModel.fromMap(Map<String, dynamic> map) {
    return PatientAppointmentModel(
      id: map['id'] ?? '',
      patientId: map['patientId'] ?? '',
      doctorId: map['doctorId'] ?? '',
      doctorName: map['doctorName'] ?? '',
      dateTime: DateTime.fromMillisecondsSinceEpoch(map['dateTime'] ?? 0),
      type: map['type'] ?? 'onsite',
      status: map['status'] ?? 'pending',
      notes: map['notes'],
      reason: map['reason'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'dateTime': dateTime.millisecondsSinceEpoch,
      'type': type,
      'status': status,
      'notes': notes,
      'reason': reason,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  PatientAppointmentModel copyWith({
    String? id,
    String? patientId,
    String? doctorId,
    String? doctorName,
    DateTime? dateTime,
    String? type,
    String? status,
    String? notes,
    String? reason,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PatientAppointmentModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      doctorId: doctorId ?? this.doctorId,
      doctorName: doctorName ?? this.doctorName,
      dateTime: dateTime ?? this.dateTime,
      type: type ?? this.type,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
