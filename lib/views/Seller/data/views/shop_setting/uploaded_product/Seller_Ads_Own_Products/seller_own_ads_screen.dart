import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/Seller_Ads_Own_Products/seller_own_ad_provider.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/Seller_Ads_Own_Products/seller_own_ad_widgets.dart';
import 'package:wood_service/widgets/custom_appbar.dart';

class SellerOwnAdsScreen extends StatefulWidget {
  const SellerOwnAdsScreen({super.key});

  @override
  State<SellerOwnAdsScreen> createState() => _SellerOwnAdsScreenState();
}

class _SellerOwnAdsScreenState extends State<SellerOwnAdsScreen> {
  bool _initialLoadTriggered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ChangeNotifierProvider(
      create: (_) => SellerOwnAdProvider(),
      child: Scaffold(
        appBar: CustomAppBar(
          title: AppStrings.myProductAds,
          showBackButton: true,
        ),
        body: Consumer<SellerOwnAdProvider>(
          builder: (context, provider, child) {
            if (!_initialLoadTriggered &&
                provider.ads.isEmpty &&
                !provider.isLoading) {
              _initialLoadTriggered = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && context.mounted) {
                  provider.loadAds();
                }
              });
            }

            return Column(
              children: [
                ProductAdsStatisticsBar(provider: provider),
                ProductAdsFilterBar(provider: provider),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => provider.refresh(),
                    color: colorScheme.primary,
                    child: _buildContent(context, provider),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, SellerOwnAdProvider provider) {
    final colorScheme = Theme.of(context).colorScheme;

    if (provider.isLoading && provider.ads.isEmpty) {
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

    if (provider.hasError && provider.ads.isEmpty) {
      return ProductAdsErrorState(
        message: provider.errorMessage ?? AppStrings.anErrorOccurred,
        onRetry: () => provider.loadAds(),
      );
    }

    if (provider.filteredAds.isEmpty) {
      return ProductAdsEmptyState(
        statusFilter: provider.statusFilter,
        onViewAll: provider.statusFilter != null
            ? () => provider.setStatusFilter(null)
            : null,
      );
    }

    final pad = context.w(20);
    final bottomPad = context.h(20) + context.h(24);
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(pad, pad, pad, bottomPad),
      itemCount: provider.filteredAds.length + (provider.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == provider.filteredAds.length) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted &&
                context.mounted &&
                provider.hasMore &&
                !provider.isLoading) {
              provider.loadMore();
            }
          });
          return Padding(
            padding: context.paddingAll(16),
            child: Center(
              child: SizedBox(
                width: context.w(28),
                height: context.h(28),
                child: CircularProgressIndicator(
                  strokeWidth: context.r(2),
                  color: colorScheme.primary,
                ),
              ),
            ),
          );
        }
        return ProductAdCard(ad: provider.filteredAds[index]);
      },
    );
  }
}
