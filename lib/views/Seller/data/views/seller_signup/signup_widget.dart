import 'dart:io';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/core/theme/app_text_style.dart';
import 'package:wood_service/views/Seller/data/views/seller_signup/registration_data/register_viewmodel.dart';
import 'package:wood_service/widgets/custom_textfield.dart';

Widget buildFormField({
  required BuildContext context,
  required String label,
  required TextEditingController controller,
  required IconData icon,
  required String hintText,
  TextInputType textInputType = TextInputType.text,
}) {
  final colorScheme = Theme.of(context).colorScheme;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CustomText(label, type: CustomTextType.subtitleMedium),
      Padding(
        padding: EdgeInsets.only(top: context.h(4), bottom: context.h(12)),
        child: CustomTextFormField(
          prefixIcon: Icon(icon, color: colorScheme.onSurfaceVariant),
          controller: controller,
          hintText: hintText,
          textInputType: textInputType,
        ),
      ),
    ],
  );
}

void showAddCategoryDialog(BuildContext context, RegisterViewModel viewModel) {
  final controller = TextEditingController();
  final colorScheme = Theme.of(context).colorScheme;
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(
        AppStrings.addBusinessCategory,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: Theme.of(context).brightness == Brightness.dark
              ? colorScheme.onPrimary
              : AppColors.brightOrange,
        ),
      ),
      content: CustomTextFormField.dialog(
        controller: controller,
        hintText: AppStrings.hintCategoryExample,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(AppStrings.cancel),
        ),
        ElevatedButton(
          onPressed: () {
            if (controller.text.isNotEmpty) {
              viewModel.addCategory(controller.text);
              Navigator.pop(ctx);
            }
          },
          child: Text(AppStrings.add),
        ),
      ],
    ),
  );
}

Widget buildDescriptionField(BuildContext context) {
  final viewModel = context.read<RegisterViewModel>();
  final colorScheme = Theme.of(context).colorScheme;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CustomText(
        AppStrings.businessDescriptionRequired,
        type: CustomTextType.subtitleMedium,
      ),
      Padding(
        padding: EdgeInsets.only(top: context.h(4), bottom: context.h(12)),
        child: CustomTextFormField(
          prefixIcon: Icon(
            Icons.description,
            color: colorScheme.onSurfaceVariant,
          ),
          controller: viewModel.businessDescriptionController,
          hintText: AppStrings.describeBusinessAndProducts,
          maxLines: 4,
          minline: 3,
        ),
      ),
    ],
  );
}

Widget buildShopBrandingSection(BuildContext context) {
  final viewModel = context.watch<RegisterViewModel>();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        AppStrings.shopBranding,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      SizedBox(height: context.h(15)),
      buildImageUploader(
        context: context,
        label: AppStrings.shopLogo,
        image: viewModel.shopLogo,
        onTap: viewModel.pickShopLogo,
        onRemove: viewModel.clearShopLogo,
        size: Size(context.w(120), context.h(120)),
        hintText: AppStrings.uploadLogo,
      ),
      SizedBox(height: context.h(15)),
      buildImageUploader(
        context: context,
        label: AppStrings.shopBanner,
        image: viewModel.shopBanner,
        onTap: viewModel.pickShopBanner,
        onRemove: viewModel.clearShopBanner,
        size: Size(double.infinity, context.h(160)),
        hintText: AppStrings.uploadBannerHint,
      ),
    ],
  );
}

