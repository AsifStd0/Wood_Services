import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/views/Seller/data/views/seller_prduct.dart/seller_product_provider.dart';
import 'package:wood_service/views/Seller/data/views/seller_prduct.dart/seller_produdt_widget.dart';
import 'package:wood_service/views/Seller/data/views/seller_prduct.dart/tabs/basic_tab_conent.dart';
import 'package:wood_service/views/Seller/data/views/seller_prduct.dart/tabs/inventry.dart';
import 'package:wood_service/views/Seller/data/views/seller_prduct.dart/tabs/media_tab.dart';
import 'package:wood_service/views/Seller/data/views/seller_prduct.dart/tabs/pricing_price.dart';
import 'package:wood_service/views/Seller/data/views/seller_prduct.dart/tabs/varients_tab.dart';
import 'package:wood_service/widgets/custom_appbar.dart';

class AddProductScreen extends StatelessWidget {
  const AddProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return ChangeNotifierProvider(
      create: (_) => SellerProductProvider(),
      child: Scaffold(
        backgroundColor: colorScheme.surface,
        appBar: CustomAppBar(
          title: AppStrings.addNewProduct,
          showBackButton: false,
          backgroundColor: colorScheme.surface,
        ),
        body: _AddProductContent(),
      ),
    );
  }
}

class _AddProductContent extends StatelessWidget {
  _AddProductContent();
  final List<Widget> _tabs = [
    BasicTab(),
    PricingTab(),
    InventoryTab(),
    const VariantsTab(),
    const MediaTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<SellerProductProvider>(
      builder: (context, viewModel, _) {
        print(
          "🎯 Consumer rebuilt - Current tab: ${viewModel.currentTabIndex}",
        );
        print("🎯 Product title: ${viewModel.product.title}");
        print("🎯 Product hash: ${viewModel.hashCode}");

        return Stack(
          children: [
            // Main Content
            Column(
              children: [
                _buildTabBar(context, viewModel),

                Expanded(
                  child: IndexedStack(
                    index: viewModel.currentTabIndex,
                    children: _tabs,
                  ),
                ),
              ],
            ),

            // Bottom Actions
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _buildBottomActions(context, viewModel),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTabBar(BuildContext context, SellerProductProvider viewModel) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final tabs = [AppStrings.basic, AppStrings.pricing, AppStrings.inventory, AppStrings.variants, AppStrings.media];
    final primaryColor = colorScheme.primary;
    final completedColor = colorScheme.primary;
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(bottom: BorderSide(color: colorScheme.outline.withOpacity(0.1))),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.05),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(
            tabs.length,
            (index) => _buildTabItem(
              context,
              viewModel,
              tabs[index],
              index,
              primaryColor,
              completedColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabItem(
    BuildContext context,
    SellerProductProvider viewModel,
    String title,
    int index,
    Color primaryColor,
    Color completedColor,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isActive = viewModel.currentTabIndex == index;
    final isCompleted = index < viewModel.currentTabIndex;

    return GestureDetector(
      onTap: () => viewModel.setCurrentTab(index),
      child: Container(
        padding: context.paddingSym(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive
                  ? primaryColor
                  : colorScheme.outline.withOpacity(0.1),
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            _buildTabIndicator(
              context,
              isActive,
              isCompleted,
              index,
              primaryColor,
              completedColor,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: isActive || isCompleted
                    ? colorScheme.primary
                    : colorScheme.onSurface.withOpacity(0.7),
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                fontSize: context.sp(14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabIndicator(
    BuildContext context,
    bool isActive,
    bool isCompleted,
    int index,
    Color primaryColor,
    Color completedColor,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    if (isCompleted) {
      return Container(
        width: context.w(20),
        height: context.h(20),
        decoration: BoxDecoration(
          color: completedColor,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.check_rounded,
          size: context.sp(14),
          color: colorScheme.onPrimary,
        ),
      );
    }

    return Container(
      width: context.w(20),
      height: context.h(20),
      decoration: BoxDecoration(
        color: isActive ? primaryColor : colorScheme.outline.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '${index + 1}',
          style: TextStyle(
            color: isActive
                ? colorScheme.onPrimary
                : colorScheme.onSurface.withOpacity(0.7),
            fontSize: context.sp(10),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActions(
    BuildContext context,
    SellerProductProvider viewModel,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primaryColor = colorScheme.primary;

    return Container(
      padding: context.paddingAll(10),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.1))),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, context.h(-2)),
          ),
        ],
      ),
      child: Row(
        children: [
          if (viewModel.currentTabIndex > 0)
            Expanded(child: buildPreviousButton(context, viewModel)),
          if (viewModel.currentTabIndex > 0) SizedBox(width: context.w(12)),
          Expanded(
            flex: viewModel.currentTabIndex == 0 ? 2 : 1,
            child: buildContinueButton(context, viewModel, primaryColor),
          ),
        ],
      ),
    );
  }
}
