import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/views/Seller/data/views/seller_prduct.dart/seller_product_model.dart';
import 'package:wood_service/views/Seller/data/views/seller_prduct.dart/seller_product_provider.dart';
import 'package:wood_service/widgets/custom_textfield.dart';

class BasicTab extends StatefulWidget {
  const BasicTab({super.key});

  @override
  State<BasicTab> createState() => _BasicTabState();
}

class _BasicTabState extends State<BasicTab> {
  late TextEditingController _titleController;
  late TextEditingController _shortDescController;
  late TextEditingController _descriptionController;
  String _productType = '';
  String _category = '';

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _shortDescController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _shortDescController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _updateControllers(SellerProduct product) {
    if (_titleController.text != product.title) {
      _titleController.text = product.title;
    }
    if (_shortDescController.text != product.shortDescription) {
      _shortDescController.text = product.shortDescription;
    }
    if (_descriptionController.text != product.description) {
      _descriptionController.text = product.description;
    }
    if (_productType != product.productType) {
      _productType = product.productType;
    }
    if (_category != product.category) {
      _category = product.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<SellerProductProvider>();
    final product = productProvider.product;

    // Update controllers when product data changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _updateControllers(product);
      }
    });

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return SingleChildScrollView(
      padding: context.paddingSym(horizontal: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildSectionHeader(
            context,
            AppStrings.basicInformation,
            AppStrings.enterBasicDetails,
          ),

          // Product Title
          Text(
            AppStrings.productTitleRequired,
            style: _buildLabelStyle(context: context, fontSize: 16),
          ),
          const SizedBox(height: 8),
          CustomTextFormField(
            controller: _titleController,
            hintText: AppStrings.hintProductTitle,
            onChanged: (value) => productProvider.updateTitle(value),
          ),
          const SizedBox(height: 24),

          // Short Description
          Text(
            AppStrings.shortDescriptionRequired,
            style: _buildLabelStyle(context: context, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.brieflyDescribeProduct,
            style: _buildSubtitleStyle(context: context),
          ),
          const SizedBox(height: 8),
          CustomTextFormField(
            controller: _shortDescController,
            minline: 3,
            maxLines: 3,
            hintText: 'Enter short description...',
            onChanged: (value) => productProvider.updateShortDescription(value),
          ),
          const SizedBox(height: 24),

          // Long Description
          Text(
            'Long Description *',
            style: _buildLabelStyle(context: context, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Detailed product information',
            style: _buildSubtitleStyle(context: context),
          ),
          const SizedBox(height: 8),
          CustomTextFormField(
            controller: _descriptionController,
            minline: 6,
            maxLines: 6,
            hintText: 'Enter detailed description...',
            onChanged: (value) => productProvider.updateDescription(value),
          ),
          const SizedBox(height: 24),

          // Product Type
          Text(
            'Product Type *',
            style: _buildLabelStyle(context: context, fontSize: 16),
          ),
          const SizedBox(height: 5),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.withOpacity(0.5)),
            ),
            child: DropdownButtonFormField<String>(
              key: ValueKey('productType_${_productType}'),
              value: _productType.isNotEmpty ? _productType : null,
              decoration: InputDecoration(
                hintText: 'Select a Product Type',
                fillColor: colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: colorScheme.outline),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Ready Product',
                  child: Text('Ready Product'),
                ),
                DropdownMenuItem(
                  value: 'Customize Product',
                  child: Text('Customize Product'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  productProvider.updateProductType(value);
                }
              },
            ),
          ),
          const SizedBox(height: 24),

          // Category
          Text(
            'Category *',
            style: _buildLabelStyle(context: context, fontSize: 16),
          ),
          const SizedBox(height: 5),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colorScheme.outline.withOpacity(0.5)),
            ),
            child: DropdownButtonFormField<String>(
              key: ValueKey('category_${_category}'),
              value: _category.isNotEmpty ? _category : null,
              decoration: InputDecoration(
                hintText: 'Select a category',
                fillColor: colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: colorScheme.outline),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Wood Cutting',
                  child: Text('Wood Cutting'),
                ),
                DropdownMenuItem(
                  value: 'Wood Polishing',
                  child: Text('Wood Polishing'),
                ),
                DropdownMenuItem(
                  value: 'Wood Installation',
                  child: Text('Wood Installation'),
                ),
                DropdownMenuItem(
                  value: 'Custom Furniture',
                  child: Text('Custom Furniture'),
                ),
                DropdownMenuItem(
                  value: 'Wood Repair',
                  child: Text('Wood Repair'),
                ),
                DropdownMenuItem(value: 'Other', child: Text('Other')),
              ],
              onChanged: (value) {
                if (value != null) {
                  productProvider.updateCategory(value);
                }
              },
            ),
          ),
          const SizedBox(height: 24),

          // Tags
          Text('Tags', style: _buildLabelStyle(context: context, fontSize: 16)),
          const SizedBox(height: 8),
          Text(
            'Add keywords to help customers find your product',
            style: _buildSubtitleStyle(context: context),
          ),
          const SizedBox(height: 8),
          _buildTagInput(context, productProvider, product),
          const SizedBox(height: 12),
          _buildTagChips(context, productProvider, product),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildTagInput(
    BuildContext context,
    SellerProductProvider provider,
    SellerProduct product,
  ) {
    final TextEditingController tagController = TextEditingController();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Row(
      children: [
        Expanded(
          child: CustomTextFormField(
            controller: tagController,
            hintText: 'e.g., handmade, organic, premium',
            onChanged: (value) {},
          ),
        ),
        const SizedBox(width: 12),
        ElevatedButton(
          onPressed: () {
            final tag = tagController.text.trim();
            if (tag.isNotEmpty) {
              final newTags = List<String>.from(product.tags)..add(tag);
              provider.updateTags(newTags);
              tagController.clear();
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text('Add'),
        ),
      ],
    );
  }

  Widget _buildTagChips(
    BuildContext context,
    SellerProductProvider provider,
    SellerProduct product,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    if (product.tags.isEmpty) return Container();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: product.tags.map((tag) {
        return Chip(
          label: Text(tag, style: _buildSubtitleStyle(context: context)),
          deleteIcon: Icon(Icons.close, size: 16, color: colorScheme.onPrimary),
          onDeleted: () {
            final newTags = List<String>.from(product.tags)..remove(tag);
            provider.updateTags(newTags);
          },
        );
      }).toList(),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, String subtitle) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _buildLabelStyle(context: context, fontSize: 18)),
          const SizedBox(height: 4),
          Text(subtitle, style: _buildSubtitleStyle(context: context)),
        ],
      ),
    );
  }

  TextStyle _buildLabelStyle({
    required BuildContext context,
    double fontSize = 16,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      color: colorScheme.onSurface,
    );
  }

  TextStyle _buildSubtitleStyle({required BuildContext context}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return TextStyle(
      fontSize: 14,
      color: colorScheme.onSurface.withOpacity(0.7),
    );
  }
}
