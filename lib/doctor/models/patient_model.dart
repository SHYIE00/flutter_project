class PatientModel {
  final String id;
  final String name;
  final String email;
  final int age;
  final String? phone;
  final String? address;
  final String? medicalHistory;
  final String? allergies;
  final DateTime lastVisit;
  final DateTime? nextAppointment;
  final DateTime createdAt;
  final DateTime updatedAt;

  PatientModel({
    required this.id,
    required this.name,
    required this.email,
    required this.age,
    this.phone,
    this.address,
    this.medicalHistory,
    this.allergies,
    required this.lastVisit,
    this.nextAppointment,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PatientModel.fromMap(Map<String, dynamic> map) {
    return PatientModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      age: map['age'] ?? 0,
      phone: map['phone'],
      address: map['address'],
      medicalHistory: map['medicalHistory'],
      allergies: map['allergies'],
      lastVisit: DateTime.fromMillisecondsSinceEpoch(map['lastVisit'] ?? 0),
      nextAppointment: map['nextAppointment'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['nextAppointment'])
          : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'age': age,
      'phone': phone,
      'address': address,
      'medicalHistory': medicalHistory,
      'allergies': allergies,
      'lastVisit': lastVisit.millisecondsSinceEpoch,
      'nextAppointment': nextAppointment?.millisecondsSinceEpoch,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  PatientModel copyWith({
    String? id,
    String? name,
    String? email,
    int? age,
    String? phone,
    String? address,
    String? medicalHistory,
    String? allergies,
    DateTime? lastVisit,
    DateTime? nextAppointment,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PatientModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      age: age ?? this.age,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      medicalHistory: medicalHistory ?? this.medicalHistory,
      allergies: allergies ?? this.allergies,
      lastVisit: lastVisit ?? this.lastVisit,
      nextAppointment: nextAppointment ?? this.nextAppointment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
