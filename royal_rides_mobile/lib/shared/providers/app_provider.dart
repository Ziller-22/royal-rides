import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

/// App Provider
/// Manages global app state, settings, and preferences
class AppProvider extends ChangeNotifier {
  bool _isFirstLaunch = true;
  bool _isLoading = false;
  String? _lastSelectedLocation;
  String _selectedService = AppConstants.serviceRideBooking;
  
  // Driver status (will be updated from admin dashboard)
  String _driverStatus = AppConstants.driverUnavailable;
  List<String> _availableTimeSlots = AppConstants.defaultTimeSlots;

  // Getters
  bool get isFirstLaunch => _isFirstLaunch;
  bool get isLoading => _isLoading;
  String? get lastSelectedLocation => _lastSelectedLocation;
  String get selectedService => _selectedService;
  String get driverStatus => _driverStatus;
  List<String> get availableTimeSlots => _availableTimeSlots;

  AppProvider() {
    _initializeApp();
  }

  /// Initialize app state from shared preferences
  Future<void> _initializeApp() async {
    try {
      _setLoading(true);
      
      final prefs = await SharedPreferences.getInstance();
      
      _isFirstLaunch = prefs.getBool(AppConstants.keyIsFirstLaunch) ?? true;
      _lastSelectedLocation = prefs.getString(AppConstants.keyLastLocation);
      
      notifyListeners();
    } catch (e) {
      print('Error initializing app: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Mark first launch as completed
  Future<void> completeFirstLaunch() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.keyIsFirstLaunch, false);
      _isFirstLaunch = false;
      notifyListeners();
    } catch (e) {
      print('Error completing first launch: $e');
    }
  }

  /// Save last selected location
  Future<void> saveLastLocation(String location) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.keyLastLocation, location);
      _lastSelectedLocation = location;
      notifyListeners();
    } catch (e) {
      print('Error saving last location: $e');
    }
  }

  /// Set selected service
  void setSelectedService(String service) {
    _selectedService = service;
    notifyListeners();
  }

  /// Update driver status (called from Firebase listener)
  void updateDriverStatus(String status) {
    _driverStatus = status;
    notifyListeners();
  }

  /// Update available time slots (called from Firebase listener)
  void updateAvailableTimeSlots(List<String> timeSlots) {
    _availableTimeSlots = timeSlots;
    notifyListeners();
  }

  /// Check if driver is available
  bool get isDriverAvailable => _driverStatus != AppConstants.driverUnavailable;

  /// Get driver status display text
  String get driverStatusText {
    switch (_driverStatus) {
      case AppConstants.driverOnCampus:
        return 'On Campus';
      case AppConstants.driverInTown:
        return 'In Town';
      case AppConstants.driverAcross:
        return 'Across';
      case AppConstants.driverUnavailable:
        return 'Unavailable';
      default:
        return 'Unknown';
    }
  }

  /// Get driver status color
  Color get driverStatusColor {
    switch (_driverStatus) {
      case AppConstants.driverOnCampus:
        return Colors.green;
      case AppConstants.driverInTown:
        return Colors.blue;
      case AppConstants.driverAcross:
        return Colors.orange;
      case AppConstants.driverUnavailable:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// Check if service is available based on driver status
  bool isServiceAvailable(String serviceType) {
    if (!isDriverAvailable) return false;
    
    // All services are available when driver is available
    // Can add more specific logic here if needed
    return true;
  }

  /// Get estimated wait time based on driver status
  String getEstimatedWaitTime() {
    switch (_driverStatus) {
      case AppConstants.driverOnCampus:
        return '5-10 minutes';
      case AppConstants.driverInTown:
        return '10-15 minutes';
      case AppConstants.driverAcross:
        return '20-30 minutes';
      default:
        return 'Not available';
    }
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Reset app state (for testing or debugging)
  Future<void> resetAppState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      
      _isFirstLaunch = true;
      _lastSelectedLocation = null;
      _selectedService = AppConstants.serviceRideBooking;
      _driverStatus = AppConstants.driverUnavailable;
      _availableTimeSlots = AppConstants.defaultTimeSlots;
      
      notifyListeners();
    } catch (e) {
      print('Error resetting app state: $e');
    }
  }
}