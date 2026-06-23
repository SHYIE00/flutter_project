import 'package:cloud_firestore/cloud_firestore.dart';

class PatientSearchService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<List<Map<String, dynamic>>> searchDoctors(String query) async {
    try {
      List<Map<String, dynamic>> results = [];

      // Search in doctors collection by name
      final doctorsQuery = await _firestore
          .collection('doctor_users')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThanOrEqualTo: query + '\uf8ff')
          .get();

      // Search by specialty
      final specialtyQuery = await _firestore
          .collection('doctor_users')
          .where('specialty', isGreaterThanOrEqualTo: query)
          .where('specialty', isLessThanOrEqualTo: query + '\uf8ff')
          .get();

      // Add doctors found by name
      for (var doc in doctorsQuery.docs) {
        results.add({
          'type': 'doctor',
          'data': doc.data(),
          'id': doc.id,
        });
      }

      // Add doctors found by specialty (avoid duplicates)
      for (var doc in specialtyQuery.docs) {
        if (!results.any((result) => result['id'] == doc.id)) {
          results.add({
            'type': 'doctor',
            'data': doc.data(),
            'id': doc.id,
          });
        }
      }

      return results;
    } catch (e) {
      throw Exception('Search failed: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getAllDoctors() async {
    try {
      final querySnapshot = await _firestore
          .collection('doctor_users')
          .limit(10)
          .get();

      return querySnapshot.docs.map((doc) => {
        'type': 'doctor',
        'data': doc.data(),
        'id': doc.id,
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch doctors: $e');
    }
  }
}
