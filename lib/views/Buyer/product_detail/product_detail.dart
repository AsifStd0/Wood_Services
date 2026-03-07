import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/views/Buyer/Buyer_home/buyer_home_model.dart';
import 'package:wood_service/views/Buyer/Cart_buyer/buyer_cart_provider.dart';
import 'package:wood_service/views/Buyer/product_detail/desc_spec_vari_widget.dart';
import 'package:wood_service/views/Buyer/product_detail/product_detail_second_widget.dart';
import 'package:wood_service/views/Buyer/product_detail/product_detail_widget.dart';
import 'package:wood_service/views/Buyer/product_detail/review_widget.dart';
import 'package:wood_service/widgets/custom_appbar.dart';

class ProductDetailScreen extends StatelessWidget {
  final BuyerProductModel product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    // Get cartViewModel from Provider

    return Scaffold(
      appBar: CustomAppBar(title: AppStrings.productDetails),
      body: Stack(
        children: [
          /// MAIN CONTENT
          SingleChildScrollView(
            padding: context.paddingAll(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Images
                ProductImageGallery(product: product),
                SizedBox(height: context.h(14)),

                /// Basic Info
                ProductBasicInfo(product: product),
                SizedBox(height: context.h(16)),

                MinimalQuantityStockWidget(
                  product: product,
                  onQuantityChanged: (quantity) {
                    log('🔄 Quantity updated to: $quantity');
                    final cartViewModel = context.read<BuyerCartViewModel>();
                    cartViewModel.updateQuantity(quantity);
                  },
                ),
                SizedBox(height: context.h(24)),

                /// Tabs
                ProductTabsSection(product: product),
                SizedBox(height: context.h(16)),

                /// Reviews
                ReviewsPreviewSection(
                  productId: product.id,
                  productName: product.title,
                ),

                /// Space for bottom buttons
                SizedBox(height: context.h(50)),
              ],
            ),
          ),

          /// BOTTOM ACTION BUTTONS
          Positioned(
            left: context.w(16),
            right: context.w(16),
            bottom: context.h(20),
            child: Consumer<BuyerCartViewModel>(
              builder: (context, cartViewModel, child) {
                // Calculate total price
                final totalPrice = cartViewModel.getCurrentProductTotal(
                  product,
                );

                return ProductActionButtons(
                  product: product,
                  cartViewModel: cartViewModel,
                  selectedQuantity: cartViewModel.selectedQuantity,
                  selectedSize: cartViewModel.selectedSize,
                  selectedVariant: cartViewModel.selectedVariant,
                  totalPrice: totalPrice, // Pass the calculated total
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
