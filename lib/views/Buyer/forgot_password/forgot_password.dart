import 'package:flutter/material.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/views/Buyer/set_password/set_new_password.dart';
import 'package:wood_service/widgets/custom_button.dart';
import 'package:wood_service/widgets/custom_textfield.dart';

class BuyerForgotPassword extends StatefulWidget {
  const BuyerForgotPassword({super.key});

  @override
  State<BuyerForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<BuyerForgotPassword> {
  final TextEditingController _emailController = TextEditingController();
  final FocusNode _emailFocusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Forgot Password',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        centerTitle: true,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: context.paddingAll(
                  context.responsiveValue(mobile: 24, tablet: 32, desktop: 40),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: context.paddingOnly(
                        top: context.h(20),
                        bottom: context.h(5),
                      ),
                      child: Text(
                        'Find Your Account',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      'Enter your email address or phone number to reset your password',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Padding(
                      padding: context.paddingOnly(
                        top: context.h(4),
                        bottom: context.h(8),
                      ),
                      child: CustomTextFormField(
                        controller: _emailController,
                        hintText: 'Email address or phone number',
                        onChanged: (value) {},
                        focusNode: _emailFocusNode,
                      ),
                    ),
                    SizedBox(height: context.h(40)),
                    CustomButtonUtils.login(
                      title: 'Send Reset Instructions',
                      backgroundColor: colorScheme.primary,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => SetNewPasswordScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
