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
          SizedBox(height: context.h(8)),
          CustomTextFormField(
            controller: _titleController,
            hintText: AppStrings.hintProductTitle,
            onChanged: (value) => productProvider.updateTitle(value),
          ),
          SizedBox(height: context.h(24)),

          // Short Description
          Text(
            AppStrings.shortDescriptionRequired,
            style: _buildLabelStyle(context: context, fontSize: 16),
          ),
          SizedBox(height: context.h(8)),
          Text(
            AppStrings.brieflyDescribeProduct,
            style: _buildSubtitleStyle(context: context),
          ),
          SizedBox(height: context.h(8)),
          CustomTextFormField(
            controller: _shortDescController,
            minline: 3,
            maxLines: 3,
            hintText: AppStrings.hintShortDescription,
            onChanged: (value) => productProvider.updateShortDescription(value),
          ),
          SizedBox(height: context.h(24)),

          // Long Description
          Text(
            AppStrings.longDescriptionRequired,
            style: _buildLabelStyle(context: context, fontSize: 16),
          ),
          SizedBox(height: context.h(8)),
          Text(
            AppStrings.detailedProductInfo,
            style: _buildSubtitleStyle(context: context),
          ),
          SizedBox(height: context.h(8)),
          CustomTextFormField(
            controller: _descriptionController,
            minline: 6,
            maxLines: 6,
            hintText: AppStrings.hintDetailedDescription,
            onChanged: (value) => productProvider.updateDescription(value),
          ),
          SizedBox(height: context.h(24)),

          // Product Type
          Text(
            AppStrings.productTypeRequired,
            style: _buildLabelStyle(context: context, fontSize: 16),
          ),
          SizedBox(height: context.h(5)),
          Container(
            decoration: BoxDecoration(
              borderRadius: context.borderRadius(10),
              border: Border.all(color: colorScheme.outline.withOpacity(0.5)),
            ),
            child: DropdownButtonFormField<String>(
              key: ValueKey('productType_${_productType}'),
              value: _productType.isNotEmpty ? _productType : null,
              decoration: InputDecoration(
                hintText: AppStrings.selectProductType,
                fillColor: colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: context.borderRadius(8),
                  borderSide: BorderSide(color: colorScheme.outline),
                ),
              ),
              items: [
                DropdownMenuItem(
                  value: AppStrings.readyProduct,
                  child: Text(AppStrings.readyProduct),
                ),
                DropdownMenuItem(
                  value: AppStrings.customizeProduct,
                  child: Text(AppStrings.customizeProduct),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  productProvider.updateProductType(value);
                }
              },
            ),
          ),
          SizedBox(height: context.h(24)),

          // Category
          Text(
            AppStrings.categoryRequired,
            style: _buildLabelStyle(context: context, fontSize: 16),
          ),
          SizedBox(height: context.h(5)),
          Container(
            decoration: BoxDecoration(
              borderRadius: context.borderRadius(10),
              border: Border.all(color: colorScheme.outline.withOpacity(0.5)),
            ),
            child: DropdownButtonFormField<String>(
              key: ValueKey('category_${_category}'),
              value: _category.isNotEmpty ? _category : null,
              decoration: InputDecoration(
                hintText: AppStrings.selectCategory,
                fillColor: colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: context.borderRadius(8),
                  borderSide: BorderSide(color: colorScheme.outline),
                ),
                contentPadding: context.paddingSym(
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
          SizedBox(height: context.h(24)),

          // Tags
          Text('Tags', style: _buildLabelStyle(context: context, fontSize: 16)),
          SizedBox(height: context.h(8)),
          Text(
            AppStrings.addTagsHint,
            style: _buildSubtitleStyle(context: context),
          ),
          SizedBox(height: context.h(8)),
          _buildTagInput(context, productProvider, product),
          SizedBox(height: context.h(12)),
          _buildTagChips(context, productProvider, product),
          SizedBox(height: context.h(80)),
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
            hintText: AppStrings.hintTagExample,
            onChanged: (value) {},
          ),
        ),
        SizedBox(width: context.w(12)),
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
          child: Text(AppStrings.addLabel),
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
          deleteIcon: Icon(Icons.close, size: context.sp(16), color: colorScheme.onPrimary),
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
      padding: context.paddingSym(vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: context.borderRadius(12),
        border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _buildLabelStyle(context: context, fontSize: 18)),
          SizedBox(height: context.h(4)),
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
      fontSize: context.sp(fontSize),
      fontWeight: FontWeight.w600,
      color: colorScheme.onSurface,
    );
  }

  TextStyle _buildSubtitleStyle({required BuildContext context}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return TextStyle(
      fontSize: context.sp(14),
      color: colorScheme.onSurface.withOpacity(0.7),
    );
  }
}
