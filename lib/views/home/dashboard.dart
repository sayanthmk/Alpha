import 'package:alpha/controller/auth_controller.dart';
import 'package:alpha/core/constants/colors.dart';
import 'package:alpha/core/widgets/custom_alert_dialog.dart';
import 'package:alpha/core/widgets/custom_button.dart';
import 'package:alpha/views/home/update_profile.dart';
import 'package:alpha/views/home/widgets/divider.dart';
import 'package:alpha/views/home/widgets/profile_item.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<UserAuthProvider>(
        context,
        listen: false,
      );
      authProvider.fetchUserProfile();
    });

    return Scaffold(
      backgroundColor: AppColors.secondary,
      appBar: AppBar(
        title: Text(
          'Dashboard',
          style: TextStyle(
            color: AppColors.textColor,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.secondary,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.hintText.withAlpha(2)),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: Icon(Icons.logout_outlined, color: AppColors.textColor),
              onPressed: () async {
                // Show custom alert dialog
                final bool? shouldLogout = await context.showCustomAlert(
                  title: 'Logout Confirmation',
                  content:
                      'Are you sure you want to logout? You will need to sign in again to access your account.',
                  confirmText: 'Logout',
                  cancelText: 'Stay',
                  icon: Icons.logout_outlined,
                  iconColor: Colors.red,
                  isDestructive: true,
                );

                if (shouldLogout == true) {
                  await Provider.of<UserAuthProvider>(
                    context,
                    listen: false,
                  ).logout();
                }
              },
              tooltip: 'Logout',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.hintText.withAlpha(1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Consumer<UserAuthProvider>(
        builder: (context, auth, child) {
          if (auth.user == null) {
            return Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.buttonColor,
                ),
                strokeWidth: 3,
              ),
            );
          }

          final user = auth.user!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profile Information',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Manage your personal information',
                  style: TextStyle(fontSize: 14, color: AppColors.hintText),
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.hintText.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border: Border.all(
                      color: AppColors.hintText.withOpacity(0.1),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        ProfileItem(
                          icon: Icons.person_outline,
                          label: 'Full Name',
                          value: user.name.isEmpty ? "Not set" : user.name,
                          isEmpty: user.name.isEmpty,
                        ),
                        CustomDivider(),
                        ProfileItem(
                          icon: Icons.email_outlined,
                          label: 'Email Address',
                          value: user.email.isEmpty ? "Not set" : user.email,
                          isEmpty: user.email.isEmpty,
                        ),
                        CustomDivider(),
                        ProfileItem(
                          icon: Icons.phone_outlined,
                          label: 'Mobile Number',
                          value: user.mobile,
                          isEmpty: false,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                MyCustomButton(
                  text: 'Update Profile',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const UpdateProfilePage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  height: 52,
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}
