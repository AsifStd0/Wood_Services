import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/views/Seller/data/views/seller_prduct.dart/seller_product_provider.dart';
import 'package:wood_service/widgets/custom_textfield.dart';

class InventoryTab extends StatefulWidget {
  const InventoryTab({super.key});

  @override
  State<InventoryTab> createState() => _InventoryTabState();
}

class _InventoryTabState extends State<InventoryTab> {
  late TextEditingController _skuController;
  late TextEditingController _stockQuantityController;
  late TextEditingController _lowStockAlertController;
  late TextEditingController _weightController;
  late TextEditingController _lengthController;
  late TextEditingController _widthController;
  late TextEditingController _heightController;
  late TextEditingController _specificationController;

  late FocusNode _skuFocusNode;
  late FocusNode _stockQuantityFocusNode;
  late FocusNode _lowStockAlertFocusNode;
  late FocusNode _weightFocusNode;
  late FocusNode _lengthFocusNode;
  late FocusNode _widthFocusNode;
  late FocusNode _heightFocusNode;
  late FocusNode _specificationFocusNode;

  String? _lastProductId;
  bool _isInitialized = false;
  bool _lastLoadingState = false;

  @override
  void initState() {
    super.initState();
    _skuController = TextEditingController();
    _stockQuantityController = TextEditingController();
    _lowStockAlertController = TextEditingController();
    _weightController = TextEditingController();
    _lengthController = TextEditingController();
    _widthController = TextEditingController();
    _heightController = TextEditingController();
    _specificationController = TextEditingController();

    _skuFocusNode = FocusNode();
    _stockQuantityFocusNode = FocusNode();
    _lowStockAlertFocusNode = FocusNode();
    _weightFocusNode = FocusNode();
    _lengthFocusNode = FocusNode();
    _widthFocusNode = FocusNode();
    _heightFocusNode = FocusNode();
    _specificationFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _skuController.dispose();
    _stockQuantityController.dispose();
    _lowStockAlertController.dispose();
    _weightController.dispose();
    _lengthController.dispose();
    _widthController.dispose();
    _heightController.dispose();
    _specificationController.dispose();

    _skuFocusNode.dispose();
    _stockQuantityFocusNode.dispose();
    _lowStockAlertFocusNode.dispose();
    _weightFocusNode.dispose();
    _lengthFocusNode.dispose();
    _widthFocusNode.dispose();
    _heightFocusNode.dispose();
    _specificationFocusNode.dispose();
    super.dispose();
  }

