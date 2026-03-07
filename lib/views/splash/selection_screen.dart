import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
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
  int? _hoveredButton; // 0: buyer, 1: seller, null: none
  bool _isBuyerPressed = false;
  bool _isSellerPressed = false;

  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scaleAnim = Tween<double>(
      begin: 0.92,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 1.0, curve: Curves.easeIn),
      ),
    );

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(context.r(24));

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.primary.withOpacity(0.18),
              colorScheme.surface,
              colorScheme.surface,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.3, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: context.paddingSym(
                horizontal: context.responsiveValue(
                  mobile: 20,
                  tablet: 32,
                  desktop: 48,
                ),
                vertical: context.h(32),
              ),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fadeAnim.value,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: ScaleTransition(scale: _scaleAnim, child: child),
                    ),
                  );
                },
                child: _buildMainCard(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainCard(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxWidth: context.responsiveValue(
          mobile: double.infinity,
          tablet: 560,
          desktop: 560,
        ),
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(context.r(28)),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.12),
            blurRadius: 32,
            offset: const Offset(0, 12),
            spreadRadius: -4,
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(
        horizontal: context.w(26),
        vertical: context.h(32),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildLogoHeader(context),
          SizedBox(height: context.h(32)),
          _buildWelcomeText(context),
          SizedBox(height: context.h(36)),
          _buildBuyerButton(context),
          SizedBox(height: context.h(16)),
          _buildSellerButton(context),
          SizedBox(height: context.h(24)),
          _buildFooterText(context),
        ],
      ),
    );
  }

  Widget _buildLogoHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          height: context.h(70),
          width: context.w(70),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                isDark ? AppColors.primary : AppColors.brightOrange,
                isDark
                    ? AppColors.primary.withOpacity(0.8)
                    : AppColors.brightOrange,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: (isDark ? AppColors.primary : AppColors.brightOrange)
                    .withOpacity(0.4),
                blurRadius: 16,
                offset: const Offset(0, 8),
                spreadRadius: -2,
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.chair_rounded,
              color: colorScheme.onPrimary,
              size: context.sp(36),
            ),
          ),
        ),
        SizedBox(width: context.w(18)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: [
                    isDark ? AppColors.primary : AppColors.brightOrange,
                    isDark
                        ? AppColors.primary.withOpacity(0.7)
                        : AppColors.brightOrange,
                  ],
                ).createShader(bounds),
                child: Text(
                  AppStrings.gigaHome,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: context.sp(28),
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(height: context.h(2)),
              Text(
                AppStrings.findPerfectFurniture,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: context.sp(14),
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeText(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.w(16),
            vertical: context.h(6),
          ),
          decoration: BoxDecoration(
            color: colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(context.r(30)),
          ),
          child: Text(
            '👋 WELCOME',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ),
        SizedBox(height: context.h(12)),
        Text(
          AppStrings.chooseHowToUse,
          style: theme.textTheme.titleMedium?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w600,
            fontSize: context.sp(18),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildBuyerButton(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isHovered = _hoveredButton == 0;
    final isPressed = _isBuyerPressed;

    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredButton = 0),
      onExit: (_) => setState(() => _hoveredButton = null),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isBuyerPressed = true),
        onTapUp: (_) => setState(() => _isBuyerPressed = false),
        onTapCancel: () => setState(() => _isBuyerPressed = false),

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          // transform: isPressed
          //     ? Matrix4.identity()..scale(0.98)
          //     : isHovered
          //         ? Matrix4.identity()..scale(1.02)
          //         : Matrix4.identity(),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  isDark ? AppColors.primary : AppColors.brightOrange,
                  isDark
                      ? AppColors.primary.withOpacity(0.8)
                      : AppColors.brightOrange,
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(context.r(18)),
              boxShadow: [
                if (isHovered || isPressed)
                  BoxShadow(
                    color: (isDark ? AppColors.primary : AppColors.brightOrange)
                        .withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                    spreadRadius: 0,
                  ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) =>
                          BuyerLoginScreen(role: 'buyer'),
                      transitionsBuilder: (_, animation, __, child) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                      transitionDuration: const Duration(milliseconds: 300),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(context.r(18)),
                splashColor: Colors.white.withOpacity(0.2),
                highlightColor: Colors.transparent,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    vertical: context.h(18),
                    horizontal: context.w(24),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(context.w(8)),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(context.r(12)),
                        ),
                        child: Icon(
                          Icons.shopping_cart_rounded,
                          color: colorScheme.onPrimary,
                          size: context.sp(22),
                        ),
                      ),
                      SizedBox(width: context.w(16)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.imBuying,
                              style: AppCustomTextStyle.buttonText(context)
                                  .copyWith(
                                    color: colorScheme.onPrimary,
                                    fontSize: context.sp(18),
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            SizedBox(height: context.h(4)),
                            Text(
                              'Find and purchase furniture',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onPrimary.withOpacity(0.8),
                                fontSize: context.sp(12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.all(context.w(6)),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          color: colorScheme.onPrimary,
                          size: context.sp(18),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSellerButton(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isHovered = _hoveredButton == 1;
    final isPressed = _isSellerPressed;

    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredButton = 1),
      onExit: (_) => setState(() => _hoveredButton = null),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isSellerPressed = true),
        onTapUp: (_) => setState(() => _isSellerPressed = false),
        onTapCancel: () => setState(() => _isSellerPressed = false),

        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          // transform: isPressed
          //     ? Matrix4.identity():.scale(0.98)
          //     : isHovered
          //         ? Matrix4.identity():.scale(1.02)
          //         : Matrix4.identity():,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  isDark ? AppColors.primary : AppColors.brightOrange,
                  isDark
                      ? AppColors.primary.withOpacity(0.8)
                      : AppColors.brightOrange,
                ].map((c) => c.withOpacity(0.1)).toList(),
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              border: Border.all(
                color: isDark ? AppColors.primary : AppColors.brightOrange,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(context.r(18)),
              boxShadow: [
                if (isHovered || isPressed)
                  BoxShadow(
                    color: (isDark ? AppColors.primary : AppColors.brightOrange)
                        .withOpacity(0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) => SellerLogin(role: 'seller'),
                      transitionsBuilder: (_, animation, __, child) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                      transitionDuration: const Duration(milliseconds: 300),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(context.r(18)),
                splashColor:
                    (isDark ? AppColors.primary : AppColors.brightOrange)
                        .withOpacity(0.1),
                highlightColor: Colors.transparent,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    vertical: context.h(18),
                    horizontal: context.w(24),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(context.w(8)),
                        decoration: BoxDecoration(
                          color:
                              (isDark
                                      ? AppColors.primary
                                      : AppColors.brightOrange)
                                  .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(context.r(12)),
                        ),
                        child: Icon(
                          Icons.storefront_rounded,
                          color: isDark
                              ? AppColors.primary
                              : AppColors.brightOrange,
                          size: context.sp(22),
                        ),
                      ),
                      SizedBox(width: context.w(16)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.imSelling,
                              style: AppCustomTextStyle.buttonText(context)
                                  .copyWith(
                                    color: isDark
                                        ? AppColors.primary
                                        : AppColors.brightOrange,
                                    fontSize: context.sp(18),
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            SizedBox(height: context.h(4)),
                            Text(
                              'List and sell your furniture',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: context.sp(12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.all(context.w(6)),
                        decoration: BoxDecoration(
                          color:
                              (isDark
                                      ? AppColors.primary
                                      : AppColors.brightOrange)
                                  .withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          color: isDark
                              ? AppColors.primary
                              : AppColors.brightOrange,
                          size: context.sp(18),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooterText(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Text(
      'Join thousands of buyers and sellers',
      style: theme.textTheme.bodySmall?.copyWith(
        color: colorScheme.onSurfaceVariant.withOpacity(0.7),
        fontSize: context.sp(12),
      ),
    );
  }
}
