import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _user;
  bool _isLoading = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;

  Future<void> login(String email, String password, UserRole role) async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await _authService.login(email, password, role);
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> registerFarmer({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String location,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await _authService.registerFarmer(
        name: name,
        email: email,
        phone: phone,
        password: password,
        location: location,
      );
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> registerCompany({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String businessLicenseNumber,
    required String location,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await _authService.registerCompany(
        name: name,
        email: email,
        phone: phone,
        password: password,
        businessLicenseNumber: businessLicenseNumber,
        location: location,
      );
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  Future<void> checkAuthStatus() async {
    final isLoggedIn = await _authService.isLoggedIn();
    if (isLoggedIn) {
      _user = await _authService.getCurrentUser();
      notifyListeners();
    }
  }
}