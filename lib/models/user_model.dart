import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String userId;
  final String userName;
  final String email;
  final String passwordHash;
  final String role; // 'admin' or 'user'
  final double totalSpent;
  final List<String> transactionHistory;
  final DateTime createdAt;

  UserModel({
    required this.userId,
    required this.userName,
    required this.email,
    required this.passwordHash,
    required this.role,
    required this.totalSpent,
    required this.transactionHistory,
    required this.createdAt,
  });

  // Convert UserModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'email': email,
      'passwordHash': passwordHash,
      'role': role,
      'totalSpent': totalSpent,
      'transactionHistory': transactionHistory,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create UserModel from Firestore document
  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserModel(
      userId: documentId,
      userName: map['userName'] ?? '',
      email: map['email'] ?? '',
      passwordHash: map['passwordHash'] ?? '',
      role: map['role'] ?? 'user',
      totalSpent: (map['totalSpent'] ?? 0).toDouble(),
      transactionHistory: List<String>.from(map['transactionHistory'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Create UserModel from Firestore DocumentSnapshot
  factory UserModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return UserModel.fromMap(data, snapshot.id);
  }

  bool get isAdmin => role == 'admin';

  // CopyWith method for updating properties
  UserModel copyWith({
    String? userId,
    String? userName,
    String? email,
    String? passwordHash,
    String? role,
    double? totalSpent,
    List<String>? transactionHistory,
    DateTime? createdAt,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      role: role ?? this.role,
      totalSpent: totalSpent ?? this.totalSpent,
      transactionHistory: transactionHistory ?? this.transactionHistory,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
