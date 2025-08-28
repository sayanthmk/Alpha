import 'package:alpha/controller/auth_controller.dart';
import 'package:alpha/controller/login_controller.dart';
import 'package:alpha/core/constants/colors.dart';
import 'package:alpha/core/widgets/custom_button.dart';
import 'package:alpha/core/widgets/custom_snackbar.dart';
import 'package:alpha/core/widgets/custom_textform_field.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  // void _showSnackBar(
  //   BuildContext context,
  //   String message, {
  //   bool isError = false,
  // }) {
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(
  //       content: Text(message),
  //       backgroundColor: isError ? Colors.red : AppColors.buttonColor,
  //       behavior: SnackBarBehavior.floating,
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  //     ),
  //   );
  // }

  // Future<void> _handleLogin(BuildContext context) async {
  //   final loginProvider = Provider.of<LoginProvider>(context, listen: false);
  //   final authProvider = Provider.of<UserAuthProvider>(context, listen: false);

  //   if (loginProvider.usernameController.text.isEmpty ||
  //       loginProvider.passwordController.text.isEmpty) {
  //     _showSnackBar(
  //       context,
  //       'Please enter username and password',
  //       isError: true,
  //     );
  //     return;
  //   }

  //   loginProvider.setLoading(true);

  //   try {
  //     await authProvider.login(
  //       loginProvider.usernameController.text,
  //       loginProvider.passwordController.text,
  //     );
  //     _showSnackBar(context, 'Login successful!');
  //   } catch (e) {
  //     _showSnackBar(context, 'Login failed: $e', isError: true);
  //   } finally {
  //     loginProvider.setLoading(false);
  //   }
  // }
  // Future<void> _handleLogin(BuildContext context) async {
  //   final loginProvider = Provider.of<LoginProvider>(context, listen: false);
  //   final authProvider = Provider.of<UserAuthProvider>(context, listen: false);

  //   if (loginProvider.usernameController.text.isEmpty ||
  //       loginProvider.passwordController.text.isEmpty) {
  //     CustomSnackBar.show(
  //       context,
  //       message: 'Please enter username and password',
  //       isError: true,
  //     );
  //     return;
  //   }

  //   loginProvider.setLoading(true);

  //   try {
  //     await authProvider.login(
  //       loginProvider.usernameController.text,
  //       loginProvider.passwordController.text,
  //     );
  //     CustomSnackBar.show(context, message: 'Login successful!');
  //   } catch (e) {
  //     CustomSnackBar.show(context, message: 'Login failed: $e', isError: true);
  //   } finally {
  //     loginProvider.setLoading(false);
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LoginProvider(),
      child: Scaffold(
        backgroundColor: AppColors.secondary,
        appBar: AppBar(
          title: Text(
            'Login',
            style: TextStyle(
              color: AppColors.textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: AppColors.secondary,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColors.textColor),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Center(
              child: SingleChildScrollView(
                child: Consumer<LoginProvider>(
                  builder: (context, loginProvider, child) {
                    return Form(
                      key: loginProvider.formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // App Logo or Title
                          Text(
                            'Welcome Back',
                            style: TextStyle(
                              color: AppColors.textColor,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Sign in to continue',
                            style: TextStyle(
                              color: AppColors.hintText,
                              fontSize: 16,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 48),

                          // Username Field
                          CustomTextFormField(
                            controller: loginProvider.usernameController,
                            labelText: 'Username',
                            hintText: 'Enter your username',
                            keyboardType: TextInputType.text,
                            prefixIcon: Icon(
                              Icons.person_outline,
                              color: AppColors.hintText,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Password Field
                          CustomTextFormField(
                            controller: loginProvider.passwordController,
                            labelText: 'Password',
                            hintText: 'Enter your password',
                            obscureText: true,
                            prefixIcon: Icon(
                              Icons.lock_outline,
                              color: AppColors.hintText,
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Login Button
                          MyCustomButton(
                            text: 'Login',
                            onPressed: () async {
                              final loginProvider = Provider.of<LoginProvider>(
                                context,
                                listen: false,
                              );
                              final authProvider =
                                  Provider.of<UserAuthProvider>(
                                    context,
                                    listen: false,
                                  );

                              if (loginProvider
                                      .usernameController
                                      .text
                                      .isEmpty ||
                                  loginProvider
                                      .passwordController
                                      .text
                                      .isEmpty) {
                                CustomSnackBar.show(
                                  context,
                                  message: 'Please enter username and password',
                                  isError: true,
                                );
                                return;
                              }

                              loginProvider.setLoading(true);

                              try {
                                await authProvider.login(
                                  loginProvider.usernameController.text,
                                  loginProvider.passwordController.text,
                                );
                                CustomSnackBar.show(
                                  context,
                                  message: 'Login successful!',
                                );
                              } catch (e) {
                                CustomSnackBar.show(
                                  context,
                                  message: 'Login failed: $e',
                                  isError: true,
                                );
                              } finally {
                                loginProvider.setLoading(false);
                              }
                            },
                            isLoading: loginProvider.isLoading,
                            icon: Icon(
                              Icons.login,
                              size: 20,
                              color: AppColors.secondary,
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Forgot Password
                          TextButton(
                            onPressed: () {
                              // Add forgot password functionality
                            },
                            child: Text(
                              'Forgot Password?',
                              style: TextStyle(
                                color: AppColors.buttonColor,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
