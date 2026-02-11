import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

// Firebase-based persistent storage with Email/Password and Google Auth
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Collection references
  static const String _usersCollection = 'users';
  static const String _requestsCollection = 'requests';
  static const String _messagesCollection = 'messages';
  static const String _donationDrivesCollection = 'donation_drives';
  static const String _registrationsCollection = 'drive_registrations';

  // Hash password using SHA-256 (Firebase also handles this)
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  // Register new user with Email/Password
  Future<int> registerUser({
    required String fullName,
    required String email,
    required String phone,
    required String bloodType,
    required bool isPotentialDonor,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final userId = userCredential.user!.uid;

      final userData = {
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'blood_type': bloodType,
        'is_potential_donor': isPotentialDonor,
        'auth_provider': 'email',
        'created_at': FieldValue.serverTimestamp(),
        'points': 0,
        'lives_saved': 0,
        'availability_status': 'ready',
      };

      await _firestore
          .collection(_usersCollection)
          .doc(userId)
          .set(userData);

      return userId.hashCode;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw Exception('Email already registered');
      } else if (e.code == 'weak-password') {
        throw Exception('Password should be at least 6 characters');
      }
      throw Exception('Registration failed: ${e.message}');
    }
  }

  // Login user with Email/Password
  Future<Map<String, dynamic>?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final userId = userCredential.user!.uid;

      final userDoc = await _firestore
          .collection(_usersCollection)
          .doc(userId)
          .get();

      if (!userDoc.exists) {
        return await _createUserDocumentForEmailAuth(userId, email);
      }

      final userData = userDoc.data()!;
      userData['id'] = userId.hashCode;
      userData['uid'] = userId;

      return userData;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'wrong-password') {
        return null;
      }
      throw Exception('Login failed: ${e.message}');
    }
  }

  // Sign in with Google
  Future<Map<String, dynamic>?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) return null;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final userId = userCredential.user!.uid;
      final email = userCredential.user!.email;
      final fullName = userCredential.user!.displayName ?? 'User';
      final phoneNumber = userCredential.user!.phoneNumber ?? '';

      final userDoc = await _firestore
          .collection(_usersCollection)
          .doc(userId)
          .get();

      Map<String, dynamic> userData;

      if (!userDoc.exists) {
        userData = {
          'full_name': fullName,
          'email': email,
          'phone': phoneNumber,
          'blood_type': 'O+',
          'is_potential_donor': true,
          'auth_provider': 'google',
          'created_at': FieldValue.serverTimestamp(),
          'points': 0,
          'lives_saved': 0,
          'availability_status': 'ready',
        };

        await _firestore
            .collection(_usersCollection)
            .doc(userId)
            .set(userData);

        userData['id'] = userId.hashCode;
        userData['uid'] = userId;
      } else {
        userData = userDoc.data()!;
        userData['id'] = userId.hashCode;
        userData['uid'] = userId;
      }

      return userData;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>> _createUserDocumentForEmailAuth(
      String userId, String email) async {
    final userData = {
      'full_name': email.split('@')[0],
      'email': email,
      'phone': '',
      'blood_type': 'O+',
      'is_potential_donor': true,
      'auth_provider': 'email',
      'created_at': FieldValue.serverTimestamp(),
      'points': 0,
      'lives_saved': 0,
      'availability_status': 'ready',
    };

    await _firestore
        .collection(_usersCollection)
        .doc(userId)
        .set(userData);

    userData['id'] = userId.hashCode;
    userData['uid'] = userId;

    return userData;
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final userDoc = await _firestore
        .collection(_usersCollection)
        .doc(user.uid)
        .get();

    if (!userDoc.exists) return null;

    final userData = userDoc.data()!;
    userData['id'] = user.uid.hashCode;
    userData['uid'] = user.uid;

    return userData;
  }

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final querySnapshot = await _firestore
        .collection(_usersCollection)
        .where('email', isEqualTo: email)
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) return null;

    final doc = querySnapshot.docs.first;
    final userData = doc.data();
    userData['id'] = doc.id.hashCode;
    userData['uid'] = doc.id;

    return userData;
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    final querySnapshot = await _firestore
        .collection(_usersCollection)
        .limit(100)
        .get();

    for (var doc in querySnapshot.docs) {
      if (doc.id.hashCode == id) {
        final userData = doc.data();
        userData['id'] = id;
        userData['uid'] = doc.id;
        return userData;
      }
    }
    return null;
  }

  Future<int> updateUser({
    required int id,
    String? fullName,
    String? phone,
    String? bloodType,
    bool? isPotentialDonor,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return 0;

    final updateData = <String, dynamic>{};

    if (fullName != null) updateData['full_name'] = fullName;
    if (phone != null) updateData['phone'] = phone;
    if (bloodType != null) updateData['blood_type'] = bloodType;
    if (isPotentialDonor != null) {
      updateData['is_potential_donor'] = isPotentialDonor ? 1 : 0;
    }

    await _firestore
        .collection(_usersCollection)
        .doc(user.uid)
        .update(updateData);

    return 1;
  }

  Future<void> updateUserStats({
    required int userId,
    required int pointsToAdd,
    required int livesSavedToAdd,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection(_usersCollection)
        .doc(user.uid)
        .update({
      'points': FieldValue.increment(pointsToAdd),
      'lives_saved': FieldValue.increment(livesSavedToAdd),
    });
  }

  Future<void> updateAvailabilityStatus({
    required int userId,
    required String status,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection(_usersCollection)
        .doc(user.uid)
        .update({'availability_status': status});
  }

  Future<String> addBloodRequest({
    required String bloodType,
    required String hospitalName,
    required String location,
    required String urgency,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }

    final docRef = await _firestore.collection(_requestsCollection).add({
      'blood_type': bloodType,
      'hospital_name': hospitalName,
      'location': location,
      'urgency': urgency,
      'created_at': FieldValue.serverTimestamp(),
      'status': 'active',
      'user_id': user.uid,
      'user_email': user.email,
    });

    // Return the actual Firestore document ID (string) for use in messaging
    return docRef.id;
  }

  Future<List<Map<String, dynamic>>> getActiveRequests() async {
    final querySnapshot = await _firestore
        .collection(_requestsCollection)
        .where('status', isEqualTo: 'active')
        .orderBy('created_at', descending: true)
        .limit(50)
        .get();

    return querySnapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id; // Use actual Firestore document ID, not hash code
      return data;
    }).toList();
  }

  // Stream active blood requests in real-time (no orderBy to avoid index requirement)
  Stream<QuerySnapshot> getActiveRequestsStream() {
    return _firestore
        .collection(_requestsCollection)
        .where('status', isEqualTo: 'active')
        .limit(1)
        .snapshots();
  }

  // Delete all blood requests (for testing)
  Future<void> deleteAllRequests() async {
    final querySnapshot = await _firestore
        .collection(_requestsCollection)
        .get();

    final batch = _firestore.batch();
    for (var doc in querySnapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // Stream for specific request updates (for requester to track responders)
  Stream<DocumentSnapshot> getRequestStream(String requestId) {
    return _firestore
        .collection(_requestsCollection)
        .doc(requestId)
        .snapshots();
  }

  // Update request status when donor responds
  Future<void> updateRequestStatus({
    required String requestId,
    required String status,
    String? responderId,
    String? responderName,
    String? responderEmail,
    String? responderBloodType,
  }) async {
    final updateData = <String, dynamic>{
      'status': status,
      'updated_at': FieldValue.serverTimestamp(),
    };

    if (responderId != null) updateData['responder_id'] = responderId;
    if (responderName != null) updateData['responder_name'] = responderName;
    if (responderEmail != null) updateData['responder_email'] = responderEmail;
    if (responderBloodType != null) updateData['responder_blood_type'] = responderBloodType;

    await _firestore
        .collection(_requestsCollection)
        .doc(requestId)
        .update(updateData);
  }

  // Send message in chat
  Future<void> sendMessage({
    required String requestId,
    required String senderId,
    required String senderName,
    required String message,
    required bool isRequester,
  }) async {
    await _firestore
        .collection(_requestsCollection)
        .doc(requestId)
        .collection(_messagesCollection)
        .add({
      'sender_id': senderId,
      'sender_name': senderName,
      'message': message,
      'is_requester': isRequester,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Stream messages for a request
  Stream<QuerySnapshot> getMessagesStream(String requestId) {
    return _firestore
        .collection(_requestsCollection)
        .doc(requestId)
        .collection(_messagesCollection)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // Mark messages as read (optional enhancement)
  Future<void> markMessagesAsRead({
    required String requestId,
    required String userId,
  }) async {
    // Implementation for read receipts can be added later
  }

  Future<void> logout() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }

  bool get isUserLoggedIn => _auth.currentUser != null;

  String? get currentAuthProvider {
    final user = _auth.currentUser;
    if (user == null) return null;

    for (final provider in user.providerData) {
      if (provider.providerId == 'password') {
        return 'email';
      } else if (provider.providerId == 'google.com') {
        return 'google';
      }
    }
    return null;
  }

  // ============ DONATION DRIVES METHODS ============

  // Get all donation drives stream
  Stream<QuerySnapshot> getDonationDrivesStream() {
    return _firestore
        .collection(_donationDrivesCollection)
        .where('status', whereIn: ['upcoming', 'ongoing'])
        .snapshots();
  }

  // Get all donation drives (one-time fetch)
  Future<List<Map<String, dynamic>>> getDonationDrives() async {
    final querySnapshot = await _firestore
        .collection(_donationDrivesCollection)
        .where('status', whereIn: ['upcoming', 'ongoing'])
        .orderBy('date', descending: true)
        .limit(50)
        .get();

    return querySnapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  // Get donation drives by blood type
  Stream<QuerySnapshot> getDonationDrivesByBloodType(String bloodType) {
    return _firestore
        .collection(_donationDrivesCollection)
        .where('status', whereIn: ['upcoming', 'ongoing'])
        .where('blood_type_needed', isEqualTo: bloodType)
        .snapshots();
  }

  // Search donation drives by location or hospital name
  Future<List<Map<String, dynamic>>> searchDonationDrives(String query) async {
    final queryLower = query.toLowerCase();

    // Get all drives and filter client-side (Firestore doesn't support case-insensitive search well)
    final querySnapshot = await _firestore
        .collection(_donationDrivesCollection)
        .where('status', whereIn: ['upcoming', 'ongoing'])
        .limit(50)
        .get();

    return querySnapshot.docs
        .where((doc) {
          final data = doc.data();
          final hospitalName = (data['hospital_name'] ?? '').toString().toLowerCase();
          final location = (data['location'] ?? '').toString().toLowerCase();
          final title = (data['title'] ?? '').toString().toLowerCase();
          return hospitalName.contains(queryLower) ||
              location.contains(queryLower) ||
              title.contains(queryLower);
        })
        .map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return data;
        })
        .toList();
  }

  // Register for a donation drive
  Future<void> registerForDonationDrive({
    required String driveId,
    required String userId,
    required String userName,
    required String userEmail,
    required String userBloodType,
    required String userPhone,
  }) async {
    // Check if already registered
    final existingRegistration = await _firestore
        .collection(_donationDrivesCollection)
        .doc(driveId)
        .collection(_registrationsCollection)
        .where('user_id', isEqualTo: userId)
        .limit(1)
        .get();

    if (existingRegistration.docs.isNotEmpty) {
      throw Exception('Already registered for this drive');
    }

    // Add registration
    await _firestore
        .collection(_donationDrivesCollection)
        .doc(driveId)
        .collection(_registrationsCollection)
        .add({
      'user_id': userId,
      'user_name': userName,
      'user_email': userEmail,
      'user_blood_type': userBloodType,
      'user_phone': userPhone,
      'registered_at': FieldValue.serverTimestamp(),
      'status': 'registered',
    });

    // Increment registered donors count
    await _firestore
        .collection(_donationDrivesCollection)
        .doc(driveId)
        .update({
      'registered_donors': FieldValue.increment(1),
    });
  }

  // Check if user is registered for a drive
  Future<bool> isUserRegisteredForDrive(String driveId, String userId) async {
    final querySnapshot = await _firestore
        .collection(_donationDrivesCollection)
        .doc(driveId)
        .collection(_registrationsCollection)
        .where('user_id', isEqualTo: userId)
        .limit(1)
        .get();

    return querySnapshot.docs.isNotEmpty;
  }

  // Get user's registered drives
  Future<List<Map<String, dynamic>>> getUserRegisteredDrives(String userId) async {
    // Get all drives and check user registrations
    final querySnapshot = await _firestore
        .collection(_donationDrivesCollection)
        .where('status', whereIn: ['upcoming', 'ongoing'])
        .limit(50)
        .get();

    List<Map<String, dynamic>> registeredDrives = [];

    for (var doc in querySnapshot.docs) {
      final registrationSnapshot = await _firestore
          .collection(_donationDrivesCollection)
          .doc(doc.id)
          .collection(_registrationsCollection)
          .where('user_id', isEqualTo: userId)
          .limit(1)
          .get();

      if (registrationSnapshot.docs.isNotEmpty) {
        final data = doc.data();
        data['id'] = doc.id;
        data['registration'] = registrationSnapshot.docs.first.data();
        registeredDrives.add(data);
      }
    }

    return registeredDrives;
  }

  // Cancel registration for a drive
  Future<void> cancelDriveRegistration({
    required String driveId,
    required String userId,
  }) async {
    // Find and delete the registration
    final querySnapshot = await _firestore
        .collection(_donationDrivesCollection)
        .doc(driveId)
        .collection(_registrationsCollection)
        .where('user_id', isEqualTo: userId)
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) {
      throw Exception('Registration not found');
    }

    await querySnapshot.docs.first.reference.delete();

    // Decrement registered donors count
    await _firestore
        .collection(_donationDrivesCollection)
        .doc(driveId)
        .update({
      'registered_donors': FieldValue.increment(-1),
    });
  }

  // Create a new donation drive (for admin use)
  Future<String> createDonationDrive({
    required String title,
    required String hospitalName,
    required String location,
    required String date,
    required String startTime,
    required String endTime,
    required double distance,
    bool isUrgent = false,
    String? imageUrl,
    String? mapImageUrl,
    int? targetDonors,
    String description = '',
    String status = 'upcoming',
    String? bloodTypeNeeded,
    required String contactPhone,
    required String contactEmail,
  }) async {
    final docRef = await _firestore.collection(_donationDrivesCollection).add({
      'title': title,
      'hospital_name': hospitalName,
      'location': location,
      'date': date,
      'start_time': startTime,
      'end_time': endTime,
      'distance': distance,
      'is_urgent': isUrgent,
      'image_url': imageUrl,
      'map_image_url': mapImageUrl,
      'registered_donors': 0,
      'target_donors': targetDonors,
      'description': description,
      'status': status,
      'blood_type_needed': bloodTypeNeeded,
      'contact_phone': contactPhone,
      'contact_email': contactEmail,
      'created_at': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }

  // Update donation drive status
  Future<void> updateDonationDriveStatus({
    required String driveId,
    required String status,
  }) async {
    await _firestore
        .collection(_donationDrivesCollection)
        .doc(driveId)
        .update({'status': status});
  }
}
