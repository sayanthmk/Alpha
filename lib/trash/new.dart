// import 'dart:developer';

// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'dart:async';
// import 'package:shared_preferences/shared_preferences.dart';

// class ApiService {
//   static const String baseUrl =
//       'https://warrantykeeper.thealphagency.com/apis/v1/';

//   static Future<Map<String, dynamic>> login(
//     String username,
//     String password,
//   ) async {
//     try {
//       final response = await http.post(
//         Uri.parse('${baseUrl}login'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'username': username, 'password': password}),
//       );

//       return jsonDecode(response.body);
//     } catch (e) {
//       return {'error': true, 'message': 'Network error: $e'};
//     }
//   }

//   static Future<Map<String, dynamic>> refreshToken(String refreshToken) async {
//     try {
//       final response = await http.post(
//         Uri.parse('${baseUrl}refresh_token'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'refresh': refreshToken}),
//       );

//       return jsonDecode(response.body);
//     } catch (e) {
//       return {'error': true, 'message': 'Network error: $e'};
//     }
//   }

//   static Future<Map<String, dynamic>> logout(String refreshToken) async {
//     try {
//       final response = await http.post(
//         Uri.parse('${baseUrl}logout'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'refresh': refreshToken}),
//       );

//       return {'error': false, 'message': 'Logged out successfully'};
//     } catch (e) {
//       return {'error': true, 'message': 'Network error: $e'};
//     }
//   }

//   static Future<Map<String, dynamic>> getUserInfo(String accessToken) async {
//     try {
//       final response = await http.get(
//         Uri.parse('${baseUrl}user_info'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $accessToken',
//         },
//       );

//       return jsonDecode(response.body);
//     } catch (e) {
//       return {'error': true, 'message': 'Network error: $e'};
//     }
//   }

//   static Future<Map<String, dynamic>> updateProfile(
//     String accessToken,
//     String name,
//     String email,
//   ) async {
//     try {
//       log('$accessToken,$name,$email');
//       final response = await http.post(
//         Uri.parse('${baseUrl}update_profile'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $accessToken',
//         },
//         body: jsonEncode({'name': name, 'email': email}),
//       );

//       return jsonDecode(response.body);
//     } catch (e) {
//       return {'error': true, 'message': 'Network error: $e'};
//     }
//   }
// }

// class TokenManager {
//   static Timer? _refreshTimer;

//   static void startTokenRefresh(
//     String refreshToken,
//     Function(String, String) onTokenRefreshed,
//   ) {
//     _refreshTimer?.cancel();
//     _refreshTimer = Timer.periodic(Duration(minutes: 10), (timer) async {
//       final result = await ApiService.refreshToken(refreshToken);
//       if (!result.containsKey('error') || result['error'] == false) {
//         final newAccessToken = result['access'];
//         final newRefreshToken = result['refresh'];
//         await _saveTokens(newAccessToken, newRefreshToken);
//         onTokenRefreshed(newAccessToken, newRefreshToken);
//       }
//     });
//   }

//   static void stopTokenRefresh() {
//     _refreshTimer?.cancel();
//   }

//   static Future<void> _saveTokens(
//     String accessToken,
//     String refreshToken,
//   ) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('access_token', accessToken);
//     await prefs.setString('refresh_token', refreshToken);
//   }

//   static Future<Map<String, String?>> getTokens() async {
//     final prefs = await SharedPreferences.getInstance();
//     return {
//       'access_token': prefs.getString('access_token'),
//       'refresh_token': prefs.getString('refresh_token'),
//     };
//   }

//   static Future<void> clearTokens() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove('access_token');
//     await prefs.remove('refresh_token');
//   }
// }

// class SplashScreen extends StatefulWidget {
//   @override
//   _SplashScreenState createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   @override
//   void initState() {
//     super.initState();
//     _checkLoginStatus();
//   }

//   _checkLoginStatus() async {
//     await Future.delayed(Duration(seconds: 2));
//     final tokens = await TokenManager.getTokens();

//     if (tokens['access_token'] != null && tokens['refresh_token'] != null) {
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(
//           builder: (context) => DashboardScreen(
//             accessToken: tokens['access_token']!,
//             refreshToken: tokens['refresh_token']!,
//           ),
//         ),
//       );
//     } else {
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => LoginScreen()),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.blue,
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.lock, size: 80, color: Colors.white),
//             SizedBox(height: 20),
//             Text(
//               'Auth App',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             SizedBox(height: 20),
//             CircularProgressIndicator(color: Colors.white),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class LoginScreen extends StatefulWidget {
//   @override
//   _LoginScreenState createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final _usernameController = TextEditingController(text: '9999999999');
//   final _passwordController = TextEditingController(text: 'Alpha@2025');
//   bool _isLoading = false;
//   bool _obscurePassword = true;

//   @override
//   void dispose() {
//     _usernameController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }

//   _login() async {
//     if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
//       _showMessage('Please fill all fields');
//       return;
//     }

//     setState(() {
//       _isLoading = true;
//     });

