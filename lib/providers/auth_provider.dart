import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  String? get errorMessage => _errorMessage;

  /// Initialize auth state - call on app start
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    _isLoading = true;
    notifyListeners();

    try {
      print('🔵 AuthProvider: Initializing...');
      
      // Ensure default admin exists
      await _authService.ensureAdminExists();
      
      // Check for existing session
      _currentUser = await _authService.getCurrentUser();
      
      if (_currentUser != null) {
        print('✅ AuthProvider: Found logged in user: ${_currentUser!.email}');
      } else {
        print('🔵 AuthProvider: No user logged in');
      }
      
      _isInitialized = true;
    } catch (e) {
      print('❌ AuthProvider: Initialization error: $e');
      _errorMessage = 'Failed to initialize: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Register new user
  Future<bool> register({
    required String userName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      print('🔵 AuthProvider: Registering user: $email');
      
      _currentUser = await _authService.registerUser(
        userName: userName,
        email: email,
        password: password,
        role: 'user',
      );
      
      print('✅ AuthProvider: Registration successful');
      return true;
    } catch (e) {
      print('❌ AuthProvider: Registration failed: $e');
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Login user
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      print('🔵 AuthProvider: Logging in user: $email');
      
      _currentUser = await _authService.loginUser(
        email: email,
        password: password,
      );
      
      print('✅ AuthProvider: Login successful');
      return true;
    } catch (e) {
      print('❌ AuthProvider: Login failed: $e');
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Login admin
  Future<bool> loginAdmin({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      print('🔵 AuthProvider: Logging in admin: $email');
      
      _currentUser = await _authService.loginAdmin(
        email: email,
        password: password,
      );
      
      print('✅ AuthProvider: Admin login successful');
      return true;
    } catch (e) {
      print('❌ AuthProvider: Admin login failed: $e');
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Logout current user
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.logout();
      _currentUser = null;
      print('✅ AuthProvider: Logged out');
    } catch (e) {
      print('❌ AuthProvider: Logout error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh current user data
  Future<void> refreshUser() async {
    if (_currentUser == null) return;
    
    try {
      _currentUser = await _authService.getUserById(_currentUser!.userId);
      notifyListeners();
    } catch (e) {
      print('❌ AuthProvider: Error refreshing user: $e');
    }
  }

  /// Update password
  Future<bool> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_currentUser == null) {
      _errorMessage = 'No user logged in';
      notifyListeners();
      return false;
    }
    
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.updatePassword(
        userId: _currentUser!.userId,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      
      print('✅ AuthProvider: Password updated');
      return true;
    } catch (e) {
      print('❌ AuthProvider: Password update failed: $e');
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
