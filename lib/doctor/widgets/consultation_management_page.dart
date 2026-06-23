import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../services/prescription_service.dart';
import '../../services/appointment_notification_service.dart';

class ConsultationManagementPage extends StatefulWidget {
  const ConsultationManagementPage({super.key});

  @override
  State<ConsultationManagementPage> createState() => _ConsultationManagementPageState();
}

class _ConsultationManagementPageState extends State<ConsultationManagementPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final doctorId = _auth.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Consultations',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF4F46E5),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Filter Tabs
          _buildFilterTabs(),
          
          // Consultations List
          Expanded(
            child: _buildConsultationsList(doctorId),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final filters = ['All', 'Pending Review', 'Completed', 'Prescribed'];
    
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((filter) {
            final isSelected = _selectedFilter == filter;
            return Container(
              margin: const EdgeInsets.only(left: 16),
              child: GestureDetector(
                onTap: () => setState(() => _selectedFilter = filter),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF4F46E5) : Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    filter,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildConsultationsList(String doctorId) {
    Query query;
    
    // Apply filters with proper index support
    if (_selectedFilter == 'Pending Review') {
      query = _firestore
          .collection('appointments')
          .where('doctorId', isEqualTo: doctorId)
          .where('status', isEqualTo: 'pending')
          .orderBy('appointmentDate', descending: true);
    } else if (_selectedFilter == 'Completed') {
      query = _firestore
          .collection('appointments')
          .where('doctorId', isEqualTo: doctorId)
          .where('status', isEqualTo: 'completed')
          .orderBy('appointmentDate', descending: true);
    } else if (_selectedFilter == 'Prescribed') {
      query = _firestore
          .collection('appointments')
          .where('doctorId', isEqualTo: doctorId)
          .where('hasPrescription', isEqualTo: true)
          .orderBy('appointmentDate', descending: true);
    } else {
      // For 'All' filter, use simple query without additional where clauses
      query = _firestore
          .collection('appointments')
          .where('doctorId', isEqualTo: doctorId)
          .orderBy('appointmentDate', descending: true);
    }

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final consultations = snapshot.data?.docs ?? [];

        if (consultations.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.medical_services,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No consultations found',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: consultations.length,
          itemBuilder: (context, index) {
            final consultation = consultations[index];
            final data = consultation.data() as Map<String, dynamic>;
            
            return _buildConsultationCard(consultation.id, data);
          },
        );
      },
    );
  }

  Widget _buildConsultationCard(String consultationId, Map<String, dynamic> data) {
    final appointmentDate = (data['appointmentDate'] as Timestamp).toDate();
    final patientName = data['patientName'] ?? 'Unknown Patient';
    final status = data['status'] ?? 'pending';
    final reason = data['reason'] ?? 'No reason provided';
    final hasPrescription = data['hasPrescription'] ?? false;
    final time = DateFormat('HH:mm').format(appointmentDate);
    final date = DateFormat('MMM dd, yyyy').format(appointmentDate);

    Color statusColor;
    IconData statusIcon;
    String statusText;
    
    if (hasPrescription) {
      statusColor = const Color(0xFF7C3AED);
      statusIcon = Icons.medication;
      statusText = 'PRESCRIBED';
    } else if (status == 'completed') {
      statusColor = const Color(0xFF059669);
      statusIcon = Icons.check_circle;
      statusText = 'COMPLETED';
    } else {
      statusColor = const Color(0xFFF59E0B);
      statusIcon = Icons.schedule;
      statusText = 'PENDING REVIEW';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          statusIcon,
                          color: statusColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              patientName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1F2937),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '$date at $time',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Reason
            Text(
              'Reason: $reason',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _viewConsultationDetails(consultationId, data),
                    icon: const Icon(Icons.visibility, size: 18),
                    label: const Text('View Details'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF4F46E5),
                      side: const BorderSide(color: Color(0xFF4F46E5)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(width: 12),
                
                if (status == 'pending') ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _reviewConsultation(consultationId, data),
                      icon: const Icon(Icons.rate_review, size: 18),
                      label: const Text('Review'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF59E0B),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ] else if (status == 'completed' && !hasPrescription) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _writePrescription(consultationId, data),
                      icon: const Icon(Icons.medication, size: 18),
                      label: const Text('Prescribe'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7C3AED),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _viewPrescription(consultationId, data),
                      icon: const Icon(Icons.description, size: 18),
                      label: const Text('Prescription'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _viewConsultationDetails(String consultationId, Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Consultation Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Patient: ${data['patientName'] ?? 'Unknown'}'),
            Text('Date: ${DateFormat('MMM dd, yyyy').format((data['appointmentDate'] as Timestamp).toDate())}'),
            Text('Time: ${DateFormat('HH:mm').format((data['appointmentDate'] as Timestamp).toDate())}'),
            Text('Reason: ${data['reason'] ?? 'No reason provided'}'),
            Text('Status: ${data['status'] ?? 'pending'}'),
            if (data['diagnosis'] != null)
              Text('Diagnosis: ${data['diagnosis']}'),
            if (data['notes'] != null)
              Text('Notes: ${data['notes']}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _reviewConsultation(String consultationId, Map<String, dynamic> data) {
    final diagnosisController = TextEditingController();
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Review Consultation'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: diagnosisController,
                decoration: const InputDecoration(
                  labelText: 'Diagnosis',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                // Update appointment status
                await _firestore.collection('appointments').doc(consultationId).update({
                  'status': 'completed',
                  'diagnosis': diagnosisController.text,
                  'notes': notesController.text,
                  'reviewedAt': FieldValue.serverTimestamp(),
                });

                // Send notification to patient
                final patientId = data['patientId'];
                final doctorName = data['doctorName'] ?? 'Dr. Unknown';
                final hasPrescription = data['hasPrescription'] ?? false;
                
                if (patientId != null) {
                  await AppointmentNotificationService.sendAppointmentCompletedNotification(
                    patientId,
                    doctorName,
                    consultationId,
                    hasPrescription,
                  );
                }
                
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Consultation reviewed successfully and patient notified'),
                      backgroundColor: Color(0xFF059669),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: const Color(0xFFEF4444),
                    ),
                  );
                }
              }
            },
            child: const Text('Complete Review'),
          ),
        ],
      ),
    );
  }

  void _writePrescription(String consultationId, Map<String, dynamic> data) {
    PrescriptionService.showPrescriptionDialog(context, consultationId, data);
  }

  void _viewPrescription(String consultationId, Map<String, dynamic> data) {
    PrescriptionService.showViewPrescriptionDialog(context, data);
  }
}
