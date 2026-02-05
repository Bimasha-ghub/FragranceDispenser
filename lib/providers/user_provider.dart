import 'package:flutter/foundation.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';
import '../services/pdf_service.dart';

class UserProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  final PdfService _pdfService = PdfService();

  // Loading states
  bool _isLoading = false;
  bool _isProcessingPayment = false;
  
  // User data
  UserModel? _currentUser;
  List<TransactionModel> _transactions = [];
  
  // Error handling
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  bool get isProcessingPayment => _isProcessingPayment;
  UserModel? get currentUser => _currentUser;
  List<TransactionModel> get transactions => _transactions;
  String? get errorMessage => _errorMessage;
  double get totalSpent => _currentUser?.totalSpent ?? 0.0;

  // ==================== USER OPERATIONS ====================

  /// Initialize or get user (for demo purposes, using email)
  Future<void> initializeUser(String email, String userName) async {
    print('🟡 UserProvider: initializeUser called with email=$email, userName=$userName');
    
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _firebaseService.getOrCreateUserByEmail(email, userName);
      print('✅ UserProvider: User initialized: ${_currentUser!.userId} (${_currentUser!.userName})');
      print('📊 User totalSpent: \$${_currentUser!.totalSpent}');
      print('📊 User transaction history count: ${_currentUser!.transactionHistory.length}');
      print('📊 Transaction IDs in user history: ${_currentUser!.transactionHistory}');
      
      print('🟡 UserProvider: Fetching initial transactions...');
      await fetchTransactions();
      
      print('📊 Final state: ${_transactions.length} transactions loaded, totalSpent: \$${_currentUser!.totalSpent}');
    } catch (e) {
      print('❌ UserProvider: Failed to initialize user: $e');
      _errorMessage = 'Failed to initialize user: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch user transactions
  Future<void> fetchTransactions() async {
    print('🟡 UserProvider: fetchTransactions called');
    
    if (_currentUser == null) {
      print('⚠️ UserProvider: Cannot fetch transactions - user not initialized');
      return;
    }
    
    print('🟡 UserProvider: Fetching transactions for user: ${_currentUser!.userId}');
    
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _transactions = await _firebaseService.getTransactionsByUser(_currentUser!.userId);
      print('✅ UserProvider: Fetched ${_transactions.length} transactions');
    } catch (e) {
      print('❌ UserProvider: Error fetching transactions: $e');
      _errorMessage = 'Failed to load transactions: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==================== TRANSACTION OPERATIONS ====================

  /// Process a purchase (with PayHere payment integration)
  Future<TransactionModel?> processPurchase({
    required String scentId,
    required String scentName,
    required String locationName,
    required int numberOfPuffs,
    required double pricePerPuff,
    required int slotNumber,
    String? paymentId,
    String? orderId,
  }) async {
    print('🟡 UserProvider: processPurchase called');
    print('🟡 Current user: ${_currentUser?.userId} (${_currentUser?.userName})');
    print('🟡 PayHere paymentId: $paymentId, orderId: $orderId');
    
    if (_currentUser == null) {
      print('❌ UserProvider: User not initialized');
      _errorMessage = 'User not initialized';
      notifyListeners();
      return null;
    }

    _isProcessingPayment = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final totalAmount = numberOfPuffs * pricePerPuff;
      
      print('🟡 UserProvider: Creating transaction...');
      // Create transaction
      final transaction = TransactionModel(
        transactionId: '', // Will be set by Firestore
        userId: _currentUser!.userId,
        scentId: scentId,
        scentName: scentName,
        locationName: locationName,
        numberOfPuffs: numberOfPuffs,
        pricePerPuff: pricePerPuff,
        totalAmount: totalAmount,
        timestamp: DateTime.now(),
        paymentStatus: paymentId != null ? 'completed' : 'pending',
        paymentId: paymentId,
        orderId: orderId,
        slotNumber: slotNumber,
      );

      // Add transaction to Firestore
      print('🟡 UserProvider: Adding transaction to Firestore...');
      final transactionId = await _firebaseService.addTransaction(transaction);
      print('✅ UserProvider: Transaction added with ID: $transactionId');
      
      // Only delay if payment wasn't already processed via PayHere
      if (paymentId == null) {
        // Simulate payment processing delay
        await Future.delayed(const Duration(seconds: 1));
      }
      
      // Update transaction status to completed
      print('🟡 UserProvider: Updating transaction status...');
      await _firebaseService.updateTransactionStatus(transactionId, 'completed');
      
      // Update user's total spent and transaction history
      print('🟡 UserProvider: Updating user transaction data...');
      await _firebaseService.updateUserTransaction(
        _currentUser!.userId,
        transactionId,
        totalAmount,
      );
      
      // Refresh user data to get updated totalSpent
      print('🟡 UserProvider: Refreshing user data...');
      final updatedUser = await _firebaseService.getUserById(_currentUser!.userId);
      if (updatedUser != null) {
        _currentUser = updatedUser;
        print('✅ UserProvider: User data refreshed, new totalSpent: \$${_currentUser!.totalSpent}');
      }
      
      // Fetch updated transaction
      print('🟡 UserProvider: Fetching completed transaction...');
      final completedTransaction = await _firebaseService.getTransactionById(transactionId);
      
      // Refresh transactions list
      print('🟡 UserProvider: Refreshing transactions list...');
      await fetchTransactions();
      
      print('✅ UserProvider: Purchase completed successfully');
      return completedTransaction;
    } catch (e) {
      print('❌ UserProvider: Error processing purchase: $e');
      _errorMessage = 'Failed to process purchase: $e';
      notifyListeners();
      return null;
    } finally {
      _isProcessingPayment = false;
      notifyListeners();
    }
  }

  // ==================== PDF OPERATIONS ====================

  /// Generate and share invoice
  Future<void> generateAndShareInvoice(TransactionModel transaction) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final pdfFile = await _pdfService.generateInvoice(transaction);
      await _pdfService.shareInvoice(pdfFile);
    } catch (e) {
      _errorMessage = 'Failed to generate invoice: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Save invoice to device
  Future<String?> saveInvoice(TransactionModel transaction) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final filePath = await _pdfService.saveInvoiceToDevice(transaction);
      return filePath;
    } catch (e) {
      _errorMessage = 'Failed to save invoice: $e';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Print invoice
  Future<void> printInvoice(TransactionModel transaction) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _pdfService.printInvoice(transaction);
    } catch (e) {
      _errorMessage = 'Failed to print invoice: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==================== UTILITY METHODS ====================

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Get transaction by ID
  TransactionModel? getTransactionById(String transactionId) {
    try {
      return _transactions.firstWhere((t) => t.transactionId == transactionId);
    } catch (e) {
      return null;
    }
  }

  /// Get total number of puffs purchased
  int get totalPuffsPurchased {
    return _transactions.fold(0, (sum, transaction) => sum + transaction.numberOfPuffs);
  }

  /// Get transactions by date range
  List<TransactionModel> getTransactionsByDateRange(DateTime start, DateTime end) {
    return _transactions.where((transaction) {
      return transaction.timestamp.isAfter(start) && transaction.timestamp.isBefore(end);
    }).toList();
  }

  /// Get successful transactions only
  List<TransactionModel> get successfulTransactions {
    return _transactions.where((t) => t.paymentStatus == 'completed').toList();
  }
}