  void _updateControllers(
    SellerProductProvider provider, {
    bool force = false,
  }) {
    final product = provider.product;

    // Update product ID tracking
    final currentProductId = product.id ?? '';
    if (_lastProductId != currentProductId) {
      _lastProductId = currentProductId;
      _isInitialized = false;
    }

    // Only update controllers if product changed or on initial load
    // AND field is not currently focused (user not typing)
    if (force || !_isInitialized) {
      // Update SKU only if not focused
      if (!_skuFocusNode.hasFocus) {
        if (_skuController.text != product.sku) {
          _skuController.text = product.sku;
        }
      }

      // Update Stock Quantity only if not focused
      if (!_stockQuantityFocusNode.hasFocus) {
        final stockText = product.stockQuantity.toString();
        if (_stockQuantityController.text != stockText) {
          _stockQuantityController.text = stockText;
        }
      }

      // Update Low Stock Alert only if not focused
      if (!_lowStockAlertFocusNode.hasFocus) {
        final alertText = product.lowStockAlert?.toString() ?? '5';
        if (_lowStockAlertController.text != alertText) {
          _lowStockAlertController.text = alertText;
        }
      }

      // Update Weight only if not focused
      if (!_weightFocusNode.hasFocus) {
        final weightText = product.weight?.toString() ?? '';
        if (_weightController.text != weightText) {
          _weightController.text = weightText;
        }
      }

      // Update Length only if not focused
      if (!_lengthFocusNode.hasFocus) {
        final lengthText = product.dimensions?.length.toString() ?? '';
        if (_lengthController.text != lengthText) {
          _lengthController.text = lengthText;
        }
      }

      // Update Width only if not focused
      if (!_widthFocusNode.hasFocus) {
        final widthText = product.dimensions?.width.toString() ?? '';
        if (_widthController.text != widthText) {
          _widthController.text = widthText;
        }
      }

      // Update Height only if not focused
      if (!_heightFocusNode.hasFocus) {
        final heightText = product.dimensions?.height.toString() ?? '';
        if (_heightController.text != heightText) {
          _heightController.text = heightText;
        }
      }

      // Update Specification only if not focused
      if (!_specificationFocusNode.hasFocus) {
        final specText = product.dimensions?.specification ?? '';
        if (_specificationController.text != specText) {
          _specificationController.text = specText;
        }
      }

      _isInitialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<SellerProductProvider>();
    final product = productProvider.product;

    // Update controllers when:
    // 1. Product ID changes (new product loaded)
    // 2. Loading state changes from true to false (API data just loaded)
    final currentProductId = product.id ?? '';
    final currentLoadingState = productProvider.isLoading;
    final productIdChanged = _lastProductId != currentProductId;
    final loadingJustFinished = _lastLoadingState && !currentLoadingState;

    if (productIdChanged || loadingJustFinished) {
      if (productIdChanged) {
        _lastProductId = currentProductId;
        _isInitialized = false; // Reset initialization when product changes
      }
      if (loadingJustFinished) {
        _isInitialized = false; // Reset initialization when API data loads
      }
      _lastLoadingState = currentLoadingState;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _updateControllers(productProvider, force: true);
        }
      });
    } else {
      _lastLoadingState = currentLoadingState;
    }

    return SingleChildScrollView(
      padding: context.paddingAll(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            context,
            AppStrings.inventoryManagement,
            AppStrings.manageStockLevelsSku,
          ),

          // SKU
          _buildTextFieldWithLabel(
            context,
            _skuController,
            _skuFocusNode,
            AppStrings.skuStockKeepingUnit,
            AppStrings.uniqueIdentifierInventory,
            AppStrings.hintSkuExample,
            Icons.qr_code_rounded,
            (value) => productProvider.updateSku(value),
          ),
          SizedBox(height: context.h(24)),

          // Stock Quantity
          _buildTextFieldWithLabel(
            context,
            _stockQuantityController,
            _stockQuantityFocusNode,
            AppStrings.stockQuantity,
            AppStrings.currentAvailableStock,
            '0',
            Icons.inventory_2_rounded,
            (value) {
              if (value.isEmpty) {
                productProvider.updateStockQuantity(0);
              } else {
                final stock = int.tryParse(value);
                if (stock != null) {
                  productProvider.updateStockQuantity(stock);
                }
              }
            },
          ),
          SizedBox(height: context.h(24)),

          // Low Stock Alert
          _buildTextFieldWithLabel(
            context,
            _lowStockAlertController,
            _lowStockAlertFocusNode,
            AppStrings.lowStockAlert,
            AppStrings.notifiedWhenStockReaches,
            '5',
            Icons.notifications_active_rounded,
            (value) {
              if (value.isEmpty) {
                productProvider.updateLowStockAlert(null);
              } else {
                final alert = int.tryParse(value);
                if (alert != null) {
                  productProvider.updateLowStockAlert(alert);
                }
              }
            },
          ),
          SizedBox(height: context.h(24)),

          // Weight & Dimensions
          _buildSectionSubHeader(
            context,
            AppStrings.weightAndDimensions,
            AppStrings.shippingWeightAndPackageDimensions,
          ),
          SizedBox(height: context.h(12)),

          Row(
            children: [
              Expanded(
                child: _buildDimensionField(
                  context,
                  _weightController,
                  _weightFocusNode,
                  AppStrings.weightKg,
                  Icons.scale_rounded,
                  (value) {
                    if (value.isEmpty) {
                      productProvider.updateWeight(null);
                    } else {
                      final weight = double.tryParse(value);
                      if (weight != null) {
                        productProvider.updateWeight(weight);
                      }
                    }
                  },
                ),
              ),
              SizedBox(width: context.w(12)),
              Expanded(
                child: _buildDimensionField(
                  context,
                  _lengthController,
                  _lengthFocusNode,
                  AppStrings.lengthCm,
                  Icons.straighten_rounded,
                  (value) {
                    if (value.isEmpty) {
                      productProvider.updateDimensions(length: null);
                    } else {
                      final length = double.tryParse(value);
                      if (length != null) {
                        productProvider.updateDimensions(length: length);
                      }
                    }
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: context.h(12)),
          Row(
            children: [
              Expanded(
                child: _buildDimensionField(
                  context,
                  _widthController,
                  _widthFocusNode,
                  AppStrings.widthCm,
                  Icons.straighten_rounded,
                  (value) {
                    if (value.isEmpty) {
                      productProvider.updateDimensions(width: null);
                    } else {
                      final width = double.tryParse(value);
                      if (width != null) {
                        productProvider.updateDimensions(width: width);
                      }
                    }
                  },
                ),
              ),
              SizedBox(width: context.w(12)),
              Expanded(
                child: _buildDimensionField(
                  context,
                  _heightController,
                  _heightFocusNode,
                  AppStrings.heightCm,
                  Icons.height_rounded,
                  (value) {
                    if (value.isEmpty) {
                      productProvider.updateDimensions(height: null);
                    } else {
                      final height = double.tryParse(value);
                      if (height != null) {
                        productProvider.updateDimensions(height: height);
                      }
                    }
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: context.h(24)),

          // Dimension Specification
          _buildTextFieldWithLabel(
            context,
            _specificationController,
            _specificationFocusNode,
            AppStrings.dimensionSpecification,
            AppStrings.humanReadableDimensions,
            AppStrings.hintEnterDimensions,
            Icons.aspect_ratio_rounded,
            (value) => productProvider.updateDimensions(specification: value),
          ),
          SizedBox(height: context.h(70)),
        ],
      ),
    );
  }

  Widget _buildTextFieldWithLabel(
    BuildContext context,
    TextEditingController controller,
    FocusNode focusNode,
    String title,
    String subtitle,
    String hintText,
    IconData icon,
    Function(String) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: _buildLabelStyle(context: context, fontSize: 18)),
        SizedBox(height: context.h(4)),
        Text(subtitle, style: _buildSubtitleStyle(context: context)),
        SizedBox(height: context.h(8)),
        CustomTextFormField(
          controller: controller,
          focusNode: focusNode,
          hintText: hintText,
          prefixIcon: Icon(icon, color: Colors.grey[400]),
          textInputType: TextInputType.number,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildDimensionField(
    BuildContext context,
    TextEditingController controller,
    FocusNode focusNode,
    String label,
    IconData icon,
    Function(String) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: context.sp(14),
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: context.h(4)),
        CustomTextFormField(
          controller: controller,
          focusNode: focusNode,
          hintText: label,
          prefixIcon: Icon(icon, size: 20, color: Colors.grey[400]),
          textInputType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    String subtitle,
  ) {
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

  Widget _buildSectionSubHeader(
    BuildContext context,
    String title,
    String subtitle,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: _buildLabelStyle(context: context, fontSize: 18)),
        SizedBox(height: context.h(4)),
        Text(subtitle, style: _buildSubtitleStyle(context: context)),
      ],
    );
  }

  TextStyle _buildLabelStyle({
    required BuildContext context,
    double fontSize = 16,
    Color? color,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return TextStyle(
      fontSize: context.sp(fontSize),
      fontWeight: FontWeight.w600,
      color: color ?? colorScheme.onSurface,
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
