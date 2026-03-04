import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/app/app_theme_provider.dart';
import 'package:wood_service/app/index.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/selller_setting_provider.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/setting_data/seller_settings_repository.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/status/seller_stats_screen.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/Seller_Ads_Own_Products/seller_own_ads_screen.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/uploaded_products_screen.dart';
import 'package:wood_service/views/splash/splash_screen.dart';
import 'package:wood_service/widgets/custom_appbar.dart';
import 'package:wood_service/widgets/shop_widgets.dart';

class SellerSettingsScreen extends StatelessWidget {
  const SellerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          SellerSettingsProvider(locator<SellerSettingsRepository>()),
      child: const _SellerSettingsScreenContent(),
    );
  }
}

class _SellerSettingsScreenContent extends StatelessWidget {
  const _SellerSettingsScreenContent();

  void _showLogoutDialog(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog(
      context: context,
      builder: (ctx) => Consumer<SellerSettingsProvider>(
        builder: (context, provider, child) {
          return AlertDialog(
            backgroundColor: colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: context.borderRadius(20),
            ),
            title: Row(
              children: [
                Icon(Icons.logout_rounded, color: colorScheme.error, size: context.sp(26)),
                SizedBox(width: context.w(12)),
                Text(
                  AppStrings.confirmLogout,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            content: Text(
              AppStrings.areYouSureLogout,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  AppStrings.cancel,
                  style: TextStyle(color: colorScheme.primary),
                ),
              ),
              FilledButton(
                onPressed: provider.isLoading
                    ? null
                    : () async {
                        Navigator.pop(ctx);
                        final success = await provider.logout();
                        if (success && context.mounted) {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const OnboardingScreen(),
                            ),
                            (route) => false,
                          );
                        } else if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(AppStrings.logoutFailed),
                              backgroundColor: colorScheme.error,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.error,
                  foregroundColor: colorScheme.onError,
                  shape: RoundedRectangleBorder(
                    borderRadius: context.borderRadius(12),
                  ),
                ),
                child: provider.isLoading
                    ? SizedBox(
                        width: context.w(22),
                        height: context.h(22),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.onError,
                        ),
                      )
                    : const Text(AppStrings.logout),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: CustomAppBar(
        title: AppStrings.settings,
        showBackButton: false,
        actions: [
          Consumer<SellerSettingsProvider>(
            builder: (context, provider, _) => IconButton(
              icon: Icon(
                provider.isEditing ? Icons.close_rounded : Icons.edit_rounded,
                color: colorScheme.onSurface,
              ),
              tooltip: provider.isEditing ? AppStrings.cancel : AppStrings.editProfile,
              onPressed: () {
                if (provider.isEditing) {
                  provider.setEditing(false);
                } else {
                  provider.setEditing(true);
                }
              },
            ),
          ),
        ],
      ),
      body: Consumer<SellerSettingsProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && !provider.hasData) {
            return _buildLoadingState(context);
          }

          if (!provider.hasData) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.primaryGradient.colors.first,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    AppStrings.loading,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(context.w(20), context.h(16), context.w(20), context.h(32)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildShopHeaderCard(context, provider),
                SizedBox(height: context.h(24)),

                _buildQuickActionsSection(context, provider),
                SizedBox(height: context.h(24)),

                _buildMyAdsSection(context),
                SizedBox(height: context.h(24)),

                _buildMainInfoContainer(context, provider),
                SizedBox(height: context.h(24)),

                _buildSectionCard(
                  context,
                  title: AppStrings.shopBranding,
                  icon: Icons.palette_rounded,
                  child: _buildShopBrandingSection(context, provider),
                ),
                SizedBox(height: context.h(24)),

                _buildSectionCard(
                  context,
                  title: AppStrings.bankDetailsForPayouts,
                  icon: Icons.account_balance_rounded,
                  child: _buildBankDetailsSection(context, provider),
                ),
                SizedBox(height: context.h(24)),

                _buildSectionCard(
                  context,
                  title: AppStrings.businessDocumentsRequired,
                  icon: Icons.description_rounded,
                  child: _buildDocumentsSection(context, provider),
                ),
                SizedBox(height: context.h(24)),

                if (provider.isEditing) ...[
                  _buildSaveButton(context, provider),
                  SizedBox(height: context.h(24)),
                ],

                _buildPreferencesSection(context),
                SizedBox(height: context.h(24)),

                _buildLogoutSection(context, provider),
                SizedBox(height: context.h(32)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 52,
            height: 52,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Loading your shop',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Fetching your profile…',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSection(
    BuildContext context,
    SellerSettingsProvider provider,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: _buildQuickActionCard(
            context: context,
            title: 'Statistics',
            subtitle: 'View analytics',
            icon: Icons.analytics_rounded,
            // color: colorScheme.primary,
            color: colorScheme.onSurface.withOpacity(0.6),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SellerStatsScreen(),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildQuickActionCard(
            context: context,
            title: 'Products',
            subtitle: 'Manage items',
            icon: Icons.inventory_2_rounded,
            // color: colorScheme.primary,
            color: colorScheme.onSurface.withOpacity(0.6),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const UploadedProductsScreen(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colorScheme.outline.withOpacity(0.15)),
            boxShadow: [
              BoxShadow(
                color: colorScheme.outline.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.6),
                  // color: colorScheme.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShopHeaderCard(
    BuildContext context,
    SellerSettingsProvider provider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isVerified = provider.currentUser?.isVerified == true;
    final isActive = provider.currentUser?.isActive == true;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.outline.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: colorScheme.outline.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: (provider.shopLogo == null && provider.shopLogoUrl == null)
                  ? colorScheme.primary.withOpacity(0.6)
                  : null,
              shape: BoxShape.circle,
              border: Border.all(
                color: colorScheme.outline.withOpacity(0.2),
                width: 2,
              ),
            ),
            child: provider.shopLogo != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(36),
                    child: Image.file(provider.shopLogo!, fit: BoxFit.cover),
                  )
                : provider.shopLogoUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(36),
                    child: Image.network(
                      provider.shopLogoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.store_rounded,
                        color: colorScheme.primary,
                        size: 36,
                      ),
                    ),
                  )
                : Icon(
                    Icons.store_rounded,
                    color: colorScheme.primary,
                    size: 36,
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.currentUser?.shopName?.isNotEmpty == true
                      ? provider.currentUser!.shopName!
                      : 'Your Shop Name',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  provider.currentUser?.businessName?.isNotEmpty == true
                      ? provider.currentUser!.businessName!
                      : 'Business Name',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.7),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.email_outlined,
                      size: 14,
                      color: colorScheme.onSurface.withOpacity(0.7),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        provider.currentUser?.email ?? '—',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.7),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isVerified
                            ? colorScheme.primary
                                  .withOpacity(0.15)
                                  .withOpacity(0.15)
                            : colorScheme.primary
                                  .withOpacity(0.12)
                                  .withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isVerified
                              ? colorScheme.primary
                              : colorScheme.outline.withOpacity(0.12),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isVerified
                                ? Icons.verified_rounded
                                : Icons.schedule_rounded,
                            size: 14,
                            color: isVerified
                                ? colorScheme.primary
                                : colorScheme.onSurface.withOpacity(0.7),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isActive ? 'Active' : 'Pending',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isVerified
                                  ? colorScheme.primary
                                  : colorScheme.onSurface.withOpacity(0.7),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShopBannerSection(
    BuildContext context,
    SellerSettingsProvider provider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.image_rounded,
                    color: colorScheme.onSurface,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Shop Banner',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              if (provider.isEditing)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Edit',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: provider.isEditing ? () => provider.pickShopBanner() : null,
            child: Container(
              width: double.infinity,
              height: 150,
              decoration: BoxDecoration(
                color:
                    (provider.shopBanner == null &&
                        provider.shopBannerUrl == null)
                    ? colorScheme.primary.withOpacity(0.6)
                    : null,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
              ),
              child: provider.shopBanner != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        provider.shopBanner!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : provider.shopBannerUrl != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        provider.shopBannerUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _buildPlaceholderBanner(context),
                      ),
                    )
                  : _buildPlaceholderBanner(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderBanner(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate_rounded,
          size: 40,
          color: colorScheme.onSurface.withOpacity(0.7),
        ),
        const SizedBox(height: 8),
        Text(
          'Tap to upload banner',
          style: TextStyle(
            color: colorScheme.onSurface.withOpacity(0.7),
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.outline.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: colorScheme.outline.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: colorScheme.onSurface, size: 22),
              ),
              const SizedBox(width: 14),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildPersonalInfoSection(
    BuildContext context,
    SellerSettingsProvider provider,
  ) {
    return Column(
      children: [
        buildInfoField(
          context: context,
          label: AppStrings.name,
          controller: provider.nameController,
          icon: Icons.person_rounded,
          isEditing: provider.isEditing,
        ),
        const SizedBox(height: 16),
        buildInfoField(
          context: context,
          label: AppStrings.email,
          controller: provider.emailController,
          icon: Icons.email_rounded,
          isEditing: provider.isEditing,
        ),
        const SizedBox(height: 16),
        buildPhoneFieldWithCountryCode(
          context: context,
          label: AppStrings.phone,
          controller: provider.phoneController,
          isEditing: provider.isEditing,
          countryCode: provider.countryCode,
          onCountryCodeChanged: (code) => provider.countryCode = code,
        ),
      ],
    );
  }

  Widget _buildBusinessInfoSection(
    BuildContext context,
    SellerSettingsProvider provider,
  ) {
    return Column(
      children: [
        buildInfoField(
          context: context,
          label: 'Business Name',
          controller: provider.businessNameController,
          icon: Icons.business_rounded,
          isEditing: provider.isEditing,
        ),
        const SizedBox(height: 16),
        buildInfoField(
          context: context,
          label: 'Shop Name',
          controller: provider.shopNameController,
          icon: Icons.store_rounded,
          isEditing: provider.isEditing,
        ),
        const SizedBox(height: 16),
        buildInfoTextArea(
          context: context,
          label: 'Business Description',
          controller: provider.descriptionController,
          icon: Icons.description_rounded,
          isEditing: provider.isEditing,
        ),
        const SizedBox(height: 16),
        buildInfoField(
          context: context,
          label: 'Business Address',
          controller: provider.addressController,
          icon: Icons.location_on_rounded,
          isEditing: provider.isEditing,
        ),
      ],
    );
  }

  Widget _buildShopBrandingSection(
    BuildContext context,
    SellerSettingsProvider provider,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildImageUploader(
            context: context,
            label: 'Shop Logo',
            image: provider.shopLogo,
            imageUrl: provider.shopLogoUrl,
            onTap: provider.isEditing ? () => provider.pickShopLogo() : null,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildImageUploader(
            context: context,
            label: 'Shop Banner',
            image: provider.shopBanner,
            imageUrl: provider.shopBannerUrl,
            onTap: provider.isEditing ? () => provider.pickShopBanner() : null,
          ),
        ),
      ],
    );
  }

  Widget _buildImageUploader({
    required BuildContext context,
    required String label,
    required File? image,
    required String? imageUrl,
    required VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
            ),
            child: image != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(image, fit: BoxFit.cover),
                  )
                : imageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _buildPlaceholder(context, label),
                    ),
                  )
                : _buildPlaceholder(context, label),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholder(BuildContext context, String label) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          label.contains('Logo')
              ? Icons.add_photo_alternate_rounded
              : Icons.add_to_photos_rounded,
          color: colorScheme.onSurfaceVariant,
          size: 34,
        ),
        const SizedBox(height: 8),
        Text(
          label.contains('Logo') ? 'Upload logo' : 'Upload banner',
          style: TextStyle(
            fontSize: 13,
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildBankDetailsSection(
    BuildContext context,
    SellerSettingsProvider provider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colorScheme.primary.withOpacity(0.4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colorScheme.primary.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.security_rounded,
                size: 20,
                color: colorScheme.onSurface,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Your information is encrypted and secure.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        buildInfoField(
          context: context,
          label: 'IBAN',
          controller: provider.ibanController,
          icon: Icons.receipt_rounded,
          isEditing: provider.isEditing,
        ),
      ],
    );
  }

  Widget _buildDocumentsSection(
    BuildContext context,
    SellerSettingsProvider provider,
  ) {
    final user = provider.currentUser;
    return Column(
      children: [
        _buildDocumentItem(
          context: context,
          title: 'Business License',
          url: user?.businessLicense,
          icon: Icons.business_center_rounded,
        ),
        const SizedBox(height: 12),
        _buildDocumentItem(
          context: context,
          title: 'Tax Certificate',
          url: user?.taxCertificate,
          icon: Icons.receipt_long_rounded,
        ),
        const SizedBox(height: 12),
        _buildDocumentItem(
          context: context,
          title: 'Identity Proof',
          url: user?.identityProof,
          icon: Icons.badge_rounded,
        ),
      ],
    );
  }

  void _showDocumentViewer(BuildContext context, String title, String url) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isImage =
        url.toLowerCase().contains('.jpg') ||
        url.toLowerCase().contains('.jpeg') ||
        url.toLowerCase().contains('.png') ||
        url.toLowerCase().contains('.gif') ||
        url.toLowerCase().contains('.webp');

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    color: colorScheme.onSurface,
                    size: 28,
                  ),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Flexible(
              child: Container(
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colorScheme.outline.withOpacity(0.2),
                  ),
                ),
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.7,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: isImage
                      ? InteractiveViewer(
                          minScale: 0.5,
                          maxScale: 4,
                          child: Image.network(
                            url,
                            fit: BoxFit.contain,
                            loadingBuilder: (_, child, progress) =>
                                progress == null
                                ? child
                                : Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: CircularProgressIndicator(
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                  ),
                            errorBuilder: (_, __, ___) => Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                  'Failed to load image',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.description_rounded,
                                color: colorScheme.onSurfaceVariant,
                                size: 48,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Document available at link',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              SelectableText(
                                url,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentItem({
    required BuildContext context,
    required String title,
    required String? url,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final hasDocument = url != null && url.isNotEmpty;
    final colorScheme = theme.colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: hasDocument
            ? () => _showDocumentViewer(context, title, url)
            : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: hasDocument
                ? colorScheme.primary.withOpacity(0.3)
                : colorScheme.surface.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasDocument
                  ? colorScheme.primary.withOpacity(0.25)
                  : colorScheme.outline.withOpacity(0.15),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: hasDocument
                      ? colorScheme.primary.withOpacity(0.6)
                      : colorScheme.surface.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: hasDocument
                      ? colorScheme.onSurface
                      //  AppColors.primaryGradient.colors.first
                      : colorScheme.onSurface.withOpacity(0.7),
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasDocument ? 'Tap to view' : 'No document uploaded',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              if (hasDocument)
                Icon(
                  Icons.visibility_rounded,
                  color: colorScheme.primary,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMyAdsSection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.outline.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: colorScheme.outline.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.campaign_rounded,
                  color: colorScheme.onSurface,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Text(
                'My Ads',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Create and manage ads to reach more customers.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.7),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SellerOwnAdsScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.campaign_rounded, size: 20),
              label: const Text('Manage Ads'),
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainInfoContainer(
    BuildContext context,
    SellerSettingsProvider provider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: colorScheme.outline.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.info_rounded,
                  color: colorScheme.onSurface,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Text(
                'Shop Information',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (provider.isEditing || provider.shopBannerUrl != null) ...[
            _buildShopBannerSection(context, provider),
            const SizedBox(height: 20),
          ],
          _buildPersonalInfoSection(context, provider),
          const SizedBox(height: 20),
          _buildBusinessInfoSection(context, provider),
        ],
      ),
    );
  }

  Widget _buildPreferencesSection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final appTheme = context.watch<AppThemeProvider>();

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: colorScheme.outline.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Text(
              'Preferences',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.primary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
            child: Material(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                child: SwitchListTile(
                  secondary: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.dark_mode_outlined,
                      color: colorScheme.primary,
                      size: 24,
                    ),
                  ),
                  title: Text(
                    'Dark Mode',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  subtitle: Text(
                    appTheme.isSellerDarkMode ? 'Enabled' : 'Disabled',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  value: appTheme.isSellerDarkMode,
                  onChanged: (value) => appTheme.setDarkModeForSeller(value),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutSection(
    BuildContext context,
    SellerSettingsProvider provider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: colorScheme.outline.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Text(
              'Account',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.primary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
            child: Material(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: () => _showLogoutDialog(context),
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.logout_rounded,
                          color: colorScheme.onErrorContainer,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sign Out',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.error,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Sign out of your account',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: colorScheme.onSurfaceVariant,
                        size: 24,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(
    BuildContext context,
    SellerSettingsProvider provider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: provider.isLoading
            ? null
            : () async {
                final success = await provider.saveChanges();
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Profile updated successfully'),
                      backgroundColor: colorScheme.tertiary,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } else if (context.mounted && provider.errorMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(provider.errorMessage!),
                      backgroundColor: colorScheme.error,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: provider.isLoading
            ? SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colorScheme.onPrimary,
                ),
              )
            : Text(
                'Save Changes',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onPrimary,
                ),
              ),
      ),
    );
  }
}
