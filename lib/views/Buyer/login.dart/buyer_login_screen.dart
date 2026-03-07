import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/core/theme/app_text_style.dart';
import 'package:wood_service/views/Buyer/buyer_signup/buyer_signup.dart';
import 'package:wood_service/views/Buyer/forgot_password/forgot_password.dart';
import 'package:wood_service/views/Seller/data/views/seller_signup/registration_data/register_viewmodel.dart';
import 'package:wood_service/widgets/custom_button.dart';
import 'package:wood_service/widgets/custom_text_style.dart';
import 'package:wood_service/widgets/custom_textfield.dart';

class BuyerLoginScreen extends StatefulWidget {
  final String role;

  const BuyerLoginScreen({super.key, required this.role});

  @override
  State<BuyerLoginScreen> createState() => _BuyerLoginScreenState();
}

class _BuyerLoginScreenState extends State<BuyerLoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  AnimationController? _animController;
  Animation<double>? _fadeAnim;
  Animation<Offset>? _slideAnim;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeViewModel();
  }

  void _initializeViewModel() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final viewModel = context.read<RegisterViewModel>();
        // Set login role to buyer
        if (viewModel.loginRole != widget.role) {
          viewModel.loginRole = widget.role; // Sets to 'buyer'
        }
      }
    });
  }

  void _initializeAnimations() {
    // Initialize animations
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    _fadeAnim = CurvedAnimation(
      parent: _animController!,
      curve: Curves.easeInOut,
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.02),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController!, curve: Curves.easeOut));

    // Use WidgetsBinding to ensure safe animation start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _animController!.forward();
      }
    });
  }

  @override
  void dispose() {
    _animController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slideAnim;
    final fade = _fadeAnim;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.primary.withOpacity(0.06),
              colorScheme.surface,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Main content
              Center(
                child: SingleChildScrollView(
                  padding: context.paddingSym(
                    horizontal: context.responsiveValue(
                      mobile: 20,
                      tablet: 40,
                      desktop: 60,
                    ),
                    vertical: context.h(28),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: context.responsiveValue(
                        mobile: double.infinity,
                        tablet: 520,
                        desktop: 600,
                      ),
                    ),
                    child: _buildAnimatedContent(slide, fade),
                  ),
                ),
              ),

              // Custom back button in top-left corner
              Positioned(
                top: context.h(16),
                left: context.w(16),
                child: _buildBackButton(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(),
        borderRadius: BorderRadius.circular(context.r(12)),
        child: Container(
          padding: context.paddingAll(8),
          decoration: BoxDecoration(
            color: colorScheme.surface.withOpacity(0.9),
            borderRadius: BorderRadius.circular(context.r(12)),
            boxShadow: [
              BoxShadow(
                color: theme.shadowColor.withOpacity(0.1),
                blurRadius: 8,
                offset: Offset(0, context.h(2)),
              ),
            ],
          ),
          child: Icon(
            Icons.arrow_back_ios_new,
            size: context.sp(20),
            color: colorScheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedContent(
    Animation<Offset>? slide,
    Animation<double>? fade,
  ) {
    Widget content = Stack(
      children: [
        // Main content
        _buildLoginCard(),

        // Bottom signup text positioned at bottom
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: context.h(14)),
            child: AuthBottomText(
              questionText: AppStrings.dontHaveAccount,
              actionText: AppStrings.signUp,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BuyerSignupScreen(role: 'buyer'),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );

    if (slide != null && fade != null) {
      content = SlideTransition(
        position: slide,
        child: FadeTransition(opacity: fade, child: content),
      );
    }

    return content;
  }

  Widget _buildLoginCard() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Consumer<RegisterViewModel>(
      builder: (context, viewModel, child) {
        return Card(
          elevation: 18,
          color: colorScheme.surface,
          shape: RoundedRectangleBorder(borderRadius: context.borderRadius(16)),
          shadowColor: theme.shadowColor.withOpacity(0.06),
          child: Padding(
            padding: context.paddingSym(
              horizontal: context.w(22),
              vertical: context.h(56),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      height: context.h(54),
                      width: context.w(54),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? colorScheme.primary
                            : AppColors.brightOrange,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.primary.withOpacity(0.18),
                            blurRadius: 10,
                            offset: Offset(0, context.h(6)),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.shopping_cart_outlined,
                          color: colorScheme.onPrimary,
                          size: context.sp(28),
                        ),
                      ),
                    ),
                    SizedBox(width: context.w(12)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            AppStrings.welcomeBuyer,
                            type: CustomTextType.headingLittleLarge,
                            // color: colorScheme.primary,
                            // if theme is dark then color: colorScheme.onPrimary else color:
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? colorScheme.onPrimary
                                : AppColors.brightOrange,
                          ),
                          SizedBox(height: context.h(2)),
                          Text(
                            AppStrings.loginToContinue,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontSize: context.sp(13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: context.h(22)),

                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Email Field
                      CustomTextFormField.email(
                        controller: viewModel.loginEmailController,
                        hintText: AppStrings.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppStrings.emailRequired;
                          }
                          if (!value.contains('@')) {
                            return AppStrings.invalidEmail;
                          }
                          return null;
                        },
                        context: context,
                      ),
                      SizedBox(height: context.h(14)),

                      // Password Field
                      CustomTextFormField.password(
                        controller: viewModel.loginPasswordController,
                        hintText: AppStrings.password,
                        obscureText: viewModel.obscurePassword,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppStrings.passwordRequired;
                          }
                          if (value.length < 6) {
                            return AppStrings.passwordTooShort;
                          }
                          return null;
                        },
                        suffixIcon: IconButton(
                          icon: Icon(
                            viewModel.obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                          onPressed: viewModel.togglePasswordVisibility,
                        ),
                        context: context,
                      ),

                      SizedBox(height: context.h(10)),

                      // Forgot Password
                      Align(
                        alignment: Alignment.centerRight,
                        child: CustomButtonUtils.textButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const BuyerForgotPassword(),
                              ),
                            );
                          },
                          child: Text(
                            AppStrings.forgotPassword,
                            style: TextStyle(
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? colorScheme.onPrimary
                                  : AppColors.brightOrange,
                              fontWeight: FontWeight.w600,
                              fontSize: context.sp(14),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: context.h(6)),

                      // Login Button
                      SizedBox(
                        width: double.infinity,
                        child: CustomButtonUtils.login(
                          // color: colorScheme.primary,
                          color: colorScheme.onPrimary,
                          backgroundColor:
                              Theme.of(context).brightness == Brightness.dark
                              ? colorScheme.primary
                              : AppColors.brightOrange,
                          title: viewModel.isLoginLoading
                              ? AppStrings.loggingIn
                              : AppStrings.login,
                          onPressed: viewModel.isLoginLoading
                              ? null
                              : () => _handleLogin(context, viewModel),
                        ),
                      ),

                      // Error Message
                      if (viewModel.loginErrorMessage != null)
                        Padding(
                          padding: EdgeInsets.only(top: context.h(12)),
                          child: Text(
                            viewModel.loginErrorMessage!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontSize: context.sp(14),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),

                      SizedBox(height: context.h(18)),

                      // Divider with text
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: Theme.of(
                                context,
                              ).colorScheme.outline.withOpacity(0.5),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: context.w(12),
                            ),
                            child: Text(
                              AppStrings.orContinueWith,
                              style: AppCustomTextStyle.inputHint(context)
                                  .copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                    fontSize: context.sp(12),
                                  ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: Theme.of(
                                context,
                              ).colorScheme.outline.withOpacity(0.5),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: context.h(16)),
                    ],
                  ),
                ),

                SizedBox(height: context.h(12)),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleLogin(
    BuildContext context,
    RegisterViewModel viewModel,
  ) async {
    // Validate form
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    // Close keyboard
    FocusScope.of(context).unfocus();

    // Set login role to buyer
    viewModel.loginRole = 'buyer';

    // Call handleLogin which handles everything (loading, errors, navigation)
    try {
      await viewModel.handleLogin(context);
    } catch (e) {
      // Fallback error handling if handleLogin fails
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.loginError}: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

// Helper widget for bottom text
class AuthBottomText extends StatelessWidget {
  final String questionText;
  final String actionText;
  final VoidCallback onPressed;

  const AuthBottomText({
    super.key,
    required this.questionText,
    required this.actionText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(questionText, style: AppCustomTextStyle.inputHint(context)),
        GestureDetector(
          onTap: onPressed,
          child: Text(
            actionText,
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? colorScheme.primary
                  : AppColors.brightOrange,
              fontWeight: FontWeight.w600,
              fontSize: context.sp(14),
            ),
          ),
        ),
      ],
    );
  }
}
