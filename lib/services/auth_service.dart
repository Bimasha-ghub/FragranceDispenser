import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  static const String _userIdKey = 'logged_in_user_id';
  static const String _userRoleKey = 'logged_in_user_role';

  /// Hash password using SHA-256
  String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Verify password against stored hash
  bool verifyPassword(String password, String storedHash) {
    final inputHash = hashPassword(password);
    return inputHash == storedHash;
  }

  /// Register a new user
  Future<UserModel?> registerUser({
    required String userName,
    required String email,
    required String password,
    String role = 'user',
  }) async {
    try {
      print('🔵 AuthService: Registering new user: $email');
      
      // Check if email already exists
      final existingUser = await _firestore
          .collection('users')
          .where('email', isEqualTo: email.toLowerCase().trim())
          .limit(1)
          .get();
      
      if (existingUser.docs.isNotEmpty) {
        print('❌ AuthService: Email already registered');
        throw Exception('Email already registered');
      }
      
      // Hash password
      final passwordHash = hashPassword(password);
      
      // Create user
      final newUser = UserModel(
        userId: '',
        userName: userName.trim(),
        email: email.toLowerCase().trim(),
        passwordHash: passwordHash,
        role: role,
        totalSpent: 0.0,
        transactionHistory: [],
        createdAt: DateTime.now(),
      );
      
      final docRef = await _firestore.collection('users').add(newUser.toMap());
      final doc = await docRef.get();
      
      print('✅ AuthService: User registered successfully: ${docRef.id}');
      
      final user = UserModel.fromSnapshot(doc);
      
      // Save session
      await _saveSession(user.userId, user.role);
      
      return user;
    } catch (e) {
      print('❌ AuthService: Registration failed: $e');
      rethrow;
    }
  }

  /// Login user with email and password
  Future<UserModel?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      print('🔵 AuthService: Logging in user: $email');
      
      // Find user by email
      final snapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email.toLowerCase().trim())
          .limit(1)
          .get();
      
      if (snapshot.docs.isEmpty) {
        print('❌ AuthService: User not found');
        throw Exception('Invalid email or password');
      }
      
      final user = UserModel.fromSnapshot(snapshot.docs.first);
      
      // Verify password
      if (!verifyPassword(password, user.passwordHash)) {
        print('❌ AuthService: Invalid password');
        throw Exception('Invalid email or password');
      }
      
      print('✅ AuthService: Login successful: ${user.userId}');
      
      // Save session
      await _saveSession(user.userId, user.role);
      
      return user;
    } catch (e) {
      print('❌ AuthService: Login failed: $e');
      rethrow;
    }
  }

  /// Login admin with email and password
  Future<UserModel?> loginAdmin({
    required String email,
    required String password,
  }) async {
    try {
      print('🔵 AuthService: Logging in admin: $email');
      
      final user = await loginUser(email: email, password: password);
      
      if (user == null || user.role != 'admin') {
        print('❌ AuthService: Not an admin account');
        throw Exception('Not authorized as admin');
      }
      
      print('✅ AuthService: Admin login successful');
      return user;
    } catch (e) {
      print('❌ AuthService: Admin login failed: $e');
      rethrow;
    }
  }

  /// Create default admin account if none exists
  Future<void> ensureAdminExists() async {
    try {
      final adminSnapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'admin')
          .limit(1)
          .get();
      
      if (adminSnapshot.docs.isEmpty) {
        print('🔵 AuthService: Creating default admin account');
        
        await registerUser(
          userName: 'Admin',
          email: 'admin@fragrance.com',
          password: 'admin123',
          role: 'admin',
        );
        
        // Clear session so admin needs to login
        await logout();
        
        print('✅ AuthService: Default admin created (admin@fragrance.com / admin123)');
      }
    } catch (e) {
      print('⚠️ AuthService: Error ensuring admin exists: $e');
    }
  }

  /// Get currently logged in user
  Future<UserModel?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString(_userIdKey);
      
      if (userId == null || userId.isEmpty) {
        return null;
      }
      
      final doc = await _firestore.collection('users').doc(userId).get();
      
      if (!doc.exists) {
        await logout();
        return null;
      }
      
      return UserModel.fromSnapshot(doc);
    } catch (e) {
      print('❌ AuthService: Error getting current user: $e');
      return null;
    }
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey) != null;
  }

  /// Check if logged in user is admin
  Future<bool> isAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userRoleKey) == 'admin';
  }

  /// Logout current user
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    await prefs.remove(_userRoleKey);
    print('✅ AuthService: User logged out');
  }

  /// Save session to shared preferences
  Future<void> _saveSession(String userId, String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, userId);
    await prefs.setString(_userRoleKey, role);
  }

  /// Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromSnapshot(doc);
      }
      return null;
    } catch (e) {
      print('❌ AuthService: Error getting user: $e');
      return null;
    }
  }

  /// Update user password
  Future<bool> updatePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists) {
        throw Exception('User not found');
      }
      
      final user = UserModel.fromSnapshot(doc);
      
      // Verify current password
      if (!verifyPassword(currentPassword, user.passwordHash)) {
        throw Exception('Current password is incorrect');
      }
      
      // Update password
      final newHash = hashPassword(newPassword);
      await _firestore.collection('users').doc(userId).update({
        'passwordHash': newHash,
      });
      
      print('✅ AuthService: Password updated successfully');
      return true;
    } catch (e) {
      print('❌ AuthService: Error updating password: $e');
      rethrow;
    }
  }
}
