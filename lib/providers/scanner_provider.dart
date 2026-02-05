import 'package:flutter/foundation.dart';
import '../models/location_model.dart';
import '../models/scent_model.dart';
import '../services/firebase_service.dart';

class ScannerProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  // Loading states
  bool _isScanning = false;
  bool _isLoadingLocation = false;
  bool _isLoadingScents = false;
  
  // Scanned data
  LocationModel? _scannedLocation;
  List<ScentModel> _availableScents = [];
  
  // Error handling
  String? _errorMessage;

  // Getters
  bool get isScanning => _isScanning;
  bool get isLoadingLocation => _isLoadingLocation;
  bool get isLoadingScents => _isLoadingScents;
  bool get isLoading => _isLoadingLocation || _isLoadingScents;
  LocationModel? get scannedLocation => _scannedLocation;
  List<ScentModel> get availableScents => _availableScents;
  String? get errorMessage => _errorMessage;

  // ==================== SCANNER OPERATIONS ====================

  /// Set scanning state
  void setScanning(bool scanning) {
    _isScanning = scanning;
    notifyListeners();
  }

  /// Process scanned QR code
  Future<bool> processQRCode(String qrCodeData) async {
    print('📱 ScannerProvider: processQRCode called with data: "$qrCodeData"');
    
    _isLoadingLocation = true;
    _errorMessage = null;
    _scannedLocation = null;
    _availableScents = [];
    notifyListeners();

    try {
      print('📱 ScannerProvider: Fetching location by QR code...');
      // Fetch location by QR code data
      _scannedLocation = await _firebaseService.getLocationByQRCode(qrCodeData);
      
      if (_scannedLocation == null) {
        print('❌ ScannerProvider: No location found for QR code: "$qrCodeData"');
        _errorMessage = 'Invalid QR code. Location not found.';
        _isLoadingLocation = false;
        notifyListeners();
        return false;
      }

      print('✅ ScannerProvider: Location found: ${_scannedLocation!.locationName} (ID: ${_scannedLocation!.locationId})');
      
      // Fetch available scents for this location
      print('📱 ScannerProvider: Fetching scents for location ID: ${_scannedLocation!.locationId}');
      await fetchAvailableScents(_scannedLocation!.locationId);
      
      print('✅ ScannerProvider: Process completed. Found ${_availableScents.length} scents');
      return true;
    } catch (e) {
      print('❌ ScannerProvider: Error processing QR code: $e');
      _errorMessage = 'Failed to process QR code: $e';
      _isLoadingLocation = false;
      notifyListeners();
      return false;
    }
  }

  /// Process scanned QR code by location ID
  Future<bool> processLocationId(String locationId) async {
    _isLoadingLocation = true;
    _errorMessage = null;
    _scannedLocation = null;
    _availableScents = [];
    notifyListeners();

    try {
      // Fetch location by ID
      _scannedLocation = await _firebaseService.getLocationById(locationId);
      
      if (_scannedLocation == null) {
        _errorMessage = 'Location not found.';
        _isLoadingLocation = false;
        notifyListeners();
        return false;
      }

      // Fetch available scents for this location
      await fetchAvailableScents(locationId);
      
      return true;
    } catch (e) {
      _errorMessage = 'Failed to load location: $e';
      _isLoadingLocation = false;
      notifyListeners();
      return false;
    }
  }

  /// Fetch available scents for a location
  Future<void> fetchAvailableScents(String locationId) async {
    print('📱 ScannerProvider: fetchAvailableScents called for locationId: "$locationId"');
    
    _isLoadingScents = true;
    notifyListeners();

    try {
      _availableScents = await _firebaseService.getAvailableScentsByLocation(locationId);
      
      print('📱 ScannerProvider: Received ${_availableScents.length} scents from Firebase');
      
      if (_availableScents.isEmpty) {
        print('⚠️ ScannerProvider: No scents found for location: $locationId');
        _errorMessage = 'No scents available at this location.';
      } else {
        for (var scent in _availableScents) {
          print('  🌸 ${scent.name} (${scent.brand}) - \$${scent.pricePerPuff}/puff - Available: ${scent.availability}');
        }
      }
    } catch (e) {
      print('❌ ScannerProvider: Error fetching scents: $e');
      _errorMessage = 'Failed to load scents: $e';
    } finally {
      _isLoadingLocation = false;
      _isLoadingScents = false;
      notifyListeners();
    }
  }

  /// Get a specific scent by ID
  Future<ScentModel?> getScentById(String scentId) async {
    try {
      return await _firebaseService.getScentById(scentId);
    } catch (e) {
      _errorMessage = 'Failed to load scent: $e';
      notifyListeners();
      return null;
    }
  }

  /// Refresh available scents
  Future<void> refreshScents() async {
    if (_scannedLocation != null) {
      await fetchAvailableScents(_scannedLocation!.locationId);
    }
  }

  /// Clear scanned data
  void clearScannedData() {
    _scannedLocation = null;
    _availableScents = [];
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Validate QR code format
  bool isValidQRCode(String qrCodeData) {
    // Add custom validation logic here
    // For now, just check if it's not empty
    return qrCodeData.isNotEmpty;
  }

  /// Filter scents by availability
  List<ScentModel> getAvailableScentsOnly() {
    return _availableScents.where((scent) => scent.availability).toList();
  }

  /// Search scents by name or brand
  List<ScentModel> searchScents(String query) {
    if (query.isEmpty) return _availableScents;
    
    final lowerQuery = query.toLowerCase();
    return _availableScents.where((scent) {
      return scent.name.toLowerCase().contains(lowerQuery) ||
             scent.brand.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Sort scents by name
  List<ScentModel> getScentsSortedByName() {
    final sorted = List<ScentModel>.from(_availableScents);
    sorted.sort((a, b) => a.name.compareTo(b.name));
    return sorted;
  }

  /// Sort scents by price
  List<ScentModel> getScentsSortedByPrice({bool ascending = true}) {
    final sorted = List<ScentModel>.from(_availableScents);
    sorted.sort((a, b) {
      return ascending
          ? a.pricePerPuff.compareTo(b.pricePerPuff)
          : b.pricePerPuff.compareTo(a.pricePerPuff);
    });
    return sorted;
  }
}
