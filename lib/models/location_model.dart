import 'package:cloud_firestore/cloud_firestore.dart';

class LocationModel {
  final String locationId;
  final String locationName;
  final String address;
  final String qrCodeData;
  final DateTime createdAt;

  LocationModel({
    required this.locationId,
    required this.locationName,
    required this.address,
    required this.qrCodeData,
    required this.createdAt,
  });

  // Convert LocationModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'locationId': locationId,
      'locationName': locationName,
      'address': address,
      'qrCodeData': qrCodeData,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create LocationModel from Firestore document
  factory LocationModel.fromMap(Map<String, dynamic> map, String documentId) {
    return LocationModel(
      locationId: documentId,
      locationName: map['locationName'] ?? '',
      address: map['address'] ?? '',
      qrCodeData: map['qrCodeData'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Create LocationModel from Firestore DocumentSnapshot
  factory LocationModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return LocationModel.fromMap(data, snapshot.id);
  }

  // CopyWith method for updating properties
  LocationModel copyWith({
    String? locationId,
    String? locationName,
    String? address,
    String? qrCodeData,
    DateTime? createdAt,
  }) {
    return LocationModel(
      locationId: locationId ?? this.locationId,
      locationName: locationName ?? this.locationName,
      address: address ?? this.address,
      qrCodeData: qrCodeData ?? this.qrCodeData,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
