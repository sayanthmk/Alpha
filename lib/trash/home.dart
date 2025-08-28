// import 'dart:async';
// import 'dart:convert';
// import 'package:alpha/controller/auth_controller.dart';
// import 'package:alpha/core/constants/data_api.dart';
// import 'package:alpha/models/user_model.dart';
// import 'package:alpha/services/auth_services.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:provider/provider.dart';

// Ensure you have these dependencies in your pubspec.yaml file:
// dependencies:
//   flutter:
//     sdk: flutter
//   provider: ^6.0.5
//   http: ^1.1.0

// Base URL for the APIs
// const String baseUrl = 'https://warrantykeeper.thealphagency.com/apis/v1/';

// // A simple model to represent user data
// class User {
//   final String name;
//   final String email;
//   final String mobile;

//   User({required this.name, required this.email, required this.mobile});

//   // Updated to handle the nested JSON structure from the user_info API
//   factory User.fromJson(Map<String, dynamic> json) {
//     final userProfile = json['user_profile'] as Map<String, dynamic>? ?? {};
//     final firstName = json['first_name'] as String? ?? '';
//     final lastName = json['last_name'] as String? ?? '';
//     final fullName = '$firstName $lastName'.trim();

//     return User(
//       name: fullName.isEmpty ? (json['username'] ?? '') : fullName,
//       email: json['email'] ?? '',
//       mobile: userProfile['mobile'] ?? '',
//     );
//   }
// }

// Service class for handling all API calls
// class ApiService {
//   final String baseUri;

//   ApiService(this.baseUri);

//   // API 1: Login
//   Future<Map<String, dynamic>> login(String username, String password) async {
//     final uri = Uri.parse('$baseUri/login');
//     final response = await http.post(
//       uri,
//       headers: {'Content-Type': 'application/json'},
//       body: json.encode({'username': username, 'password': password}),
//     );
//     print('Login API Response: ${response.body}');
//     if (response.statusCode == 200) {
//       return json.decode(response.body);
//     } else {
//       throw Exception('Failed to login. Status code: ${response.statusCode}');
//     }
//   }

//   // API 2: Refresh Token
//   Future<Map<String, dynamic>> refreshToken(String refreshToken) async {
//     final uri = Uri.parse('$baseUri/refresh_token');
//     final response = await http.post(
//       uri,
//       headers: {'Content-Type': 'application/json'},
//       body: json.encode({'refresh': refreshToken}),
//     );
//     print('Refresh Token API Response: ${response.body}');
//     if (response.statusCode == 200) {
//       return json.decode(response.body);
//     } else {
//       throw Exception(
//         'Failed to refresh token. Status code: ${response.statusCode}',
//       );
//     }
//   }

//   // API 3: Logout
//   Future<Map<String, dynamic>> logout(
//     String refreshToken,
//     String accessToken,
//   ) async {
//     final uri = Uri.parse('$baseUri/logout');
//     final response = await http.post(
//       uri,
//       headers: {
//         'Content-Type': 'application/json',
//         'Authorization': 'Bearer $accessToken',
//       },
//       body: json.encode({'refresh': refreshToken}),
//     );
//     print('Logout API Response: ${response.body}');
//     if (response.statusCode == 200) {
//       return json.decode(response.body);
//     } else {
//       throw Exception('Failed to logout. Status code: ${response.statusCode}');
//     }
//   }

//   // API 4: User Profile
//   Future<Map<String, dynamic>> getUserInfo(String accessToken) async {
//     final uri = Uri.parse('$baseUri/user_info');
//     final response = await http.get(
//       uri,
//       headers: {'Authorization': 'Bearer $accessToken'},
//     );
//     print('User Info API Response: ${response.body}');
//     if (response.statusCode == 200) {
//       // The user_info API returns a map directly, not with an 'error' key
//       return json.decode(response.body);
//     } else {
//       throw Exception(
//         'Failed to fetch user info. Status code: ${response.statusCode}',
//       );
//     }
//   }

//   // API 5: Update Profile
//   Future<Map<String, dynamic>> updateProfile(
//     String accessToken,
//     String name,
//     String email,
//   ) async {
//     final uri = Uri.parse('$baseUri/update_profile');
//     final response = await http.post(
//       uri,
//       headers: {
//         'Content-Type': 'application/json',
//         'Authorization': 'Bearer $accessToken',
//       },
//       body: json.encode({'name': name, 'email': email}),
//     );
//     print('Update Profile API Response: ${response.body}');
//     if (response.statusCode == 200) {
//       final responseData = json.decode(response.body);
//       // Check if the API returned an error
//       if (responseData['error'] == true) {
//         throw Exception(responseData['message'] ?? 'Failed to update profile');
//       }
//       return responseData;
//     } else {
//       throw Exception(
//         'Failed to update profile. Status code: ${response.statusCode}',
//       );
//     }
//   }
// }

