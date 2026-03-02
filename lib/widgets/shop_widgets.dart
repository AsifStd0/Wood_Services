import 'dart:io';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/selller_setting_provider.dart';
import 'package:wood_service/widgets/custom_textfield.dart';

// Common widgets used in the seller settings screen

Widget buildShopHeader(SellerSettingsProvider provider) {
  return Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
      border: Border.all(color: Colors.grey.withOpacity(0.1)),
    ),
    child: Row(
      children: [
        // Shop Logo
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: (provider.shopLogo == null && provider.shopLogoUrl == null)
                ? const Color(0xFF667EEA)
                : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: provider.shopLogo != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: Image.file(provider.shopLogo!, fit: BoxFit.cover),
                )
              : provider.shopLogoUrl != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: Image.network(
                    provider.shopLogoUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.store_rounded,
                        color: Colors.white,
                        size: 30,
                      );
                    },
                  ),
                )
              : const Icon(Icons.store_rounded, color: Colors.white, size: 30),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                provider.currentUser?.shopName?.isNotEmpty == true
                    ? provider.currentUser!.shopName!
                    : 'Your Shop Name',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                provider.currentUser?.businessName?.isNotEmpty == true
                    ? provider.currentUser!.businessName!
                    : 'Business Name',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      provider.currentUser?.email ?? 'email@example.com',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: provider.currentUser?.isVerified == true
                          ? Colors.green.withOpacity(0.1)
                          : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          provider.currentUser?.isVerified == true
                              ? Icons.verified_rounded
                              : Icons.pending_rounded,
                          size: 12,
                          color: provider.currentUser?.isVerified == true
                              ? Colors.green
                              : Colors.orange,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          provider.currentUser?.isVerified == true
                              ? 'Verified'
                              : 'Pending',
                          style: TextStyle(
                            fontSize: 10,
                            color: provider.currentUser?.isVerified == true
                                ? Colors.green
                                : Colors.orange,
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
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface.withOpacity(0.7),
        ),
      ),
      const SizedBox(height: 8),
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
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface.withOpacity(0.7),
        ),
      ),
      const SizedBox(height: 8),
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
                textStyle: TextStyle(fontSize: 14, color: Colors.grey[800]),
              ),
              controller: controller,
              hintText: 'Phone number',
              textInputType: TextInputType.phone,
            )
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: colorScheme.surface.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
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
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      controller.text.isEmpty ? '—' : controller.text,
                      style: TextStyle(
                        fontSize: 14,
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
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface.withOpacity(0.7),
        ),
      ),
      const SizedBox(height: 8),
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
                        const SnackBar(
                          content: Text('Profile updated successfully!'),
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
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: provider.isLoading
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colorScheme.onPrimary,
                      ),
                    ),
                  )
                : const Text(
                    'Save Changes',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    ],
  );
}

Widget buildShopBrandingSection(
  SellerSettingsProvider provider,
  BuildContext context,
) {
  return Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
      border: Border.all(color: Colors.grey.withOpacity(0.1)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shop Branding',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildImageUploader(
                context: context,
                label: 'Shop Logo',
                image: provider.shopLogo,
                imageUrl: provider.shopLogoUrl,
                onTap: provider.isEditing
                    ? () => provider.pickShopLogo()
                    : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildImageUploader(
                context: context,
                label: 'Shop Banner',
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
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface.withOpacity(0.7),
        ),
      ),
      const SizedBox(height: 8),
      GestureDetector(
        onTap: onTap,
        child: Container(
          height: 120,
          decoration: BoxDecoration(
            color: colorScheme.surface.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colorScheme.outline.withOpacity(0.15)),
          ),
          child: image != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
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
        size: 32,
      ),
      const SizedBox(height: 8),
      Text(
        label.contains('Logo') ? 'Upload Logo' : 'Upload Banner',
        style: TextStyle(
          fontSize: 12,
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
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
      border: Border.all(color: Colors.grey.withOpacity(0.1)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bank Details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              Icons.security_rounded,
              size: 16,
              color: colorScheme.onSurface.withOpacity(0.7),
            ),
            const SizedBox(width: 8),
            Text(
              'Your information is encrypted and secure',
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        buildInfoField(
          context: context,
          label: 'IBAN',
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
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
      border: Border.all(color: Colors.grey.withOpacity(0.1)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Shop Banner',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            if (viewModel.isEditing)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Edit Mode',
                  style: TextStyle(
                    fontSize: 10,
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: viewModel.isEditing ? () => viewModel.pickShopBanner() : null,
          child: Container(
            width: double.infinity,
            height: 140,
            decoration: BoxDecoration(
              color:
                  (viewModel.shopBanner == null &&
                      viewModel.shopBannerUrl == null)
                  ? colorScheme.surface.withOpacity(0.5)
                  : null,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colorScheme.outline.withOpacity(0.15)),
            ),
            child: viewModel.shopBanner != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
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
        size: 32,
        color: colorScheme.onSurface.withOpacity(0.7),
      ),
      const SizedBox(height: 8),
      Text(
        'Upload Banner Image',
        style: TextStyle(
          color: colorScheme.onSurface.withOpacity(0.7),
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );
}
