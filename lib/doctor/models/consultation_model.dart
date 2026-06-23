class ConsultationModel {
  final String id;
  final String patientId;
  final String patientName;
  final String doctorId;
  final DateTime dateTime;
  final String type; // 'initial', 'follow-up', 'emergency'
  final String status; // 'scheduled', 'in-progress', 'completed'
  final String? notes;
  final String? prescription;
  final String? diagnosis;
  final List<String>? symptoms;
  final DateTime createdAt;
  final DateTime updatedAt;

  ConsultationModel({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.dateTime,
    required this.type,
    required this.status,
    this.notes,
    this.prescription,
    this.diagnosis,
    this.symptoms,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ConsultationModel.fromMap(Map<String, dynamic> map) {
    return ConsultationModel(
      id: map['id'] ?? '',
      patientId: map['patientId'] ?? '',
      patientName: map['patientName'] ?? '',
      doctorId: map['doctorId'] ?? '',
      dateTime: DateTime.fromMillisecondsSinceEpoch(map['dateTime'] ?? 0),
      type: map['type'] ?? 'initial',
      status: map['status'] ?? 'scheduled',
      notes: map['notes'],
      prescription: map['prescription'],
      diagnosis: map['diagnosis'],
      symptoms: map['symptoms'] != null ? List<String>.from(map['symptoms']) : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'patientName': patientName,
      'doctorId': doctorId,
      'dateTime': dateTime.millisecondsSinceEpoch,
      'type': type,
      'status': status,
      'notes': notes,
      'prescription': prescription,
      'diagnosis': diagnosis,
      'symptoms': symptoms,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  ConsultationModel copyWith({
    String? id,
    String? patientId,
    String? patientName,
    String? doctorId,
    DateTime? dateTime,
    String? type,
    String? status,
    String? notes,
    String? prescription,
    String? diagnosis,
    List<String>? symptoms,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ConsultationModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      doctorId: doctorId ?? this.doctorId,
      dateTime: dateTime ?? this.dateTime,
      type: type ?? this.type,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      prescription: prescription ?? this.prescription,
      diagnosis: diagnosis ?? this.diagnosis,
      symptoms: symptoms ?? this.symptoms,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