// Provider for state management
// class UserAuthProvider with ChangeNotifier {
//   final ApiService _apiService = ApiService(baseUrl);
//   String? _accessToken;
//   String? _refreshToken;
//   User? _user;
//   Timer? _tokenRefreshTimer;

//   bool get isAuthenticated => _accessToken != null;
//   User? get user => _user;
//   String? get accessToken => _accessToken;
//   String? get refreshToken => _refreshToken;

//   // Login method
//   Future<void> login(String username, String password) async {
//     try {
//       final response = await _apiService.login(username, password);
//       // The login API has an 'error' key, so we can check it
//       if (!response['error']) {
//         _accessToken = response['token']['access_token'];
//         _refreshToken = response['token']['refresh_token'];
//         // In a real app, you would save these to SharedPreferences or secure storage.
//         startTokenRefreshTimer();
//         await fetchUserProfile();
//       } else {
//         throw Exception(response['message'] ?? 'Login failed');
//       }
//     } catch (e) {
//       print('Login Error: $e');
//       rethrow;
//     }
//     notifyListeners();
//   }

//   // Logout method
//   Future<void> logout() async {
//     try {
//       if (_refreshToken != null && _accessToken != null) {
//         await _apiService.logout(_refreshToken!, _accessToken!);
//       }
//     } catch (e) {
//       print('Logout Error: $e');
//     } finally {
//       _accessToken = null;
//       _refreshToken = null;
//       _user = null;
//       _tokenRefreshTimer?.cancel();
//       // In a real app, you would clear data from secure storage.
//       notifyListeners();
//     }
//   }

//   // Fetch user profile
//   Future<void> fetchUserProfile() async {
//     if (_accessToken == null) return;
//     try {
//       final response = await _apiService.getUserInfo(_accessToken!);
//       // We directly use the response since the user_info API doesn't have an 'error' key
//       _user = User.fromJson(response);
//     } catch (e) {
//       print('Fetch User Profile Error: $e');
//       _user = null; // Clear user data on failure
//     }
//     notifyListeners();
//   }

//   // Update user profile
//   Future<void> updateProfile(String name, String email) async {
//     if (_accessToken == null) return;

//     // Validate inputs before sending to API
//     if (name.trim().isEmpty || email.trim().isEmpty) {
//       throw Exception('Name and Email are required and cannot be empty.');
//     }

//     try {
//       await _apiService.updateProfile(_accessToken!, name.trim(), email.trim());
//       // Refresh user profile after successful update
//       await fetchUserProfile();
//     } catch (e) {
//       print('Update Profile Error: $e');
//       rethrow;
//     }
//   }

//   // Token refresh logic every 10 minutes
//   void startTokenRefreshTimer() {
//     _tokenRefreshTimer?.cancel(); // Cancel any existing timer
//     _tokenRefreshTimer = Timer.periodic(const Duration(minutes: 9), (
//       timer,
//     ) async {
//       print('Attempting to refresh token...');
//       if (_refreshToken != null) {
//         try {
//           final response = await _apiService.refreshToken(_refreshToken!);
//           _accessToken = response['access'];
//           _refreshToken = response['refresh'];
//           print('Token refreshed successfully!');
//           notifyListeners();
//         } catch (e) {
//           print('Failed to refresh token: $e. Logging out.');
//           logout();
//           timer.cancel();
//         }
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _tokenRefreshTimer?.cancel();
//     super.dispose();
//   }


// Main App Widget
// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider(
//       create: (context) => UserAuthProvider(),
//       child: MaterialApp(
//         title: 'Auth App',
//         theme: ThemeData(
//           primarySwatch: Colors.blue,
//           visualDensity: VisualDensity.adaptivePlatformDensity,
//         ),
//         home: Consumer<UserAuthProvider>(
//           builder: (context, auth, child) {
//             if (auth.isAuthenticated) {
//               return const DashboardScreen();
//             } else {
//               return const LoginScreen();
//             }
//           },
//         ),
//       ),
//     );
//   }


// Login Screen UI
// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   _LoginScreenState createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final TextEditingController _usernameController = TextEditingController(
//     text: '9999999999',
//   );
//   final TextEditingController _passwordController = TextEditingController(
//     text: 'Alpha@2025',
//   );
//   bool _isLoading = false;

//   Future<void> _handleLogin() async {
//     if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please enter username and password')),
//       );
//       return;
//     }

