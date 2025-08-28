import 'dart:async';
import 'package:alpha/core/constants/data_api.dart';
import 'package:alpha/models/user_model.dart';
import 'package:alpha/services/auth_services.dart';
import 'package:flutter/material.dart';

class UserAuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService(baseUrl);
  String? _accessToken;
  String? _refreshToken;
  User? _user;
  Timer? _tokenRefreshTimer;

  bool get isAuthenticated => _accessToken != null;
  User? get user => _user;
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;

  // Login method
  Future<void> login(String username, String password) async {
    try {
      final response = await _apiService.login(username, password);
      // The login API has an 'error' key, so we can check it
      if (!response['error']) {
        _accessToken = response['token']['access_token'];
        _refreshToken = response['token']['refresh_token'];
        // In a real app, you would save these to SharedPreferences or secure storage.
        startTokenRefreshTimer();
        await fetchUserProfile();
      } else {
        throw Exception(response['message'] ?? 'Login failed');
      }
    } catch (e) {
      print('Login Error: $e');
      rethrow;
    }
    notifyListeners();
  }

  // Logout method
  Future<void> logout() async {
    try {
      if (_refreshToken != null && _accessToken != null) {
        await _apiService.logout(_refreshToken!, _accessToken!);
      }
    } catch (e) {
      print('Logout Error: $e');
    } finally {
      _accessToken = null;
      _refreshToken = null;
      _user = null;
      _tokenRefreshTimer?.cancel();
      // In a real app, you would clear data from secure storage.
      notifyListeners();
    }
  }

  // Fetch user profile
  Future<void> fetchUserProfile() async {
    if (_accessToken == null) return;
    try {
      final response = await _apiService.getUserInfo(_accessToken!);
      // We directly use the response since the user_info API doesn't have an 'error' key
      _user = User.fromJson(response);
    } catch (e) {
      print('Fetch User Profile Error: $e');
      _user = null; // Clear user data on failure
    }
    notifyListeners();
  }

  // Update user profile
  Future<void> updateProfile(String name, String email) async {
    if (_accessToken == null) return;

    // Validate inputs before sending to API
    if (name.trim().isEmpty || email.trim().isEmpty) {
      throw Exception('Name and Email are required and cannot be empty.');
    }

    try {
      await _apiService.updateProfile(_accessToken!, name.trim(), email.trim());
      // Refresh user profile after successful update
      await fetchUserProfile();
    } catch (e) {
      print('Update Profile Error: $e');
      rethrow;
    }
  }

  // Token refresh logic every 10 minutes
  void startTokenRefreshTimer() {
    _tokenRefreshTimer?.cancel(); // Cancel any existing timer
    _tokenRefreshTimer = Timer.periodic(const Duration(minutes: 9), (
      timer,
    ) async {
      print('Attempting to refresh token...');
      if (_refreshToken != null) {
        try {
          final response = await _apiService.refreshToken(_refreshToken!);
          _accessToken = response['access'];
          _refreshToken = response['refresh'];
          print('Token refreshed successfully!');
          notifyListeners();
        } catch (e) {
          print('Failed to refresh token: $e. Logging out.');
          logout();
          timer.cancel();
        }
      }
    });
  }

  @override
  void dispose() {
    _tokenRefreshTimer?.cancel();
    super.dispose();
  }
}
