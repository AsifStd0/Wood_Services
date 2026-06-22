import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/views/Buyer/Buyer_home/buyer_home_model.dart';
import 'package:wood_service/views/Buyer/product_detail/desc_spec_vari_widget.dart';
import 'package:wood_service/views/Buyer/product_detail/product_detail_widget.dart';
import 'package:wood_service/views/Buyer/product_detail/review_widget.dart';
import 'package:wood_service/widgets/custom_appbar.dart';

import '../../../app/index.dart';

class ProductImageGallery extends StatefulWidget {
  final BuyerProductModel product;

  const ProductImageGallery({super.key, required this.product});

  @override
  State<ProductImageGallery> createState() => _ProductImageGalleryState();
}

class _ProductImageGalleryState extends State<ProductImageGallery> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Get actual product images from the product model
  List<String> get productImages {
    final images = <String>[];

    // Add featured image first if available
    if (widget.product.featuredImage != null &&
        widget.product.featuredImage!.isNotEmpty) {
      images.add(_getFullImageUrl(widget.product.featuredImage!));
    }

    // Add gallery images
    for (final imageUrl in widget.product.imageGallery) {
      if (imageUrl.isNotEmpty) {
        final fullUrl = _getFullImageUrl(imageUrl);
        // Avoid duplicates if featured image is also in gallery
        if (!images.contains(fullUrl)) {
          images.add(fullUrl);
        }
      }
    }

    // If no images, return placeholder
    if (images.isEmpty) {
      return ['placeholder']; // Will show placeholder icon
    }

    return images;
  }

  // Build full image URL
  String _getFullImageUrl(String imagePath) {
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }
    // If it starts with /uploads/ or /, prepend base URL
    if (imagePath.startsWith('/')) {
      return '${Config.baseUrl}$imagePath';
    }
    // Otherwise, assume it's in uploads folder
    return '${Config.baseUrl}/uploads/$imagePath';
  }

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_pageListener);
  }

  void _pageListener() {
    setState(() {
      _currentPage = _pageController.page?.round() ?? 0;
    });
  }

  void _onThumbnailTap(int index) {
    setState(() {
      _currentPage = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.removeListener(_pageListener);
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildMainSlider(context),
        SizedBox(height: context.h(16)),
        _buildThumbnailStrip(context),
      ],
    );
  }

  Widget _buildMainSlider(BuildContext context) {
    return SizedBox(
      height: context.h(200),
      child: Stack(
        children: [
          // Main PageView Slider
          PageView.builder(
            controller: _pageController,
            itemCount: productImages.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              final theme = Theme.of(context);
              final colorScheme = theme.colorScheme;
              final surfaceContainer = colorScheme.surfaceContainerHighest;
              final onSurfaceVariant = colorScheme.onSurfaceVariant;
              return Container(
                margin: context.paddingSym(horizontal: 8),
                decoration: BoxDecoration(
                  borderRadius: context.borderRadius(16),
                  color: surfaceContainer.withOpacity(0.5),
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withOpacity(0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: context.borderRadius(16),
                  child: productImages[index] == 'placeholder'
                      ? Container(
                          color: surfaceContainer,
                          child: Icon(
                            Icons.image,
                            size: context.sp(80),
                            color: onSurfaceVariant,
                          ),
                        )
                      : Image.network(
                          productImages[index],
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              color: surfaceContainer,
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
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: surfaceContainer,
                              child: Icon(
                                Icons.broken_image,
                                size: context.sp(80),
                                color: onSurfaceVariant,
                              ),
                            );
                          },
                        ),
                ),
              );
            },
          ),

          if (productImages.length > 1)
            Positioned(
              bottom: 16,
              right: 16,
              child: Builder(
                builder: (context) {
                  final colorScheme = Theme.of(context).colorScheme;
                  return Container(
                    padding: context.paddingSym(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.inverseSurface,
                      borderRadius: context.borderRadius(20),
                    ),
                    child: Text(
                      '${_currentPage + 1}/${productImages.length}',
                      style: TextStyle(
                        color: colorScheme.onInverseSurface,
                        fontSize: context.sp(12),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildThumbnailStrip(BuildContext context) {
    if (productImages.length <= 1) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final surfaceContainer = colorScheme.surfaceContainerHighest;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;
    return SizedBox(
      height: context.h(70),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: productImages.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => _onThumbnailTap(index),
            child: Container(
              width: context.w(70),
              height: context.h(70),
              margin: EdgeInsets.only(
                right: context.w(12),
                left: index == 0 ? context.w(16) : 0,
              ),
              decoration: BoxDecoration(
                borderRadius: context.borderRadius(12),
                border: Border.all(
                  color: _currentPage == index
                      ? colorScheme.primary
                      : Colors.transparent,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: theme.shadowColor.withOpacity(0.12),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: context.borderRadius(10),
                child: Stack(
                  children: [
                    productImages[index] == 'placeholder'
                        ? Container(
                            color: surfaceContainer,
                            child: Icon(
                              Icons.image,
                              size: context.sp(30),
                              color: onSurfaceVariant,
                            ),
                          )
                        : Image.network(
                            productImages[index],
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                color: surfaceContainer,
                                child: Center(
                                  child: SizedBox(
                                    width: context.w(20),
                                    height: context.h(20),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      value:
                                          loadingProgress.expectedTotalBytes !=
                                              null
                                          ? loadingProgress
                                                    .cumulativeBytesLoaded /
                                                loadingProgress
                                                    .expectedTotalBytes!
                                          : null,
                                    ),
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: surfaceContainer,
                                child: Icon(
                                  Icons.broken_image,
                                  size: context.sp(30),
                                  color: onSurfaceVariant,
                                ),
                              );
                            },
                          ),
                    if (_currentPage == index)
                      Container(
                        decoration: BoxDecoration(
                          color: colorScheme.scrim.withOpacity(0.3),
                          borderRadius: context.borderRadius(10),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.check,
                            color: colorScheme.surface,
                            size: context.sp(20),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}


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
