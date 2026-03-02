import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_extensions.dart';
import 'package:wood_service/Responsive/screen_utils.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/Seller_Ads_Own_Products/create_product_ad_screen.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/Seller_Ads_Own_Products/seller_own_ad_provider.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/uploaded_product_detail_screen.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/uploaded_product_model.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/uploaded_product_provider.dart';

Widget buildProductUploadCard(
  UploadedProductModel product,
  UploadedProductProvider provider,
  BuildContext context,
) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  final radius = ScreenUtils.r(12);
  final padding = ScreenUtils.space(8);

  return GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (detailContext) => ChangeNotifierProvider.value(
            value: provider,
            child: UploadedProductDetailScreen(product: product),
          ),
        ),
      ).then((_) {
        provider.refresh();
      });
    },
    child: Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: colorScheme.outline.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(radius),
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
                                size: 40,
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
                            size: 40,
                          ),
                        ),
                ),
                Positioned(
                  top: padding,
                  right: padding,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _createAdForProduct(context, product),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: EdgeInsets.all(ScreenUtils.space(8)),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withOpacity(0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: theme.shadowColor.withOpacity(0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.campaign_rounded,
                          color: colorScheme.onPrimary,
                          size: 18,
                        ),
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
              padding: EdgeInsets.all(padding),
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
                  SizedBox(height: ScreenUtils.space(2)),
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
                      Expanded(
                        child: Text(
                          product.formattedPrice,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colorScheme.primary,
                            fontSize: ScreenUtils.sp(14),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: ScreenUtils.space(6).w),
                      Flexible(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: ScreenUtils.space(6).w,
                            vertical: ScreenUtils.space(2),
                          ),
                          decoration: BoxDecoration(
                            color: product.stockQuantity > 0
                                ? colorScheme.tertiaryContainer.withOpacity(0.6)
                                : colorScheme.errorContainer.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(
                              ScreenUtils.r(8),
                            ),
                          ),
                          child: Text(
                            '${double.tryParse(product.stockQuantity.toString())?.toStringAsFixed(0) ?? product.stockQuantity.toString()} stock',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: product.stockQuantity > 0
                                  ? colorScheme.tertiary
                                  : colorScheme.error,
                              fontWeight: FontWeight.w600,
                              fontSize: ScreenUtils.sp(10),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (product.variants.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: ScreenUtils.space(4).h),
                      child: Text(
                        '${product.variants.length} variants',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: ScreenUtils.sp(10),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

void _createAdForProduct(BuildContext context, UploadedProductModel product) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => ChangeNotifierProvider(
      create: (_) => SellerOwnAdProvider(),
      child: CreateProductAdScreen(product: product),
    ),
  ).then((created) {
    if (created == true && context.mounted) {
      final colorScheme = Theme.of(context).colorScheme;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Ad request created successfully!'),
          backgroundColor: colorScheme.tertiary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  });
}

Widget buildEmptyState(BuildContext context, UploadedProductProvider provider) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;

  return Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 64,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 20),
          Text(
            'No products found',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            provider.statusFilter != null
                ? 'Try changing the filter'
                : 'Start by uploading your first product',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
