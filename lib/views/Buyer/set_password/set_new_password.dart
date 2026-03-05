import 'package:flutter/material.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/views/Buyer/phone_verification/phone_verification.dart';
import 'package:wood_service/widgets/custom_button.dart';

class SetNewPasswordScreen extends StatefulWidget {
  const SetNewPasswordScreen({super.key});

  @override
  State<SetNewPasswordScreen> createState() => _SetNewPasswordScreenState();
}

class _SetNewPasswordScreenState extends State<SetNewPasswordScreen> {
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  double _strength = 0;
  String _strengthLabel = AppStrings.weak;

  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  void _checkPasswordStrength(String password) {
    double strength = 0;

    if (password.isEmpty) {
      strength = 0;
    } else if (password.length < 6) {
      strength = 0.25;
    } else if (password.length < 8) {
      strength = 0.5;
    } else if (password.contains(RegExp(r'[A-Z]')) &&
        password.contains(RegExp(r'[0-9]')) &&
        password.contains(RegExp(r'[!@#\$&*~]'))) {
      strength = 1.0;
    } else {
      strength = 0.75;
    }

    String label;
    if (strength <= 0.25) {
      label = AppStrings.weak;
    } else if (strength <= 0.5) {
      label = AppStrings.fair;
    } else if (strength <= 0.75) {
      label = AppStrings.good;
    } else {
      label = AppStrings.strong;
    }

    setState(() {
      _strength = strength;
      _strengthLabel = label;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color accentColor = const Color(0xFFB97A56);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF6F3),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black87, size: context.sp(24)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppStrings.setNewPassword,
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: context.sp(18),
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: context.paddingSym(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.newPassword,
              style: TextStyle(
                fontSize: context.sp(14),
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: context.h(6)),
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              onChanged: _checkPasswordStrength,
              style: TextStyle(fontSize: context.sp(16)),
              decoration: InputDecoration(
                hintText: AppStrings.enterNewPassword,
                filled: true,
                fillColor: accentColor.withOpacity(0.08),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: accentColor,
                    size: context.sp(22),
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
                contentPadding: context.paddingSym(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: context.borderRadius(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            SizedBox(height: context.h(12)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.passwordStrength,
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  _strengthLabel,
                  style: TextStyle(
                    fontSize: context.sp(13),
                    color: accentColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            SizedBox(height: context.h(6)),
            ClipRRect(
              borderRadius: context.borderRadius(4),
              child: LinearProgressIndicator(
                value: _strength,
                backgroundColor: Colors.grey.shade300,
                color: accentColor,
                minHeight: context.h(6),
              ),
            ),
            SizedBox(height: context.h(20)),
            Text(
              AppStrings.confirmNewPassword,
              style: TextStyle(
                fontSize: context.sp(14),
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: context.h(6)),
            TextField(
              controller: _confirmController,
              obscureText: _obscureConfirm,
              style: TextStyle(fontSize: context.sp(16)),
              decoration: InputDecoration(
                hintText: AppStrings.confirmNewPasswordHint,
                filled: true,
                fillColor: accentColor.withOpacity(0.08),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirm
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: accentColor,
                    size: context.sp(22),
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureConfirm = !_obscureConfirm;
                    });
                  },
                ),
                contentPadding: context.paddingSym(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: context.borderRadius(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const Spacer(),
            CustomButtonUtils.login(
              title: AppStrings.resetPassword,
              backgroundColor: AppColors.brightOrange,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PhoneVerificationScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
