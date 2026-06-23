import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'widgets/patient_home_page.dart';
import 'widgets/patient_schedules_page.dart';
import 'widgets/patient_notifications_page.dart';
import 'widgets/patient_profile_page.dart';
import 'widgets/patient_edit_profile_page.dart';
import 'widgets/patient_appointment_management_page.dart';
import 'services/patient_dialog_service.dart';
import 'services/patient_snackbar_service.dart';
import 'services/patient_search_service.dart';
import '../services/unified_appointment_service.dart';

class PatientDashboard extends StatefulWidget {
  const PatientDashboard({super.key});

  @override
  State<PatientDashboard> createState() => _PatientDashboardState();
}

class _PatientDashboardState extends State<PatientDashboard> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  int _currentIndex = 0;
  List<Map<String, dynamic>> _searchResults = [];

  final List<String> _titles = [
    'Home',
    'Schedules',
    'Notifications',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        backgroundColor: const Color(0xFF6B46C1),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_currentIndex == 3) // Only show logout on profile page
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await _auth.signOut();
                if (mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
            ),
        ],
      ),
      body: _buildPageContent(),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF6B46C1),
          unselectedItemColor: Colors.grey[600],
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today),
              label: 'Schedules',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notifications_outlined),
              activeIcon: Icon(Icons.notifications),
              label: 'Notifications',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageContent() {
    switch (_currentIndex) {
      case 0:
        return PatientHomePage(
          onSearch: _handleSearch,
          onSearchSubmit: _handleSearchSubmit,
          onBookAppointment: _bookAppointment,
          onSeeAllDoctors: _showAllDoctors,
          onBookAppointmentAction: _showAppointmentTypeDialog,
          onDentalCareTips: _showDentalCareTips,
          onClinicInformation: _showClinicInformation,
          onDentalRecords: _showDentalRecords,
          onManageAppointments: () {
            setState(() {
              _currentIndex = 1; // Navigate to Schedules page
            });
          },
        );
      case 1:
        return const PatientSchedulesPage();
      case 2:
        return const PatientNotificationsPage();
      case 3:
        return PatientProfilePage(
          onEditProfile: _showEditProfileDialog,
          onSignOut: _showSignOutDialog,
        );
      default:
        return PatientHomePage(
          onSearch: _handleSearch,
          onSearchSubmit: _handleSearchSubmit,
          onBookAppointment: _bookAppointment,
          onSeeAllDoctors: _showAllDoctors,
          onBookAppointmentAction: _showAppointmentTypeDialog,
          onDentalCareTips: _showDentalCareTips,
          onClinicInformation: _showClinicInformation,
          onDentalRecords: _showDentalRecords,
          onManageAppointments: () {
            setState(() {
              _currentIndex = 1; // Navigate to Schedules page
            });
          },
        );
    }
  }

  // SERVICE METHODS
  void _handleSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        _searchResults.clear();
      });
      return;
    }
    
    _performSearch(query);
  }

  void _handleSearchSubmit(String query) {
    if (query.isNotEmpty) {
      _performSearch(query);
    }
  }

  Future<void> _performSearch(String query) async {
    try {
      final results = await PatientSearchService.searchDoctors(query);
      
      setState(() {
        _searchResults = results;
      });

      // Show search results if any found
      if (results.isNotEmpty) {
        PatientDialogService.showSearchResults(context, query, results);
      } else {
        PatientDialogService.showNoResultsFound(context, query);
      }
    } catch (e) {
      PatientDialogService.showSearchError(context, e.toString());
    }
  }

  void _bookAppointment(Map<String, dynamic> doctorData) {
    PatientDialogService.showSearchResults(context, '', [{'data': doctorData}]);
  }

  void _showEditProfileDialog() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PatientEditProfilePage(),
      ),
    );
  }


  void _showSignOutDialog() async {
    PatientDialogService.showSignOutDialog(context, () async {
      try {
        // Show loading indicator
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6B46C1)),
            ),
          ),
        );

        // Sign out from Firebase
        await _auth.signOut();
        
        // Close loading dialog
        if (mounted) {
          Navigator.pop(context);
          
          // Navigate to login page
          Navigator.pushReplacementNamed(context, '/login');
          
          // Show success message
          PatientSnackBarService.showSuccess(context, 'Signed out successfully');
        }
      } catch (e) {
        // Close loading dialog if it's still open
        if (mounted) {
          Navigator.pop(context);
          
          // Show error message
          PatientSnackBarService.showError(context, 'Error signing out: ${e.toString()}');
        }
      }
    });
  }

  void _showAllDoctors() {
    PatientDialogService.showAllDoctorsDialog(context, _bookAppointment);
  }

  void _showDentalCareTips() {
    PatientDialogService.showDentalCareTipsDialog(context);
  }

  void _showClinicInformation() {
    PatientDialogService.showClinicInformationDialog(context);
  }

  void _showDentalRecords() {
    PatientDialogService.showDentalRecordsDialog(context);
  }

  void _showDoctorSelectionDialog(String appointmentType) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text('Select Doctor for ${appointmentType == 'onsite' ? 'Onsite' : 'Online'} Appointment'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('doctor_users').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6B46C1)),
                  ),
                );
              }
              
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Error loading doctors: ${snapshot.error}',
                    style: TextStyle(color: Colors.red[600]),
                  ),
                );
              }
              
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.medical_services_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      Container(
                        height: 16,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF6B46C1).withValues(alpha: 0.1),
                              const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                      Text(
                        'No doctors available',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              }
              
              final doctors = snapshot.data!.docs;
              return ListView.builder(
                itemCount: doctors.length,
                itemBuilder: (context, index) {
                  final doctor = doctors[index];
                  final data = doctor.data() as Map<String, dynamic>;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundColor: const Color(0xFF6B46C1).withValues(alpha: 0.1),
                          backgroundImage: _getDoctorImageFromData(data),
                          child: _getDoctorImageFromData(data) == null
                              ? Text(
                                  (data['name'] ?? 'D')[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: Color(0xFF6B46C1),
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : null,
                        ),
                        Container(
                          width: 12,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF6B46C1).withValues(alpha: 0.2),
                                const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data['name'] ?? 'Dr. Unknown',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              Container(
                                height: 4,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      const Color(0xFF6B46C1).withValues(alpha: 0.1),
                                      const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                ),
                              ),
                              Text(
                                data['specialty'] ?? 'General Dentistry',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              Text(
                                '${data['experience'] ?? '0 years'} experience',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                            // Add the document ID to the doctor data
                            final doctorDataWithId = {
                              ...data,
                              'id': doctor.id,
                              'uid': doctor.id,
                            };
                            _showBookingDialog(appointmentType, doctorDataWithId);
                          },
                          icon: const Icon(Icons.calendar_today, color: Color(0xFF6B46C1)),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  ImageProvider? _getDoctorImageFromData(Map<String, dynamic> data) {
    final imageLink = data['imageLink'] ?? data['image_url'] ?? data['profileImage'];
    
    if (imageLink != null && imageLink.toString().isNotEmpty) {
      return NetworkImage(imageLink.toString());
    }
    
    final doctorName = data['name'] ?? 'Dr. Unknown';
    final placeholderUrl = 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(doctorName)}&background=6B46C1&color=ffffff&size=100&bold=true';
    
    return NetworkImage(placeholderUrl);
  }

  void _showAppointmentTypeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF6B46C1).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.calendar_today,
                color: Color(0xFF6B46C1),
                size: 20,
              ),
            ),
            Container(
              width: 12,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF6B46C1).withValues(alpha: 0.3),
                    const Color(0xFF8B5CF6).withValues(alpha: 0.3),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            const Text('Book Appointment'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Choose your preferred consultation type:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            Container(
              height: 20,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF6B46C1).withValues(alpha: 0.1),
                    const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            
            // Onsite Option
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                _showDoctorSelectionDialog('onsite');
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF059669).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF059669).withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF059669).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.location_on,
                        color: Color(0xFF059669),
                        size: 24,
                      ),
                    ),
                    Container(
                      width: 12,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF059669).withValues(alpha: 0.2),
                            const Color(0xFF10B981).withValues(alpha: 0.2),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Onsite Visit',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF059669),
                            ),
                          ),
                          Container(
                            height: 4,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF059669).withValues(alpha: 0.1),
                                  const Color(0xFF10B981).withValues(alpha: 0.1),
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                          ),
                          Text(
                            'In-person consultation at our clinic',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      color: Color(0xFF059669),
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
            
            Container(
              height: 12,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF6B46C1).withValues(alpha: 0.1),
                    const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            
            // Online Option
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                _showDoctorSelectionDialog('online');
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.video_call,
                        color: Color(0xFF3B82F6),
                        size: 24,
                      ),
                    ),
                    Container(
                      width: 12,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF3B82F6).withValues(alpha: 0.2),
                            const Color(0xFF60A5FA).withValues(alpha: 0.2),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Online Consultation',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF3B82F6),
                            ),
                          ),
                          Container(
                            height: 4,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF3B82F6).withValues(alpha: 0.1),
                                  const Color(0xFF60A5FA).withValues(alpha: 0.1),
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                          ),
                          Text(
                            'Virtual appointment from your home',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      color: Color(0xFF3B82F6),
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showBookingDialog(String appointmentType, Map<String, dynamic> doctorData) {
    final reasonController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    String selectedTime = '9:00 AM';
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text('Book ${appointmentType == 'onsite' ? 'Onsite' : 'Online'} Appointment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Doctor Selection
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select Doctor:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF6B46C1).withValues(alpha: 0.1),
                              const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          _showDoctorSelectionDialog(appointmentType);
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: Colors.blue.withValues(alpha: 0.1),
                                backgroundImage: _getDoctorImageFromData(doctorData),
                                child: _getDoctorImageFromData(doctorData) == null
                                    ? Text(
                                        (doctorData['name'] ?? 'D')[0].toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.blue,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      )
                                    : null,
                              ),
                              Container(
                                width: 12,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      const Color(0xFF6B46C1).withValues(alpha: 0.2),
                                      const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      doctorData['name'] ?? 'Dr. Unknown',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      doctorData['specialty'] ?? 'General Dentistry',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_drop_down, color: Colors.grey),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 16,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF6B46C1).withValues(alpha: 0.1),
                        const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                
                // Reason for Visit
                TextField(
                  controller: reasonController,
                  decoration: const InputDecoration(
                    labelText: 'Reason for Visit',
                    hintText: 'Describe your dental concern...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                Container(
                  height: 16,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF6B46C1).withValues(alpha: 0.1),
                        const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                
                // Date Selection
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select Date & Time:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF6B46C1).withValues(alpha: 0.1),
                              const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: selectedDate,
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now().add(const Duration(days: 30)),
                                );
                                if (date != null) {
                                  setState(() {
                                    selectedDate = date;
                                  });
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.grey[300]!),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                                    Container(
                                      width: 8,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            const Color(0xFF6B46C1).withValues(alpha: 0.2),
                                            const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                                          ],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Container(
                            width: 8,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF6B46C1).withValues(alpha: 0.2),
                                  const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Select Time'),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        '9:00 AM', '10:00 AM', '11:00 AM', '2:00 PM', '3:00 PM', '4:00 PM'
                                      ].map((time) => ListTile(
                                        title: Text(time),
                                        onTap: () {
                                          setState(() {
                                            selectedTime = time;
                                          });
                                          Navigator.pop(context);
                                        },
                                      )).toList(),
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.grey[300]!),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.access_time, size: 16, color: Colors.grey),
                                    Container(
                                      width: 8,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            const Color(0xFF6B46C1).withValues(alpha: 0.2),
                                            const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                                          ],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      selectedTime,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isLoading ? null : () async {
                if (reasonController.text.trim().isEmpty) {
                  PatientSnackBarService.showError(context, 'Please provide a reason for your visit');
                  return;
                }

                setState(() {
                  isLoading = true;
                });

                try {
                  await UnifiedAppointmentService.createAppointment(
                    doctorId: doctorData['id'] ?? doctorData['uid'] ?? 'unknown',
                    doctorName: doctorData['name'] ?? doctorData['displayName'] ?? 'Dr. Unknown',
                    appointmentType: appointmentType,
                    appointmentDate: selectedDate,
                    appointmentTime: selectedTime,
                    reason: reasonController.text.trim(),
                  );

                  if (context.mounted) {
                    Navigator.pop(context);
                    PatientSnackBarService.showSuccess(context, 'Appointment booked successfully!');
                  }
                } catch (e) {
                  if (context.mounted) {
                    PatientSnackBarService.showError(context, 'Failed to book appointment: $e');
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: appointmentType == 'onsite' 
                    ? const Color(0xFF059669)
                    : const Color(0xFF3B82F6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Book Appointment'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAppointmentManagement() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PatientAppointmentManagementPage(),
      ),
    );
  }
}
