import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../database/database_helper.dart';
import '../models/donation_drive.dart';
import 'registration_confirmation_screen.dart';

class DonationDrivesScreen extends StatefulWidget {
  const DonationDrivesScreen({super.key});

  @override
  State<DonationDrivesScreen> createState() => _DonationDrivesScreenState();
}

class _DonationDrivesScreenState extends State<DonationDrivesScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _searchController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _selectedFilter = 'all'; // all, upcoming, urgent
  String _selectedBloodType = 'all';
  String _searchQuery = '';
  bool _isFilterExpanded = false;

  final List<String> _bloodTypes = [
    'all',
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Stream<QuerySnapshot> _getDrivesStream() {
    if (_searchQuery.isNotEmpty) {
      // For search, we'll need to use a different approach
      // Return all and filter in the widget
      return _dbHelper.getDonationDrivesStream();
    } else if (_selectedBloodType != 'all') {
      return _dbHelper.getDonationDrivesByBloodType(_selectedBloodType);
    } else {
      return _dbHelper.getDonationDrivesStream();
    }
  }

  Future<void> _registerForDrive(DonationDrive drive) async {
    final user = _auth.currentUser;
    if (user == null) {
      _showSnackBar('Please log in to register', isError: true);
      return;
    }

    try {
      final userData = await _dbHelper.getCurrentUser();
      if (userData == null) {
        _showSnackBar('User data not found', isError: true);
        return;
      }

      // Check if already registered
      final isRegistered = await _dbHelper.isUserRegisteredForDrive(
        drive.id,
        user.uid,
      );

      if (isRegistered) {
        _showSnackBar('You are already registered for this drive', isError: false);
        return;
      }

      // Show confirmation dialog
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirm Registration'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Register for: ${drive.title}'),
              const SizedBox(height: 8),
              Text('Location: ${drive.location}'),
              const SizedBox(height: 8),
              Text('Date: ${drive.date}'),
              const SizedBox(height: 8),
              Text('Time: ${drive.startTime} - ${drive.endTime}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE83030),
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirm'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await _dbHelper.registerForDonationDrive(
          driveId: drive.id,
          userId: user.uid,
          userName: userData['full_name'] ?? 'User',
          userEmail: userData['email'] ?? '',
          userBloodType: userData['blood_type'] ?? 'O+',
          userPhone: userData['phone'] ?? '',
        );

        if (mounted) {
          // Prepare registration data
          final registrationData = {
            'id': user.uid,
            'full_name': userData['full_name'] ?? 'User',
            'email': userData['email'] ?? '',
            'phone': userData['phone'] ?? '',
            'blood_type': userData['blood_type'] ?? 'O+',
          };

          // Prepare drive data
          final driveData = {
            'id': drive.id,
            'title': drive.title,
            'hospital_name': drive.hospitalName,
            'location': drive.location,
            'date': drive.date,
            'start_time': drive.startTime,
            'end_time': drive.endTime,
            'distance': drive.distance,
            'is_urgent': drive.isUrgent,
            'image_url': drive.imageUrl,
            'map_image_url': drive.mapImageUrl,
            'registered_donors': drive.registeredDonors,
            'target_donors': drive.targetDonors,
            'description': drive.description,
            'status': drive.status,
            'blood_type_needed': drive.bloodTypeNeeded,
            'contact_phone': drive.contactPhone,
            'contact_email': drive.contactEmail,
            'created_at': drive.createdAt?.toIso8601String(),
          };

          // Navigate to confirmation screen
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => RegistrationConfirmationScreen(
                registrationData: registrationData,
                driveData: driveData,
              ),
            ),
          );
        }
      }
    } catch (e) {
      _showSnackBar('Error: ${e.toString()}', isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF211111)
          : const Color(0xFFF8F6F6),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(isDark),

            // Content
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _getDrivesStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          Text(
                            'Error loading drives',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            snapshot.error.toString(),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.grey,
                            ),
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
                          Icon(
                            Icons.event_available,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No donation drives found',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Check back later for upcoming events',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final drives = snapshot.data!.docs
                      .map((doc) => DonationDrive.fromJson(doc.data() as Map<String, dynamic>, doc.id))
                      .toList();

                  // Filter based on search query
                  var filteredDrives = drives;
                  if (_searchQuery.isNotEmpty) {
                    filteredDrives = drives
                        .where((drive) =>
                            drive.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                            drive.hospitalName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                            drive.location.toLowerCase().contains(_searchQuery.toLowerCase()))
                        .toList();
                  }

                  if (filteredDrives.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No matches found',
                            style: theme.textTheme.titleLarge,
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredDrives.length,
                    itemBuilder: (context, index) {
                      return _buildDriveCard(filteredDrives[index], isDark);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(theme, isDark),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      color: (isDark
              ? const Color(0xFF211111)
              : const Color(0xFFF8F6F6))
          .withOpacity(0.9),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Top bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new),
                    style: IconButton.styleFrom(
                      backgroundColor: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.2),
                    ),
                  ),
                  Text(
                    'Donation Drives',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      // TODO: Implement notifications
                    },
                    icon: const Icon(Icons.notifications),
                    style: IconButton.styleFrom(
                      backgroundColor: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Search bar
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Icon(Icons.search, color: Colors.grey),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Search hospitals or locations',
                          border: InputBorder.none,
                          hintStyle: TextStyle(color: Colors.grey),
                        ),
                        style: const TextStyle(fontSize: 16),
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Filter chips
              Row(
                children: [
                  _buildFilterChip(
                    label: 'Distance',
                    icon: Icons.straighten,
                    isSelected: _selectedFilter == 'distance',
                    onTap: () {
                      setState(() {
                        _selectedFilter = _selectedFilter == 'distance' ? 'all' : 'distance';
                      });
                    },
                    isDark: isDark,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Date',
                    icon: Icons.calendar_today,
                    isSelected: _selectedFilter == 'date',
                    onTap: () {
                      setState(() {
                        _selectedFilter = _selectedFilter == 'date' ? 'all' : 'date';
                      });
                    },
                    isDark: isDark,
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _isFilterExpanded = !_isFilterExpanded;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: _selectedBloodType != 'all'
                            ? const Color(0xFFE83030)
                            : (isDark
                                ? Colors.white.withOpacity(0.1)
                                : Colors.white),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bloodtype,
                            size: 18,
                            color: _selectedBloodType != 'all'
                                ? Colors.white
                                : (isDark ? Colors.white70 : Colors.black87),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _selectedBloodType == 'all' ? 'Blood Type' : _selectedBloodType,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: _selectedBloodType != 'all'
                                  ? Colors.white
                                  : (isDark ? Colors.white70 : Colors.black87),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            _isFilterExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            size: 18,
                            color: _selectedBloodType != 'all'
                                ? Colors.white
                                : (isDark ? Colors.white70 : Colors.black87),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Blood type dropdown
              if (_isFilterExpanded)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey.shade900 : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.3),
                    ),
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _bloodTypes.map((type) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedBloodType = type;
                            _isFilterExpanded = false;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _selectedBloodType == type
                                ? const Color(0xFFE83030)
                                : (isDark
                                    ? Colors.grey.shade800
                                    : Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            type == 'all' ? 'All Types' : type,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: _selectedBloodType == type
                                  ? Colors.white
                                  : (isDark ? Colors.white70 : Colors.black87),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFE83030)
              : (isDark ? Colors.white.withOpacity(0.1) : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : Colors.grey.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected
                  ? Colors.white
                  : (isDark ? Colors.white70 : Colors.black87),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : (isDark ? Colors.white70 : Colors.black87),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down,
              size: 18,
              color: isSelected
                  ? Colors.white
                  : (isDark ? Colors.white70 : Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDriveCard(DonationDrive drive, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : Colors.grey.withOpacity(0.1),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges and distance
                  Row(
                    children: [
                      if (drive.isUrgent)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE83030).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'URGENT NEED',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE83030),
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      if (drive.isUrgent)
                        const SizedBox(width: 8),
                      Text(
                        '${drive.distance.toStringAsFixed(1)} miles away',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Title
                  Text(
                    drive.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Date and time
                  _buildInfoRow(
                    icon: Icons.event,
                    text: drive.date,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 6),
                  _buildInfoRow(
                    icon: Icons.schedule,
                    text: '${drive.startTime} - ${drive.endTime}',
                    isDark: isDark,
                  ),

                  // Progress bar if target is set
                  if (drive.targetDonors != null && drive.registeredDonors != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${drive.registeredDonors} registered',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                'Target: ${drive.targetDonors}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: drive.registeredDonors! / drive.targetDonors!,
                              backgroundColor: isDark
                                  ? Colors.grey.shade800
                                  : Colors.grey.shade200,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFFE83030),
                              ),
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Register button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _registerForDrive(drive),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE83030),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Register Now',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),

            // Map thumbnail
            SizedBox(
              width: 80,
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: double.infinity,
                      height: 80,
                      child: Container(
                        color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                        child: drive.mapImageUrl != null
                            ? Image.network(
                                drive.mapImageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(
                                    Icons.map,
                                    size: 32,
                                    color: Colors.grey.shade400,
                                  );
                                },
                              )
                            : Icon(
                                Icons.map,
                                size: 32,
                                color: Colors.grey.shade400,
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'View Map',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey.shade400,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String text,
    required bool isDark,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: const Color(0xFFE83030),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavigationBar(ThemeData theme, bool isDark) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: (isDark ? const Color(0xFF1A1A1A) : Colors.white).withOpacity(0.9),
            border: Border(
              top: BorderSide(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.2),
              ),
            ),
          ),
          child: ClipRRect(
            child: BackdropFilter(
              filter: const ColorFilter.mode(Colors.transparent, BlendMode.srcOver),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildNavItem(
                        icon: Icons.home,
                        label: 'Home',
                        isSelected: true,
                        onTap: () {
                          Navigator.pop(context);
                        },
                        isDark: isDark,
                      ),
                      _buildNavItem(
                        icon: Icons.event_available,
                        label: 'Bookings',
                        isSelected: false,
                        onTap: () {
                          // TODO: Navigate to bookings
                        },
                        isDark: isDark,
                      ),
                      const SizedBox(width: 56), // Space for FAB
                      _buildNavItem(
                        icon: Icons.history,
                        label: 'History',
                        isSelected: false,
                        onTap: () {
                          // TODO: Navigate to history
                        },
                        isDark: isDark,
                      ),
                      _buildNavItem(
                        icon: Icons.account_circle,
                        label: 'Profile',
                        isSelected: false,
                        onTap: () {
                          // TODO: Navigate to profile
                        },
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        // Center FAB
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: Transform.translate(
            offset: const Offset(0, -32),
            child: Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () {
                      // TODO: Navigate to donate screen
                    },
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE83030),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFE83030).withOpacity(0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF211111)
                              : const Color(0xFFF8F6F6),
                          width: 4,
                        ),
                      ),
                      child: const Icon(
                        Icons.add,
                        size: 28,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Donate',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 24,
            color: isSelected
                ? const Color(0xFFE83030)
                : Colors.grey.shade400,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: isSelected
                  ? const Color(0xFFE83030)
                  : Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }
}
