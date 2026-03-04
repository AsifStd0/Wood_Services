// widgets/uploaded_product_section.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/app/locator.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/uploaded_product_model.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/uploaded_product_provider.dart';

class UploadedProductSection extends StatefulWidget {
  const UploadedProductSection({super.key});

  @override
  State<UploadedProductSection> createState() => _UploadedProductSectionState();
}

class _UploadedProductSectionState extends State<UploadedProductSection> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<UploadedProductProvider>();
      provider.loadProducts(status: null);
    });
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent * 0.8) {
        final provider = context.read<UploadedProductProvider>();
        if (provider.hasMore && !provider.isLoading) {
          provider.loadMore();
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ChangeNotifierProvider(
      create: (_) => locator<UploadedProductProvider>(),
      child: Consumer<UploadedProductProvider>(
        builder: (context, provider, child) {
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
                _buildHeader(context, provider),
                Divider(height: 1, color: colorScheme.outline.withOpacity(0.2)),
                if (provider.isLoading && provider.products.isEmpty)
                  _buildLoadingState(context)
                else if (provider.isEmpty)
                  _buildEmptyState(context, provider)
                else
                  _buildProductList(context, provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UploadedProductProvider provider) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: context.paddingAll(16),
      child: Row(
        children: [
          Icon(Icons.inventory_2_rounded, color: colorScheme.primary, size: context.r(24)),
          SizedBox(width: context.w(12)),
          Expanded(
            child: Text(
              AppStrings.myUploadedProducts,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: context.paddingAll(40),
      child: Center(
        child: SizedBox(
          width: context.w(40),
          height: context.h(40),
          child: CircularProgressIndicator(
            strokeWidth: context.r(2),
            color: colorScheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    UploadedProductProvider provider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: context.paddingAll(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: context.r(64),
            color: colorScheme.onSurfaceVariant,
          ),
          SizedBox(height: context.h(16)),
          Text(
            AppStrings.noProductsFound,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          SizedBox(height: context.h(8)),
          Text(
            provider.statusFilter != null
                ? AppStrings.tryChangingFilter
                : AppStrings.startByUploadingFirstProduct,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProductList(
    BuildContext context,
    UploadedProductProvider provider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final padding = context.w(8);

    return Column(
      children: [
        GridView.builder(
          controller: _scrollController,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: context.paddingAll(8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: padding,
            mainAxisSpacing: padding,
            childAspectRatio: 0.66,
          ),
          itemCount: provider.products.length,
          itemBuilder: (context, index) {
            return _buildProductCard(
              context,
              provider.products[index],
              provider,
            );
          },
        ),
        if (provider.isLoading && provider.products.isNotEmpty)
          Padding(
            padding: context.paddingAll(16),
            child: Center(
              child: SizedBox(
                width: context.w(32),
                height: context.h(32),
                child: CircularProgressIndicator(
                  strokeWidth: context.r(2),
                  color: colorScheme.primary,
                ),
              ),
            ),
          ),
        if (provider.hasMore && !provider.isLoading)
          Padding(
            padding: context.paddingAll(16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => provider.loadMore(),
                child: Text(AppStrings.loadMore),
              ),
            ),
          ),
        if (provider.totalProducts > 0)
          Padding(
            padding: context.paddingAll(16),
            child: Text(
              AppStrings.showingProductsCount
                  .replaceFirst('%s', provider.products.length.toString())
                  .replaceFirst('%s', provider.totalProducts.toString()),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    UploadedProductModel product,
    UploadedProductProvider provider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: context.borderRadius(12),
        border: Border.all(color: colorScheme.outline.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.06),
            blurRadius: context.r(6),
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(context.r(12)),
                  ),
                  child: product.displayImage.isNotEmpty
                      ? Image.network(
                          product.displayImage,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) {
                            return Container(
                              color: colorScheme.surfaceContainerLow,
                              child: Icon(
                                Icons.image_not_supported_rounded,
                                color: colorScheme.onSurfaceVariant,
                                size: context.r(40),
                              ),
                            );
                          },
                          loadingBuilder: (_, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              color: colorScheme.surfaceContainerLow,
                              child: Center(
                                child: CircularProgressIndicator(
                                  value:
                                      loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                      : null,
                                  color: colorScheme.primary,
                                ),
                              ),
                            );
                          },
                        )
                      : Container(
                          color: colorScheme.surfaceContainerLow,
                          child: Icon(
                            Icons.image_not_supported_rounded,
                            color: colorScheme.onSurfaceVariant,
                            size: context.r(40),
                          ),
                        ),
                ),
                Positioned(
                  top: context.h(8),
                  left: context.w(8),
                  child: GestureDetector(
                    onTap: () => _showDeleteDialog(context, product, provider),
                    child: Container(
                      padding: context.paddingAll(6),
                      decoration: BoxDecoration(
                        color: colorScheme.error.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: colorScheme.onError,
                          size: context.r(16),
                        ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: context.paddingAll(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: context.h(4)),
                  Text(
                    product.category,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        product.formattedPrice,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.primary,
                        ),
                      ),
                      Container(
                        padding: context.paddingSym(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: product.stockQuantity > 0
                              ? colorScheme.tertiaryContainer.withOpacity(0.6)
                              : colorScheme.errorContainer.withOpacity(0.5),
                          borderRadius: context.borderRadius(8),
                        ),
                        child: Text(
                          AppStrings.stockLabel
                              .replaceFirst('%s', product.stockQuantity.toString()),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: product.stockQuantity > 0
                                ? colorScheme.tertiary
                                : colorScheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (product.variants.isNotEmpty)
                    Padding(
                      padding: context.paddingOnly(top: 4),
                      child: Text(
                        AppStrings.variantsCount
                            .replaceFirst('%s', product.variants.length.toString()),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: context.sp(10),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    UploadedProductModel product,
    UploadedProductProvider provider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colorScheme.surface,
        title: Text(
          AppStrings.deleteProductTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            color: colorScheme.onSurface,
          ),
        ),
        content: Text(
          AppStrings.areYouSureDeleteProduct.replaceFirst('%s', product.title),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.cancel, style: TextStyle(color: colorScheme.primary)),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await provider.deleteProduct(product.id);
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.productDeletedSuccessfully),
                    backgroundColor: colorScheme.tertiary,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } else if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      provider.errorMessage ?? AppStrings.failedToDeleteProduct,
                    ),
                    backgroundColor: colorScheme.error,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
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
