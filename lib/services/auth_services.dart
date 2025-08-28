import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUri;

  ApiService(this.baseUri);

  // API 1: Login
  Future<Map<String, dynamic>> login(String username, String password) async {
    final uri = Uri.parse('$baseUri/login');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'username': username, 'password': password}),
    );
    print('Login API Response: ${response.body}');
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to login. Status code: ${response.statusCode}');
    }
  }

  // API 2: Refresh Token
  Future<Map<String, dynamic>> refreshToken(String refreshToken) async {
    final uri = Uri.parse('$baseUri/refresh_token');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'refresh': refreshToken}),
    );
    print('Refresh Token API Response: ${response.body}');
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception(
        'Failed to refresh token. Status code: ${response.statusCode}',
      );
    }
  }

  // API 3: Logout
  Future<Map<String, dynamic>> logout(
    String refreshToken,
    String accessToken,
  ) async {
    final uri = Uri.parse('$baseUri/logout');
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: json.encode({'refresh': refreshToken}),
    );
    print('Logout API Response: ${response.body}');
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to logout. Status code: ${response.statusCode}');
    }
  }

  // API 4: User Profile
  Future<Map<String, dynamic>> getUserInfo(String accessToken) async {
    final uri = Uri.parse('$baseUri/user_info');
    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $accessToken'},
    );
    print('User Info API Response: ${response.body}');
    if (response.statusCode == 200) {
      // The user_info API returns a map directly, not with an 'error' key
      return json.decode(response.body);
    } else {
      throw Exception(
        'Failed to fetch user info. Status code: ${response.statusCode}',
      );
    }
  }

  // API 5: Update Profile
  Future<Map<String, dynamic>> updateProfile(
    String accessToken,
    String name,
    String email,
  ) async {
    final uri = Uri.parse('$baseUri/update_profile');
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: json.encode({'name': name, 'email': email}),
    );
    print('Update Profile API Response: ${response.body}');
    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      // Check if the API returned an error
      if (responseData['error'] == true) {
        throw Exception(responseData['message'] ?? 'Failed to update profile');
      }
      return responseData;
    } else {
      throw Exception(
        'Failed to update profile. Status code: ${response.statusCode}',
      );
    }
  }
}
