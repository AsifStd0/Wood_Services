import 'dart:io';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/selller_setting_provider.dart';
import 'package:wood_service/widgets/custom_textfield.dart';

// Common widgets used in the seller settings screen

Widget buildShopHeader(BuildContext context, SellerSettingsProvider provider) {
  final colorScheme = Theme.of(context).colorScheme;
  return Container(
    padding: context.paddingAll(20),
    decoration: BoxDecoration(
      color: colorScheme.surface,
      borderRadius: context.borderRadius(16),
      boxShadow: [
        BoxShadow(
          color: colorScheme.shadow.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
      border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
    ),
    child: Row(
      children: [
        // Shop Logo
        Container(
          width: context.w(60),
          height: context.h(60),
          decoration: BoxDecoration(
            color: (provider.shopLogo == null && provider.shopLogoUrl == null)
                ? colorScheme.primary.withOpacity(0.8)
                : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: provider.shopLogo != null
              ? ClipRRect(
                  borderRadius: context.borderRadius(30),
                  child: Image.file(provider.shopLogo!, fit: BoxFit.cover),
                )
              : provider.shopLogoUrl != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: Image.network(
                    provider.shopLogoUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, error, stackTrace) {
                      return Icon(
                        Icons.store_rounded,
                        color: colorScheme.onPrimary,
                        size: context.sp(30),
                      );
                    },
                  ),
                )
              : Icon(Icons.store_rounded, color: colorScheme.onPrimary, size: context.sp(30)),
        ),
        SizedBox(width: context.w(8)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                provider.currentUser?.shopName?.isNotEmpty == true
                    ? provider.currentUser!.shopName!
                    : AppStrings.yourShopName,
                style: TextStyle(
                  fontSize: context.sp(18),
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              SizedBox(height: context.h(2)),
              Text(
                provider.currentUser?.businessName?.isNotEmpty == true
                    ? provider.currentUser!.businessName!
                    : AppStrings.businessNamePlaceholder,
                style: TextStyle(fontSize: context.sp(14), color: colorScheme.onSurfaceVariant),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: context.h(4)),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      provider.currentUser?.email ?? AppStrings.hintEmailPlaceholder,
                      style: TextStyle(
                        fontSize: context.sp(13),
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Container(
                    padding: context.paddingSym(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: provider.currentUser?.isVerified == true
                          ? AppColors.success.withOpacity(0.1)
                          : AppColors.warning.withOpacity(0.1),
                      borderRadius: context.borderRadius(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          provider.currentUser?.isVerified == true
                              ? Icons.verified_rounded
                              : Icons.pending_rounded,
                          size: context.sp(12),
                          color: provider.currentUser?.isVerified == true
                              ? AppColors.success
                              : AppColors.warning,
                        ),
                        SizedBox(width: context.w(4)),
                        Text(
                          provider.currentUser?.isVerified == true
                              ? AppStrings.verified
                              : AppStrings.pending,
                          style: TextStyle(
                            fontSize: context.sp(10),
                            color: provider.currentUser?.isVerified == true
                                ? AppColors.success
                                : AppColors.warning,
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

Widget buildInfoField({
  required BuildContext context,
  required String label,
  required TextEditingController controller,
  required IconData icon,
  required bool isEditing,
}) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          fontSize: context.sp(14),
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface.withOpacity(0.7),
        ),
      ),
      SizedBox(height: context.h(8)),
      CustomTextFormField(
        enabled: isEditing,
        prefixIcon: Icon(icon, color: colorScheme.onSurface.withOpacity(0.7)),
        controller: controller,
      ),
    ],
  );
}

/// Phone field with country code/flag (like signup). When not editing, shows code + number read-only.
Widget buildPhoneFieldWithCountryCode({
  required BuildContext context,
  required String label,
  required TextEditingController controller,
  required bool isEditing,
  required String countryCode,
  required ValueChanged<String> onCountryCodeChanged,
}) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          fontSize: context.sp(14),
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface.withOpacity(0.7),
        ),
      ),
      SizedBox(height: context.h(8)),
      isEditing
          ? CustomTextFormField(
              enabled: true,
              prefixIcon: CountryCodePicker(
                onChanged: (CountryCode code) {
                  onCountryCodeChanged(code.dialCode ?? '+966');
                },
                initialSelection: countryCode == '+966'
                    ? 'SA'
                    : (countryCode == '+1' ? 'US' : 'SA'),
                favorite: const ['+966', 'SA', '+1', 'US'],
                showCountryOnly: false,
                showOnlyCountryWhenClosed: false,
                alignLeft: false,
                showFlag: true,
                showFlagDialog: true,
                padding: EdgeInsets.zero,
                textStyle: TextStyle(fontSize: context.sp(14), color: colorScheme.onSurface),
              ),
              controller: controller,
              hintText: AppStrings.phoneNumber,
              textInputType: TextInputType.phone,
            )
          : Container(
              padding: context.paddingSym(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: colorScheme.surface.withOpacity(0.5),
                borderRadius: context.borderRadius(12),
                border: Border.all(
                  color: colorScheme.outline.withOpacity(0.15),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      border: Border(
                        right: BorderSide(
                          color: colorScheme.outline.withOpacity(0.15),
                        ),
                      ),
                    ),
                  child: Text(
                    countryCode,
                    style: TextStyle(
                      fontSize: context.sp(14),
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ),
                  SizedBox(width: context.w(8)),
                  Expanded(
                    child: Text(
                      controller.text.isEmpty ? '—' : controller.text,
                      style: TextStyle(
                        fontSize: context.sp(14),
                        color: colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    ],
  );
}

Widget buildInfoTextArea({
  required BuildContext context,
  required String label,
  required TextEditingController controller,
  required IconData icon,
  required bool isEditing,
}) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          fontSize: context.sp(14),
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface.withOpacity(0.7),
        ),
      ),
      SizedBox(height: context.h(8)),
      CustomTextFormField(
        enabled: isEditing,
        prefixIcon: Icon(icon, color: colorScheme.onSurface.withOpacity(0.7)),
        controller: controller,
        maxLines: 4,
      ),
    ],
  );
}

Widget saveChangesButton(
  BuildContext context,
  SellerSettingsProvider provider,
) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  return Column(
    children: [
      if (provider.isEditing) ...[
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: provider.isLoading
                ? null
                : () async {
                    final success = await provider.saveChanges();
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(AppStrings.profileUpdatedSuccessfully),
                        ),
                      );
                    } else if (provider.errorMessage != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(provider.errorMessage!)),
                      );
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              padding: context.paddingSym(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: context.borderRadius(16),
              ),
            ),
            child: provider.isLoading
                ? SizedBox(
                    height: context.h(20),
                    width: context.w(20),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colorScheme.onPrimary,
                      ),
                    ),
                  )
                : Text(
                    AppStrings.saveChanges,
                    style: TextStyle(fontSize: context.sp(16), fontWeight: FontWeight.w600),
                  ),
          ),
        ),
        SizedBox(height: context.h(12)),
      ],
    ],
  );
}

