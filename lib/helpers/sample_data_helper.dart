import 'package:cloud_firestore/cloud_firestore.dart';
import '../database/database_helper.dart';

class SampleDataHelper {
  static final DatabaseHelper _dbHelper = DatabaseHelper();
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> populateSampleDonationDrives() async {
    final batch = _firestore.batch();
    final collection = _firestore.collection('donation_drives');

    final sampleDrives = [
      {
        'title': 'Kenyatta Hospital Annual Drive',
        'hospital_name': 'Kenyatta National Hospital',
        'location': 'Nairobi, Kenya',
        'date': '2025-10-24',
        'start_time': '09:00 AM',
        'end_time': '05:00 PM',
        'distance': 0.8,
        'is_urgent': true,
        'image_url': null,
        'map_image_url': 'https://lh3.googleusercontent.com/aida-public/AB6AXuD6RA2AIPdctwvPkzpBZTTQHmImqQ0KbDHT2NPNH4vpdGLV5Co-6zHqP14Vf-vZM_msoRQpsji5VkBK5lnT7chLJ5_1lKdwnZ3b4FKq7KG8FJBqicgoc5HisAp2akLOjQWfM6slcLsp9AVul_98PCkwQKmAZMjHn_zYzT-vKXRRvfwP76n50WyJgpuGaFOzwNCZJepNY_rv8lOKDvMtQEsWVCuJtIDNlTKVU0SYZeboDJVWc-rkCMKzFInQQahvPoRYJtxpwN8BoUw',
        'registered_donors': 15,
        'target_donors': 50,
        'description': 'Join us for our annual blood donation drive. All blood types needed!',
        'status': 'upcoming',
        'blood_type_needed': null,
        'contact_phone': '+254 720 123 456',
        'contact_email': 'bloodbank@kenyhosp.co.ke',
        'created_at': FieldValue.serverTimestamp(),
      },
      {
        'title': 'City General Emergency Drive',
        'hospital_name': 'City General Hospital',
        'location': 'Nairobi, Kenya',
        'date': '2025-10-25',
        'start_time': '10:00 AM',
        'end_time': '04:00 PM',
        'distance': 2.5,
        'is_urgent': false,
        'image_url': null,
        'map_image_url': 'https://lh3.googleusercontent.com/aida-public/AB6AXuD6RA2AIPdctwvPkzpBZTTQHmImqQ0KbDHT2NPNH4vpdGLV5Co-6zHqP14Vf-vZM_msoRQpsji5VkBK5lnT7chLJ5_1lKdwnZ3b4FKq7KG8FJBqicgoc5HisAp2akLOjQWfM6slcLsp9AVul_98PCkwQKmAZMjHn_zYzT-vKXRRvfwP76n50WyJgpuGaFOzwNCZJepNY_rv8lOKDvMtQEsWVCuJtIDNlTKVU0SYZeboDJVWc-rkCMKzFInQQahvPoRYJtxpwN8BoUw',
        'registered_donors': 8,
        'target_donors': 30,
        'description': 'Emergency blood drive - help us save lives!',
        'status': 'upcoming',
        'blood_type_needed': 'O+',
        'contact_phone': '+254 733 456 789',
        'contact_email': 'donations@citygeneral.co.ke',
        'created_at': FieldValue.serverTimestamp(),
      },
      {
        'title': 'Red Cross Community Fair',
        'hospital_name': 'Kenya Red Cross',
        'location': 'Westlands, Nairobi',
        'date': '2025-10-28',
        'start_time': '08:30 AM',
        'end_time': '06:00 PM',
        'distance': 4.1,
        'is_urgent': false,
        'image_url': null,
        'map_image_url': 'https://lh3.googleusercontent.com/aida-public/AB6AXuD6RA2AIPdctwvPkzpBZTTQHmImqQ0KbDHT2NPNH4vpdGLV5Co-6zHqP14Vf-vZM_msoRQpsji5VkBK5lnT7chLJ5_1lKdwnZ3b4FKq7KG8FJBqicgoc5HisAp2akLOjQWfM6slcLsp9AVul_98PCkwQKmAZMjHn_zYzT-vKXRRvfwP76n50WyJgpuGaFOzwNCZJepNY_rv8lOKDvMtQEsWVCuJtIDNlTKVU0SYZeboDJVWc-rkCMKzFInQQahvPoRYJtxpwN8BoUw',
        'registered_donors': 22,
        'target_donors': 40,
        'description': 'Community blood drive with free health screenings.',
        'status': 'upcoming',
        'blood_type_needed': null,
        'contact_phone': '+254 722 987 654',
        'contact_email': 'info@redcross.or.ke',
        'created_at': FieldValue.serverTimestamp(),
      },
      {
        'title': 'M.P. Shah Hospital Drive',
        'hospital_name': 'M.P. Shah Hospital',
        'location': 'Parklands, Nairobi',
        'date': '2025-11-02',
        'start_time': '08:00 AM',
        'end_time': '05:00 PM',
        'distance': 3.2,
        'is_urgent': true,
        'image_url': null,
        'map_image_url': null,
        'registered_donors': 5,
        'target_donors': 25,
        'description': 'Urgent need for O-negative blood type. Please help!',
        'status': 'upcoming',
        'blood_type_needed': 'O-',
        'contact_phone': '+254 720 111 222',
        'contact_email': 'bloodbank@mpshahhospital.co.ke',
        'created_at': FieldValue.serverTimestamp(),
      },
      {
        'title': 'Nairobi Hospital Weekend Drive',
        'hospital_name': 'The Nairobi Hospital',
        'location': 'Nairobi, Kenya',
        'date': '2025-11-05',
        'start_time': '09:00 AM',
        'end_time': '04:00 PM',
        'distance': 1.5,
        'is_urgent': false,
        'image_url': null,
        'map_image_url': null,
        'registered_donors': 18,
        'target_donors': 60,
        'description': 'Weekend blood donation camp - all are welcome!',
        'status': 'upcoming',
        'blood_type_needed': null,
        'contact_phone': '+254 727 777 000',
        'contact_email': 'donate@nairobihospital.or.ke',
        'created_at': FieldValue.serverTimestamp(),
      },
      {
        'title': 'Aga Khan University Hospital',
        'hospital_name': 'Aga Khan University Hospital',
        'location': 'Westlands, Nairobi',
        'date': '2025-11-10',
        'start_time': '07:30 AM',
        'end_time': '06:00 PM',
        'distance': 3.8,
        'is_urgent': false,
        'image_url': null,
        'map_image_url': null,
        'registered_donors': 30,
        'target_donors': 45,
        'description': 'Join our blood donation camp and save lives.',
        'status': 'upcoming',
        'blood_type_needed': null,
        'contact_phone': '+254 730 000 000',
        'contact_email': 'bloodbank@aku.edu',
        'created_at': FieldValue.serverTimestamp(),
      },
    ];

    for (final drive in sampleDrives) {
      final docRef = collection.doc();
      batch.set(docRef, drive);
    }

    await batch.commit();
    print('Sample donation drives populated successfully!');
  }

  static Future<void> clearAllDonationDrives() async {
    final querySnapshot = await _firestore.collection('donation_drives').get();

    final batch = _firestore.batch();
    for (var doc in querySnapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
    print('All donation drives cleared!');
  }

  static Future<void> addSingleDrive({
    required String title,
    required String hospitalName,
    required String location,
    required String date,
    required String startTime,
    required String endTime,
    required double distance,
    bool isUrgent = false,
    String? mapImageUrl,
    int targetDonors = 30,
    String bloodTypeNeeded = '',
    required String contactPhone,
    required String contactEmail,
  }) async {
    await _dbHelper.createDonationDrive(
      title: title,
      hospitalName: hospitalName,
      location: location,
      date: date,
      startTime: startTime,
      endTime: endTime,
      distance: distance,
      isUrgent: isUrgent,
      mapImageUrl: mapImageUrl,
      targetDonors: targetDonors,
      bloodTypeNeeded: bloodTypeNeeded.isEmpty ? null : bloodTypeNeeded,
      contactPhone: contactPhone,
      contactEmail: contactEmail,
    );
    print('Donation drive added: $title');
  }
}
