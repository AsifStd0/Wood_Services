import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/views/Buyer/Cart_buyer/buyer_cart_provider.dart';
import 'package:wood_service/widgets/app_input_decoration.dart';
import 'package:wood_service/widgets/custom_textfield.dart';

class CartCheckoutBottomSheet extends StatefulWidget {
  const CartCheckoutBottomSheet({super.key});

  @override
  State<CartCheckoutBottomSheet> createState() =>
      _CartCheckoutBottomSheetState();
}

class _CartCheckoutBottomSheetState extends State<CartCheckoutBottomSheet> {
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _estimatedDurationController = TextEditingController();
  final _specialRequirementsController = TextEditingController();

  String? _selectedDate;
  String _paymentMethod = 'card';
  bool _isLoading = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    _locationController.dispose();
    _estimatedDurationController.dispose();
    _specialRequirementsController.dispose();
    super.dispose();
  }

  Map<String, dynamic>? _buildOrderDetails() {
    final details = <String, dynamic>{};

    if (_descriptionController.text.trim().isNotEmpty) {
      details['description'] = _descriptionController.text.trim();
    }
    if (_locationController.text.trim().isNotEmpty) {
      details['location'] = _locationController.text.trim();
    }

    // preferredDate is REQUIRED by backend - use selected date or default to tomorrow
    if (_selectedDate != null && _selectedDate!.trim().isNotEmpty) {
      details['preferredDate'] = _selectedDate!.trim();
    } else {
      // Default to tomorrow if not selected
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      details['preferredDate'] =
          '${tomorrow.year.toString().padLeft(4, '0')}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';
    }

    if (_estimatedDurationController.text.trim().isNotEmpty) {
      details['estimatedDuration'] = _estimatedDurationController.text.trim();
    }
    if (_specialRequirementsController.text.trim().isNotEmpty) {
      details['specialRequirements'] = _specialRequirementsController.text
          .trim();
    }

    return details.isEmpty ? null : details;
  }

  Future<void> _pickPreferredDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      _selectedDate =
          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    });
  }

  Future<void> _handleCheckout() async {
    if (_isLoading) return;
    if (_descriptionController.text.trim().isEmpty ||
        _locationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.pleaseFillDescriptionAndLocation),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final cartViewModel = Provider.of<BuyerCartViewModel>(
        context,
        listen: false,
      );
      final orderDetails = _buildOrderDetails();

      log('🧾 Cart checkout...');
      log('   Items: ${cartViewModel.cartItems.length}');
      log('   Payment: $_paymentMethod');
      log('   OrderDetails: $orderDetails');

      final result = await cartViewModel.checkoutCart(
        paymentMethod: _paymentMethod,
        orderDetails: orderDetails,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      final ok = result['success'] == true;
      final msg =
          (result['message'] ??
                  (ok
                      ? AppStrings.checkoutSuccessful
                      : AppStrings.checkoutFailed))
              .toString();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: ok ? AppColors.success : AppColors.error,
          duration: const Duration(seconds: 3),
        ),
      );

      if (ok) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.failedToPlaceOrder}: $e'),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: context.paddingOnly(
          left: 16,
          right: 16,
          top: 16,
          bottom: 16 + bottomInset,
        ),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.checkout,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),

              Text(
                AppStrings.orderDetails,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              SizedBox(height: context.h(8)),
              CustomTextFormField(
                controller: _descriptionController,
                hintText: AppStrings.descriptionLabel,
                prefixIcon: Icon(
                  Icons.description,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                minline: 2,
                maxLines: 4,
              ),

              SizedBox(height: context.h(10)),
              CustomTextFormField(
                controller: _locationController,
                hintText: AppStrings.locationLabel,
                prefixIcon: Icon(
                  Icons.location_on,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
              ),

              SizedBox(height: context.h(10)),

              InkWell(
                onTap: _isLoading ? null : _pickPreferredDate,
                child: InputDecorator(
                  decoration: AppInputDecoration.outlined(
                    context: context,
                    labelText: AppStrings.preferredDate,
                    hintText: AppStrings.preferredDate,
                  ),

                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedDate ??
                              DateTime.now()
                                  .add(const Duration(days: 1))
                                  .toString()
                                  .split(' ')[0],
                        ),
                      ),
                      Icon(
                        Icons.calendar_today,
                        size: context.sp(18),
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: context.h(10)),

              // TextField(
              //   controller: _estimatedDurationController,
              //   textInputAction: TextInputAction.next,
              //   decoration: const InputDecoration(
              //     labelText: 'Estimated Duration (optional)',
              //     border: OutlineInputBorder(),
              //   ),
              // ),
              CustomTextFormField(
                controller: _estimatedDurationController,
                hintText: AppStrings.estimatedDurationOptional,
                prefixIcon: Icon(
                  Icons.schedule,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                minline: 1,
                maxLines: 3,
              ),
              SizedBox(height: context.h(10)),
              CustomTextFormField(
                controller: _specialRequirementsController,
                hintText: AppStrings.specialRequirementsOptional,
                prefixIcon: Icon(
                  Icons.info,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
                minline: 1,
                maxLines: 3,
              ),
              SizedBox(height: context.h(12)),

              Text(
                AppStrings.paymentMethod,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              SizedBox(height: context.h(8)),
              DropdownButtonFormField<String>(
                value: _paymentMethod,
                items: [
                  DropdownMenuItem(
                    value: 'card',
                    child: Text(
                      AppStrings.card,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  // DropdownMenuItem(value: 'cod', child: Text('Cash on Delivery')),
                  // DropdownMenuItem(value: 'mada', child: Text('Mada/SADAD')),
                  // DropdownMenuItem(value: 'apple_pay', child: Text('Apple Pay', style: TextStyle(color: Theme.of(context).colorScheme.onSurface,),),),
                ].map((e) => e).toList(),
                onChanged: _isLoading
                    ? null
                    : (v) => setState(() => _paymentMethod = v ?? 'card'),
                decoration: AppInputDecoration.outlined(
                  context: context,
                  labelText: AppStrings.paymentMethod,
                  hintText: AppStrings.paymentMethod,
                ),
              ),

              SizedBox(height: context.h(14)),
              SizedBox(
                width: double.infinity,
                height: context.h(48),
                child: ElevatedButton(
                  onPressed:
                      (_descriptionController.text.trim().isNotEmpty &&
                          _locationController.text.trim().isNotEmpty &&
                          !_isLoading)
                      ? _handleCheckout
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        Theme.of(context).brightness == Brightness.dark
                        ? AppColors.primary
                        : AppColors.yellowButton,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.r(12)),
                    ),
                  ),
                  child: _isLoading
                      ? SizedBox(
                          height: context.h(20),
                          width: context.w(20),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Theme.of(context).brightness == Brightness.dark
                                  ? AppColors.white
                                  : AppColors.black,
                            ),
                          ),
                        )
                      : Text(
                          AppStrings.placeOrder,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? AppColors.white
                                    : AppColors.black,
                              ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