Widget buildShopBrandingSection(
  SellerSettingsProvider provider,
  BuildContext context,
) {
  final colorScheme = Theme.of(context).colorScheme;
  return Container(
    padding: context.paddingAll(20),
    decoration: BoxDecoration(
      color: colorScheme.surface,
      borderRadius: context.borderRadius(16),
      boxShadow: [
        BoxShadow(
          color: colorScheme.shadow.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
      border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.shopBranding,
          style: TextStyle(
            fontSize: context.sp(18),
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
          ),
        ),
        SizedBox(height: context.h(16)),
        Row(
          children: [
            Expanded(
              child: _buildImageUploader(
                context: context,
                label: AppStrings.shopLogo,
                image: provider.shopLogo,
                imageUrl: provider.shopLogoUrl,
                onTap: provider.isEditing
                    ? () => provider.pickShopLogo()
                    : null,
              ),
            ),
            SizedBox(width: context.w(16)),
            Expanded(
              child: _buildImageUploader(
                context: context,
                label: AppStrings.shopBanner,
                image: provider.shopBanner,
                imageUrl: provider.shopBannerUrl,
                onTap: provider.isEditing
                    ? () => provider.pickShopBanner()
                    : null,
              ),
            ),
          ],
        ),
      ],
    ),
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
        style: TextStyle(
          fontSize: context.sp(14),
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface.withOpacity(0.7),
        ),
      ),
      SizedBox(height: context.h(8)),
      GestureDetector(
        onTap: onTap,
        child: Container(
          height: context.h(120),
          decoration: BoxDecoration(
            color: colorScheme.surface.withOpacity(0.5),
            borderRadius: context.borderRadius(12),
            border: Border.all(color: colorScheme.outline.withOpacity(0.15)),
          ),
          child: image != null
              ? ClipRRect(
                  borderRadius: context.borderRadius(12),
                  child: Image.file(image, fit: BoxFit.cover),
                )
              : imageUrl != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildPlaceholder(context, label);
                    },
                  ),
                )
              : _buildPlaceholder(context, label),
        ),
      ),
    ],
  );
}

