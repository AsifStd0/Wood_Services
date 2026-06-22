import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/views/Buyer/Buyer_home/buyer_home_model.dart';
import 'package:wood_service/views/Buyer/Cart_buyer/buyer_cart_provider.dart';
import 'package:wood_service/widgets/app_input_decoration.dart';
import 'package:wood_service/widgets/custom_textfield.dart';

class BuyNowBottomSheet extends StatefulWidget {
  final BuyerProductModel product;
  final int quantity;
  final String? selectedSize;
  final String? selectedVariant;
  final double totalPrice;

  const BuyNowBottomSheet({
    super.key,
    required this.product,
    required this.quantity,
    this.selectedSize,
    this.selectedVariant,
    required this.totalPrice,
  });

  @override
  State<BuyNowBottomSheet> createState() => _BuyNowBottomSheetState();
}

class _BuyNowBottomSheetState extends State<BuyNowBottomSheet> {
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _estimatedDurationController =
      TextEditingController();
  final TextEditingController _specialRequirementsController =
      TextEditingController();
  String? _selectedDate;
  String? _paymentMethod = 'card';
  bool _useSalePrice = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    _locationController.dispose();
    _estimatedDurationController.dispose();
    _specialRequirementsController.dispose();
    super.dispose();
  }

  // Calculate price breakdown
  Map<String, double> get priceBreakdown {
    final unitPrice = _useSalePrice && widget.product.salePrice != null
        ? widget.product.salePrice!
        : widget.product.basePrice;
    final subtotal = unitPrice * widget.quantity;
    final tax = (widget.product.taxRate ?? 0) * subtotal / 100;
    final total = subtotal + tax;

    return {
      'unitPrice': unitPrice,
      'subtotal': subtotal,
      'tax': tax,
      'total': total,
    };
  }

  double get unitPrice => priceBreakdown['unitPrice']!;
  double get subtotal => priceBreakdown['subtotal']!;
  double get tax => priceBreakdown['tax']!;
  double get total => priceBreakdown['total']!;

  // Build selectedVariants array
  List<Map<String, String>> _buildSelectedVariants() {
    final variants = <Map<String, String>>[];
    if (widget.selectedSize != null && widget.selectedSize!.isNotEmpty) {
      variants.add({'type': 'size', 'value': widget.selectedSize!});
    }
    if (widget.selectedVariant != null && widget.selectedVariant!.isNotEmpty) {
      // Determine variant type based on context
      final variantType =
          widget.selectedVariant!.toLowerCase().contains('color')
          ? 'color'
          : widget.selectedVariant!.toLowerCase().contains('finish')
          ? 'finish'
          : 'variant';
      variants.add({'type': variantType, 'value': widget.selectedVariant!});
    }
    return variants;
  }

  // Build orderDetails map
  Map<String, dynamic>? _buildOrderDetails() {
    final details = <String, dynamic>{};

    if (_descriptionController.text.isNotEmpty) {
      details['description'] = _descriptionController.text;
    }
    if (_locationController.text.isNotEmpty) {
      details['location'] = _locationController.text;
    }

    // preferredDate is REQUIRED by backend - use selected date or default to tomorrow
    if (_selectedDate != null && _selectedDate!.isNotEmpty) {
      details['preferredDate'] = _selectedDate!;
    } else {
      // Default to tomorrow if not selected
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      details['preferredDate'] =
          '${tomorrow.year.toString().padLeft(4, '0')}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';
    }

    if (_estimatedDurationController.text.isNotEmpty) {
      details['estimatedDuration'] = _estimatedDurationController.text;
    }
    if (_specialRequirementsController.text.isNotEmpty) {
      details['specialRequirements'] = _specialRequirementsController.text;
    }

    return details.isEmpty ? null : details;
  }

  Future<void> _handlePlaceOrder() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final cartViewModel = Provider.of<BuyerCartViewModel>(
        context,
        listen: false,
      );

      final selectedVariants = _buildSelectedVariants();
      final orderDetails = _buildOrderDetails();

      log('🛒 Placing order   111111...');
      log('   Service ID: ${widget.product.id}');
      log('   Quantity: ${widget.quantity}');
      log('   Use Sale Price: $_useSalePrice');
      log('   Payment Method: $_paymentMethod');
      log('   Selected Variants: $selectedVariants');
      log('   Order Details: $orderDetails');

      final result = await cartViewModel.buyNow(
        serviceId: widget.product.id,
        quantity: widget.quantity,
        useSalePrice: _useSalePrice,
        paymentMethod: _paymentMethod ?? 'card',
        selectedVariants: selectedVariants.isEmpty ? null : selectedVariants,
        orderDetails: orderDetails,
      );

      if (context.mounted) {
        setState(() {
          _isLoading = false;
        });
        log('asif khan afridi');
        if (result['success'] == true) {
          // Extract order ID from response
          final orderId = result['orderId'] ?? result['order']['_id'];
          log('✅ Order placed! ID: $orderId');
          log('message');
          log(' ---------- 1111111$orderId');
          Navigator.pop(context);
          // if (orderId != null) {
          //   log(' ---------- $orderId');
          //   // Navigate to review screen
          //   Navigator.push(
          //     context,
          //     MaterialPageRoute(
          //       builder: (_) => OrderRatingScreen(
          //         orderId: orderId,
          //         orderItemId: orderId, // Using orderId as fallback
          //         items: [widget.product.title],
          //         buyerProduct: widget.product,
          //         cartItemId: orderId,
          //         productId: widget.product.id,
          //         quantity: widget.quantity,
          //         totalPrice: total.toDouble(),
          //       ),
          //     ),
          //   );
          // } else {
          //   ScaffoldMessenger.of(context).showSnackBar(
          //     const SnackBar(
          //       content: Text('Order placed successfully!'),
          //       backgroundColor: Colors.green,
          //     ),
          //   );
          //   Navigator.pop(
          //     context,
          //     true,
          //   ); // Close bottom sheet and return to product
          // }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? AppStrings.failedToPlaceOrder),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (error) {
      log('❌ Place order error: $error');
      if (context.mounted) {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.failedToPlaceOrder}: $error'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      height: context.screenHeight * 0.9,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.r(20)),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: context.paddingAll(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Details
                    _buildProductDetails(),

                    SizedBox(height: context.h(20)),

                    // Variants Summary
                    if (widget.selectedSize != null ||
                        widget.selectedVariant != null)
                      _buildVariantsSummary(),

                    SizedBox(height: context.h(20)),

                    // Order Details Form
                    _buildOrderDetailsForm(),

                    SizedBox(height: context.h(20)),

                    // Payment Options
                    _buildPaymentOptions(),

                    SizedBox(height: context.h(20)),

                    // Price Breakdown
                    _buildPriceBreakdown(),

                    SizedBox(height: context.h(20)),
                  ],
                ),
              ),
            ),

            // Footer with Place Order Button
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final theme = Theme.of(context);
    return Container(
      padding: context.paddingAll(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        // color: AppColors.brightOrange,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outline.withOpacity(0.3)),
        ),
      ),
      child: Row(
        children: [
          Text(
            AppStrings.placeOrder,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildProductDetails() {
    return Container(
      padding: context.paddingAll(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: context.borderRadius(12),
      ),
      child: Row(
        children: [
          // Product Image
          ClipRRect(
            borderRadius: context.borderRadius(8),
            child: Image.network(
              widget.product.featuredImage ??
                  widget.product.imageGallery.firstOrNull ??
                  'https://via.placeholder.com/80',
              width: context.w(80),
              height: context.h(80),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                final cs = Theme.of(context).colorScheme;
                return Container(
                  width: context.w(80),
                  height: context.h(80),
                  color: cs.surfaceContainerHighest,
                  child: Icon(Icons.image, color: cs.onSurfaceVariant),
                );
              },
            ),
          ),
          SizedBox(width: context.w(12)),

          // Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.product.title,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: context.sp(15),
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: context.h(4)),
                Text(
                  AppStrings.quantityWithValue.replaceFirst(
                    '%s',
                    '${widget.quantity}',
                  ),
                  style: TextStyle(
                    fontSize: context.sp(14),
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: context.h(4)),
                Text(
                  '\$${unitPrice.toStringAsFixed(2)} ${AppStrings.eachLabel}',
                  style: TextStyle(
                    fontSize: context.sp(16),
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVariantsSummary() {
    return Container(
      padding: context.paddingAll(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: context.borderRadius(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.selectedOptions,
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          SizedBox(height: context.h(8)),
          if (widget.selectedSize != null)
            Text('${AppStrings.sizeLabel}: ${widget.selectedSize}'),
          if (widget.selectedVariant != null)
            Text('${AppStrings.variantLabel}: ${widget.selectedVariant}'),
        ],
      ),
    );
  }

  Widget _buildOrderDetailsForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.orderDetails,
          style: TextStyle(
            fontSize: context.sp(18),
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        SizedBox(height: context.h(12)),

        CustomTextFormField(
          controller: _descriptionController,
          hintText: AppStrings.describeOrderRequirements,
          maxLines: 3,
          validator: (value) =>
              value?.isEmpty == true ? AppStrings.requiredField : null,
          prefixIcon: Icon(Icons.description),
          textInputType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          textAlign: TextAlign.start,
          minline: 3,
          fillcolor: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),

        SizedBox(height: context.h(12)),

        CustomTextFormField(
          controller: _locationController,
          hintText: AppStrings.hintLocation,
          prefixIcon: Icon(Icons.location_on),
          textInputType: TextInputType.streetAddress,
          textInputAction: TextInputAction.next,
          textAlign: TextAlign.start,
          fillcolor: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),

        SizedBox(height: context.h(12)),

        // Preferred Date
        InkWell(
          onTap: () async {
            final now = DateTime.now();
            final selectedDate = await showDatePicker(
              context: context,
              initialDate: now.add(const Duration(days: 1)),
              firstDate: now,
              lastDate: now.add(const Duration(days: 365)),
            );
            if (selectedDate != null && mounted) {
              setState(() {
                _selectedDate =
                    '${selectedDate.year.toString().padLeft(4, '0')}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
              });
            }
          },
          child: InputDecorator(
            decoration: AppInputDecoration.outlined(
              context: context,
              labelText: AppStrings.preferredDate,
              hintText: AppStrings.preferredDate,
            ),
            child: Text(
              _selectedDate ??
                  DateTime.now()
                      .add(const Duration(days: 1))
                      .toString()
                      .split(' ')[0],
              style: TextStyle(
                color: _selectedDate != null
                    ? Theme.of(context).colorScheme.onSurface
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),

        SizedBox(height: context.h(12)),

        // Estimated Duration
        CustomTextFormField(
          controller: _estimatedDurationController,
          hintText: AppStrings.hintEstimatedDuration,
          prefixIcon: Icon(Icons.schedule),
          textInputType: TextInputType.text,
          textInputAction: TextInputAction.next,
          textAlign: TextAlign.start,
          fillcolor: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),

        SizedBox(height: context.h(12)),

        CustomTextFormField(
          controller: _specialRequirementsController,
          hintText: AppStrings.specialInstructions,
          maxLines: 2,
          prefixIcon: Icon(Icons.info),
          textInputType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          textAlign: TextAlign.start,
          fillcolor: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
      ],
    );
  }

  Widget _buildPaymentOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.paymentOptions,
          style: TextStyle(
            fontSize: context.sp(18),
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        SizedBox(height: context.h(12)),

        // Use Sale Price
        CheckboxListTile(
          title: Text(
            AppStrings.useSalePrice,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
          subtitle: Text(
            _useSalePrice && widget.product.salePrice != null
                ? '${AppStrings.salePriceLabel}: \$${widget.product.salePrice!.toStringAsFixed(2)}'
                : '${AppStrings.basePriceLabel}: \$${widget.product.basePrice.toStringAsFixed(2)}',
          ),
          value: _useSalePrice,
          onChanged: widget.product.salePrice != null
              ? (value) {
                  setState(() {
                    _useSalePrice = value ?? false;
                  });
                }
              : null,
          activeColor: Theme.of(context).colorScheme.primary,
        ),

        SizedBox(height: context.h(8)),

        // Payment Method
        Text(
          '${AppStrings.paymentMethodLabel}:',
          style: TextStyle(
            fontSize: context.sp(14),
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        SizedBox(height: context.h(8)),
        Row(
          children: [
            Expanded(
              child: RadioListTile<String>(
                title: Text(
                  AppStrings.card,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                value: 'card',
                groupValue: _paymentMethod,
                onChanged: (value) {
                  setState(() {
                    _paymentMethod = value;
                  });
                },
                activeColor: Theme.of(context).colorScheme.primary,
              ),
            ),
            // Expanded(
            //   child: RadioListTile<String>(
            //     title: const Text('Cash on Delivery'),
            //     value: 'cod',
            //     groupValue: _paymentMethod,
            //     onChanged: (value) {
            //       setState(() {
            //         _paymentMethod = value;
            //       });
            //     },
            //     activeColor: Theme.of(context).colorScheme.primary,
            //   ),
            // ),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceBreakdown() {
    return Container(
      padding: context.paddingAll(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: context.borderRadius(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.priceSummary,
            style: TextStyle(
              fontSize: context.sp(18),
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          SizedBox(height: context.h(12)),
          _buildPriceRow(
            AppStrings.unitPrice,
            '\$${unitPrice.toStringAsFixed(2)}',
          ),
          _buildPriceRow(AppStrings.quantity, '${widget.quantity}'),
          _buildPriceRow(
            AppStrings.subtotal,
            '\$${subtotal.toStringAsFixed(2)}',
          ),
          _buildPriceRow(
            AppStrings.taxLabel.replaceFirst('%s', '${widget.product.taxRate ?? 0}'),
            '\$${tax.toStringAsFixed(2)}',
          ),
          const Divider(),
          _buildPriceRow(
            AppStrings.total,
            '\$${total.toStringAsFixed(2)}',
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: context.paddingSym(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: context.sp(isTotal ? 18 : 14),
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: context.sp(isTotal ? 18 : 14),
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      padding: context.paddingAll(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          top: BorderSide(color: colorScheme.outline.withOpacity(0.3)),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${AppStrings.total}:',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              Text(
                '\$${total.toStringAsFixed(2)}',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: context.h(12)),
          SizedBox(
            width: double.infinity,
            height: context.h(50),
            child: ElevatedButton(
              onPressed:
                  (_descriptionController.text.isNotEmpty &&
                      _locationController.text.isNotEmpty &&
                      !_isLoading)
                  ? _handlePlaceOrder
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brightOrange,
                foregroundColor: colorScheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: context.borderRadius(12),
                ),
                elevation: 2,
              ),
              child: _isLoading
                  ? SizedBox(
                      height: context.h(20),
                      width: context.w(20),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.white,
                        ),
                      ),
                    )
                  : Text(
                      AppStrings.buyNow,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
