import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/core/theme/app_text_style.dart';
import 'package:wood_service/views/Seller/data/views/seller_signup/registration_data/register_viewmodel.dart';
import 'package:wood_service/widgets/custom_appbar.dart';
import 'package:wood_service/widgets/custom_button.dart';
import 'package:wood_service/widgets/custom_textfield.dart';

// ignore: must_be_immutable
class BuyerSignupScreen extends StatefulWidget {
  String role;
  BuyerSignupScreen({super.key, required this.role});

  @override
  State<BuyerSignupScreen> createState() => _BuyerSignupScreenState();
}

class _BuyerSignupScreenState extends State<BuyerSignupScreen> {
  // Add this to both SellerSignupScreen and BuyerSignupScreen

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: CustomAppBar(
        title: AppStrings.buyerSignup,
        fontSize: context.sp(22),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkGrey
            : AppColors.brightOrange.withOpacity(0.07),
        showBackButton: true,
        onBackPressed: () {
          Navigator.of(context).pop();
        },
      ),
      body: SafeArea(
        child: Consumer<RegisterViewModel>(
          builder: (context, viewModel, child) {
            return Stack(
              children: [
                Column(
                  children: [
                    /// Scrollable content
                    Expanded(
                      child: SingleChildScrollView(
                        padding: context.paddingAll(
                          context.responsiveValue(
                            mobile: 24,
                            tablet: 40,
                            desktop: 60,
                          ),
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: context.responsiveValue(
                              mobile: double.infinity,
                              tablet: 700,
                              desktop: 900,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header Section
                              _buildHeaderSection(context),
                              SizedBox(height: context.h(20)),

                              // Profile Image Section
                              _buildProfileImageSection(context, viewModel),
                              SizedBox(height: context.h(20)),

                              // Personal Information Section
                              _buildPersonalInfoSection(context, viewModel),

                              // Business Information Section
                              _buildBusinessInfoSection(context, viewModel),
                              SizedBox(height: context.h(20)),

                              // Submit Button
                              _buildSubmitButton(
                                context,
                                viewModel,
                                widget.role,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Loading overlay
                if (viewModel.isLoading)
                  Container(
                    color: Theme.of(
                      context,
                    ).colorScheme.shadow.withOpacity(0.5),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          SizedBox(height: context.h(16)),
                          Text(
                            AppStrings.registering,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                  fontSize: context.sp(14),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: context.paddingOnly(
            top: context.h(20),
            bottom: context.h(5),
          ),
          child: Text(
            AppStrings.buyerRegistration,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).brightness == Brightness.dark
                  ? colorScheme.primary
                  : AppColors.brightOrange,
              fontWeight: FontWeight.bold,
              fontSize: context.sp(24),
            ),
          ),
        ),
        Text(
          AppStrings.completeProfileToStart,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontSize: context.sp(14),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileImageSection(
    BuildContext context,
    RegisterViewModel viewModel,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          AppStrings.profilePicture,
          type: CustomTextType.subtitleMedium,
        ),
        SizedBox(height: context.h(8)),
        Center(
          child: GestureDetector(
            onTap: () => viewModel.pickImage('profile'),
            child: Container(
              width: context.w(120),
              height: context.h(120),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorScheme.surfaceContainerLow,
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: viewModel.profileImage != null
                  ? ClipOval(
                      child: Image.file(
                        viewModel.profileImage!,
                        fit: BoxFit.cover,
                        width: context.w(120),
                        height: context.h(120),
                      ),
                    )
                  : Icon(
                      Icons.camera_alt_outlined,
                      size: context.sp(40),
                      color: colorScheme.onSurfaceVariant,
                    ),
            ),
          ),
        ),
        SizedBox(height: context.h(8)),
        Center(
          child: Text(
            AppStrings.tapToUploadProfilePicture,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: context.sp(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalInfoSection(
    BuildContext context,
    RegisterViewModel viewModel,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.personalInformation,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.dark
                ? colorScheme.primary
                : AppColors.brightOrange,
            fontSize: context.sp(18),
          ),
        ),
        SizedBox(height: context.h(15)),

        // Full Name Field - Using RegisterViewModel
        CustomText(AppStrings.fullName, type: CustomTextType.subtitleMedium),
        Padding(
          padding: context.paddingOnly(
            top: context.h(4),
            bottom: context.h(12),
          ),
          child: CustomTextFormField(
            controller: viewModel.nameController,
            validator: (value) =>
                value?.isEmpty == true ? AppStrings.requiredField : null,
            hintText: AppStrings.hintFullName,
          ),
        ),
        CustomText(
          AppStrings.emailAddress,
          type: CustomTextType.subtitleMedium,
        ),
        Padding(
          padding: context.paddingOnly(
            top: context.h(4),
            bottom: context.h(12),
          ),
          child: CustomTextFormField(
            controller: viewModel.emailController,
            validator: (value) {
              if (value?.isEmpty == true) return AppStrings.requiredField;
              if (!value!.contains('@')) return AppStrings.invalidEmail;
              return null;
            },
            hintText: AppStrings.hintEmail,
            textInputType: TextInputType.emailAddress,
          ),
        ),

        CustomText(
          '${AppStrings.password} *',
          type: CustomTextType.subtitleMedium,
        ),
        Padding(
          padding: context.paddingOnly(
            top: context.h(4),
            bottom: context.h(12),
          ),
          child: CustomTextFormField(
            controller: viewModel.passwordController,
            validator: (value) {
              if (value?.isEmpty == true) return AppStrings.requiredField;
              if (value!.length < 6) return AppStrings.passwordTooShort;
              return null;
            },
            hintText: AppStrings.hintPassword,
            obscureText: viewModel.obscurePassword,
            suffixIcon: IconButton(
              icon: Icon(
                viewModel.obscurePassword
                    ? Icons.visibility_off
                    : Icons.visibility,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              onPressed: viewModel.togglePasswordVisibility,
            ),
          ),
        ),

        CustomText(
          '${AppStrings.confirmPassword} *',
          type: CustomTextType.subtitleMedium,
        ),
        Padding(
          padding: context.paddingOnly(
            top: context.h(4),
            bottom: context.h(12),
          ),
          child: CustomTextFormField(
            controller: viewModel.confirmPasswordController,
            validator: (value) {
              if (value?.isEmpty == true) return AppStrings.requiredField;
              if (value != viewModel.passwordController.text) {
                return AppStrings.passwordsDoNotMatch;
              }
              return null;
            },
            hintText: AppStrings.hintConfirmPassword,
            obscureText: viewModel.obscureConfirmPassword,
            suffixIcon: IconButton(
              icon: Icon(
                viewModel.obscureConfirmPassword
                    ? Icons.visibility_off
                    : Icons.visibility,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              onPressed: viewModel.toggleConfirmPasswordVisibility,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBusinessInfoSection(
    BuildContext context,
    RegisterViewModel viewModel,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              AppStrings.contactNumber,
              type: CustomTextType.subtitleMedium,
            ),
            Padding(
              padding: context.paddingOnly(
                top: context.h(4),
                bottom: context.h(12),
              ),
              child: CustomTextFormField(
                prefixIcon: CountryCodePicker(
                  onChanged: (CountryCode countryCode) {
                    viewModel.countryCode = countryCode.dialCode ?? '+966';
                  },
                  initialSelection: 'SA', // Saudi Arabia
                  favorite: const [
                    '+966',
                    'SA',
                    '+1',
                    'US',
                  ], // Saudi Arabia, USA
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
        ),
        CustomText(
          AppStrings.businessInformationOptional,
          fontSize: context.sp(18),
          fontWeight: FontWeight.bold,
          color: Theme.of(context).brightness == Brightness.dark
              ? colorScheme.primary
              : AppColors.brightOrange,
        ),
        SizedBox(height: context.h(15)),

        // Business Name Field - Optional for buyer
        CustomText(
          AppStrings.businessNameOptional,
          type: CustomTextType.subtitleMedium,
        ),
        Padding(
          padding: context.paddingOnly(
            top: context.h(4),
            bottom: context.h(12),
          ),
          child: CustomTextFormField(
            controller: viewModel.businessNameController,
            hintText: AppStrings.hintBusinessName,
          ),
        ),
        CustomText(
          '${AppStrings.address}',
          type: CustomTextType.subtitleMedium,
        ),
        Padding(
          padding: context.paddingOnly(
            top: context.h(4),
            bottom: context.h(12),
          ),
          child: CustomTextFormField(
            controller: viewModel.businessAddressController,
            hintText: AppStrings.hintAddress,
            validator: (value) =>
                value?.isEmpty == true ? AppStrings.requiredField : null,
          ),
        ),
        CustomText(
          AppStrings.shortDescriptionOptional,
          type: CustomTextType.subtitleMedium,
        ),
        Padding(
          padding: context.paddingOnly(
            top: context.h(4),
            bottom: context.h(12),
          ),
          child: CustomTextFormField(
            controller: viewModel.businessDescriptionController,
            minline: 4,
            maxLines: 4,
            hintText: AppStrings.hintDescription,
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(
    BuildContext context,
    RegisterViewModel viewModel,
    String role,
  ) {
    // Show error message if exists
    Widget? errorWidget;
    final colorScheme = Theme.of(context).colorScheme;
    if (viewModel.errorMessage != null) {
      errorWidget = Padding(
        padding: EdgeInsets.only(bottom: context.h(16)),
        child: Container(
          padding: context.paddingAll(12),
          decoration: BoxDecoration(
            color: colorScheme.errorContainer.withOpacity(0.5),
            borderRadius: context.borderRadius(8),
            border: Border.all(color: colorScheme.error),
          ),
          child: Row(
            children: [
              Icon(Icons.error_outline, color: colorScheme.error),
              SizedBox(width: context.w(8)),
              Expanded(
                child: Text(
                  viewModel.errorMessage!,
                  style: TextStyle(
                    color: colorScheme.error,
                    fontSize: context.sp(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      children: [
        if (errorWidget != null) errorWidget,
        Opacity(
          opacity: viewModel.isLoading ? 0.6 : 1.0,
          child: IgnorePointer(
            ignoring: viewModel.isLoading,
            child: CustomButtonUtils.login(
              title: AppStrings.reisterBuyer,
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? colorScheme.primary
                  : AppColors.brightOrange,
              color: colorScheme.onPrimary,
              isLoading: false, // Never show button's loading indicator
              disabled: false, // Let opacity handle visual state
              onPressed: viewModel.isLoading
                  ? null
                  : () => viewModel.handleSubmission(context, role),
            ),
          ),
        ),
      ],
    );
  }
}
