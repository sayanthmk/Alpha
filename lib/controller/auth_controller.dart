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
      if (!response['error']) {
        _accessToken = response['token']['access_token'];
        _refreshToken = response['token']['refresh_token'];
        startTokenRefreshTimer();
        await fetchUserProfile();
      } else {
        throw Exception(response['message'] ?? 'Login failed');
      }
    } catch (e) {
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
    } finally {
      _accessToken = null;
      _refreshToken = null;
      _user = null;
      _tokenRefreshTimer?.cancel();
      notifyListeners();
    }
  }

  // Fetch user profile
  Future<void> fetchUserProfile() async {
    if (_accessToken == null) return;
    try {
      final response = await _apiService.getUserInfo(_accessToken!);
      _user = User.fromJson(response);
    } catch (e) {
      _user = null;
    }
    notifyListeners();
  }

  // Update user profile
  Future<void> updateProfile(String name, String email) async {
    if (_accessToken == null) return;

    if (name.trim().isEmpty || email.trim().isEmpty) {
      throw Exception('Name and Email are required and cannot be empty.');
    }

    try {
      await _apiService.updateProfile(_accessToken!, name.trim(), email.trim());
      await fetchUserProfile();
    } catch (e) {
      rethrow;
    }
  }

  // Token refresh logic every 10 minutes
  void startTokenRefreshTimer() {
    _tokenRefreshTimer?.cancel();
    _tokenRefreshTimer = Timer.periodic(const Duration(minutes: 9), (
      timer,
    ) async {
      if (_refreshToken != null) {
        try {
          final response = await _apiService.refreshToken(_refreshToken!);
          _accessToken = response['access'];
          _refreshToken = response['refresh'];
          notifyListeners();
        } catch (e) {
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
