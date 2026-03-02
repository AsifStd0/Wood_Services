// screens/uploaded_product_detail_screen.dart
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/screen_utils.dart';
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
    final padding = ScreenUtils.space(16);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Product Details',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageSection(context),
            SizedBox(height: ScreenUtils.space(24)),
            _buildInfoCard(
              context,
              title: 'Basic Information',
              children: [
                _buildInfoRow(context, 'Title', product.title),
                _buildInfoRow(context, 'Category', product.category),
                _buildInfoRow(context, 'Product Type', product.productType),
                _buildInfoRow(context, 'Location', product.location),
                _buildInfoRow(context, 'Status', product.statusText, isStatus: true),
              ],
            ),
            SizedBox(height: ScreenUtils.space(16)),
            _buildInfoCard(
              context,
              title: 'Pricing',
              children: [
                _buildInfoRow(context, 'Price', product.formattedPrice),
                _buildInfoRow(context, 'Currency', product.currency),
                _buildInfoRow(context, 'Price Unit', product.priceUnit),
                _buildInfoRow(context, 'Tax Rate', '${product.taxRate}%'),
              ],
            ),
            SizedBox(height: ScreenUtils.space(16)),
            _buildInfoCard(
              context,
              title: 'Inventory',
              children: [
                _buildInfoRow(context, 'Stock Quantity', product.stockQuantity.toString()),
                _buildInfoRow(context, 'Low Stock Alert', product.lowStockAlert.toString()),
                _buildInfoRow(context, 'Availability', product.availability),
              ],
            ),
            SizedBox(height: ScreenUtils.space(16)),
            if (product.description.isNotEmpty)
              _buildInfoCard(
                context,
                title: 'Description',
                children: [
                  Padding(
                    padding: EdgeInsets.all(ScreenUtils.space(16)),
                    child: Text(
                      product.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
                    ),
                  ),
                ],
              ),
            if (product.description.isNotEmpty) SizedBox(height: ScreenUtils.space(16)),
            if (product.variants.isNotEmpty)
              _buildInfoCard(
                context,
                title: 'Variants (${product.variants.length})',
                children: [
                  ...product.variants.map(
                    (variant) => _buildVariantRow(context, variant),
                  ),
                ],
              ),
            if (product.variants.isNotEmpty) SizedBox(height: ScreenUtils.space(16)),
            if (product.tags.isNotEmpty)
              _buildInfoCard(
                context,
                title: 'Tags',
                children: [
                  Padding(
                    padding: EdgeInsets.all(ScreenUtils.space(16)),
                    child: Wrap(
                      spacing: ScreenUtils.space(8),
                      runSpacing: ScreenUtils.space(8),
                      children: product.tags.map((tag) => _buildTagChip(context, tag)).toList(),
                    ),
                  ),
                ],
              ),
            if (product.tags.isNotEmpty) SizedBox(height: ScreenUtils.space(16)),
            _buildInfoCard(
              context,
              title: 'Ratings & Statistics',
              children: [
                _buildInfoRow(
                  context,
                  'Average Rating',
                  product.ratings.average > 0
                      ? '${product.ratings.average.toStringAsFixed(1)} ⭐'
                      : 'No ratings yet',
                ),
                _buildInfoRow(context, 'Total Reviews', product.ratings.count.toString()),
                _buildInfoRow(context, 'Completed Projects', product.completedProjects.toString()),
              ],
            ),
            SizedBox(height: ScreenUtils.space(16)),
            _buildInfoCard(
              context,
              title: 'Timeline',
              children: [
                _buildInfoRow(context, 'Created At', _formatDate(product.createdAt)),
                _buildInfoRow(context, 'Last Updated', _formatDate(product.updatedAt)),
              ],
            ),
            SizedBox(height: ScreenUtils.space(24)),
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
      padding: EdgeInsets.symmetric(
        horizontal: ScreenUtils.space(16),
        vertical: ScreenUtils.space(8),
      ),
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
      padding: EdgeInsets.symmetric(
        horizontal: ScreenUtils.space(12),
        vertical: ScreenUtils.space(6),
      ),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withOpacity(0.5),
        borderRadius: BorderRadius.circular(ScreenUtils.r(16)),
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
    final padding = ScreenUtils.space(16);
    final radius = ScreenUtils.r(12);

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(radius),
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
            padding: EdgeInsets.all(padding),
            child: Row(
              children: [
                Icon(Icons.image_rounded, color: colorScheme.primary),
                SizedBox(width: ScreenUtils.space(8)),
                Text(
                  'Images (${allImages.length})',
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
              padding: EdgeInsets.all(ScreenUtils.space(40)),
              child: Center(
                child: Icon(
                  Icons.image_not_supported_rounded,
                  size: 48,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            SizedBox(
              height: 300,
              child: PageView.builder(
                itemCount: allImages.length,
                itemBuilder: (context, index) {
                  return Stack(
                    children: [
                      Padding(
                        padding: EdgeInsets.all(ScreenUtils.space(8)),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(ScreenUtils.r(8)),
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
                        top: ScreenUtils.space(16),
                        right: ScreenUtils.space(16),
                        child: Consumer<UploadedProductProvider>(
                          builder: (context, provider, child) {
                            return IconButton(
                              icon: Container(
                                padding: EdgeInsets.all(ScreenUtils.space(8)),
                                decoration: BoxDecoration(
                                  color: colorScheme.error,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.delete_rounded,
                                  color: colorScheme.onError,
                                  size: 20,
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
          'Delete Image',
          style: theme.textTheme.titleLarge?.copyWith(color: colorScheme.onSurface),
        ),
        content: Text(
          'Are you sure you want to delete this image? This action cannot be undone.',
          style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: TextStyle(color: colorScheme.primary)),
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
                          ? 'Image deleted successfully'
                          : provider.errorMessage ?? 'Failed to delete image',
                    ),
                    backgroundColor: success ? colorScheme.tertiary : colorScheme.error,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                if (success) provider.refresh();
              }
            },
            style: FilledButton.styleFrom(backgroundColor: colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final padding = ScreenUtils.space(16);
    final radius = ScreenUtils.r(12);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(radius),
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
            padding: EdgeInsets.all(padding),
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
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final horizontalPadding = ScreenUtils.space(16);
    final verticalPadding = ScreenUtils.space(12);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: verticalPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: ScreenUtils.w(100),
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
                    padding: EdgeInsets.symmetric(
                      horizontal: ScreenUtils.space(8),
                      vertical: ScreenUtils.space(4),
                    ),
                    decoration: BoxDecoration(
                      color: product.isActive
                          ? colorScheme.tertiaryContainer.withOpacity(0.5)
                          : colorScheme.tertiaryContainer.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(ScreenUtils.r(8)),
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
            icon: const Icon(Icons.edit_rounded),
            label: const Text('Edit Product'),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: ScreenUtils.space(16)),
            ),
          ),
        ),
        SizedBox(width: ScreenUtils.space(12)),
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
                label: Text(isDeleting ? 'Deleting...' : 'Delete'),
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.error,
                  foregroundColor: colorScheme.onError,
                  padding: EdgeInsets.symmetric(vertical: ScreenUtils.space(16)),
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
          'Delete Product',
          style: theme.textTheme.titleLarge?.copyWith(color: colorScheme.onSurface),
        ),
        content: Text(
          'Are you sure you want to delete "${product.title}"? This action cannot be undone.',
          style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: TextStyle(color: colorScheme.primary)),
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
