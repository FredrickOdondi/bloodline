import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

class RegistrationConfirmationScreen extends StatefulWidget {
  final Map<String, dynamic> registrationData;
  final Map<String, dynamic> driveData;

  const RegistrationConfirmationScreen({
    super.key,
    required this.registrationData,
    required this.driveData,
  });

  @override
  State<RegistrationConfirmationScreen> createState() =>
      _RegistrationConfirmationScreenState();
}

class _RegistrationConfirmationScreenState
    extends State<RegistrationConfirmationScreen> {
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _addToCalendar() async {
    try {
      // Create calendar event using Google Calendar URL
      final DateTime eventDate = DateTime.parse(widget.driveData['date'] ?? '');
      final startTime = _parseTime(widget.driveData['start_time'] ?? '');
      final endTime = _parseTime(widget.driveData['end_time'] ?? '');

      final startDateTime = DateTime(
        eventDate.year,
        eventDate.month,
        eventDate.day,
        startTime.hour,
        startTime.minute,
      );

      final endDateTime = DateTime(
        eventDate.year,
        eventDate.month,
        eventDate.day,
        endTime.hour,
        endTime.minute,
      );

      // Format dates for Google Calendar URL
      final formatDate = DateTime(startDateTime.year, startDateTime.month, startDateTime.day,
          startDateTime.hour, startDateTime.minute);
      final formatEndDate = DateTime(endDateTime.year, endDateTime.month, endDateTime.day,
          endDateTime.hour, endDateTime.minute);

      final startDateStr = DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(formatDate);
      final endDateStr = DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(formatEndDate);

      final title = 'Blood Donation: ${widget.driveData['hospital_name']}';
      final description = (widget.driveData['description'] ??
          'Blood donation drive at ${widget.driveData['hospital_name']}. '
          'Your donation can save up to 3 lives!')
          .replaceAll('\n', ' ');
      final location = widget.driveData['location'] ?? '';

      final calendarUrl = 'https://www.google.com/calendar/render?action=TEMPLATE'
          '&text=${Uri.encodeComponent(title)}'
          '&dates=${startDateStr.replaceAll(':', '').replaceAll('-', '')}Z/${endDateStr.replaceAll(':', '').replaceAll('-', '')}Z'
          '&details=${Uri.encodeComponent(description)}'
          '&location=${Uri.encodeComponent(location)}';

      await launchUrl(
        Uri.parse(calendarUrl),
        mode: LaunchMode.externalApplication,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Opening Google Calendar...'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open calendar: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  DateTime _parseTime(String timeString) {
    final hasFormat = timeString.contains('AM') || timeString.contains('PM');
    final parts = timeString.replaceAll('AM', '').replaceAll('PM', '').trim().split(':');

    int hour = int.parse(parts[0]);
    final minute = int.parse(parts[1].split(' ')[0]);

    if (hasFormat && timeString.contains('PM') && hour != 12) {
      hour += 12;
    } else if (hasFormat && timeString.contains('AM') && hour == 12) {
      hour = 0;
    }

    return DateTime(2024, 1, 1, hour, minute);
  }

  Future<void> _getDirections() async {
    final location = widget.driveData['location'] ?? '';
    final url = 'https://www.google.com/maps/search/?api=1&query=$location';

    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open maps: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF102213)
          : const Color(0xFFF6F8F6),
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.grey.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        color: isDark ? Colors.white : Colors.grey.shade800,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Confirmation',
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.grey.shade800,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 56),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Success Icon and Message
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.2,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: const Color(0xFF13EC37).withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_circle,
                                color: Color(0xFF13EC37),
                                size: 40,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Thank You!',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32),
                              child: Text(
                                'Your registration is confirmed.\nYou\'re helping save a life today.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Event Detail Card
                    Container(
                      margin: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? Colors.grey.shade800
                              : Colors.grey.shade200,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Map Preview
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(12),
                            ),
                            child: SizedBox(
                              width: double.infinity,
                              height: 160,
                              child: Stack(
                                children: [
                                  Image.network(
                                    widget.driveData['map_image_url'] ?? '',
                                    width: double.infinity,
                                    height: 160,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: Colors.grey.shade300,
                                        child: Center(
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.location_on,
                                                size: 48,
                                                color: const Color(0xFFEF4444),
                                              ),
                                              const SizedBox(height: 8),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                                child: Text(
                                                  widget.driveData['location'] ?? 'Location',
                                                  style: const TextStyle(fontSize: 12),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Urgent Badge
                                if (widget.driveData['is_urgent'] == true)
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEF4444).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.water_drop,
                                          size: 14,
                                          color: const Color(0xFFEF4444),
                                        ),
                                        const SizedBox(width: 4),
                                        const Text(
                                          'URGENT REQUIREMENT',
                                          style: TextStyle(
                                            color: Color(0xFFEF4444),
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                // Blood Type
                                const SizedBox(height: 16),
                                Text(
                                  widget.driveData['blood_type_needed'] != null
                                      ? '${widget.driveData['blood_type_needed']} Whole Blood Donation'
                                      : 'Blood Donation Drive',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 24),

                                // Hospital Info
                                _buildInfoRow(
                                  icon: Icons.local_hospital,
                                  title: widget.driveData['hospital_name'] ?? 'Hospital',
                                  subtitle: widget.driveData['location'] ?? 'Location',
                                  isDark: isDark,
                                ),

                                const SizedBox(height: 16),

                                // Date & Time
                                _buildInfoRow(
                                  icon: Icons.calendar_today,
                                  title: _formatDate(widget.driveData['date'] ?? ''),
                                  subtitle: '${widget.driveData['start_time']} - ${widget.driveData['end_time']}',
                                  isDark: isDark,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Action Buttons
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // Add to Calendar
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton.icon(
                              onPressed: _addToCalendar,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF13EC37),
                                foregroundColor: const Color(0xFF1A1A1A),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              icon: const Icon(Icons.event),
                              label: const Text('Add to Calendar'),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Get Directions
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton.icon(
                              onPressed: _getDirections,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isDark
                                    ? const Color(0xFF1E293B)
                                    : Colors.white,
                                foregroundColor:
                                    isDark ? Colors.white : const Color(0xFF1A1A1A),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                side: BorderSide(
                                  color: isDark
                                      ? Colors.grey.shade700
                                      : Colors.grey.shade300,
                                  width: 2,
                                ),
                                elevation: 0,
                              ),
                              icon: const Icon(Icons.directions),
                              label: const Text('Get Directions'),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Back to Dashboard
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context).popUntil(
                                (route) => route.isFirst || route.settings.name == 'DashboardPage',
                              );
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Back to Dashboard',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_forward,
                                  size: 18,
                                  color: Colors.grey.shade600,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Contact Info
                          Text(
                            'Need to reschedule? Please contact the donor coordinator\nat least 4 hours before your slot.',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade400,
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: const Color(0xFFEF4444),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final tomorrow = now.add(const Duration(days: 1));

      if (date.year == tomorrow.year &&
          date.month == tomorrow.month &&
          date.day == tomorrow.day) {
        return 'Tomorrow, ${date.month} ${date.day}';
      }

      return '${date.month} ${date.day}, ${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}
