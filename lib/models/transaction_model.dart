import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String transactionId;
  final String userId;
  final String scentId;
  final String scentName;
  final String locationName;
  final int numberOfPuffs;
  final double pricePerPuff;
  final double totalAmount;
  final DateTime timestamp;
  final String paymentStatus; // "pending", "completed", "failed"
  final String? paymentId; // PayHere payment ID
  final String? orderId; // Order ID for payment tracking
  final int slotNumber; // Slot number from scent (1, 2, or 3)

  TransactionModel({
    required this.transactionId,
    required this.userId,
    required this.scentId,
    required this.scentName,
    required this.locationName,
    required this.numberOfPuffs,
    required this.pricePerPuff,
    required this.totalAmount,
    required this.timestamp,
    required this.paymentStatus,
    this.paymentId,
    this.orderId,
    required this.slotNumber,
  });

  // Convert TransactionModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'transactionId': transactionId,
      'userId': userId,
      'scentId': scentId,
      'scentName': scentName,
      'locationName': locationName,
      'numberOfPuffs': numberOfPuffs,
      'pricePerPuff': pricePerPuff,
      'totalAmount': totalAmount,
      'timestamp': Timestamp.fromDate(timestamp),
      'paymentStatus': paymentStatus,
      'paymentId': paymentId,
      'orderId': orderId,
      'slotNumber': slotNumber,
    };
  }

  // Create TransactionModel from Firestore document
  factory TransactionModel.fromMap(Map<String, dynamic> map, String documentId) {
    return TransactionModel(
      transactionId: documentId,
      userId: map['userId'] ?? '',
      scentId: map['scentId'] ?? '',
      scentName: map['scentName'] ?? '',
      locationName: map['locationName'] ?? '',
      numberOfPuffs: map['numberOfPuffs'] ?? 0,
      pricePerPuff: (map['pricePerPuff'] ?? 0).toDouble(),
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      paymentStatus: map['paymentStatus'] ?? 'pending',
      paymentId: map['paymentId'],
      orderId: map['orderId'],
      slotNumber: map['slotNumber'] ?? 1,
    );
  }

  // Create TransactionModel from Firestore DocumentSnapshot
  factory TransactionModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return TransactionModel.fromMap(data, snapshot.id);
  }

  // CopyWith method for updating properties
  TransactionModel copyWith({
    String? transactionId,
    String? userId,
    String? scentId,
    String? scentName,
    String? locationName,
    int? numberOfPuffs,
    double? pricePerPuff,
    double? totalAmount,
    DateTime? timestamp,
    String? paymentStatus,
    String? paymentId,
    String? orderId,
    int? slotNumber,
  }) {
    return TransactionModel(
      transactionId: transactionId ?? this.transactionId,
      userId: userId ?? this.userId,
      scentId: scentId ?? this.scentId,
      scentName: scentName ?? this.scentName,
      locationName: locationName ?? this.locationName,
      numberOfPuffs: numberOfPuffs ?? this.numberOfPuffs,
      pricePerPuff: pricePerPuff ?? this.pricePerPuff,
      totalAmount: totalAmount ?? this.totalAmount,
      timestamp: timestamp ?? this.timestamp,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentId: paymentId ?? this.paymentId,
      orderId: orderId ?? this.orderId,
      slotNumber: slotNumber ?? this.slotNumber,
    );
  }
}
