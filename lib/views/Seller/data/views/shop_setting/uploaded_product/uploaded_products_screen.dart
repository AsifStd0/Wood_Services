// screens/uploaded_products_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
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
    final colorScheme = Theme.of(context).colorScheme;
    final crossAxisCount = context.responsiveValue(
      mobile: 2,
      tablet: 3,
      desktop: 4,
    );
    final pad = context.w(24);
    final bottomPad = context.h(24) + context.h(32);

    if (provider.isLoading && provider.products.isEmpty) {
      return Center(
        child: SizedBox(
          width: context.w(48),
          height: context.h(48),
          child: CircularProgressIndicator(
            strokeWidth: context.r(2.5),
            color: colorScheme.primary,
          ),
        ),
      );
    }

    if (provider.isEmpty) {
      return buildEmptyState(context, provider);
    }

    final spacing = context.w(12);
    return GridView.builder(
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(pad, pad, pad, bottomPad),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: 0.62,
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
