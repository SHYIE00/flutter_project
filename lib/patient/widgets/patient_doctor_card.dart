import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PatientDoctorCard extends StatelessWidget {
  final String name;
  final String specialty;
  final String experience;
  final String rating;
  final String avatar;
  final String? imageLink;
  final VoidCallback? onBook;

  const PatientDoctorCard({
    super.key,
    required this.name,
    required this.specialty,
    required this.experience,
    required this.rating,
    required this.avatar,
    this.imageLink,
    this.onBook,
  });

  factory PatientDoctorCard.fromFirebase(
    QueryDocumentSnapshot doctorDoc,
    Function(Map<String, dynamic>) onBook,
  ) {
    final data = doctorDoc.data() as Map<String, dynamic>;
    final name = data['name'] ?? 'Dr. Unknown';
    final specialty = data['specialty'] ?? 'General Dentistry';
    final experience = data['experience'] ?? '0 years';
    final rating = data['rating']?.toString() ?? '4.5';
    final avatar = data['gender'] == 'female' ? '👩‍⚕️' : '👨‍⚕️';
    final imageLink = data['imageLink'] ?? data['image_url'] ?? data['profileImage'];
    
    return PatientDoctorCard(
      name: name,
      specialty: specialty,
      experience: experience,
      rating: rating,
      avatar: avatar,
      imageLink: imageLink,
      onBook: () => onBook(data),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onBook,
      child: Container(
        height: 200,
        width: 180,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              spreadRadius: 0,
              blurRadius: 15,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Avatar section
            CircleAvatar(
              radius: 28,
              backgroundColor: const Color(0xFF059669).withOpacity(0.1),
              backgroundImage: imageLink != null && imageLink!.isNotEmpty 
                  ? NetworkImage(imageLink!) 
                  : null,
              child: imageLink == null || imageLink!.isEmpty
                  ? Text(
                      name.isNotEmpty ? name[0].toUpperCase() : 'D',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF059669),
                      ),
                    )
                  : null,
            ),
            
            // Name and specialty section
            Column(
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF1F2937),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  specialty,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            
            // Stats section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        experience,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          color: Color(0xFF059669),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        'Experience',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 9,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: 11,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            rating,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              color: Color(0xFF059669),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Rating',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 9,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
