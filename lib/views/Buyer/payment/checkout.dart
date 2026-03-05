import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/views/Buyer/Model/cart_item_model.dart';
import 'package:wood_service/widgets/custom_textfield.dart';

class CheckoutScreen extends StatefulWidget {
  // ✅ Accept cart items from previous screen
  final List<CartItemModelData> cartItems;

  const CheckoutScreen({super.key, required this.cartItems});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _selectedPaymentIndex = 0;
  bool _agreeToTerms = false;
  late List<CartItemModelData> _selectedItems; // Store selected items
  double _subtotal = 0.0;
  double _total = 0.0;

  final List<PaymentMethod> _paymentMethods = [
    PaymentMethod(
      icon: Icons.credit_card,
      title: 'Credit/Debit Card',
      type: 'card',
    ),
    PaymentMethod(
      icon: Icons.account_balance,
      title: 'Mada/SADAD',
      type: 'mada',
    ),
    PaymentMethod(
      icon: Icons.phone_iphone,
      title: 'Apple Pay',
      type: 'apple_pay',
    ),
    PaymentMethod(icon: Icons.money, title: 'Cash on Delivery', type: 'cod'),
  ];

  @override
  void initState() {
    super.initState();
    // ✅ Initialize with passed cart items
    _selectedItems = widget.cartItems;
    _calculateTotals();
  }

  void _calculateTotals() {
    // Calculate subtotal from selected items
    _subtotal = _selectedItems.fold(0.0, (sum, item) {
      return sum + (item.price * item.quantity);
    });

    // For now, shipping is free
    _total = _subtotal;
  }

