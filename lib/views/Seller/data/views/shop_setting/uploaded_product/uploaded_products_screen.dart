// screens/uploaded_products_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_config.dart';
import 'package:wood_service/Responsive/responsive_extensions.dart';
import 'package:wood_service/Responsive/screen_utils.dart';
import 'package:wood_service/app/locator.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/Seller_Ads_Own_Products/seller_own_ads_screen.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/my_product_widget.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/uploaded_product_provider.dart';
import 'package:wood_service/widgets/custom_appbar.dart';

class UploadedProductsScreen extends StatefulWidget {
  const UploadedProductsScreen({super.key});

  @override
  State<UploadedProductsScreen> createState() => _UploadedProductsScreenState();
}

class _UploadedProductsScreenState extends State<UploadedProductsScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _initialLoadTriggered = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      if (mounted) {
        final provider = context.read<UploadedProductProvider>();
        if (provider.hasMore && !provider.isLoading) {
          provider.loadMore();
        }
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ChangeNotifierProvider(
      create: (_) => locator<UploadedProductProvider>(),
      child: Scaffold(
        appBar: CustomAppBar(
          title: AppStrings.myUploadedProducts,
          showBackButton: true,
          actions: [
            IconButton(
              icon: Icon(Icons.campaign_rounded, color: colorScheme.onSurface),
              tooltip: AppStrings.myAds,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SellerOwnAdsScreen(),
                  ),
                );
              },
            ),
          ],
        ),
        body: Consumer<UploadedProductProvider>(
          builder: (context, provider, child) {
            if (!_initialLoadTriggered &&
                provider.products.isEmpty &&
                !provider.isLoading) {
              _initialLoadTriggered = true;
              Future.microtask(() {
                if (mounted) {
                  provider.loadProducts(status: null);
                }
              });
            }

            return RefreshIndicator(
              onRefresh: () => provider.refresh(),
              color: colorScheme.primary,
              child: Column(
                children: [Expanded(child: _buildContent(context, provider))],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, UploadedProductProvider provider) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final width = MediaQuery.of(context).size.width;
    final screenType = ResponsiveConfig.getScreenType(width);
    final crossAxisCount = screenType.columns.clamp(2, 4);
    final padding = ScreenUtils.space(24).w;

    if (provider.isLoading && provider.products.isEmpty) {
      return Center(
        child: SizedBox(
          width: 48.w,
          height: 48.h,
          child: CircularProgressIndicator(
            strokeWidth: 2.5.w,
            color: colorScheme.primary,
          ),
        ),
      );
    }

    if (provider.isEmpty) {
      return buildEmptyState(context, provider);
    }

    final spacing = ScreenUtils.space(12).w;
    return GridView.builder(
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(
        padding,
        padding,
        padding,
        padding + ScreenUtils.space(32).h,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: spacing.w,
        mainAxisSpacing: spacing.w,
        childAspectRatio: 0.62.w,
      ),
      itemCount: provider.products.length,
      itemBuilder: (context, index) {
        return buildProductUploadCard(
          provider.products[index],
          provider,
          context,
        );
      },
    );
  }
}
