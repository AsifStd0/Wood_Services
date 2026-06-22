import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/views/Buyer/Buyer_home/buyer_home_model.dart';
import 'package:wood_service/views/Buyer/Buyer_home/favorite_button.dart';
import 'package:wood_service/views/Buyer/Favorite_Screen/buyer_favorite_product_model.dart';
import 'package:wood_service/views/Buyer/Favorite_Screen/favorite_provider.dart';
import 'package:wood_service/views/Buyer/product_detail/product_detail.dart';
import 'package:wood_service/views/Buyer/product_detail/product_detail_second_widget.dart';
import 'package:wood_service/widgets/custom_appbar.dart';
import 'package:wood_service/widgets/custom_button.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  // Pagination state
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  // Local favorites list
  final List<FavoriteProduct> _favoriteProducts = [];

  @override
  void initState() {
    super.initState();

    // Defer loading and listener to after first frame to avoid
    // notifyListeners() during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final provider = Provider.of<FavoriteProvider>(context, listen: false);
        provider.addListener(_onProviderChanged);
        _loadFavorites();
      }
    });
  }

  @override
  void dispose() {
    final provider = Provider.of<FavoriteProvider>(context, listen: false);
    provider.removeListener(_onProviderChanged);
    super.dispose();
  }

  // Handle provider changes
  void _onProviderChanged() {
    if (!mounted) return;

    final provider = Provider.of<FavoriteProvider>(context, listen: false);

    // Remove items that are no longer favorited
    _favoriteProducts.removeWhere((product) {
      return !provider.isProductFavorited(product.productId);
    });

    // Reset pagination if list becomes empty
    if (_favoriteProducts.isEmpty && mounted) {
      setState(() {
        _currentPage = 1;
        _hasMore = false;
      });
    }
  }

  // Load favorites
  Future<void> _loadFavorites({bool refresh = false}) async {
    if (_isLoadingMore && !refresh) return;

    setState(() {
      if (refresh) {
        _currentPage = 1;
        _favoriteProducts.clear();
        _hasMore = true;
      }
      _isLoadingMore = true;
    });

    try {
      final provider = Provider.of<FavoriteProvider>(context, listen: false);
      final products = await provider.getFavoriteProducts(
        page: _currentPage,
        limit: 20,
        refreshCache: refresh,
      );

      setState(() {
        if (refresh) {
          _favoriteProducts.clear();
        }
        _favoriteProducts.addAll(products);
        _hasMore = products.length == 20;
        if (products.isNotEmpty) {
          _currentPage++;
        }
      });
    } catch (error) {
      log('❌ Load favorites error: $error');
      _showErrorSnackbar('${AppStrings.failedToLoadFavorites}: $error');
    } finally {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  // Clear all favorites dialog
  void _showClearAllDialog() {
    if (_favoriteProducts.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppStrings.clearAllFavorites,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: context.sp(18),
          ),
        ),
        content: Text(
          AppStrings.removeAllItemsFromFavorites.replaceAll(
            '%s',
            '${_favoriteProducts.length}',
          ),
          style: TextStyle(fontSize: context.sp(14)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppStrings.cancel,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
          TextButton(
            onPressed: () => _clearAllFavorites(),
            child: Text(
              AppStrings.clearAll,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  // Clear all favorites
  Future<void> _clearAllFavorites() async {
    Navigator.pop(context);

    final tempList = List<FavoriteProduct>.from(_favoriteProducts);

    // Optimistic update
    setState(() {
      _favoriteProducts.clear();
    });

    try {
      final provider = Provider.of<FavoriteProvider>(context, listen: false);
      await provider.clearAllFavorites();

      _showSuccessSnackbar(AppStrings.allFavoritesCleared);
    } catch (error) {
      // Restore on error
      setState(() {
        _favoriteProducts.clear();
        _favoriteProducts.addAll(tempList);
      });
      _showErrorSnackbar('${AppStrings.error}: $error');
    }
  }

  // Helper methods
  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.success),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FavoriteProvider>(
      builder: (context, provider, child) {
        final totalFavorites = provider.favoriteCount;
        final isLoading = provider.isLoading;

        return Scaffold(
          appBar: CustomAppBar(
            title: AppStrings.myFavorites,
            showBackButton: false,
          ),
          body: isLoading && _favoriteProducts.isEmpty
              ? Center(
                  child: CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                )
              : _favoriteProducts.isEmpty
              ? _buildEmptyView()
              : _buildFavoritesList(totalFavorites),
        );
      },
    );
  }

  // Empty state
  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_border_rounded,
            size: context.w(80),
            color: Theme.of(context).colorScheme.onSurface,
          ),
          SizedBox(height: context.h(16)),
          Text(
            AppStrings.noFavoritesYet,
            style: TextStyle(
              fontSize: context.sp(20),
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  // Favorites list with grid
  Widget _buildFavoritesList(int totalFavorites) {
    return RefreshIndicator(
      onRefresh: () => _loadFavorites(refresh: true),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: context.paddingSym(horizontal: 16, vertical: 12),
              color: Theme.of(context).colorScheme.surface,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$totalFavorites ${totalFavorites == 1 ? AppStrings.item : AppStrings.items}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: context.sp(16),
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _showClearAllDialog,
                    icon: Icon(
                      Icons.delete_outline,
                      size: context.sp(18),
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    label: Text(AppStrings.clearAll),
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Grid of favorites
          SliverPadding(
            padding: context.paddingAll(12),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: context.w(12),
                mainAxisSpacing: context.h(12),
                childAspectRatio: 0.70,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) =>
                    _buildFavoriteCard(_favoriteProducts[index]),
                childCount: _favoriteProducts.length,
              ),
            ),
          ),

          // Load more indicator
          if (_hasMore)
            SliverToBoxAdapter(
              child: Padding(
                padding: context.paddingSym(vertical: 16),
                child: Center(
                  child: _isLoadingMore
                      ? CircularProgressIndicator(
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : TextButton(
                          onPressed: () => _loadFavorites(),
                          child: Text(
                            AppStrings.loadMore,
                            style: TextStyle(
                              fontSize: context.sp(14),
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Single favorite card
  Widget _buildFavoriteCard(FavoriteProduct product) {
    final hasDiscount = product.discountPercentage > 0;
    final buyerProduct = _convertToBuyerProduct(product);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: context.borderRadius(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Image section
          Expanded(
            flex: 2,
            child: Stack(
              children: [
                // Product Image
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(context.r(16)),
                      topRight: Radius.circular(context.r(16)),
                    ),
                  ),
                  child: _buildProductImage(product),
                ),

                // Favorite Button
                Positioned(
                  top: 8,
                  right: 8,
                  child: FavoriteButton(
                    productId: product.productId,
                    initialIsFavorited: true,
                  ),
                ),

                // Discount Badge
                if (hasDiscount)
                  Positioned(
                    top: 10,
                    left: 8,
                    child: Container(
                      padding: context.paddingSym(horizontal: 4, vertical: 3),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.error,
                        borderRadius: context.borderRadius(8),
                      ),
                      child: Text(
                        '${product.discountPercentage.toInt()}% OFF',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontSize: context.sp(9),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Details section
          Expanded(
            flex: 3,
            child: Padding(
              padding: context.paddingOnly(
                left: 8,
                right: 8,
                top: 5,
                bottom: 2,
              ),
              child: _buildProductDetails(product, buyerProduct),
            ),
          ),
        ],
      ),
    );
  }

  // Product image widget
  Widget _buildProductImage(FavoriteProduct product) {
    if (product.featuredImage == null) {
      return Center(
        child: CircleAvatar(
          radius: 30,
          backgroundColor: Theme.of(context).colorScheme.onSurface,
          child: Icon(
            Icons.image,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(context.r(16)),
        topRight: Radius.circular(context.r(16)),
      ),
      child: Image.network(
        product.featuredImage!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Icon(
              Icons.image,
              size: 40,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          );
        },
      ),
    );
  }

  // Product details widget
  Widget _buildProductDetails(
    FavoriteProduct product,
    BuyerProductModel buyerProduct,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Title and Description
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.title,
              style: TextStyle(
                fontSize: context.sp(14),
                fontWeight: FontWeight.bold,
                height: 1.2,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              product.shortDescription,
              style: TextStyle(
                fontSize: context.sp(11),
                color: Theme.of(context).colorScheme.onSurface,
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),

        // Price and Rating
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Price
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '\$${product.finalPrice.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: context.sp(15),
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    if (product.basePrice > product.finalPrice)
                      Text(
                        '\$${product.basePrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: context.sp(12),
                          color: Theme.of(context).colorScheme.onSurface,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),

                // Rating
                if (product.rating > 0)
                  Container(
                    padding: context.paddingSym(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      borderRadius: context.borderRadius(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: context.sp(12),
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        SizedBox(width: context.w(2)),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: context.sp(12),
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),

        // Order Now Button
        SizedBox(
          width: double.infinity,
          child: CustomButton(
            backgroundColor: AppColors.yellowButton,
            height: context.h(32),
            padding: context.paddingSym(horizontal: 12),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(product: buyerProduct),
                ),
              );
            },
            child: Text(
              AppStrings.orderNow,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: context.sp(14),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Convert FavoriteProduct to BuyerProductModel
  BuyerProductModel _convertToBuyerProduct(FavoriteProduct favorite) {
    return BuyerProductModel(
      id: favorite.productId,
      sellerId: null,
      sellerInfo: null,
      title: favorite.title,
      shortDescription: favorite.shortDescription,
      longDescription: favorite.longDescription ?? '',
      category: favorite.category,
      productType: null,
      tags: [],
      basePrice: favorite.basePrice,
      salePrice: favorite.salePrice,
      costPrice: null,
      taxRate: null,
      currency: 'USD',
      hasDiscount: favorite.discountPercentage > 0,
      sku: null,
      stockQuantity: favorite.stockQuantity,
      lowStockAlert: null,
      weight: null,
      dimensions: null,
      dimensionSpec: null,
      variants: [],
      variantTypes: [],
      featuredImage: favorite.featuredImage,
      imageGallery: favorite.imageGallery,
      video: null,
      status: 'active',
      isActive: true,
      views: favorite.views,
      salesCount: favorite.salesCount,
      inStock: favorite.inStock,
      finalPrice: favorite.finalPrice,
      discountPercentage: favorite.discountPercentage,
      rating: favorite.rating > 0 ? favorite.rating : null,
      reviewCount: null,
      isFavorited: true,
      favoriteId: favorite.id,
      createdAt: favorite.addedDate,
      updatedAt: favorite.addedDate,
      createdBy: null,
    );
  }
}
