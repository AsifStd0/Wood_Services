// screens/uploaded_product_detail_screen.dart
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/views/Seller/data/views/seller_prduct.dart/tabs/edit_products/edit_product_screen.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/uploaded_product_model.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/uploaded_product_provider.dart';
import 'package:wood_service/widgets/custom_appbar.dart';

class UploadedProductDetailScreen extends StatelessWidget {
  final UploadedProductModel product;

  const UploadedProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    log('product is here \n ${product.title}');

    return Scaffold(
      appBar: CustomAppBar(
        title: AppStrings.productDetails,
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: context.paddingAll(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageSection(context),
            SizedBox(height: context.h(24)),
            _buildInfoCard(
              context,
              title: AppStrings.basicInformation,
              children: [
                _buildInfoRow(context, AppStrings.title, product.title),
                _buildInfoRow(context, AppStrings.categoryLabel, product.category),
                _buildInfoRow(context, AppStrings.productType, product.productType),
                _buildInfoRow(context, AppStrings.location, product.location),
                _buildInfoRow(context, AppStrings.statusLabel, product.statusText, isStatus: true),
              ],
            ),
            SizedBox(height: context.h(16)),
            _buildInfoCard(
              context,
              title: AppStrings.pricing,
              children: [
                _buildInfoRow(context, AppStrings.price, product.formattedPrice),
                _buildInfoRow(context, AppStrings.currencyRequired, product.currency),
                _buildInfoRow(context, AppStrings.priceUnit, product.priceUnit),
                _buildInfoRow(context, AppStrings.taxRate, '${product.taxRate}%'),
              ],
            ),
            SizedBox(height: context.h(16)),
            _buildInfoCard(
              context,
              title: AppStrings.inventory,
              children: [
                _buildInfoRow(context, AppStrings.stockQuantityLabel, product.stockQuantity.toString()),
                _buildInfoRow(context, AppStrings.lowStockAlertLabel, product.lowStockAlert.toString()),
                _buildInfoRow(context, AppStrings.availability, product.availability),
              ],
            ),
            SizedBox(height: context.h(16)),
            if (product.description.isNotEmpty)
              _buildInfoCard(
                context,
                title: AppStrings.description,
                children: [
                  Padding(
                    padding: context.paddingAll(16),
                    child: Text(
                      product.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
                    ),
                  ),
                ],
              ),
            if (product.description.isNotEmpty) SizedBox(height: context.h(16)),
            if (product.variants.isNotEmpty)
              _buildInfoCard(
                context,
                title: AppStrings.variantsCountLabel.replaceFirst('%s', product.variants.length.toString()),
                children: [
                  ...product.variants.map(
                    (variant) => _buildVariantRow(context, variant),
                  ),
                ],
              ),
            if (product.variants.isNotEmpty) SizedBox(height: context.h(16)),
            if (product.tags.isNotEmpty)
              _buildInfoCard(
                context,
                title: AppStrings.tags,
                children: [
                  Padding(
                    padding: context.paddingAll(16),
                    child: Wrap(
                      spacing: context.w(8),
                      runSpacing: context.h(8),
                      children: product.tags.map((tag) => _buildTagChip(context, tag)).toList(),
                    ),
                  ),
                ],
              ),
            if (product.tags.isNotEmpty) SizedBox(height: context.h(16)),
            _buildInfoCard(
              context,
              title: AppStrings.ratingsAndStatistics,
              children: [
                _buildInfoRow(
                  context,
                  AppStrings.averageRating,
                  product.ratings.average > 0
                      ? '${product.ratings.average.toStringAsFixed(1)} ⭐'
                      : AppStrings.noRatingsYet,
                ),
                _buildInfoRow(context, AppStrings.totalReviews, product.ratings.count.toString()),
                _buildInfoRow(context, AppStrings.completedProjects, product.completedProjects.toString()),
              ],
            ),
            SizedBox(height: context.h(16)),
            _buildInfoCard(
              context,
              title: AppStrings.timeline,
              children: [
                _buildInfoRow(context, AppStrings.createdAt, _formatDate(product.createdAt)),
                _buildInfoRow(context, AppStrings.lastUpdated, _formatDate(product.updatedAt)),
              ],
            ),
            SizedBox(height: context.h(24)),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildVariantRow(BuildContext context, ProductVariant variant) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: context.paddingSym(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${variant.type}: ${variant.value}',
              style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (variant.priceAdjustment != 0)
            Text(
              variant.priceAdjustment > 0
                  ? '+\$${variant.priceAdjustment.toStringAsFixed(2)}'
                  : '\$${variant.priceAdjustment.toStringAsFixed(2)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: variant.priceAdjustment > 0
                    ? colorScheme.tertiary
                    : colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }

  Widget _buildTagChip(BuildContext context, String tag) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: context.paddingSym(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withOpacity(0.5),
        borderRadius: context.borderRadius(16),
        border: Border.all(color: colorScheme.primary.withOpacity(0.3)),
      ),
      child: Text(
        tag,
        style: theme.textTheme.labelMedium?.copyWith(color: colorScheme.onSurface),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildImageSection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final allImages = [
      if (product.featuredImage.isNotEmpty) product.featuredImage,
      ...product.images.where((img) => img != product.featuredImage),
    ];

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: context.borderRadius(12),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: context.paddingAll(16),
            child: Row(
              children: [
                Icon(Icons.image_rounded, color: colorScheme.primary),
                SizedBox(width: context.w(8)),
                Text(
                  AppStrings.imagesCount.replaceFirst('%s', allImages.length.toString()),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colorScheme.outline.withOpacity(0.2)),
          if (allImages.isEmpty)
            Padding(
              padding: context.paddingAll(40),
              child: Center(
                child: Icon(
                  Icons.image_not_supported_rounded,
                  size: context.r(48),
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            SizedBox(
              height: context.h(300),
              child: PageView.builder(
                itemCount: allImages.length,
                itemBuilder: (context, index) {
                  return Stack(
                    children: [
                      Padding(
                        padding: context.paddingAll(8),
                        child: ClipRRect(
                          borderRadius: context.borderRadius(8),
                          child: Image.network(
                            allImages[index],
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) {
                              return Container(
                                color: colorScheme.surfaceContainerLow,
                                child: Icon(
                                  Icons.image_not_supported_rounded,
                                  color: colorScheme.onSurfaceVariant,
                                  size: 48,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Positioned(
                        top: context.h(16),
                        right: context.w(16),
                        child: Consumer<UploadedProductProvider>(
                          builder: (context, provider, child) {
                            return IconButton(
                              icon: Container(
                                padding: context.paddingAll(8),
                                decoration: BoxDecoration(
                                  color: colorScheme.error,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.delete_rounded,
                                  color: colorScheme.onError,
                                  size: context.r(20),
                                ),
                              ),
                              onPressed: provider.isLoading
                                  ? null
                                  : () => _showDeleteImageDialog(
                                      context,
                                      provider,
                                      allImages[index],
                                    ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _showDeleteImageDialog(
    BuildContext context,
    UploadedProductProvider provider,
    String imageUrl,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colorScheme.surface,
        title: Text(
          AppStrings.deleteImageTitle,
          style: theme.textTheme.titleLarge?.copyWith(color: colorScheme.onSurface),
        ),
        content: Text(
          AppStrings.areYouSureDeleteImage,
          style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppStrings.cancel, style: TextStyle(color: colorScheme.primary)),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              final success = await provider.deleteProductImage(product.id, imageUrl);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? AppStrings.imageDeletedSuccessfully
                          : provider.errorMessage ?? AppStrings.failedToDeleteImage,
                    ),
                    backgroundColor: success ? colorScheme.tertiary : colorScheme.error,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                if (success) provider.refresh();
              }
            },
            style: FilledButton.styleFrom(backgroundColor: colorScheme.error),
            child: Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: context.borderRadius(12),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: context.paddingAll(16),
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          Divider(height: 1, color: colorScheme.outline.withOpacity(0.2)),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value, {
    bool isStatus = false,
  }  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: context.paddingSym(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: context.w(100),
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: isStatus
                ? Container(
                    padding: context.paddingSym(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: product.isActive
                          ? colorScheme.tertiaryContainer.withOpacity(0.5)
                          : colorScheme.tertiaryContainer.withOpacity(0.3),
                      borderRadius: context.borderRadius(8),
                    ),
                    child: Text(
                      value,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: product.isActive
                            ? colorScheme.tertiary
                            : colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                : Text(
                    value,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: colorScheme.onSurface,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditProductScreen(
                    productId: product.id,
                    productModel: product,
                  ),
                ),
              ).then((shouldRefresh) {
                if (shouldRefresh == true && context.mounted) {
                  context.read<UploadedProductProvider>().refresh();
                }
              });
            },
            icon: Icon(Icons.edit_rounded),
            label: Text(AppStrings.editProductLabel),
            style: OutlinedButton.styleFrom(
              padding: context.paddingSym(vertical: 16),
            ),
          ),
        ),
        SizedBox(width: context.w(12)),
        Expanded(
          child: Consumer<UploadedProductProvider>(
            builder: (context, provider, child) {
              final isDeleting = provider.isLoading;
              return FilledButton.icon(
                onPressed: isDeleting
                    ? null
                    : () => _showDeleteConfirmation(context, provider),
                icon: isDeleting
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.onError,
                        ),
                      )
                    : const Icon(Icons.delete_rounded),
                label: Text(isDeleting ? AppStrings.deleting : AppStrings.delete),
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.error,
                  foregroundColor: colorScheme.onError,
                  padding: context.paddingSym(vertical: 16),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _showDeleteConfirmation(
    BuildContext context,
    UploadedProductProvider provider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colorScheme.surface,
        title: Text(
          AppStrings.deleteProductTitle,
          style: theme.textTheme.titleLarge?.copyWith(color: colorScheme.onSurface),
        ),
        content: Text(
          AppStrings.areYouSureDeleteProductWithWarning.replaceFirst('%s', product.title),
          style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppStrings.cancel, style: TextStyle(color: colorScheme.primary)),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              final success = await provider.deleteProduct(product.id);
              if (context.mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('"${product.title}" deleted successfully'),
                      backgroundColor: colorScheme.tertiary,
                      duration: const Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        provider.errorMessage ?? 'Failed to delete product',
                      ),
                      backgroundColor: colorScheme.error,
                      duration: const Duration(seconds: 3),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            style: FilledButton.styleFrom(backgroundColor: colorScheme.error),
            child: Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }
}
