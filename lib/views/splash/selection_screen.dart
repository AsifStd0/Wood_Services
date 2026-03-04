import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/views/Buyer/login.dart/buyer_login_screen.dart';
import 'package:wood_service/views/Seller/data/views/seller_login/seller_login.dart';
import 'package:wood_service/widgets/custom_text_style.dart';

class SelectionScreen extends StatefulWidget {
  const SelectionScreen({super.key});

  @override
  State<SelectionScreen> createState() => _SelectionScreenState();
}

class _SelectionScreenState extends State<SelectionScreen>
    with SingleTickerProviderStateMixin {
  bool _showContent = false;
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scaleAnim = Tween<double>(
      begin: 0.96,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    Timer(const Duration(milliseconds: 150), () {
      if (mounted) {
        setState(() => _showContent = true);
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  ButtonStyle _filledButtonStyle(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ElevatedButton.styleFrom(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      elevation: 6,
      padding: EdgeInsets.symmetric(
        vertical: context.h(14),
        horizontal: context.w(20),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.r(14)),
      ),
      textStyle: AppCustomTextStyle.buttonText(context),
    );
  }

  ButtonStyle _outlinedButtonStyle(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return OutlinedButton.styleFrom(
      foregroundColor: colorScheme.primary,
      side: BorderSide(color: colorScheme.primary, width: 1.8),
      backgroundColor: colorScheme.surface,
      padding: EdgeInsets.symmetric(
        vertical: context.h(14),
        horizontal: context.w(20),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.r(14)),
      ),
      textStyle: AppCustomTextStyle.buttonText(
        context,
      ).copyWith(color: colorScheme.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final radius = BorderRadius.circular(context.r(20));

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.primary.withOpacity(0.14),
              colorScheme.surface,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: context.paddingSym(
                horizontal: context.responsiveValue(
                  mobile: 22,
                  tablet: 32,
                  desktop: 48,
                ),
                vertical: context.h(36),
              ),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 450),
                opacity: _showContent ? 1 : 0,
                child: SlideTransition(
                  position: _slideAnim,
                  child: ScaleTransition(
                    scale: _scaleAnim,
                    child: Container(
                      width: double.infinity,
                      constraints: BoxConstraints(
                        maxWidth: context.responsiveValue(
                          mobile: double.infinity,
                          tablet: 520,
                          desktop: 520,
                        ),
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: radius,
                        boxShadow: [
                          BoxShadow(
                            color: theme.shadowColor.withOpacity(0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: context.w(22),
                        vertical: context.h(28),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                height: context.h(64),
                                width: context.w(64),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: colorScheme.primary.withOpacity(
                                        0.28,
                                      ),
                                      blurRadius: 12,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.chair_outlined,
                                    color: colorScheme.onPrimary,
                                    size: context.sp(32),
                                  ),
                                ),
                              ),
                              SizedBox(width: context.w(14)),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.gigaHome,
                                    style: theme.textTheme.headlineSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: colorScheme.onSurface,
                                        ),
                                  ),
                                  SizedBox(height: context.h(2)),
                                  Text(
                                    AppStrings.findPerfectFurniture,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: context.h(30)),
                          Text(
                            AppStrings.chooseHowToUse,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontSize: context.sp(14),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: context.h(22)),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ElevatedButton(
                                style: _filledButtonStyle(context),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          BuyerLoginScreen(role: 'buyer'),
                                    ),
                                  );
                                },
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.shopping_cart_outlined,
                                          size: context.sp(20),
                                          color: colorScheme.onPrimary,
                                        ),
                                        SizedBox(width: context.w(10)),
                                        Text(
                                          AppStrings.imBuying,
                                          style:
                                              AppCustomTextStyle.buttonText(
                                                context,
                                              ).copyWith(
                                                color: colorScheme.onPrimary,
                                              ),
                                        ),
                                      ],
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      size: context.sp(16),
                                      color: colorScheme.onPrimary,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: context.h(14)),
                              OutlinedButton(
                                style: _outlinedButtonStyle(context),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          SellerLogin(role: 'seller'),
                                    ),
                                  );
                                },
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.storefront_outlined,
                                          size: context.sp(20),
                                          color: colorScheme.primary,
                                        ),
                                        SizedBox(width: context.w(10)),
                                        Text(
                                          AppStrings.imSelling,
                                          style:
                                              AppCustomTextStyle.buttonText(
                                                context,
                                              ).copyWith(
                                                color: colorScheme.primary,
                                              ),
                                        ),
                                      ],
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      size: context.sp(16),
                                      color: colorScheme.primary,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
