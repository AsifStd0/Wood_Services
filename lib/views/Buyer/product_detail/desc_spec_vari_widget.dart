import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/views/Buyer/Buyer_home/buyer_home_model.dart';
import 'package:wood_service/views/Buyer/Cart_buyer/buyer_cart_provider.dart';

class ProductTabsSection extends StatefulWidget {
  final BuyerProductModel product;

  const ProductTabsSection({super.key, required this.product});

  @override
  State<ProductTabsSection> createState() => _ProductTabsSectionState();
}

class _ProductTabsSectionState extends State<ProductTabsSection> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    // Get selected variant from Provider
    final selectedVariant = context.select<BuyerCartViewModel, String?>(
      (viewModel) => viewModel.selectedVariant,
    );

    final cartViewModel = Provider.of<BuyerCartViewModel>(
      context,
      listen: false,
    );

    return Column(
      children: [
        Row(
          children: [
            _buildTab(context, AppStrings.description, 0),
            _buildTab(context, AppStrings.specifications, 1),
            // TODO: Add product variants tab
            // _buildTab(context, AppStrings.selectVariant, 2),
            _buildTab(context, AppStrings.productVariants, 2),
          ],
        ),
        const SizedBox(height: 16),

        // Tab Content with REAL DATA from your model
        _buildTabContent(cartViewModel, selectedVariant),
      ],
    );
  }

  Widget _buildTab(BuildContext context, String title, int index) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },
        child: Container(
          padding: context.paddingSym(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected
                    ? colorScheme.primary
                    : Colors.transparent.withOpacity(0),
                width: 2,
              ),
            ),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
              fontSize: context.sp(12),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(
    BuyerCartViewModel cartViewModel,
    String? selectedVariant,
  ) {
    switch (_selectedTab) {
      case 0: // Description
        return _buildDescriptionTab(context);

      case 1: // Specifications
        return _buildSpecificationsTab(context, widget.product);

      case 2: // Variants
        return _buildVariantsTab(
          cartViewModel,
          selectedVariant,
          widget.product,
          context,
        );

      default:
        return const SizedBox();
    }
  }

  // ========== DESCRIPTION TAB (Using your model data) ==========
  Widget _buildDescriptionTab(BuildContext context) {
    final shortDescription = widget.product.shortDescription.trim();
    final longDescription = widget.product.longDescription.trim();

    if (shortDescription.isEmpty && longDescription.isEmpty) {
      return Container(
        padding: context.paddingAll(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: context.borderRadius(8),
        ),
        child: Center(
          child: Text(
            AppStrings.noDescriptionAvailable,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: context.paddingSym(horizontal: 10),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Short Description
          if (shortDescription.isNotEmpty) ...[
            Text(
              AppStrings.overview,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            Text(
              shortDescription,
              style: TextStyle(
                fontSize: context.sp(14),
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                height: 1.6,
              ),
            ),
            SizedBox(height: context.h(10)),
          ],

          // Long Description
          if (longDescription.isNotEmpty) ...[
            Text(
              AppStrings.detailedDescription,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            _buildFormattedText(longDescription),
          ],

          // Tags (if available)
          if (widget.product.tags.isNotEmpty) ...[
            Text(
              AppStrings.tags,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            Wrap(
              spacing: context.w(8),
              runSpacing: context.h(8),
              children: widget.product.tags.map((tag) {
                return Container(
                  padding: context.paddingSym(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    borderRadius: context.borderRadius(16),
                    border: Border.all(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.1),
                    ),
                  ),
                  child: Text(
                    '#$tag',
                    style: TextStyle(
                      fontSize: context.sp(12),
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFormattedText(String text) {
    final lines = text.split('\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        final trimmedLine = line.trim();

        if (trimmedLine.isEmpty) {
          return const SizedBox(height: 12);
        }

        // Check for bullet points
        if (trimmedLine.startsWith('- ') ||
            trimmedLine.startsWith('• ') ||
            trimmedLine.startsWith('* ')) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.circle,
                size: 6,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  trimmedLine.substring(2).trim(),
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.6),
                    height: 1.6,
                  ),
                ),
              ),
            ],
          );
        }
        // Check for numbered list
        else if (RegExp(r'^\d+\.\s').hasMatch(trimmedLine)) {
          final match = RegExp(r'^(\d+)\.\s+(.*)').firstMatch(trimmedLine);
          if (match != null) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${match.group(1)}.',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      match.group(2)!,
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.6),
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
        }

        // Regular paragraph
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            trimmedLine,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              height: 1.6,
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ========== SPECIFICATIONS TAB (Using your model data) ==========
Widget _buildSpecificationsTab(BuildContext context, product) {
  final dimensions = product.dimensions;
  final weight = product.weight;
  final dimensionSpec = product.dimensionSpec;

  // Check if any specification data is available
  final hasDimensions =
      dimensions != null &&
      (dimensions.length != null ||
          dimensions.width != null ||
          dimensions.height != null);

  final hasWeight = weight != null && weight > 0;
  final hasDimensionSpec = dimensionSpec != null && dimensionSpec.isNotEmpty;

  if (!hasDimensions && !hasWeight && !hasDimensionSpec) {
    return Container(
      padding: context.paddingAll(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: context.borderRadius(8),
      ),
      child: Center(
        child: Text(
          AppStrings.noSpecificationsAvailable,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }

  return Container(
    padding: context.paddingAll(16),
    decoration: BoxDecoration(
      color: Colors.grey[50],
      borderRadius: context.borderRadius(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.productSpecifications,
          style: TextStyle(
            fontSize: context.sp(16),
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        SizedBox(height: context.h(16)),

        // Stock Information
        _buildSpecItem(
          context: context,
          label: AppStrings.stockStatus,
          value: product.stockStatus,
          valueColor: product.isInStock ? Colors.green : Colors.red,
        ),

        _buildSpecItem(
          context: context,
          label: AppStrings.availableQuantity,
          value: AppStrings.unitsCount.replaceFirst(
            '%s',
            '${product.stockQuantity}',
          ),
        ),

        if (product.lowStockAlert != null) ...[
          _buildSpecItem(
            context: context,
            label: AppStrings.lowStockAlertLabel,
            value: AppStrings.unitsCount.replaceFirst(
              '%s',
              '${product.lowStockAlert}',
            ),
          ),
        ],

        // SKU
        if (product.sku != null && product.sku!.isNotEmpty) ...[
          _buildSpecItem(context: context, label: 'SKU', value: product.sku!),
        ],

        // Dimensions
        if (hasDimensions) ...[
          SizedBox(height: context.h(8)),
          Text(
            AppStrings.dimensions,
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          SizedBox(height: context.h(8)),

          if (dimensions!.length != null) ...[
            _buildSpecItem(
              context: context,
              label: AppStrings.length,
              value: '${dimensions.length!.toStringAsFixed(1)} cm',
            ),
          ],

          if (dimensions.width != null) ...[
            _buildSpecItem(
              context: context,
              label: AppStrings.width,
              value: '${dimensions.width!.toStringAsFixed(1)} cm',
            ),
          ],

          if (dimensions.height != null) ...[
            _buildSpecItem(
              context: context,
              label: AppStrings.height,
              value: '${dimensions.height!.toStringAsFixed(1)} cm',
            ),
          ],

          if (dimensions.formatted != null) ...[
            _buildSpecItem(
              context: context,
              label: AppStrings.formatted,
              value: dimensions.formatted!,
            ),
          ],
        ],

        // Weight
        if (hasWeight) ...[
          _buildSpecItem(
            context: context,
            label: AppStrings.weight,
            value: '${weight!.toStringAsFixed(2)} kg',
          ),
        ],

        // Dimension Spec (additional dimension info)
        if (hasDimensionSpec) ...[
          _buildSpecItem(
            context: context,
            label: AppStrings.dimensionSpecification,
            value: dimensionSpec!,
          ),
        ],

        // Additional Product Info
        SizedBox(height: context.h(8)),
        Text(
          AppStrings.productInformation,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: context.h(8)),

        _buildSpecItem(
          context: context,
          label: AppStrings.categoryLabel,
          value: product.category,
        ),

        if (product.currency.isNotEmpty) ...[
          _buildSpecItem(
            context: context,
            label: 'Currency',
            value: product.currency,
          ),
        ],

        if (product.taxRate != null && product.taxRate! > 0) ...[
          _buildSpecItem(
            context: context,
            label: AppStrings.taxRate,
            value: '${product.taxRate!.toStringAsFixed(2)}%',
          ),
        ],

        // Performance Metrics
        SizedBox(height: context.h(8)),
        Text(
          AppStrings.performance,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: context.h(8)),

        _buildSpecItem(
          context: context,
          label: AppStrings.views,
          value: '${product.views}',
        ),

        _buildSpecItem(
          context: context,
          label: AppStrings.totalSales,
          value: '${product.salesCount}',
        ),

        if (product.rating != null) ...[
          _buildSpecItem(
            context: context,
            label: AppStrings.averageRating,
            value: '${product.rating!.toStringAsFixed(1)} / 5.0',
            valueColor: Colors.amber,
          ),
        ],

        if (product.reviewCount != null) ...[
          _buildSpecItem(
            context: context,
            label: AppStrings.totalReviews,
            value: '${product.reviewCount}',
          ),
        ],

        _buildSpecItem(
          context: context,
          label: AppStrings.created,
          value: _formatDate(product.createdAt),
        ),

        if (product.updatedAt != product.createdAt) ...[
          _buildSpecItem(
            context: context,
            label: AppStrings.lastUpdated,
            value: _formatDate(product.updatedAt),
          ),
        ],
      ],
    ),
  );
}

Widget _buildSpecItem({
  required BuildContext context,
  required String label,
  required String value,
  Color? valueColor,
}) {
  return Padding(
    padding: context.paddingSym(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: context.w(140),
          child: Text(
            '$label:',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
              fontSize: context.sp(14),
            ),
          ),
        ),
        SizedBox(width: context.w(12)),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: valueColor ?? Colors.grey[700],
              fontSize: context.sp(14),
            ),
          ),
        ),
      ],
    ),
  );
}

String _formatDate(DateTime date) {
  final now = DateTime.now();
  final difference = now.difference(date);

  if (difference.inDays > 365) {
    final years = (difference.inDays / 365).floor();
    return '$years ${years == 1 ? 'year' : 'years'} ago';
  } else if (difference.inDays > 30) {
    final months = (difference.inDays / 30).floor();
    return '$months ${months == 1 ? 'month' : 'months'} ago';
  } else if (difference.inDays > 0) {
    return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
  } else if (difference.inHours > 0) {
    return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
  } else {
    return 'Today';
  }
}

// ========== VARIANTS TAB (Using your model data) ==========
Widget _buildVariantsTab(
  BuyerCartViewModel cartViewModel,
  String? selectedVariant,
  BuyerProductModel product,
  BuildContext context,
) {
  if (product.variants.isEmpty) {
    return Container(
      padding: context.paddingAll(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: context.borderRadius(8),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: context.r(48),
              color: Colors.grey[400],
            ),
            SizedBox(height: context.h(12)),
            Text(
              AppStrings.noVariantsAvailable,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                fontStyle: FontStyle.italic,
              ),
            ),
            SizedBox(height: context.h(8)),
            Text(
              'This product comes in standard configuration only',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Header
      Row(
        children: [
          Text(
            'Available Variants',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${product.variants.length} options',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),

      // Variant types summary
      if (product.variantTypes.isNotEmpty) ...[
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: product.variantTypes.map((type) {
            return Chip(
              label: Text(type, style: const TextStyle(fontSize: 12)),
              backgroundColor: Theme.of(
                context,
              ).colorScheme.surfaceContainerLow,
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
      ],

      // Variants list
      ...product.variants.map((variant) {
        final isSelected = selectedVariant == variant.value;
        final variantStock = variant.stock ?? product.stockQuantity;
        final isVariantInStock = variant.isActive && variantStock > 0;

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.surfaceContainerLow,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected
                    ? Theme.of(context).colorScheme.surfaceContainerLow
                    : Theme.of(context).colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.surfaceContainerLow,
                ),
              ),
              child: Center(
                child: Text(
                  variant.type[0].toUpperCase(),
                  style: TextStyle(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(
                            context,
                          ).colorScheme.onSurface.withOpacity(0.6),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            title: Text(
              '${variant.type}: ${variant.name}',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? Theme.of(context).colorScheme.onSurface
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stock status
                Text(
                  isVariantInStock ? '$variantStock in stock' : 'Out of stock',
                  style: TextStyle(
                    color: isVariantInStock
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),

                // Price adjustment
                if (variant.priceAdjustment != 0) ...[
                  const SizedBox(height: 2),
                  Text(
                    variant.priceAdjustment > 0
                        ? 'Extra: +\$${variant.priceAdjustment.toStringAsFixed(2)}'
                        : 'Discount: -\$${(variant.priceAdjustment * -1).toStringAsFixed(2)}',
                    style: TextStyle(
                      color: variant.priceAdjustment > 0
                          ? Theme.of(context).colorScheme.error
                          : Colors.green,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Selection indicator
                if (isSelected)
                  Icon(
                    Icons.check_circle_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),

                // SKU if available
                if (variant.sku != null && variant.sku!.isNotEmpty)
                  Text(
                    variant.sku!,
                    style: TextStyle(
                      fontSize: 10,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
              ],
            ),
            onTap: () {
              if (isVariantInStock) {
                cartViewModel.updateVariant(isSelected ? null : variant.value);
              }
            },
          ),
        );
      }),

      // Selected variant info
      if (selectedVariant != null) ...[
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Variant selected',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Price will be adjusted accordingly',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  cartViewModel.updateVariant(null);
                },
                child: Text(
                  'Clear',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}
