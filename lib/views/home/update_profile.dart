import 'package:alpha/controller/auth_controller.dart';
import 'package:alpha/controller/profile_update_controller.dart';
import 'package:alpha/core/constants/colors.dart' show AppColors;
import 'package:alpha/core/widgets/custom_button.dart';
import 'package:alpha/views/home/widgets/text_field.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UpdateProfilePage extends StatelessWidget {
  const UpdateProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final controller = ProfileUpdateController();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final auth = Provider.of<UserAuthProvider>(context, listen: false);
          controller.initializeControllers(
            auth.user?.name ?? '',
            auth.user?.email ?? '',
          );
        });
        return controller;
      },
      child: Consumer<ProfileUpdateController>(
        builder: (context, controller, child) {
          return Scaffold(
            backgroundColor: AppColors.secondary,
            appBar: AppBar(
              title: Text(
                'Update Profile',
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
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back_ios_new,
                  color: AppColors.textColor,
                  size: 20,
                ),
                onPressed: () => Navigator.of(context).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.hintText.withOpacity(0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(
                  height: 1,
                  color: AppColors.hintText.withOpacity(0.2),
                ),
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.buttonColor.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.buttonColor.withOpacity(0.1),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.buttonColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.info_outline,
                            color: AppColors.buttonColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Profile Information',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Update your personal details to keep your profile current',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.hintText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Form(
                    key: controller.formKey,
                    child: Column(
                      children: [
                        CustomTextField(
                          controller: controller.nameController,
                          label: 'Full Name',
                          hint: 'Enter your full name',
                          icon: Icons.person_outline,
                          isRequired: true,
                        ),
                        const SizedBox(height: 24),
                        CustomTextField(
                          controller: controller.emailController,
                          label: 'Email Address',
                          hint: 'Enter your email address',
                          icon: Icons.email_outlined,
                          isRequired: true,
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(
                        Icons.security_outlined,
                        size: 16,
                        color: AppColors.hintText,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Your information is secure and will only be used for account purposes',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.hintText,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  MyCustomButton(
                    text: 'Update Profile',
                    onPressed: controller.isLoading
                        ? null
                        : () => controller.handleUpdateProfile(context),
                    isLoading: controller.isLoading,
                    icon: controller.isLoading
                        ? null
                        : const Icon(Icons.save_outlined, size: 18),
                    height: 52,
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton(
                      onPressed: controller.isLoading
                          ? null
                          : () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.hintText,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 24,
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
