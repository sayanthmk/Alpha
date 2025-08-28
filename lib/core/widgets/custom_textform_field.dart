import 'package:alpha/controller/textform_provider.dart';
import 'package:alpha/core/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CustomTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final String? hintText;
  final bool obscureText;
  final bool isPasswordField;
  final TextInputType? keyboardType;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;

  const CustomTextFormField({
    super.key,
    required this.controller,
    required this.labelText,
    this.hintText,
    this.obscureText = false,
    this.isPasswordField = false,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: TextStyle(
            color: AppColors.textColor,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Consumer<CustomTextFormFieldProvider>(
          builder: (context, provider, child) {
            bool shouldObscure = isPasswordField
                ? provider.isObscureText
                : obscureText;

            Widget? finalSuffixIcon = suffixIcon;
            if (isPasswordField) {
              finalSuffixIcon = IconButton(
                icon: Icon(
                  provider.isObscureText
                      ? Icons.visibility
                      : Icons.visibility_off,
                  color: AppColors.hintText,
                ),
                onPressed: provider.togglePasswordVisibility,
              );
            }

            return TextFormField(
              controller: controller,
              obscureText: shouldObscure,
              keyboardType: keyboardType,
              validator: validator,
              onChanged: onChanged,
              style: TextStyle(color: AppColors.textColor, fontSize: 16),
              decoration: InputDecoration(
                hintText: hintText ?? labelText,
                hintStyle: TextStyle(color: AppColors.hintText, fontSize: 16),
                prefixIcon: prefixIcon,
                suffixIcon: finalSuffixIcon,
                filled: true,
                fillColor: AppColors.secondary,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.hintText.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.hintText.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.buttonColor,
                    width: 2,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.red, width: 1),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.red, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
