class DoctorModel {
  final String id;
  final String name;
  final String email;
  final String specialty;
  final String experience;
  final double rating;
  final String gender;
  final String? clinic;
  final bool isVerified;
  final String? licenseNumber;
  final DateTime createdAt;
  final DateTime updatedAt;

  DoctorModel({
    required this.id,
    required this.name,
    required this.email,
    required this.specialty,
    required this.experience,
    required this.rating,
    required this.gender,
    this.clinic,
    required this.isVerified,
    this.licenseNumber,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DoctorModel.fromMap(Map<String, dynamic> map) {
    return DoctorModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      specialty: map['specialty'] ?? 'General Dentistry',
      experience: map['experience'] ?? '0 years',
      rating: (map['rating'] ?? 4.5).toDouble(),
      gender: map['gender'] ?? 'male',
      clinic: map['clinic'],
      isVerified: map['isVerified'] ?? false,
      licenseNumber: map['licenseNumber'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'specialty': specialty,
      'experience': experience,
      'rating': rating,
      'gender': gender,
      'clinic': clinic,
      'isVerified': isVerified,
      'licenseNumber': licenseNumber,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  DoctorModel copyWith({
    String? id,
    String? name,
    String? email,
    String? specialty,
    String? experience,
    double? rating,
    String? gender,
    String? clinic,
    bool? isVerified,
    String? licenseNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DoctorModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      specialty: specialty ?? this.specialty,
      experience: experience ?? this.experience,
      rating: rating ?? this.rating,
      gender: gender ?? this.gender,
      clinic: clinic ?? this.clinic,
      isVerified: isVerified ?? this.isVerified,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
