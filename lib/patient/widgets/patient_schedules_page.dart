import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/patient_appointment_service.dart';
import '../services/patient_snackbar_service.dart';
import '../services/patient_prescription_service.dart';

class PatientSchedulesPage extends StatefulWidget {
  const PatientSchedulesPage({super.key});

  @override
  State<PatientSchedulesPage> createState() => _PatientSchedulesPageState();
}

class _PatientSchedulesPageState extends State<PatientSchedulesPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _selectedFilter = 'All';

  final List<String> _filters = ['All', 'Upcoming', 'Today', 'Pending', 'Approved', 'Completed', 'Cancelled'];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color.fromARGB(255, 78, 80, 221),
            const Color.fromARGB(255, 7, 71, 168),
            const Color.fromRGBO(241, 241, 249, 1),
          ],
        ),
      ),
      child: Column(
        children: [
          // Header with refresh button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'My Appointments',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: () {
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
          
          // Filter tabs
          Container(
            height: 50,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == filter;
                
                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                    selectedColor: const Color(0xFF6B46C1).withOpacity(0.2),
                    checkmarkColor: const Color(0xFF6B46C1),
                    labelStyle: TextStyle(
                      color: isSelected ? const Color(0xFF6B46C1) : Colors.grey[600],
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Appointment statistics
          _buildAppointmentStats(),
          
          const SizedBox(height: 16),
          
          // Appointments list
          Expanded(
            child: _buildAppointmentsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentStats() {
    return FutureBuilder<Map<String, int>>(
      future: PatientAppointmentService.getAppointmentStats(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final stats = snapshot.data!;
        
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total',
                  stats['total'] ?? 0,
                  Icons.calendar_today,
                  const Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatCard(
                  'Today',
                  stats['today'] ?? 0,
                  Icons.today,
                  const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatCard(
                  'Pending',
                  stats['pending'] ?? 0,
                  Icons.schedule,
                  const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String title, int count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentsList() {
    final user = _auth.currentUser;
    if (user == null) {
      return const Center(child: Text('Please log in to view appointments'));
    }

    Stream<QuerySnapshot> stream;
    
    switch (_selectedFilter) {
      case 'Upcoming':
        stream = _firestore
            .collection('appointments')
            .where('patientId', isEqualTo: user.uid)
            .where('appointmentDate', isGreaterThan: DateTime.now())
            .where('status', whereIn: ['pending', 'approved'])
            .orderBy('appointmentDate', descending: false)
            .snapshots();
        break;
      case 'Today':
        final today = DateTime.now();
        final startOfDay = DateTime(today.year, today.month, today.day);
        final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);
        stream = _firestore
            .collection('appointments')
            .where('patientId', isEqualTo: user.uid)
            .where('appointmentDate', isGreaterThanOrEqualTo: startOfDay)
            .where('appointmentDate', isLessThanOrEqualTo: endOfDay)
            .orderBy('appointmentDate', descending: false)
            .snapshots();
        break;
      case 'Pending':
        stream = _firestore
            .collection('appointments')
            .where('patientId', isEqualTo: user.uid)
            .where('status', isEqualTo: 'pending')
            .orderBy('appointmentDate', descending: false)
            .snapshots();
        break;
      case 'Approved':
        stream = _firestore
            .collection('appointments')
            .where('patientId', isEqualTo: user.uid)
            .where('status', isEqualTo: 'approved')
            .orderBy('appointmentDate', descending: false)
            .snapshots();
        break;
      case 'Completed':
        stream = _firestore
            .collection('appointments')
            .where('patientId', isEqualTo: user.uid)
            .where('status', isEqualTo: 'completed')
            .orderBy('appointmentDate', descending: true)
            .snapshots();
        break;
      case 'Cancelled':
        stream = _firestore
            .collection('appointments')
            .where('patientId', isEqualTo: user.uid)
            .where('status', isEqualTo: 'cancelled')
            .orderBy('appointmentDate', descending: true)
            .snapshots();
        break;
      default: // All
        stream = _firestore
            .collection('appointments')
            .where('patientId', isEqualTo: user.uid)
            .orderBy('appointmentDate', descending: false)
            .snapshots();
    }

    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'Error loading appointments',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  '${snapshot.error}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calendar_today_outlined, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No appointments found',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'You don\'t have any ${_selectedFilter.toLowerCase()} appointments',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          );
        }

        final appointments = snapshot.data!.docs;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: appointments.length,
          itemBuilder: (context, index) {
            final appointment = appointments[index];
            final data = appointment.data() as Map<String, dynamic>;
            return _buildAppointmentCard(data, appointment.id);
          },
        );
      },
    );
  }

  Widget _buildAppointmentCard(Map<String, dynamic> data, String appointmentId) {
    final appointmentDate = (data['appointmentDate'] as Timestamp).toDate();
    final status = data['status'] ?? 'pending';
    final appointmentType = data['appointmentType'] ?? 'onsite';
    final doctorName = data['doctorName'] ?? 'Dr. Unknown';
    final reason = data['reason'] ?? 'No reason provided';
    final appointmentTime = data['appointmentTime'] ?? '';

    final statusColor = PatientAppointmentService.getStatusColor(status);
    final statusIcon = PatientAppointmentService.getStatusIcon(status);
    final canReschedule = (status == 'pending' || status == 'approved') && appointmentDate.isAfter(DateTime.now());
    final canCancel = (status == 'pending' || status == 'approved') && appointmentDate.isAfter(DateTime.now());

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with doctor name and status
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctorName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        appointmentType == 'online' ? 'Online Consultation' : 'Onsite Visit',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 16, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Date and time
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  PatientAppointmentService.formatAppointmentDate(appointmentDate),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  PatientAppointmentService.formatAppointmentTime(appointmentTime),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (canReschedule) ...[
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.edit_calendar,
                      size: 14,
                      color: Color(0xFFF59E0B),
                    ),
                  ),
                ],
              ],
            ),
            
            const SizedBox(height: 8),
            
            // Reason
            Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    reason,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                ),
              ],
            ),
            
            // Action buttons
            if (canReschedule || canCancel || (status == 'completed' && data['hasPrescription'] == true)) ...[
              const SizedBox(height: 16),
              if (canReschedule) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 12,
                        color: Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'You can reschedule this appointment',
                        style: TextStyle(
                          fontSize: 10,
                          color: const Color(0xFFF59E0B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  if (canReschedule) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showRescheduleDialog(appointmentId, data),
                        icon: const Icon(Icons.edit_calendar, size: 16),
                        label: const Text('Reschedule'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFF59E0B),
                          side: const BorderSide(color: Color(0xFFF59E0B)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (canCancel) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showCancelDialog(appointmentId, data),
                        icon: const Icon(Icons.cancel_outlined, size: 16),
                        label: const Text('Cancel'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFEF4444),
                          side: const BorderSide(color: Color(0xFFEF4444)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (status == 'completed' && data['hasPrescription'] == true) ...[
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF10B981),
                              const Color(0xFF059669),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF10B981).withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: () => PatientPrescriptionService.showPrescriptionDialog(context, data),
                          icon: const Icon(Icons.medication_rounded, size: 16),
                          label: const Text('View Prescription'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showRescheduleDialog(String appointmentId, Map<String, dynamic> appointmentData) {
    DateTime selectedDate = (appointmentData['appointmentDate'] as Timestamp).toDate();
    String selectedTime = appointmentData['appointmentTime'] ?? '9:00 AM';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Reschedule Appointment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Date picker
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Select Date'),
                subtitle: Text('${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime.now().add(const Duration(days: 1)),
                    lastDate: DateTime.now().add(const Duration(days: 90)),
                  );
                  if (date != null) {
                    setState(() {
                      selectedDate = date;
                    });
                  }
                },
              ),
              
              // Time picker
              ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text('Select Time'),
                subtitle: Text(selectedTime),
                onTap: () async {
                  // Parse current time to set initial time
                  TimeOfDay initialTime = TimeOfDay.now();
                  if (selectedTime.isNotEmpty) {
                    try {
                      final parts = selectedTime.split(':');
                      if (parts.length >= 2) {
                        final hour = int.parse(parts[0]);
                        final minute = int.parse(parts[1].split(' ')[0]);
                        initialTime = TimeOfDay(hour: hour, minute: minute);
                      }
                    } catch (e) {
                      // If parsing fails, use current time
                      initialTime = TimeOfDay.now();
                    }
                  }
                  
                  final time = await showTimePicker(
                    context: context,
                    initialTime: initialTime,
                  );
                  if (time != null) {
                    setState(() {
                      // Format time as HH:MM AM/PM
                      final hour = time.hour;
                      final minute = time.minute;
                      final period = hour >= 12 ? 'PM' : 'AM';
                      final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
                      selectedTime = '${displayHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
                    });
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await PatientAppointmentService.rescheduleAppointment(
                    appointmentId: appointmentId,
                    newDate: selectedDate,
                    newTime: selectedTime,
                  );
                  
                  if (context.mounted) {
                    Navigator.pop(context);
                    PatientSnackBarService.showSuccess(context, 'Appointment rescheduled successfully!');
                  }
                } catch (e) {
                  if (context.mounted) {
                    PatientSnackBarService.showError(context, 'Failed to reschedule appointment: $e');
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF59E0B),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Reschedule'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCancelDialog(String appointmentId, Map<String, dynamic> appointmentData) {
    final reasonController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cancel Appointment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Are you sure you want to cancel your appointment with ${appointmentData['doctorName']}?',
              style: TextStyle(color: Colors.grey[700]),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Reason for cancellation (optional)',
                border: OutlineInputBorder(),
                hintText: 'Enter reason for cancellation...',
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Keep Appointment'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await PatientAppointmentService.cancelAppointment(
                  appointmentId: appointmentId,
                  reason: reasonController.text.trim().isEmpty ? null : reasonController.text.trim(),
                );
                
                if (context.mounted) {
                  Navigator.pop(context);
                  PatientSnackBarService.showSuccess(context, 'Appointment cancelled successfully!');
                }
              } catch (e) {
                if (context.mounted) {
                  PatientSnackBarService.showError(context, 'Failed to cancel appointment: $e');
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Cancel Appointment'),
          ),
        ],
      ),
    );
  }
}
