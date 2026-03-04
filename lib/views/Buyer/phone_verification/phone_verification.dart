import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/views/Buyer/buyer_main/buyer_main.dart';
import 'package:wood_service/widgets/custom_button.dart';

class PhoneVerificationScreen extends StatefulWidget {
  const PhoneVerificationScreen({super.key});

  @override
  State<PhoneVerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<PhoneVerificationScreen> {
  TextEditingController codeController = TextEditingController();
  int _seconds = 30; // countdown timer
  late Timer _timer;
  bool _isResendAvailable = false;

  final Color accentColor = const Color(0xFFD97A28); // orange button color

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _seconds = 30;
    _isResendAvailable = false;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds == 0) {
        timer.cancel();
        setState(() {
          _isResendAvailable = true;
        });
      } else {
        setState(() {
          _seconds--;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF6F3),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppStrings.verification,
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: context.sp(18),
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: context.paddingSym(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.enterTheCode,
              style: TextStyle(
                fontSize: context.sp(20),
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: context.h(8)),
            Text(
              AppStrings.weSentVerificationCodeTo,
              style: TextStyle(fontSize: context.sp(14), color: Colors.black54),
            ),
            const Text(
              "elena.garcia@email.com",
              style: TextStyle(
                fontSize: 14,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: context.h(32)),

            // PIN input boxes
            PinCodeTextField(
              appContext: context,
              length: 5,
              controller: codeController,
              keyboardType: TextInputType.number,
              animationType: AnimationType.fade,
              cursorColor: Colors.black87,
              backgroundColor: AppColors.white,
              pinTheme: PinTheme(
                shape: PinCodeFieldShape.box,
                borderRadius: BorderRadius.circular(8),
                fieldHeight: 50,
                fieldWidth: 45,
                inactiveColor: Colors.grey.shade300,
                selectedColor: accentColor,
                activeColor: accentColor,
              ),
              onChanged: (value) {},
            ),
            SizedBox(height: context.h(16)),

            // Resend section
            Center(
              child: Column(
                children: [
                  Text(
                    "Didn’t receive code?",
                    style: TextStyle(
                      fontSize: context.sp(14),
                      color: Colors.black54,
                    ),
                  ),
                  SizedBox(height: context.h(4)),
                  GestureDetector(
                    onTap: _isResendAvailable ? _startTimer : null,
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: context.sp(14),
                          color: Colors.black87,
                        ),
                        children: [
                          TextSpan(
                            text: AppStrings.resendIn,
                            style: const TextStyle(color: Colors.black54),
                          ),
                          TextSpan(
                            text: _isResendAvailable
                                ? AppStrings.resendNow
                                : '$_seconds',
                            style: TextStyle(
                              color: accentColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: context.h(12)),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      AppStrings.changePhoneEmail,
                      style: TextStyle(
                        color: Colors.black54,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),

            // Verify button
            // Verify button
            CustomButtonUtils.login(
              title: AppStrings.verify,
              backgroundColor: AppColors.brightOrange,
              onPressed: () {
                // context.push('/main_buyer');
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) {
                      return BuyerMainScreen();
                    },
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
