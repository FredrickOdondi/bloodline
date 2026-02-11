import 'package:cloud_firestore/cloud_firestore.dart';

class DonationDrive {
  final String id;
  final String title;
  final String hospitalName;
  final String location;
  final String date;
  final String startTime;
  final String endTime;
  final double distance;
  final bool isUrgent;
  final String? imageUrl;
  final String? mapImageUrl;
  final int? registeredDonors;
  final int? targetDonors;
  final String description;
  final String status; // upcoming, ongoing, completed
  final String? bloodTypeNeeded;
  final String contactPhone;
  final String contactEmail;
  final DateTime createdAt;

  DonationDrive({
    required this.id,
    required this.title,
    required this.hospitalName,
    required this.location,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.distance,
    this.isUrgent = false,
    this.imageUrl,
    this.mapImageUrl,
    this.registeredDonors,
    this.targetDonors,
    this.description = '',
    this.status = 'upcoming',
    this.bloodTypeNeeded,
    required this.contactPhone,
    required this.contactEmail,
    required this.createdAt,
  });

  factory DonationDrive.fromJson(Map<String, dynamic> json, String docId) {
    return DonationDrive(
      id: docId,
      title: json['title'] ?? '',
      hospitalName: json['hospital_name'] ?? '',
      location: json['location'] ?? '',
      date: json['date'] ?? '',
      startTime: json['start_time'] ?? '',
      endTime: json['end_time'] ?? '',
      distance: (json['distance'] ?? 0.0).toDouble(),
      isUrgent: json['is_urgent'] ?? false,
      imageUrl: json['image_url'],
      mapImageUrl: json['map_image_url'],
      registeredDonors: json['registered_donors'],
      targetDonors: json['target_donors'],
      description: json['description'] ?? '',
      status: json['status'] ?? 'upcoming',
      bloodTypeNeeded: json['blood_type_needed'],
      contactPhone: json['contact_phone'] ?? '',
      contactEmail: json['contact_email'] ?? '',
      createdAt: (json['created_at'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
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
      'registered_donors': registeredDonors,
      'target_donors': targetDonors,
      'description': description,
      'status': status,
      'blood_type_needed': bloodTypeNeeded,
      'contact_phone': contactPhone,
      'contact_email': contactEmail,
      'created_at': FieldValue.serverTimestamp(),
    };
  }

  DonationDrive copyWith({
    String? id,
    String? title,
    String? hospitalName,
    String? location,
    String? date,
    String? startTime,
    String? endTime,
    double? distance,
    bool? isUrgent,
    String? imageUrl,
    String? mapImageUrl,
    int? registeredDonors,
    int? targetDonors,
    String? description,
    String? status,
    String? bloodTypeNeeded,
    String? contactPhone,
    String? contactEmail,
    DateTime? createdAt,
  }) {
    return DonationDrive(
      id: id ?? this.id,
      title: title ?? this.title,
      hospitalName: hospitalName ?? this.hospitalName,
      location: location ?? this.location,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      distance: distance ?? this.distance,
      isUrgent: isUrgent ?? this.isUrgent,
      imageUrl: imageUrl ?? this.imageUrl,
      mapImageUrl: mapImageUrl ?? this.mapImageUrl,
      registeredDonors: registeredDonors ?? this.registeredDonors,
      targetDonors: targetDonors ?? this.targetDonors,
      description: description ?? this.description,
      status: status ?? this.status,
      bloodTypeNeeded: bloodTypeNeeded ?? this.bloodTypeNeeded,
      contactPhone: contactPhone ?? this.contactPhone,
      contactEmail: contactEmail ?? this.contactEmail,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
