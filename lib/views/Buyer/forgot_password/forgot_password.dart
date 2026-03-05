import 'package:flutter/material.dart';
import 'package:wood_service/core/constants/app_strings.dart';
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
          AppStrings.forgotPassword,
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: context.sp(18),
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
                        AppStrings.findYourAccount,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: context.sp(20),
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      AppStrings.enterEmailToReset,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: context.sp(14),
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
                        hintText: AppStrings.emailOrPhone,
                        onChanged: (value) {},
                        focusNode: _emailFocusNode,
                      ),
                    ),
                    SizedBox(height: context.h(40)),
                    CustomButtonUtils.login(
                      title: AppStrings.sendResetInstructions,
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