//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       await Provider.of<UserAuthProvider>(
//         context,
//         listen: false,
//       ).login(_usernameController.text, _passwordController.text);
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Login failed: $e')));
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Login')),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Center(
//           child: SingleChildScrollView(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 TextField(
//                   controller: _usernameController,
//                   decoration: const InputDecoration(
//                     labelText: 'Username',
//                     border: OutlineInputBorder(),
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 TextField(
//                   controller: _passwordController,
//                   decoration: const InputDecoration(
//                     labelText: 'Password',
//                     border: OutlineInputBorder(),
//                   ),
//                   obscureText: true,
//                 ),
//                 const SizedBox(height: 24),
//                 _isLoading
//                     ? const CircularProgressIndicator()
//                     : ElevatedButton(
//                         onPressed: _handleLogin,
//                         child: const Text('Login'),
//                       ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }


// Dashboard Screen UI
// class DashboardScreen extends StatefulWidget {
//   const DashboardScreen({super.key});

//   @override
//   _DashboardScreenState createState() => _DashboardScreenState();
// }

// class _DashboardScreenState extends State<DashboardScreen> {
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final authProvider = Provider.of<UserAuthProvider>(
//         context,
//         listen: false,
//       );
//       authProvider.fetchUserProfile();
//     });
//   }

//   void _showUpdateProfileDialog(UserAuthProvider auth) {
//     // Set default values or current user data
//     _nameController.text = auth.user?.name ?? '';
//     _emailController.text = auth.user?.email ?? '';

//     // If name is empty (username fallback), provide a more user-friendly default
//     if (_nameController.text.isEmpty || _nameController.text == '9999999999') {
//       _nameController.text = 'Your Name'; // Provide a default placeholder
//     }

//     // If email is empty, provide a placeholder
//     if (_emailController.text.isEmpty) {
//       _emailController.text =
//           'your.email@example.com'; // Provide a default placeholder
//     }

//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text('Update Profile'),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 controller: _nameController,
//                 decoration: const InputDecoration(
//                   labelText: 'Name*',
//                   hintText: 'Enter your full name',
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//               const SizedBox(height: 16),
//               TextField(
//                 controller: _emailController,
//                 decoration: const InputDecoration(
//                   labelText: 'Email*',
//                   hintText: 'Enter your email address',
//                   border: OutlineInputBorder(),
//                 ),
//                 keyboardType: TextInputType.emailAddress,
//               ),
//               const SizedBox(height: 8),
//               const Text(
//                 '* Required fields',
//                 style: TextStyle(fontSize: 12, color: Colors.grey),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//               child: const Text('Cancel'),
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 // Validate inputs
//                 if (_nameController.text.trim().isEmpty) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text('Name is required')),
//                   );
//                   return;
//                 }

//                 if (_emailController.text.trim().isEmpty) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text('Email is required')),
//                   );
//                   return;
//                 }

//                 // Basic email validation
//                 if (!_emailController.text.contains('@')) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                       content: Text('Please enter a valid email address'),
//                     ),
//                   );
//                   return;
//                 }

//                 try {
//                   await auth.updateProfile(
//                     _nameController.text.trim(),
//                     _emailController.text.trim(),
//                   );
//                   Navigator.of(context).pop();
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                       content: Text('Profile updated successfully!'),
//                       backgroundColor: Colors.green,
//                     ),
//                   );
//                 } catch (e) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(
//                       content: Text('Failed to update profile: $e'),
//                       backgroundColor: Colors.red,
//                     ),
//                   );
//                 }
//               },
//               child: const Text('Update'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Dashboard'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: () async {
//               await Provider.of<UserAuthProvider>(
//                 context,
//                 listen: false,
//               ).logout();
//             },
//           ),
//         ],
//       ),
//       body: Consumer<UserAuthProvider>(
//         builder: (context, auth, child) {
//           if (auth.user == null) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           final user = auth.user!;
//           return Center(
//             child: Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'User Profile Info',
//                     style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 16),
//                   Card(
//                     elevation: 4,
//                     child: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: [
//                               const Icon(Icons.person, color: Colors.blue),
//                               const SizedBox(width: 8),
//                               Expanded(
//                                 child: Text(
//                                   'Name: ${user.name.isEmpty ? "Not set" : user.name}',
//                                   style: const TextStyle(fontSize: 18),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 12),
//                           Row(
//                             children: [
//                               const Icon(Icons.email, color: Colors.blue),
//                               const SizedBox(width: 8),
//                               Expanded(
//                                 child: Text(
//                                   'Email: ${user.email.isEmpty ? "Not set" : user.email}',
//                                   style: const TextStyle(fontSize: 18),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 12),
//                           Row(
//                             children: [
//                               const Icon(Icons.phone, color: Colors.blue),
//                               const SizedBox(width: 8),
//                               Expanded(
//                                 child: Text(
//                                   'Mobile: ${user.mobile}',
//                                   style: const TextStyle(fontSize: 18),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//                   Center(
//                     child: ElevatedButton.icon(
//                       onPressed: () => _showUpdateProfileDialog(auth),
//                       icon: const Icon(Icons.edit),
//                       label: const Text('Update Profile'),
//                       style: ElevatedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 24,
//                           vertical: 12,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
