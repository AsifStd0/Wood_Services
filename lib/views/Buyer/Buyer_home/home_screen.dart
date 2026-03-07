import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/core/constants/app_images.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/views/Buyer/Buyer_home/ADS/ads_widgets.dart';
import 'package:wood_service/views/Buyer/Buyer_home/ADS/buyer_home_viewmodel.dart';
import 'package:wood_service/views/Buyer/Buyer_home/buyer_home_model.dart';
import 'package:wood_service/views/Buyer/Buyer_home/filter_widget.dart';
import 'package:wood_service/views/Buyer/Buyer_home/home_provider.dart';
import 'package:wood_service/views/Buyer/Buyer_home/home_widget.dart';
import 'package:wood_service/views/Seller/data/views/noification_seller/seller_notificaion_screen.dart';
import 'package:wood_service/widgets/custom_appbar.dart';

class BuyerHomeScreen extends StatefulWidget {
  const BuyerHomeScreen({super.key});
  @override
  State<BuyerHomeScreen> createState() => _SellerHomeScreenState();
}

class _SellerHomeScreenState extends State<BuyerHomeScreen> {
  String selectedCategory = 'All';
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _timer;
  Timer? _searchDebounceTimer;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startAutoSlide();

    // Load ads when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Access both providers
      final adsProvider = context.read<BuyerHomeViewModelAds>();
      adsProvider.loadActiveAds();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    _timer?.cancel();
    _searchDebounceTimer?.cancel();
    super.dispose();
  }

  void _startAutoSlide() {
    _timer = Timer.periodic(Duration(seconds: 3), (timer) {
      if (_currentPage < 3) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      _pageController.animateToPage(
        _currentPage,
        duration: Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: AppStrings.search,
        showBackButton: false,
        showSearch: true,
        searchController: _searchController,
        onSearchChanged: (value) {
          _searchDebounceTimer?.cancel();
          final trimmed = value.trim();
          final isEmpty = trimmed.isEmpty;

          if (isEmpty) {
            // Clear search immediately so list shows all products right away
            final provider = context.read<BuyerHomeViewProvider>();
            provider.setSearchDebounced(null);
            provider.applyFilters();
            return;
          }

          _searchDebounceTimer = Timer(const Duration(milliseconds: 400), () {
            if (!mounted) return;
            final provider = context.read<BuyerHomeViewProvider>();
            provider.setSearchDebounced(trimmed);
            provider.applyFilters();
          });
        },
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SellerNotificaionScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        behavior: HitTestBehavior.translucent,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: context.paddingSym(horizontal: 10),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Categories Section
                        _buildCategoriesSection(),

                        // _buildBannerAd(),
                        // ADS HERE - Another banner ad at position 1
                        BannerAdWidget(position: 1),

                        // NEW Section
                        buildNewSection(),
                        const SizedBox(height: 3),

                        // _buildFilterSection(),
                        // const SizedBox(height: 3),

                        // Filter Widget (Dropdown)
                        const ProductFilterWidget(),

                        const SizedBox(height: 3),

                        // Products Grid
                        _buildProductsGrid(),
                      ],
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

  // Native Ad styled like product card
  Widget _buildBannerAd() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ad Image placeholder
          Container(
            height: 100,
            decoration: const BoxDecoration(
              color: Colors.amber,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: const Center(
              child: Icon(Icons.ad_units, size: 40, color: Colors.white),
            ),
          ),

          // Ad Content
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'SPONSORED',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Special Offer!',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const Text(
                  'Check out this amazing deal',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ! Products Actuall Dta
  // // ! Products Actual Data
  Widget _buildProductsGrid() {
    return Consumer<BuyerHomeViewProvider>(
      builder: (context, viewModel, child) {
        // Load products on first build
        if (viewModel.products.isEmpty &&
            !viewModel.isLoading &&
            !viewModel.hasError) {
          Future.microtask(() => viewModel.loadProducts());
        }

        // Show loading state
        if (viewModel.isLoading && viewModel.products.isEmpty) {
          return Center(
            child: CircularProgressIndicator(
              color: Theme.of(context).colorScheme.primary,
            ),
          );
        }

        // Show error state
        if (viewModel.hasError && viewModel.products.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  color: Theme.of(context).colorScheme.error,
                  size: context.w(50),
                ),
                SizedBox(height: context.h(10)),
                Text(
                  AppStrings.failedToLoadProducts,
                  style: TextStyle(
                    fontSize: context.sp(14),
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                SizedBox(height: context.h(10)),
                ElevatedButton(
                  onPressed: () => viewModel.refreshProducts(),
                  child: Text(
                    AppStrings.tryAgain,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // Use BuyerProductModel DIRECTLY - NO CONVERSION
        // Apply productType filter if Ready Product or Customize Product is selected
        List<BuyerProductModel> filteredProducts;

        if (viewModel.selectedOption == 'Ready Product' ||
            viewModel.selectedOption == 'Customize Product') {
          filteredProducts = viewModel.filteredProducts;
        } else {
          filteredProducts = viewModel.products.where((product) {
            final matchesCategory = selectedCategory == 'All';
            return matchesCategory;
          }).toList();
        }

        // Local search filter (fallback when API search is not applied or for instant feedback)
        final searchQuery = viewModel.currentFilter.search?.trim();
        if (searchQuery != null && searchQuery.isNotEmpty) {
          final lowerQuery = searchQuery.toLowerCase();
          filteredProducts = filteredProducts.where((product) {
            final title = (product.title).toLowerCase();
            final short = (product.shortDescription).toLowerCase();
            final long = (product.longDescription).toLowerCase();
            return title.contains(lowerQuery) ||
                short.contains(lowerQuery) ||
                long.contains(lowerQuery);
          }).toList();
        }

        // Show empty state
        if (filteredProducts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inventory_outlined,
                  size: context.w(50),
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                SizedBox(height: context.h(10)),
                Text(
                  AppStrings.noProductsAvailable,
                  style: TextStyle(
                    fontSize: context.sp(14),
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          );
        }

        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          padding: context.paddingOnly(top: 5),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: context.w(5),
            mainAxisSpacing: context.h(5),
            childAspectRatio: 0.72,
          ),
          itemCount: filteredProducts.length,
          itemBuilder: (context, index) {
            return buildProductCard(
              filteredProducts[index], // Pass BuyerProductModel directly
              context,
            );
          },
        );
      },
    );
  }

  // ! *******
  // ! *******
  // Widget _buildFilterSection() {
  //   return Consumer<BuyerHomeViewProvider>(
  //     builder: (context, viewModel, child) {
  //       return Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           SingleChildScrollView(
  //             scrollDirection: Axis.horizontal,
  //             child: Row(
  //               children: List.generate(
  //                 viewModel
  //                     .filter
  //                     .length, // ✅ FIX: Changed from filteredProducts to filter
  //                 (index) => Padding(
  //                   padding: context.paddingOnly(
  //                     right: index == viewModel.filter.length - 1 ? 0 : 12,
  //                   ),
  //                   child: buildCategoryChip(
  //                     viewModel.filter[index].name,
  //                     isSelected: viewModel.filter[index].isSelected,
  //                     onTap: () => viewModel.selectFilter(index),
  //                     context: context,
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ),
  //           // CustomText("Products"),
  //         ],
  //       );
  //     },
  //   );
  // }

  Widget _buildImageSlider() {
    return Consumer<BuyerHomeViewProvider>(
      builder: (context, viewModel, child) {
        return SizedBox(
          height: context.h(140),
          child: PageView.builder(
            controller: _pageController,
            itemCount: 4,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
              viewModel.updateSliderIndex(index);
            },
            itemBuilder: (context, index) {
              return Container(
                margin: context.paddingSym(horizontal: 5),
                decoration: BoxDecoration(
                  borderRadius: context.borderRadius(12),
                  image: DecorationImage(
                    image: AssetImage(AppImages.sofa),
                    fit: BoxFit.fitWidth,
                  ),
                ),
                child: Stack(
                  children: [
                    // Indicators positioned at bottom center
                    Positioned(
                      bottom: context.h(10),
                      left: 0,
                      right: 0,
                      child: _buildSliderIndicators(
                        _currentPage,
                        4, // Changed to 4 since we have 4 items
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSliderIndicators(int currentIndex, int totalItems) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalItems, (index) {
        return Container(
          width: context.w(8),
          height: context.h(8),
          margin: context.paddingSym(horizontal: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: index == currentIndex
                ? Theme.of(context).colorScheme.onPrimary
                : Theme.of(context).colorScheme.onPrimary.withOpacity(0.5),
            border: index == currentIndex
                ? null
                : Border.all(
                    color: Theme.of(context).colorScheme.onPrimary,
                    width: 1,
                  ),
          ),
        );
      }),
    );
  }

  Widget _buildCategoriesSection() {
    return Consumer<BuyerHomeViewProvider>(
      builder: (context, viewModel, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Categories Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(
                  viewModel.categories.length,
                  (index) => Padding(
                    padding: context.paddingOnly(
                      right: index == viewModel.categories.length - 1 ? 0 : 12,
                    ),
                    child: buildCategoryChip(
                      viewModel.categories[index].name,
                      isSelected: viewModel.categories[index].isSelected,
                      onTap: () => viewModel.selectCategory(index),
                      context: context,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 3),

            // Image Slider with Auto-slide
            _buildImageSlider(),
          ],
        );
      },
    );
  }
}
