// Enhanced ProfileUpdateController
import 'package:alpha/controller/auth_controller.dart';
import 'package:alpha/core/widgets/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileUpdateController extends ChangeNotifier {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  TextEditingController get nameController => _nameController;
  TextEditingController get emailController => _emailController;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void initializeControllers(String name, String email) {
    nameController.text = name;
    emailController.text = email;

    if (nameController.text.isEmpty || nameController.text == '9999999999') {
      nameController.text = '';
    }

    if (emailController.text.isEmpty) {
      emailController.text = '';
    }
  }

  Future<void> handleUpdateProfile(BuildContext context) async {
    if (nameController.text.trim().isEmpty) {
      CustomSnackBar.show(
        context,
        message: 'Full name is required',
        isError: true,
      );
      return;
    }

    if (emailController.text.trim().isEmpty) {
      CustomSnackBar.show(
        context,
        message: 'Email address is required',
        isError: true,
      );
      return;
    }

    if (!RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    ).hasMatch(emailController.text.trim())) {
      CustomSnackBar.show(
        context,
        message: 'Please enter a valid email address',
        isError: true,
      );
      return;
    }

    setLoading(true);

    try {
      final auth = Provider.of<UserAuthProvider>(context, listen: false);
      await auth.updateProfile(
        nameController.text.trim(),
        emailController.text.trim(),
      );

      CustomSnackBar.show(context, message: 'Profile updated successfully!');

      Navigator.of(context).pop();
    } catch (e) {
      CustomSnackBar.show(
        context,
        message: 'Failed to update profile: $e',
        isError: true,
      );
    } finally {
      setLoading(false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}
