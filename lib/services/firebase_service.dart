import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/location_model.dart';
import '../models/scent_model.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== LOCATION OPERATIONS ====================

  /// Add a new location to Firestore
  Future<String> addLocation(LocationModel location) async {
    try {
      print('🔵 FirebaseService: Adding location to Firestore...');
      print('🔵 Location data: ${location.toMap()}');
      
      final docRef = await _firestore.collection('locations').add(location.toMap());
      
      print('✅ FirebaseService: Location added successfully with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ FirebaseService: Failed to add location: $e');
      throw Exception('Failed to add location: $e');
    }
  }

  /// Get all locations
  Future<List<LocationModel>> getLocations() async {
    try {
      print('🔵 FirebaseService: Fetching locations from Firestore...');
      final snapshot = await _firestore
          .collection('locations')
          .orderBy('createdAt', descending: true)
          .get();
      
      print('🔵 FirebaseService: Fetched ${snapshot.docs.length} locations');
      final locations = snapshot.docs.map((doc) => LocationModel.fromSnapshot(doc)).toList();
      
      for (var loc in locations) {
        print('  📍 ${loc.locationName} (${loc.locationId})');
      }
      
      return locations;
    } catch (e) {
      print('❌ FirebaseService: Failed to fetch locations: $e');
      throw Exception('Failed to fetch locations: $e');
    }
  }

  /// Get a single location by ID
  Future<LocationModel?> getLocationById(String locationId) async {
    try {
      final doc = await _firestore.collection('locations').doc(locationId).get();
      if (doc.exists) {
        return LocationModel.fromSnapshot(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch location: $e');
    }
  }

  /// Update a location
  Future<void> updateLocation(String locationId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('locations').doc(locationId).update(updates);
    } catch (e) {
      throw Exception('Failed to update location: $e');
    }
  }

  /// Delete a location
  Future<void> deleteLocation(String locationId) async {
    try {
      await _firestore.collection('locations').doc(locationId).delete();
    } catch (e) {
      throw Exception('Failed to delete location: $e');
    }
  }

  /// Get location by QR code data
  Future<LocationModel?> getLocationByQRCode(String qrCodeData) async {
    try {
      print('🔵 FirebaseService: Searching for location with QR code: "$qrCodeData"');
      
      final snapshot = await _firestore
          .collection('locations')
          .where('qrCodeData', isEqualTo: qrCodeData)
          .limit(1)
          .get();
      
      print('🔵 FirebaseService: Query returned ${snapshot.docs.length} documents');
      
      if (snapshot.docs.isNotEmpty) {
        final location = LocationModel.fromSnapshot(snapshot.docs.first);
        print('✅ FirebaseService: Found location: ${location.locationName} (ID: ${location.locationId})');
        return location;
      }
      
      print('⚠️ FirebaseService: No location found with QR code: "$qrCodeData"');
      return null;
    } catch (e) {
      print('❌ FirebaseService: Error fetching location by QR code: $e');
      throw Exception('Failed to fetch location by QR code: $e');
    }
  }

  // ==================== SCENT OPERATIONS ====================

  /// Add a new scent to Firestore
  Future<String> addScent(ScentModel scent) async {
    try {
      print('🔵 FirebaseService: Adding scent to slot ${scent.slotNumber} at location ${scent.locationId}');
      final docRef = await _firestore.collection('scents').add(scent.toMap());
      print('✅ FirebaseService: Scent added with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ FirebaseService: Failed to add scent: $e');
      throw Exception('Failed to add scent: $e');
    }
  }

  /// Add or update scent for a specific slot at a location
  Future<String> addOrUpdateScentForSlot({
    required String locationId,
    required int slotNumber,
    required String name,
    required String brand,
    required String photoUrl,
    required double pricePerPuff,
    required bool availability,
  }) async {
    try {
      print('🔵 FirebaseService: Setting scent for slot $slotNumber at location $locationId');
      
      // Check if scent already exists for this slot
      final existingScent = await getScentBySlot(locationId, slotNumber);
      
      if (existingScent != null) {
        // Update existing scent
        await updateScent(existingScent.scentId, {
          'name': name,
          'brand': brand,
          'photoUrl': photoUrl,
          'pricePerPuff': pricePerPuff,
          'availability': availability,
        });
        print('✅ FirebaseService: Updated existing scent in slot $slotNumber');
        return existingScent.scentId;
      } else {
        // Create new scent
        final scent = ScentModel(
          scentId: '',
          name: name,
          brand: brand,
          photoUrl: photoUrl,
          availability: availability,
          pricePerPuff: pricePerPuff,
          locationId: locationId,
          slotNumber: slotNumber,
          createdAt: DateTime.now(),
        );
        final docId = await addScent(scent);
        print('✅ FirebaseService: Created new scent in slot $slotNumber');
        return docId;
      }
    } catch (e) {
      print('❌ FirebaseService: Failed to add/update scent for slot: $e');
      throw Exception('Failed to add/update scent for slot: $e');
    }
  }

  /// Get scent by location and slot number
  Future<ScentModel?> getScentBySlot(String locationId, int slotNumber) async {
    try {
      final snapshot = await _firestore
          .collection('scents')
          .where('locationId', isEqualTo: locationId)
          .where('slotNumber', isEqualTo: slotNumber)
          .limit(1)
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        return ScentModel.fromSnapshot(snapshot.docs.first);
      }
      return null;
    } catch (e) {
      print('❌ FirebaseService: Error getting scent by slot: $e');
      return null;
    }
  }

  /// Get all scents for a location organized by slot
  Future<Map<int, ScentModel?>> getScentsByLocationSlots(String locationId) async {
    try {
      print('🔵 FirebaseService: Fetching scents by slots for location: $locationId');
      
      final snapshot = await _firestore
          .collection('scents')
          .where('locationId', isEqualTo: locationId)
          .get();
      
      final Map<int, ScentModel?> slots = {1: null, 2: null, 3: null};
      
      for (var doc in snapshot.docs) {
        final scent = ScentModel.fromSnapshot(doc);
        if (scent.slotNumber >= 1 && scent.slotNumber <= 3) {
          slots[scent.slotNumber] = scent;
        }
      }
      
      print('✅ FirebaseService: Slots loaded - Slot1: ${slots[1]?.name ?? "empty"}, Slot2: ${slots[2]?.name ?? "empty"}, Slot3: ${slots[3]?.name ?? "empty"}');
      return slots;
    } catch (e) {
      print('❌ FirebaseService: Error fetching scents by slots: $e');
      throw Exception('Failed to fetch scents by slots: $e');
    }
  }

  /// Delete scent from a specific slot
  Future<void> deleteScentFromSlot(String locationId, int slotNumber) async {
    try {
      final scent = await getScentBySlot(locationId, slotNumber);
      if (scent != null) {
        await deleteScent(scent.scentId);
        print('✅ FirebaseService: Deleted scent from slot $slotNumber');
      }
    } catch (e) {
      print('❌ FirebaseService: Error deleting scent from slot: $e');
      throw Exception('Failed to delete scent from slot: $e');
    }
  }

  /// Get all scents
  Future<List<ScentModel>> getScents() async {
    try {
      final snapshot = await _firestore
          .collection('scents')
          .get();
      
      final scents = snapshot.docs.map((doc) => ScentModel.fromSnapshot(doc)).toList();
      scents.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      return scents;
    } catch (e) {
      throw Exception('Failed to fetch scents: $e');
    }
  }

  /// Get scents by location
  Future<List<ScentModel>> getScentsByLocation(String locationId) async {
    try {
      // Query without orderBy to avoid composite index requirement
      final snapshot = await _firestore
          .collection('scents')
          .where('locationId', isEqualTo: locationId)
          .get();
      
      final scents = snapshot.docs.map((doc) => ScentModel.fromSnapshot(doc)).toList();
      
      // Sort by slot number
      scents.sort((a, b) => a.slotNumber.compareTo(b.slotNumber));
      
      return scents;
    } catch (e) {
      throw Exception('Failed to fetch scents by location: $e');
    }
  }

  /// Get available scents by location
  Future<List<ScentModel>> getAvailableScentsByLocation(String locationId) async {
    try {
      print('🔵 FirebaseService: Fetching available scents for locationId: "$locationId"');
      
      // Query without orderBy to avoid composite index requirement
      final snapshot = await _firestore
          .collection('scents')
          .where('locationId', isEqualTo: locationId)
          .where('availability', isEqualTo: true)
          .get();
      
      print('🔵 FirebaseService: Query returned ${snapshot.docs.length} available scents');
      
      final scents = snapshot.docs.map((doc) => ScentModel.fromSnapshot(doc)).toList();
      
      // Sort by slot number
      scents.sort((a, b) => a.slotNumber.compareTo(b.slotNumber));
      
      if (scents.isEmpty) {
        print('⚠️ FirebaseService: No available scents found for locationId: "$locationId"');
        final allScents = await _firestore
            .collection('scents')
            .where('locationId', isEqualTo: locationId)
            .get();
        print('   Total scents at location (including unavailable): ${allScents.docs.length}');
      } else {
        for (var scent in scents) {
          print('  🌸 Slot ${scent.slotNumber}: ${scent.name} by ${scent.brand} - \$${scent.pricePerPuff}/puff');
        }
      }
      
      return scents;
    } catch (e) {
      print('❌ FirebaseService: Error fetching available scents: $e');
      throw Exception('Failed to fetch available scents: $e');
    }
  }

  /// Get a single scent by ID
  Future<ScentModel?> getScentById(String scentId) async {
    try {
      final doc = await _firestore.collection('scents').doc(scentId).get();
      if (doc.exists) {
        return ScentModel.fromSnapshot(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch scent: $e');
    }
  }

  /// Update a scent
  Future<void> updateScent(String scentId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('scents').doc(scentId).update(updates);
    } catch (e) {
      throw Exception('Failed to update scent: $e');
    }
  }

  /// Delete a scent
  Future<void> deleteScent(String scentId) async {
    try {
      await _firestore.collection('scents').doc(scentId).delete();
    } catch (e) {
      throw Exception('Failed to delete scent: $e');
    }
  }

  // ==================== TRANSACTION OPERATIONS ====================

  /// Add a new transaction to Firestore
  Future<String> addTransaction(TransactionModel transaction) async {
    try {
      print('🔵 FirebaseService: Adding transaction to Firestore...');
      print('🔵 Transaction data: ${transaction.toMap()}');
      
      final docRef = await _firestore.collection('transactions').add(transaction.toMap());
      
      print('✅ FirebaseService: Transaction added successfully with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ FirebaseService: Failed to add transaction: $e');
      throw Exception('Failed to add transaction: $e');
    }
  }

  /// Get all transactions
  Future<List<TransactionModel>> getTransactions() async {
    try {
      final snapshot = await _firestore
          .collection('transactions')
          .get();
      
      final transactions = snapshot.docs
          .map((doc) => TransactionModel.fromSnapshot(doc))
          .toList();
      
      // Sort in memory to avoid index requirement
      transactions.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      
      return transactions;
    } catch (e) {
      throw Exception('Failed to fetch transactions: $e');
    }
  }

  /// Get transactions by user ID
  Future<List<TransactionModel>> getTransactionsByUser(String userId) async {
    try {
      print('🔵 FirebaseService: Fetching transactions for user: $userId');
      print('🔍 Querying: transactions collection where userId == $userId');
      
      final snapshot = await _firestore
          .collection('transactions')
          .where('userId', isEqualTo: userId)
          .get();
      
      print('🔵 FirebaseService: Query returned ${snapshot.docs.length} documents');
      
      if (snapshot.docs.isEmpty) {
        print('⚠️ WARNING: No transactions found for user $userId');
        print('💡 Check if:');
        print('   1. Transactions exist in Firestore for this userId');
        print('   2. The userId matches exactly (no extra spaces/characters)');
        print('   3. The transactions collection has documents');
      }
      
      final transactions = snapshot.docs
          .map((doc) {
            print('   📄 Document ${doc.id}: ${doc.data()}');
            return TransactionModel.fromSnapshot(doc);
          })
          .toList();
      
      // Sort in memory to avoid composite index requirement
      transactions.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      
      print('🔵 FirebaseService: Successfully parsed ${transactions.length} transactions');
      for (var txn in transactions) {
        print('  💳 [${txn.transactionId}] ${txn.scentName} - \$${txn.totalAmount} (${txn.paymentStatus}) at ${txn.timestamp}');
      }
      
      return transactions;
    } catch (e) {
      print('❌ FirebaseService: Failed to fetch transactions: $e');
      throw Exception('Failed to fetch user transactions: $e');
    }
  }

  /// Get a single transaction by ID
  Future<TransactionModel?> getTransactionById(String transactionId) async {
    try {
      final doc = await _firestore.collection('transactions').doc(transactionId).get();
      if (doc.exists) {
        return TransactionModel.fromSnapshot(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch transaction: $e');
    }
  }

  /// Update transaction status
  Future<void> updateTransactionStatus(String transactionId, String status) async {
    try {
      await _firestore.collection('transactions').doc(transactionId).update({
        'paymentStatus': status,
      });
    } catch (e) {
      throw Exception('Failed to update transaction status: $e');
    }
  }

  // ==================== USER OPERATIONS ====================

  /// Add a new user to Firestore
  Future<String> addUser(UserModel user) async {
    try {
      final docRef = await _firestore.collection('users').add(user.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add user: $e');
    }
  }

  /// Get a user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromSnapshot(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch user: $e');
    }
  }

  /// Get or create user by email (for demo purposes)
  Future<UserModel> getOrCreateUserByEmail(String email, String userName) async {
    try {
      print('🔵 FirebaseService: Getting or creating user with email: $email');
      
      // Check if user exists
      final snapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        print('✅ FirebaseService: User found in database');
        final doc = snapshot.docs.first;
        print('📄 User document ID: ${doc.id}');
        print('📄 User data: ${doc.data()}');
        return UserModel.fromSnapshot(doc);
      }
      
      print('🔵 FirebaseService: User not found, creating new user...');
      // Create new user if not exists
      final newUser = UserModel(
        userId: '',
        userName: userName,
        email: email,
        passwordHash: '', // No password for legacy users
        role: 'user',
        totalSpent: 0.0,
        transactionHistory: [],
        createdAt: DateTime.now(),
      );
      
      final docRef = await _firestore.collection('users').add(newUser.toMap());
      final doc = await docRef.get();
      print('✅ FirebaseService: New user created with ID: ${docRef.id}');
      return UserModel.fromSnapshot(doc);
    } catch (e) {
      print('❌ FirebaseService: Failed to get or create user: $e');
      throw Exception('Failed to get or create user: $e');
    }
  }

  /// Update user's total spent and add transaction to history
  Future<void> updateUserTransaction(String userId, String transactionId, double amount) async {
    try {
      print('🔵 FirebaseService: Updating user $userId transaction data...');
      print('🔵 Adding \$$amount to totalSpent');
      
      final userDoc = _firestore.collection('users').doc(userId);
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(userDoc);
        if (!snapshot.exists) {
          throw Exception('User does not exist');
        }
        
        final currentTotalSpent = (snapshot.data()?['totalSpent'] ?? 0).toDouble();
        final currentHistory = List<String>.from(snapshot.data()?['transactionHistory'] ?? []);
        
        print('🔵 Current totalSpent: \$$currentTotalSpent, New totalSpent: \$${currentTotalSpent + amount}');
        
        transaction.update(userDoc, {
          'totalSpent': currentTotalSpent + amount,
          'transactionHistory': [...currentHistory, transactionId],
        });
      });
      
      print('✅ FirebaseService: User transaction data updated successfully');
    } catch (e) {
      print('❌ FirebaseService: Failed to update user transaction: $e');
      throw Exception('Failed to update user transaction: $e');
    }
  }

  /// Update user details
  Future<void> updateUser(String userId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('users').doc(userId).update(updates);
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  // ==================== STREAM OPERATIONS ====================

  /// Stream all locations
  Stream<List<LocationModel>> streamLocations() {
    return _firestore
        .collection('locations')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => LocationModel.fromSnapshot(doc))
            .toList());
  }

  /// Stream all scents
  Stream<List<ScentModel>> streamScents() {
    return _firestore
        .collection('scents')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ScentModel.fromSnapshot(doc))
            .toList());
  }

  /// Stream scents by location
  Stream<List<ScentModel>> streamScentsByLocation(String locationId) {
    return _firestore
        .collection('scents')
        .where('locationId', isEqualTo: locationId)
        .snapshots()
        .map((snapshot) {
          final scents = snapshot.docs
              .map((doc) => ScentModel.fromSnapshot(doc))
              .toList();
          // Sort on client side
          scents.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return scents;
        });
  }

  /// Stream transactions by user
  Stream<List<TransactionModel>> streamTransactionsByUser(String userId) {
    return _firestore
        .collection('transactions')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final transactions = snapshot.docs
              .map((doc) => TransactionModel.fromSnapshot(doc))
              .toList();
          // Sort in memory to avoid composite index requirement
          transactions.sort((a, b) => b.timestamp.compareTo(a.timestamp));
          return transactions;
        });
  }
}
