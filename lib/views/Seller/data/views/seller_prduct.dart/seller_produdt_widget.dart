import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/views/Seller/data/views/seller_prduct.dart/seller_product_provider.dart';

Widget buildPreviousButton(BuildContext context, SellerProductProvider viewModel) {
  return OutlinedButton(
    onPressed: viewModel.isLoading
        ? null
        : () => viewModel.setCurrentTab(viewModel.currentTabIndex - 1),
    style: OutlinedButton.styleFrom(
      padding: context.paddingSym(vertical: 16),
      side: BorderSide(color: Colors.grey[300]!),
      shape: RoundedRectangleBorder(borderRadius: context.borderRadius(16)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.arrow_back_rounded, size: context.sp(18)),
        SizedBox(width: context.w(8)),
        Text(
          AppStrings.previous,
          style: TextStyle(
            color: Colors.grey[700],
            fontWeight: FontWeight.w600,
            fontSize: context.sp(14),
          ),
        ),
      ],
    ),
  );
}

Widget buildContinueButton(
  BuildContext context,
  SellerProductProvider viewModel,
  Color primaryColor,
) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  return ElevatedButton(
    onPressed: viewModel.isLoading
        ? null
        : () => handleNextAction(context, viewModel),
    style: ElevatedButton.styleFrom(
      backgroundColor: primaryColor,
      foregroundColor: colorScheme.onPrimary,
      padding: context.paddingSym(vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: context.borderRadius(16)),
      elevation: 2,
      shadowColor: primaryColor.withOpacity(0.3),
    ),
    child: viewModel.isLoading
        ? SizedBox(
            height: context.h(20),
            width: context.w(20),
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(colorScheme.onPrimary),
            ),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                viewModel.currentTabIndex == 4 ? AppStrings.publishProduct : AppStrings.continueLabel,
                style: TextStyle(
                  color: colorScheme.onPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: context.sp(16),
                ),
              ),
              if (viewModel.currentTabIndex < 4) SizedBox(width: context.w(8)),
              if (viewModel.currentTabIndex < 4)
                Icon(
                  Icons.arrow_forward_rounded,
                  size: context.sp(18),
                  color: colorScheme.onPrimary,
                ),
            ],
          ),
  );
}

void handleNextAction(BuildContext context, SellerProductProvider viewModel) {
  if (viewModel.currentTabIndex < 4) {
    viewModel.setCurrentTab(viewModel.currentTabIndex + 1);
  } else {
    _publishProduct(context, viewModel);
  }
}

Future<void> _publishProduct(
  BuildContext context,
  SellerProductProvider viewModel,
) async {
  log('Data is here ${viewModel.product.toJson()}');
  // ! *******
  // ! *******
  // ! *******
  // ! *******
  // ! *******
  // ! *******
  // ! *******
  // ! *******
  // ! *******
  // ! *******
  // ! *******
  // ! *******
  // ! *******
  // ! *******
  // Validate media tab before publishing
  if (viewModel.selectedImages.isEmpty) {
    showSnackBar(
      context,
      AppStrings.pleaseUploadAtLeastOneImage,
      Colors.orange,
    );
    return;
  }

  final success = await viewModel.publishProduct();
  if (context.mounted) {
    showSnackBar(
      context,
      success
          ? AppStrings.productPublishedSuccessfully
          : viewModel.errorMessage ?? AppStrings.failedToPublishProduct,
      success ? const Color(0xFF6BCF7F) : const Color(0xFFFF6B6B),
    );
  }
}

void showSnackBar(BuildContext context, String message, Color backgroundColor) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: backgroundColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
