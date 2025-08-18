import 'package:flutter/material.dart';

/// Dashboard Provider for admin data
class DashboardProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Sample data - in production, fetch from Firebase
  int _totalRides = 0;
  int _totalLaisha = 0;
  int _totalFoodDelivery = 0;
  double _totalRevenue = 0.0;

  int get totalRides => _totalRides;
  int get totalLaisha => _totalLaisha;
  int get totalFoodDelivery => _totalFoodDelivery;
  double get totalRevenue => _totalRevenue;

  Future<void> loadDashboardData() async {
    _isLoading = true;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));
    
    // Sample data
    _totalRides = 45;
    _totalLaisha = 23;
    _totalFoodDelivery = 31;
    _totalRevenue = 2450.0;

    _isLoading = false;
    notifyListeners();
  }
}