//     final result = await ApiService.login(
//       _usernameController.text,
//       _passwordController.text,
//     );

//     setState(() {
//       _isLoading = false;
//     });

//     if (result['error'] == false) {
//       final accessToken = result['token']['access_token'];
//       final refreshToken = result['token']['refresh_token'];

//       // Save tokens
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setString('access_token', accessToken);
//       await prefs.setString('refresh_token', refreshToken);

//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(
//           builder: (context) => DashboardScreen(
//             accessToken: accessToken,
//             refreshToken: refreshToken,
//           ),
//         ),
//       );
//     } else {
//       _showMessage(result['message'] ?? 'Login failed');
//     }
//   }

//   _showMessage(String message) {
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(SnackBar(content: Text(message)));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       body: SafeArea(
//         child: Center(
//           child: SingleChildScrollView(
//             padding: EdgeInsets.all(20),
//             child: Card(
//               elevation: 8,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(15),
//               ),
//               child: Padding(
//                 padding: EdgeInsets.all(30),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(Icons.lock_outline, size: 80, color: Colors.blue),
//                     SizedBox(height: 30),
//                     Text(
//                       'Welcome Back',
//                       style: TextStyle(
//                         fontSize: 28,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.grey[800],
//                       ),
//                     ),
//                     SizedBox(height: 10),
//                     Text(
//                       'Please sign in to your account',
//                       style: TextStyle(fontSize: 16, color: Colors.grey[600]),
//                     ),
//                     SizedBox(height: 40),
//                     TextField(
//                       controller: _usernameController,
//                       decoration: InputDecoration(
//                         labelText: 'Username',
//                         prefixIcon: Icon(Icons.person),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: 20),
//                     TextField(
//                       controller: _passwordController,
//                       obscureText: _obscurePassword,
//                       decoration: InputDecoration(
//                         labelText: 'Password',
//                         prefixIcon: Icon(Icons.lock),
//                         suffixIcon: IconButton(
//                           icon: Icon(
//                             _obscurePassword
//                                 ? Icons.visibility
//                                 : Icons.visibility_off,
//                           ),
//                           onPressed: () {
//                             setState(() {
//                               _obscurePassword = !_obscurePassword;
//                             });
//                           },
//                         ),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: 30),
//                     SizedBox(
//                       width: double.infinity,
//                       height: 50,
//                       child: ElevatedButton(
//                         onPressed: _isLoading ? null : _login,
//                         style: ElevatedButton.styleFrom(
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                         ),
//                         child: _isLoading
//                             ? CircularProgressIndicator(color: Colors.white)
//                             : Text('Login', style: TextStyle(fontSize: 18)),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class DashboardScreen extends StatefulWidget {
//   final String accessToken;
//   final String refreshToken;

//   DashboardScreen({required this.accessToken, required this.refreshToken});

//   @override
//   _DashboardScreenState createState() => _DashboardScreenState();
// }

// class _DashboardScreenState extends State<DashboardScreen> {
//   late String _accessToken;
//   late String _refreshToken;
//   Map<String, dynamic>? _userInfo;
//   bool _isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _accessToken = widget.accessToken;
//     _refreshToken = widget.refreshToken;
//     _loadUserInfo();
//     _startTokenRefresh();
//   }

//   @override
//   void dispose() {
//     TokenManager.stopTokenRefresh();
//     super.dispose();
//   }

//   _startTokenRefresh() {
//     TokenManager.startTokenRefresh(_refreshToken, (
//       newAccessToken,
//       newRefreshToken,
//     ) {
//       setState(() {
//         _accessToken = newAccessToken;
//         _refreshToken = newRefreshToken;
//       });
//     });
//   }

//   _loadUserInfo() async {
//     final result = await ApiService.getUserInfo(_accessToken);

//     setState(() {
//       _isLoading = false;
//       if (result['error'] != true) {
//         _userInfo = result;
//       }
//     });
//   }

//   _logout() async {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Logout'),
//         content: Text('Are you sure you want to logout?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () async {
//               Navigator.pop(context);

//               await ApiService.logout(_refreshToken);
//               await TokenManager.clearTokens();
//               TokenManager.stopTokenRefresh();

//               Navigator.pushAndRemoveUntil(
//                 context,
//                 MaterialPageRoute(builder: (context) => LoginScreen()),
//                 (route) => false,
//               );
//             },
//             child: Text('Logout'),
//           ),
//         ],
//       ),
//     );
//   }

