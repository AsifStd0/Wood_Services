import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/views/Seller/data/views/seller_prduct.dart/seller_product_model.dart';
import 'package:wood_service/views/Seller/data/views/seller_prduct.dart/seller_product_provider.dart';
import 'package:wood_service/widgets/custom_textfield.dart';

class VariantsTab extends StatefulWidget {
  const VariantsTab({super.key});

  @override
  State<VariantsTab> createState() => _VariantsTabState();
}

class _VariantsTabState extends State<VariantsTab> {
  final _variantNameController = TextEditingController();
  final _variantColorController = TextEditingController();
  final _variantPriceController = TextEditingController();
  String _selectedType = 'Size';

  @override
  void dispose() {
    _variantNameController.dispose();
    _variantColorController.dispose();
    _variantPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SellerProductProvider>();
    final product = viewModel.product;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return SingleChildScrollView(
      padding: context.paddingAll(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            AppStrings.productVariants,
            style: TextStyle(
              fontSize: context.sp(20),
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          SizedBox(height: context.h(8)),
          Text(
            AppStrings.addVariantOptions,
            style: TextStyle(color: colorScheme.onSurface.withOpacity(0.7)),
          ),
          const SizedBox(height: 24),

          // Add Variant Form
          Container(
            padding: context.paddingAll(16),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: context.borderRadius(12),
              border: Border.all(color: colorScheme.outline),
            ),
            child: Column(
              children: [
                // Type selection
                Container(
                  decoration: BoxDecoration(
                    borderRadius: context.borderRadius(10),
                    border: Border.all(
                      color: colorScheme.outline.withOpacity(0.5),
                    ),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: _selectedType,
                    decoration: InputDecoration(
                    labelText: AppStrings.variantType,
                    hintText: AppStrings.selectCategory,
                      fillColor: colorScheme.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: colorScheme.outline),
                      ),
                      contentPadding: context.paddingSym(
                        horizontal: 12,
                        vertical: 16,
                      ),
                    ),
                    items: ['Size', 'Color', 'Material'].map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(
                          type,
                          style: TextStyle(color: colorScheme.onSurface),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedType = value!;
                      });
                    },
                  ),
                ),
                SizedBox(height: context.h(16)),

                // Variant Name/Value
                CustomTextFormField(
                  controller: _variantColorController,
                  hintText: AppStrings.variantExampleHint,
                  onChanged: (value) {
                    // Controller already handles this
                  },
                ),
                SizedBox(height: context.h(16)),

                // Price adjustment
                CustomTextFormField(
                  controller: _variantPriceController,
                  hintText: 'e.g., 10.00 or -5.00',
                  textInputType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (value) {
                    // Controller already handles this
                  },
                ),
                const SizedBox(height: 24),

                // Add button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _addVariant(context, viewModel);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Add Variant',
                      style: TextStyle(color: colorScheme.onPrimary),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const SizedBox(height: 24),

          // Current Variants
          if (product.variants.isNotEmpty) ...[
            Text(
              'Current Variants (${product.variants.length})',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 12),
            ...product.variants.map((variant) {
              return _buildVariantItem(variant, viewModel, context);
            }),
          ] else ...[
            // Empty state
            Container(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    Icons.inventory_outlined,
                    size: 60,
                    color: colorScheme.onSurface.withOpacity(0.7),
                  ),
                  SizedBox(height: context.h(16)),
                  Text(
                    'No variants added yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Add variants like sizes, colors, or materials',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildVariantItem(
    ProductVariant variant,
    SellerProductProvider viewModel,
    BuildContext context,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Row(
        children: [
          // Type indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getTypeColor(variant.type),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              variant.type.substring(0, 1).toUpperCase(),
              style: TextStyle(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Variant info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${variant.type}: ${variant.value}', // ✅ Use type and value
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurface,
                  ),
                ),
                Text(
                  'Price Adjustment: \$${variant.priceAdjustment}',
                  style: TextStyle(
                    color: colorScheme.onSurface.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Price
          Text(
            variant.priceAdjustment != 0
                ? '${variant.priceAdjustment > 0 ? '+' : ''}\$${variant.priceAdjustment.toStringAsFixed(2)}'
                : 'Base',
            style: TextStyle(
              color: variant.priceAdjustment > 0
                  ? colorScheme.primary
                  : variant.priceAdjustment < 0
                  ? colorScheme.error
                  : colorScheme.onSurface.withOpacity(0.7),
            ),
          ),

          // Delete button
          IconButton(
            icon: Icon(
              Icons.delete,
              size: 18,
              color: colorScheme.onSurface.withOpacity(0.7),
            ),
            color: colorScheme.onSurface.withOpacity(0.7),
            onPressed: () {
              // Since your model doesn't have ID, remove by index
              final index = viewModel.product.variants.indexOf(variant);
              if (index != -1) {
                viewModel.removeVariant(index); // ✅ FIXED: remove by index
              }

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Removed ${variant.type}: ${variant.value}',
                    style: TextStyle(color: colorScheme.onSurface),
                  ), // ✅ FIXED: use type and value
                  backgroundColor: colorScheme.error,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(String type) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    switch (type.toLowerCase()) {
      case 'size':
        return Colors.blue;
      case 'color':
        return Colors.purple;
      case 'material':
        return Colors.orange;
      default:
        return colorScheme.onSurface.withOpacity(0.7);
    }
  }

  void _addVariant(BuildContext context, SellerProductProvider viewModel) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    if (_variantColorController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter variant value',
            style: TextStyle(color: colorScheme.onSurface),
          ),
        ),
      );
      return;
    }

    if (_variantPriceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter price adjustment',
            style: TextStyle(color: colorScheme.onSurface),
          ),
        ),
      );
      return;
    }

    final price = double.tryParse(_variantPriceController.text) ?? 0.0;

    final variant = ProductVariant(
      type: _selectedType,
      value: _variantColorController.text, // ✅ FIXED: 'value' not 'name'
      priceAdjustment: price,
    );

    viewModel.addVariant(variant);

    // Clear form
    _variantColorController.clear();
    _variantPriceController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Added $_selectedType variant',
          style: TextStyle(color: colorScheme.onSurface),
        ),
        backgroundColor: colorScheme.primary,
      ),
    );
  }
}