Widget buildImageUploader({
  required BuildContext context,
  required String label,
  required File? image,
  required VoidCallback onTap,
  required VoidCallback? onRemove,
  required Size size,
  required String hintText,
}) {
  final colorScheme = Theme.of(context).colorScheme;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CustomText(label, type: CustomTextType.subtitleMedium),
      SizedBox(height: context.h(8)),
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: size.width == double.infinity ? double.infinity : size.width,
          height: size.height,
          constraints: size.width == double.infinity
              ? BoxConstraints.expand(height: size.height)
              : null,
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: context.borderRadius(12),
            border: Border.all(color: colorScheme.outline.withOpacity(0.3)),
          ),
          child: image != null
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: context.borderRadius(12),
                      child: Image.file(
                        image,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                    Positioned(
                      top: context.h(8),
                      right: context.w(8),
                      child: GestureDetector(
                        onTap: () {
                          if (onRemove != null) {
                            onRemove();
                          }
                        },
                        child: Container(
                          padding: context.paddingAll(6),
                          decoration: BoxDecoration(
                            color: colorScheme.shadow.withOpacity(0.7),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            color: colorScheme.onSurface,
                            size: context.sp(18),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      label.contains('Logo')
                          ? Icons.add_photo_alternate
                          : Icons.add_to_photos,
                      color: colorScheme.onSurfaceVariant,
                      size: context.sp(40),
                    ),
                    SizedBox(height: context.h(8)),
                    Padding(
                      padding: context.paddingSym(horizontal: 16),
                      child: Text(
                        hintText,
                        style: TextStyle(
                          fontSize: context.sp(12),
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    ],
  );
}

Widget buildCategoriesList(BuildContext context, RegisterViewModel viewModel) {
  final colorScheme = Theme.of(context).colorScheme;
  return Wrap(
    spacing: context.w(8),
    runSpacing: context.h(8),
    children: viewModel.categories.map((category) {
      return Container(
        padding: context.paddingSym(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: colorScheme.primary.withOpacity(0.1),
          borderRadius: context.borderRadius(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              category,
              style: TextStyle(
                color: colorScheme.primary,
                fontSize: context.sp(12),
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(width: context.w(4)),
            GestureDetector(
              onTap: () => viewModel.removeCategory(category),
              child: Icon(
                Icons.close,
                size: context.sp(14),
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
      );
    }).toList(),
  );
}

Widget buildAddCategoryButton(
  BuildContext context,
  RegisterViewModel viewModel,
) {
  final colorScheme = Theme.of(context).colorScheme;
  return GestureDetector(
    onTap: () => showAddCategoryDialog(context, viewModel),
    child: Container(
      padding: context.paddingSym(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: context.borderRadius(8),
        border: Border.all(color: colorScheme.outline.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.add,
            size: context.sp(16),
            color: colorScheme.onSurfaceVariant,
          ),
          SizedBox(width: context.w(4)),
          Text(
            AppStrings.addCategory,
            style: TextStyle(
              fontSize: context.sp(12),
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget buildBankDetailsSection(BuildContext context) {
  final viewModel = context.read<RegisterViewModel>();
  final colorScheme = Theme.of(context).colorScheme;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        AppStrings.bankDetailsForPayouts,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: colorScheme.primary,
        ),
      ),
      SizedBox(height: context.h(8)),
      Row(
        children: [
          Icon(
            Icons.security,
            size: context.sp(16),
            color: colorScheme.onSurfaceVariant,
          ),
          SizedBox(width: context.w(8)),
          CustomText(AppStrings.yourInfoEncrypted, type: CustomTextType.hint),
        ],
      ),
      SizedBox(height: context.h(15)),
      buildFormField(
        context: context,
        label: AppStrings.bankNameRequired,
        controller: viewModel.bankNameController,
        icon: Icons.account_balance,
        hintText: AppStrings.hintBankName,
      ),
      buildFormField(
        context: context,
        label: AppStrings.accountNumberRequired,
        controller: viewModel.accountNumberController,
        icon: Icons.credit_card,
        hintText: AppStrings.hintAccountNumber,
        textInputType: TextInputType.number,
      ),
      buildFormField(
        context: context,
        label: 'IBAN',
        controller: viewModel.ibanController,
        icon: Icons.receipt,
        hintText: AppStrings.hintIban,
      ),
    ],
  );
}

Widget buildPhoneField(BuildContext context) {
  final viewModel = context.read<RegisterViewModel>();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CustomText('Contact Number *', type: CustomTextType.subtitleMedium),
      Padding(
        padding: EdgeInsets.only(top: context.h(4), bottom: context.h(12)),
        child: CustomTextFormField(
          prefixIcon: CountryCodePicker(
            onChanged: (CountryCode countryCode) {
              viewModel.countryCode = countryCode.dialCode ?? '+966';
            },
            initialSelection: 'SA', // Saudi Arabia
            favorite: const ['+966', 'SA', '+1', 'US'], // Saudi Arabia, USA
            showCountryOnly: false,
            showOnlyCountryWhenClosed: false,
            alignLeft: false,
            showFlag: true,
            showFlagDialog: true,
            padding: EdgeInsets.zero,
            textStyle: TextStyle(fontSize: context.sp(14)),
          ),
          controller: viewModel.phoneController,
          hintText: AppStrings.hintPhone,
          textInputType: TextInputType.phone,
        ),
      ),
    ],
  );
}

Widget buildPasswordField(
  BuildContext context, {
  required String label,
  required TextEditingController controller,
  required bool isObscure,
  required VoidCallback onToggle,
}) {
  final colorScheme = Theme.of(context).colorScheme;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CustomText(label, type: CustomTextType.subtitleMedium),
      Padding(
        padding: EdgeInsets.only(top: context.h(4), bottom: context.h(12)),
        child: CustomTextFormField(
          prefixIcon: Icon(Icons.lock, color: colorScheme.onSurfaceVariant),
          controller: controller,
          hintText: label.contains('Confirm')
              ? AppStrings.hintConfirmPassword
              : AppStrings.createPassword,
          obscureText: isObscure,
          suffixIcon: IconButton(
            icon: Icon(
              isObscure ? Icons.visibility_off : Icons.visibility,
              color: colorScheme.onSurfaceVariant,
            ),
            onPressed: onToggle,
          ),
        ),
      ),
    ],
  );
}

Widget buildBusinessInfoSection(BuildContext context) {
  final viewModel = context.read<RegisterViewModel>();
  final colorScheme = Theme.of(context).colorScheme;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        AppStrings.businessInformation,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: Theme.of(context).brightness == Brightness.dark
              ? colorScheme.onPrimary
              : AppColors.brightOrange,
        ),
      ),
      SizedBox(height: context.h(15)),
      buildFormField(
        context: context,
        label: AppStrings.businessNameRequired,
        controller: viewModel.businessNameController,
        icon: Icons.business,
        hintText: AppStrings.hintBusinessLegalName,
      ),
      buildFormField(
        context: context,
        label: AppStrings.shopNameRequired,
        controller: viewModel.shopNameController,
        icon: Icons.store,
        hintText: AppStrings.hintShopDisplayName,
      ),
      buildDescriptionField(context),
      buildFormField(
        context: context,
        label: AppStrings.businessAddressRequired,
        controller: viewModel.addressController,
        icon: Icons.location_on,
        hintText: AppStrings.hintBusinessAddress,
      ),
    ],
  );
}

Widget buildCategoriesSection(BuildContext context) {
  final viewModel = context.watch<RegisterViewModel>();
  final colorScheme = Theme.of(context).colorScheme;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        AppStrings.businessCategories,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: Theme.of(context).brightness == Brightness.dark
              ? colorScheme.onPrimary
              : AppColors.brightOrange,
        ),
      ),
      SizedBox(height: context.h(8)),
      CustomText(
        AppStrings.selectCategoriesDescribeProducts,
        type: CustomTextType.hint,
      ),
      SizedBox(height: context.h(12)),
      buildCategoriesList(context, viewModel),
      SizedBox(height: context.h(12)),
      buildAddCategoryButton(context, viewModel),
    ],
  );
}