Widget _buildPlaceholder(BuildContext context, String label) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(
        label.contains('Logo')
            ? Icons.add_photo_alternate
            : Icons.add_to_photos,
        color: colorScheme.onSurface.withOpacity(0.7),
        size: context.sp(32),
      ),
      SizedBox(height: context.h(8)),
      Text(
        label.contains('Logo') ? AppStrings.uploadLogo : AppStrings.uploadBanner,
        style: TextStyle(
          fontSize: context.sp(12),
          color: colorScheme.onSurface.withOpacity(0.7),
        ),
      ),
    ],
  );
}

Widget buildBankDetailsSection(
  SellerSettingsProvider provider,
  BuildContext context,
) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  return Container(
    padding: context.paddingAll(20),
    decoration: BoxDecoration(
      color: colorScheme.surface,
      borderRadius: context.borderRadius(16),
      boxShadow: [
        BoxShadow(
          color: colorScheme.shadow.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
      border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.bankDetails,
          style: TextStyle(
            fontSize: context.sp(18),
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        SizedBox(height: context.h(8)),
        Row(
          children: [
            Icon(
              Icons.security_rounded,
              size: context.sp(16),
              color: colorScheme.onSurface.withOpacity(0.7),
            ),
            SizedBox(width: context.w(8)),
            Text(
              AppStrings.yourInfoEncrypted,
              style: TextStyle(
                fontSize: context.sp(12),
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
        SizedBox(height: context.h(16)),
        buildInfoField(
          context: context,
          label: AppStrings.iban,
          controller: provider.ibanController,
          icon: Icons.receipt_rounded,
          isEditing: provider.isEditing,
        ),
      ],
    ),
  );
}

Widget buildShopBanner(SellerSettingsProvider viewModel, BuildContext context) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  return Container(
    padding: context.paddingAll(20),
    decoration: BoxDecoration(
      color: colorScheme.surface,
      borderRadius: context.borderRadius(16),
      boxShadow: [
        BoxShadow(
          color: colorScheme.shadow.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
      border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.shopBanner,
              style: TextStyle(
                fontSize: context.sp(16),
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            if (viewModel.isEditing)
              Container(
                padding: context.paddingSym(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.1),
                  borderRadius: context.borderRadius(12),
                ),
                child: Text(
                  AppStrings.editMode,
                  style: TextStyle(
                    fontSize: context.sp(10),
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: context.h(16)),
        GestureDetector(
          onTap: viewModel.isEditing ? () => viewModel.pickShopBanner() : null,
          child: Container(
            width: double.infinity,
            height: context.h(140),
            decoration: BoxDecoration(
              color:
                  (viewModel.shopBanner == null &&
                      viewModel.shopBannerUrl == null)
                  ? colorScheme.surface.withOpacity(0.5)
                  : null,
              borderRadius: context.borderRadius(12),
              border: Border.all(color: colorScheme.outline.withOpacity(0.15)),
            ),
            child: viewModel.shopBanner != null
                ? ClipRRect(
                    borderRadius: context.borderRadius(12),
                    child: Image.file(viewModel.shopBanner!, fit: BoxFit.cover),
                  )
                : viewModel.shopBannerUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      viewModel.shopBannerUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholderBanner(context);
                      },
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
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(
        Icons.add_photo_alternate_rounded,
        size: context.sp(32),
        color: colorScheme.onSurface.withOpacity(0.7),
      ),
      SizedBox(height: context.h(8)),
      Text(
        AppStrings.uploadBannerImage,
        style: TextStyle(
          color: colorScheme.onSurface.withOpacity(0.7),
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );
}
