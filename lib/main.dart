import 'package:alpha/controller/auth_controller.dart';
import 'package:alpha/controller/login_controller.dart';
import 'package:alpha/controller/profile_update_controller.dart';
import 'package:alpha/controller/textform_provider.dart';
import 'package:alpha/views/auth/login.dart';
import 'package:alpha/views/home/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<UserAuthProvider>(
          create: (context) => UserAuthProvider(),
        ),
        ChangeNotifierProvider<LoginProvider>(
          create: (context) => LoginProvider(),
        ),
        ChangeNotifierProvider<ProfileUpdateController>(
          create: (context) => ProfileUpdateController(),
        ),
        ChangeNotifierProvider<CustomTextFormFieldProvider>(
          create: (context) => CustomTextFormFieldProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Auth App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        debugShowCheckedModeBanner: false,
        home: Consumer<UserAuthProvider>(
          builder: (context, auth, child) {
            if (auth.isAuthenticated) {
              return const DashboardScreen();
            } else {
              return const LoginScreen();
            }
          },
        ),
      ),
    );
  }
}