//   _showUpdateProfile() {
//     final nameController = TextEditingController(
//       text: _userInfo?['name'] ?? '',
//     );
//     final emailController = TextEditingController(
//       text: _userInfo?['email'] ?? '',
//     );

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Update Profile'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             TextField(
//               controller: nameController,
//               decoration: InputDecoration(
//                 labelText: 'Name',
//                 border: OutlineInputBorder(),
//               ),
//             ),
//             SizedBox(height: 15),
//             TextField(
//               controller: emailController,
//               decoration: InputDecoration(
//                 labelText: 'Email',
//                 border: OutlineInputBorder(),
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () async {
//               Navigator.pop(context);

//               final result = await ApiService.updateProfile(
//                 _accessToken,
//                 nameController.text,
//                 emailController.text,
//               );

//               if (result['error'] != true) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text('Profile updated successfully')),
//                 );
//                 _loadUserInfo();
//               } else {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text(result['message'] ?? 'Update failed')),
//                 );
//               }
//             },
//             child: Text('Update'),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Dashboard'),
//         actions: [IconButton(icon: Icon(Icons.logout), onPressed: _logout)],
//       ),
//       body: _isLoading
//           ? Center(child: CircularProgressIndicator())
//           : RefreshIndicator(
//               onRefresh: () async {
//                 setState(() {
//                   _isLoading = true;
//                 });
//                 await _loadUserInfo();
//               },
//               child: SingleChildScrollView(
//                 physics: AlwaysScrollableScrollPhysics(),
//                 padding: EdgeInsets.all(20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Card(
//                       elevation: 4,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(15),
//                       ),
//                       child: Padding(
//                         padding: EdgeInsets.all(20),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               children: [
//                                 CircleAvatar(
//                                   radius: 30,
//                                   backgroundColor: Colors.blue,
//                                   child: Text(
//                                     _userInfo?['name']
//                                             ?.substring(0, 1)
//                                             .toUpperCase() ??
//                                         'U',
//                                     style: TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 24,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                                 SizedBox(width: 20),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         'Welcome Back!',
//                                         style: TextStyle(
//                                           fontSize: 18,
//                                           color: Colors.grey[600],
//                                         ),
//                                       ),
//                                       Text(
//                                         _userInfo?['name'] ?? 'User',
//                                         style: TextStyle(
//                                           fontSize: 24,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: 20),
//                             Divider(),
//                             SizedBox(height: 10),
//                             _buildInfoRow(
//                               Icons.email,
//                               'Email',
//                               _userInfo?['email'] ?? 'N/A',
//                             ),
//                             SizedBox(height: 10),
//                             _buildInfoRow(
//                               Icons.phone,
//                               'Mobile',
//                               _userInfo?['mobile'] ?? 'N/A',
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: 20),
//                     Card(
//                       elevation: 4,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(15),
//                       ),
//                       child: Padding(
//                         padding: EdgeInsets.all(20),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Actions',
//                               style: TextStyle(
//                                 fontSize: 20,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                             SizedBox(height: 15),
//                             ListTile(
//                               leading: CircleAvatar(
//                                 backgroundColor: Colors.blue[100],
//                                 child: Icon(Icons.edit, color: Colors.blue),
//                               ),
//                               title: Text('Update Profile'),
//                               subtitle: Text('Change your name and email'),
//                               trailing: Icon(Icons.arrow_forward_ios),
//                               onTap: _showUpdateProfile,
//                             ),
//                             ListTile(
//                               leading: CircleAvatar(
//                                 backgroundColor: Colors.green[100],
//                                 child: Icon(Icons.refresh, color: Colors.green),
//                               ),
//                               title: Text('Refresh Data'),
//                               subtitle: Text('Reload your profile information'),
//                               trailing: Icon(Icons.arrow_forward_ios),
//                               onTap: () {
//                                 setState(() {
//                                   _isLoading = true;
//                                 });
//                                 _loadUserInfo();
//                               },
//                             ),
//                             ListTile(
//                               leading: CircleAvatar(
//                                 backgroundColor: Colors.red[100],
//                                 child: Icon(Icons.logout, color: Colors.red),
//                               ),
//                               title: Text('Logout'),
//                               subtitle: Text('Sign out of your account'),
//                               trailing: Icon(Icons.arrow_forward_ios),
//                               onTap: _logout,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: 20),
//                     Card(
//                       elevation: 4,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(15),
//                       ),
//                       child: Padding(
//                         padding: EdgeInsets.all(20),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               children: [
//                                 Icon(Icons.info, color: Colors.blue),
//                                 SizedBox(width: 10),
//                                 Text(
//                                   'Token Status',
//                                   style: TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: 10),
//                             Text(
//                               'Token automatically refreshes every 10 minutes',
//                               style: TextStyle(color: Colors.grey[600]),
//                             ),
//                             SizedBox(height: 5),
//                             Row(
//                               children: [
//                                 Icon(
//                                   Icons.check_circle,
//                                   color: Colors.green,
//                                   size: 16,
//                                 ),
//                                 SizedBox(width: 5),
//                                 Text(
//                                   'Active',
//                                   style: TextStyle(
//                                     color: Colors.green,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Row(
//       children: [
//         Icon(icon, color: Colors.grey[600], size: 20),
//         SizedBox(width: 10),
//         Text(
//           '$label: ',
//           style: TextStyle(
//             fontWeight: FontWeight.w500,
//             color: Colors.grey[700],
//           ),
//         ),
//         Expanded(
//           child: Text(value, style: TextStyle(color: Colors.grey[800])),
//         ),
//       ],
//     );
//   }
// }
