import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/location_model.dart';
import '../models/scent_model.dart';
import '../services/firebase_service.dart';
import '../services/cloudinary_service.dart';

class AdminProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  final CloudinaryService _cloudinaryService = CloudinaryService();

  // Loading states
  bool _isLoading = false;
  bool _isUploadingImage = false;
  
  // Data lists
  List<LocationModel> _locations = [];
  List<ScentModel> _scents = [];
  
  // Error handling
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  bool get isUploadingImage => _isUploadingImage;
  List<LocationModel> get locations => _locations;
  List<ScentModel> get scents => _scents;
  String? get errorMessage => _errorMessage;

  // ==================== LOCATION OPERATIONS ====================

  /// Fetch all locations
  Future<void> fetchLocations() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _locations = await _firebaseService.getLocations();
    } catch (e) {
      _errorMessage = 'Failed to load locations: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a new location
  Future<bool> addLocation({
    required String locationName,
    required String address,
  }) async {
    print('🟡 AdminProvider: addLocation called with name="$locationName", address="$address"');
    
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Generate unique QR code data (location ID will be used)
      final qrCodeData = DateTime.now().millisecondsSinceEpoch.toString();
      
      print('🟡 AdminProvider: Creating LocationModel...');
      final location = LocationModel(
        locationId: '', // Will be set by Firestore
        locationName: locationName,
        address: address,
        qrCodeData: qrCodeData,
        createdAt: DateTime.now(),
      );

      print('🟡 AdminProvider: Calling FirebaseService.addLocation...');
      await _firebaseService.addLocation(location);
      
      print('🟡 AdminProvider: Location added, fetching updated list...');
      await fetchLocations(); // Refresh list
      
      print('✅ AdminProvider: Location added successfully, list has ${_locations.length} items');
      return true;
    } catch (e) {
      print('❌ AdminProvider: Error adding location: $e');
      _errorMessage = 'Failed to add location: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update a location
  Future<bool> updateLocation(String locationId, Map<String, dynamic> updates) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _firebaseService.updateLocation(locationId, updates);
      await fetchLocations(); // Refresh list
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update location: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Delete a location
  Future<bool> deleteLocation(String locationId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Also delete associated scents
      final locationScents = _scents.where((s) => s.locationId == locationId).toList();
      for (final scent in locationScents) {
        await _firebaseService.deleteScent(scent.scentId);
      }
      
      await _firebaseService.deleteLocation(locationId);
      await fetchLocations(); // Refresh list
      await fetchScents(); // Refresh scents
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete location: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==================== SCENT OPERATIONS ====================

  /// Fetch all scents
  Future<void> fetchScents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _scents = await _firebaseService.getScents();
    } catch (e) {
      _errorMessage = 'Failed to load scents: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get scents by location
  List<ScentModel> getScentsByLocation(String locationId) {
    return _scents.where((scent) => scent.locationId == locationId).toList();
  }

  /// Upload image to Cloudinary
  Future<String?> uploadScentImage(File imageFile) async {
    _isUploadingImage = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (!_cloudinaryService.isConfigured()) {
        throw Exception('Cloudinary is not configured. Please set your cloud name and upload preset.');
      }
      
      final imageUrl = await _cloudinaryService.uploadImage(imageFile);
      return imageUrl;
    } catch (e) {
      _errorMessage = 'Failed to upload image: $e';
      return null;
    } finally {
      _isUploadingImage = false;
      notifyListeners();
    }
  }

  /// Add a new scent
  Future<bool> addScent({
    required String name,
    required String brand,
    required String photoUrl,
    required bool availability,
    required double pricePerPuff,
    required String locationId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final scent = ScentModel(
        scentId: '', // Will be set by Firestore
        name: name,
        brand: brand,
        photoUrl: photoUrl,
        availability: availability,
        pricePerPuff: pricePerPuff,
        locationId: locationId,
        slotNumber: 1, // Default slot
        createdAt: DateTime.now(),
      );

      await _firebaseService.addScent(scent);
      await fetchScents(); // Refresh list
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add scent: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==================== SLOT-BASED SCENT OPERATIONS ====================

  /// Get scents organized by slots for a location
  Future<Map<int, ScentModel?>> getScentsByLocationSlots(String locationId) async {
    try {
      return await _firebaseService.getScentsByLocationSlots(locationId);
    } catch (e) {
      _errorMessage = 'Failed to load scent slots: $e';
      notifyListeners();
      return {1: null, 2: null, 3: null};
    }
  }

  /// Add or update scent for a specific slot
  Future<bool> addOrUpdateScentForSlot({
    required String locationId,
    required int slotNumber,
    required String name,
    required String brand,
    required String photoUrl,
    required double pricePerPuff,
    required bool availability,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _firebaseService.addOrUpdateScentForSlot(
        locationId: locationId,
        slotNumber: slotNumber,
        name: name,
        brand: brand,
        photoUrl: photoUrl,
        pricePerPuff: pricePerPuff,
        availability: availability,
      );
      await fetchScents();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to save scent to slot: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Delete scent from a specific slot
  Future<bool> deleteScentFromSlot(String locationId, int slotNumber) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _firebaseService.deleteScentFromSlot(locationId, slotNumber);
      await fetchScents();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete scent from slot: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update a scent
  Future<bool> updateScent(String scentId, Map<String, dynamic> updates) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _firebaseService.updateScent(scentId, updates);
      await fetchScents(); // Refresh list
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update scent: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Delete a scent
  Future<bool> deleteScent(String scentId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _firebaseService.deleteScent(scentId);
      await fetchScents(); // Refresh list
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete scent: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Search scents by name or brand
  List<ScentModel> searchScents(String query) {
    if (query.isEmpty) return _scents;
    
    final lowerQuery = query.toLowerCase();
    return _scents.where((scent) {
      return scent.name.toLowerCase().contains(lowerQuery) ||
             scent.brand.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}