  void _selectPaymentMethod(int index) {
    setState(() {
      _selectedPaymentIndex = index;
    });
    print('Selected payment: ${_paymentMethods[index].title}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.checkout,
          style: TextStyle(fontSize: context.sp(18)),
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: context.paddingAll(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOrderSummary(context),
            SizedBox(height: context.h(24)),
            _buildPaymentMethod(),
            SizedBox(height: context.h(24)),
            _buildOrderTotal(),
            SizedBox(height: context.h(24)),
            _buildTermsAgreement(),
            SizedBox(height: context.h(10)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock, color: AppColors.grey, size: context.sp(15)),
                Text(
                  AppStrings.secureCheckout,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: context.sp(12),
                  ),
                ),
              ],
            ),
            SizedBox(height: context.h(16)),
            _buildPlaceOrderButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(BuildContext context) {
    return Container(
      padding: context.paddingAll(16),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: context.borderRadius(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.orderSummary,
            style: TextStyle(
              fontSize: context.sp(18),
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: context.h(12)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${AppStrings.viewCart} (${_selectedItems.length} ${AppStrings.items})',
                style: TextStyle(fontSize: context.sp(14)),
              ),
              IconButton(
                icon: Icon(Icons.arrow_forward_ios, size: context.sp(16)),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          SizedBox(height: context.h(12)),
          ..._selectedItems.take(2).map((item) => _buildCartItemRow(item)),
          if (_selectedItems.length > 2)
            Text(
              AppStrings.andMoreItems.replaceAll('%s', '${_selectedItems.length - 2}'),
              style: TextStyle(
                fontSize: context.sp(12),
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          SizedBox(height: context.h(12)),
          Row(
            children: [
              Expanded(
                child: CustomTextFormField(
                  contentPadding: context.paddingSym(vertical: 15, horizontal: 15),
                  hintText: AppStrings.enterPromoCode,
                  fillcolor: AppColors.orangeLight,
                  onChanged: (value) {},
                  suffixIcon: Container(
                    margin: context.paddingOnly(right: 4),
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brightOrange,
                        shape: RoundedRectangleBorder(
                          borderRadius: context.borderRadius(8),
                        ),
                        padding: context.paddingSym(horizontal: 16, vertical: 8),
                        minimumSize: Size.zero,
                      ),
                      child: Text(
                        AppStrings.apply,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: context.sp(14),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCartItemRow(CartItemModelData item) {
    return Builder(
      builder: (context) {
        return Padding(
          padding: context.paddingSym(vertical: 4),
          child: Row(
            children: [
              Container(
                width: context.w(40),
                height: context.h(40),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: context.borderRadius(6),
                ),
                child: Icon(
                  Icons.shopping_bag,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  size: context.sp(20),
                ),
              ),
              SizedBox(width: context.w(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productName,
                      style: TextStyle(fontSize: context.sp(14)),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    Text(
                      '${AppStrings.quantity}: ${item.quantity} × \$${item.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: context.sp(12),
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '\$${(item.price * item.quantity).toStringAsFixed(2)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: context.sp(14),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentMethod() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.paymentMethod,
          style: TextStyle(
            fontSize: context.sp(18),
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: context.h(16)),

        // Payment Options
        ..._paymentMethods.asMap().entries.map((entry) {
          final index = entry.key;
          final method = entry.value;
          return _buildPaymentOption(
            icon: method.icon,
            title: method.title,
            isSelected: _selectedPaymentIndex == index,
            onTap: () => _selectPaymentMethod(index),
          );
        }),
      ],
    );
  }

  Widget _buildPaymentOption({
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Builder(
      builder: (context) {
        return GestureDetector(
          onTap: onTap,
          child: Container(
            margin: context.paddingOnly(bottom: 8),
            padding: context.paddingAll(16),
            decoration: BoxDecoration(
              color: isSelected
                  ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.2)
                  : Colors.transparent,
              border: Border.all(
                color: isSelected
                    ? AppColors.brightOrange
                    : Theme.of(context).colorScheme.outline,
                width: isSelected ? 2 : 1,
              ),
              borderRadius: context.borderRadius(8),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isSelected ? AppColors.brightOrange : Theme.of(context).colorScheme.onSurfaceVariant,
                  size: context.sp(24),
                ),
                SizedBox(width: context.w(12)),
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? AppColors.brightOrange : Theme.of(context).colorScheme.onSurface,
                    fontSize: context.sp(16),
                  ),
                ),
            const Spacer(),
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    color: AppColors.brightOrange,
                    size: context.sp(24),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOrderTotal() {
    return Container(
      padding: context.paddingAll(16),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: context.borderRadius(12),
      ),
      child: Column(
        children: [
          Text(
            AppStrings.orderTotal,
            style: TextStyle(
              fontSize: context.sp(18),
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: context.h(16)),
          _buildTotalRow(AppStrings.subtotal, '\$${_subtotal.toStringAsFixed(2)}'),
          _buildTotalRow(AppStrings.shipping, 'Free'),
          Divider(height: context.h(24)),
          _buildTotalRow(
            AppStrings.total,
            '\$${_total.toStringAsFixed(2)}',
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 18 : 14,
              color: isTotal ? Colors.black : Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsAgreement() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: _agreeToTerms,
          onChanged: (value) {
            setState(() {
              _agreeToTerms = value ?? false;
            });
          },
          activeColor: AppColors.brightOrange,
        ),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 14, color: Colors.black),
              children: [
                const TextSpan(text: 'I agree to the '),
                TextSpan(
                  text: 'digital contract',
                  style: const TextStyle(
                    color: AppColors.brightOrange,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      _showDigitalContract(context);
                    },
                ),
                const TextSpan(text: ' and terms of service.'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showDigitalContract(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Digital Contract'),
        content: const SingleChildScrollView(
          child: Text(
            'This is the digital contract content...\n\n'
            '1. Terms and conditions apply\n'
            '2. Return policy information\n'
            '3. Warranty details\n'
            '4. Privacy policy\n\n'
            'Please read carefully before proceeding.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // ✅ Updated: No parameters needed - uses _selectedItems from state
  Widget _buildPlaceOrderButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: context.h(50),
      child: ElevatedButton(
        onPressed: _agreeToTerms ? () {} : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: _agreeToTerms
              ? AppColors.brightOrange
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          shape: RoundedRectangleBorder(
            borderRadius: context.borderRadius(12),
          ),
        ),
        child: Text(
          AppStrings.placeOrder,
          style: TextStyle(
            fontSize: context.sp(16),
            fontWeight: FontWeight.bold,
            color: _agreeToTerms
                ? Colors.white
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class PaymentMethod {
  final IconData icon;
  final String title;
  final String type;

  PaymentMethod({required this.icon, required this.title, required this.type});
}
