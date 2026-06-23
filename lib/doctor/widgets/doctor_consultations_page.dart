import 'package:flutter/material.dart';

class DoctorConsultationsPage extends StatelessWidget {
  final Function(String) onConductConsultation;
  final Function(String) onViewConsultationNotes;

  const DoctorConsultationsPage({
    super.key,
    required this.onConductConsultation,
    required this.onViewConsultationNotes,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 16),                         
        ],
      ),
    );
  }
}