Widget buildDocumentUploader(
  BuildContext context,
  String title,
  String documentType,
) {
  final viewModel = context.watch<RegisterViewModel>();
  final file = viewModel.documents[documentType];
  final colorScheme = Theme.of(context).colorScheme;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CustomText('$title *', type: CustomTextType.subtitleMedium),
      SizedBox(height: context.h(8)),
      GestureDetector(
        onTap: () => viewModel.pickDocument(documentType),
        child: Container(
          width: double.infinity,
          height: context.h(120),
          constraints: BoxConstraints.expand(height: context.h(120)),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: context.borderRadius(12),
            border: Border.all(color: colorScheme.outline.withOpacity(0.3)),
          ),
          child: file != null
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: context.borderRadius(12),
                      child: Image.file(
                        file,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                    Positioned(
                      top: context.h(8),
                      right: context.w(8),
                      child: GestureDetector(
                        onTap: () => viewModel.clearDocument(documentType),
                        child: Container(
                          padding: context.paddingAll(6),
                          decoration: BoxDecoration(
                            color: colorScheme.shadow.withOpacity(0.7),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            color: colorScheme.onSurface,
                            size: context.sp(18),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.upload_file,
                      color: colorScheme.onSurfaceVariant,
                      size: context.sp(40),
                    ),
                    SizedBox(height: context.h(8)),
                    Padding(
                      padding: context.paddingSym(horizontal: 16),
                      child: Column(
                        children: [
                          Text(
                            AppStrings.uploadDocument.replaceAll('%s', title),
                            style: TextStyle(
                              fontSize: context.sp(12),
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: context.h(4)),
                          Text(
                            AppStrings.imageOrPdf,
                            style: TextStyle(
                              fontSize: context.sp(10),
                              color: colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    ],
  );
}

Widget buildDocumentsSection(BuildContext context) {
  final colorScheme = Theme.of(context).colorScheme;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        AppStrings.businessDocumentsRequired,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: Theme.of(context).brightness == Brightness.dark
              ? colorScheme.onPrimary
              : AppColors.brightOrange,
        ),
      ),
      SizedBox(height: context.h(8)),
      CustomText(AppStrings.uploadRequiredDocuments, type: CustomTextType.hint),
      SizedBox(height: context.h(15)),
      Column(
        children: [
          buildDocumentUploader(
            context,
            AppStrings.businessLicense,
            'businessLicense',
          ),
          SizedBox(height: context.h(12)),
          buildDocumentUploader(
            context,
            AppStrings.taxCertificate,
            'taxCertificate',
          ),
          SizedBox(height: context.h(12)),
          buildDocumentUploader(
            context,
            AppStrings.identityProof,
            'identityProof',
          ),
        ],
      ),
    ],
  );
}

Widget buildHeader(BuildContext context) {
  final colorScheme = Theme.of(context).colorScheme;
  return Padding(
    padding: EdgeInsets.only(top: context.h(20), bottom: context.h(5)),
    child: CustomText(
      AppStrings.startFurnitureBusinessGigaHome,
      type: CustomTextType.headingLittleLarge,
      color: Theme.of(context).brightness == Brightness.dark
          ? colorScheme.onPrimary
          : AppColors.brightOrange,
    ),
  );
}

Widget buildPersonalInfoSection(BuildContext context) {
  final viewModel = context.read<RegisterViewModel>();
  final colorScheme = Theme.of(context).colorScheme;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        AppStrings.personalInformation,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: context.sp(20),
          color: Theme.of(context).brightness == Brightness.dark
              ? colorScheme.onPrimary
              : AppColors.brightOrange,
        ),
      ),
      SizedBox(height: context.h(15)),
      buildFormField(
        context: context,
        label: AppStrings.fullName,
        controller: viewModel.nameController,
        icon: Icons.person,
        hintText: AppStrings.hintFullName,
      ),
      buildFormField(
        context: context,
        label: AppStrings.emailAddress,
        controller: viewModel.emailController,
        icon: Icons.email,
        hintText: AppStrings.hintEmail,
        textInputType: TextInputType.emailAddress,
      ),
      buildPhoneField(context),
      buildPasswordField(
        context,
        label: '${AppStrings.password} *',
        controller: viewModel.passwordController,
        isObscure: viewModel.obscurePassword,
        onToggle: () => viewModel.togglePasswordVisibility(),
      ),
      buildPasswordField(
        context,
        label: '${AppStrings.confirmPassword} *',
        controller: viewModel.confirmPasswordController,
        isObscure: viewModel.obscureConfirmPassword,
        onToggle: () => viewModel.toggleConfirmPasswordVisibility(),
      ),
    ],
  );
}
