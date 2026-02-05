import 'package:cloud_firestore/cloud_firestore.dart';

class ScentModel {
  final String scentId;
  final String name;
  final String brand;
  final String photoUrl;
  final bool availability;
  final double pricePerPuff;
  final String locationId;
  final int slotNumber; // 1, 2, or 3
  final DateTime createdAt;

  ScentModel({
    required this.scentId,
    required this.name,
    required this.brand,
    required this.photoUrl,
    required this.availability,
    required this.pricePerPuff,
    required this.locationId,
    required this.slotNumber,
    required this.createdAt,
  });

  // Convert ScentModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'scentId': scentId,
      'name': name,
      'brand': brand,
      'photoUrl': photoUrl,
      'availability': availability,
      'pricePerPuff': pricePerPuff,
      'locationId': locationId,
      'slotNumber': slotNumber,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create ScentModel from Firestore document
  factory ScentModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ScentModel(
      scentId: documentId,
      name: map['name'] ?? '',
      brand: map['brand'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      availability: map['availability'] ?? false,
      pricePerPuff: (map['pricePerPuff'] ?? 0).toDouble(),
      locationId: map['locationId'] ?? '',
      slotNumber: map['slotNumber'] ?? 1,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Create ScentModel from Firestore DocumentSnapshot
  factory ScentModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return ScentModel.fromMap(data, snapshot.id);
  }

  // CopyWith method for updating properties
  ScentModel copyWith({
    String? scentId,
    String? name,
    String? brand,
    String? photoUrl,
    bool? availability,
    double? pricePerPuff,
    String? locationId,
    int? slotNumber,
    DateTime? createdAt,
  }) {
    return ScentModel(
      scentId: scentId ?? this.scentId,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      photoUrl: photoUrl ?? this.photoUrl,
      availability: availability ?? this.availability,
      pricePerPuff: pricePerPuff ?? this.pricePerPuff,
      locationId: locationId ?? this.locationId,
      slotNumber: slotNumber ?? this.slotNumber,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
