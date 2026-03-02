import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/screen_utils.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/views/Seller/data/views/order_data/order_provider.dart';
import 'package:wood_service/views/Seller/data/views/order_data/order_widget.dart';
import 'package:wood_service/widgets/custom_appbar.dart';
import 'package:wood_service/widgets/custom_textfield.dart';

class OrdersScreenSeller extends StatefulWidget {
  const OrdersScreenSeller({super.key});

  @override
  State<OrdersScreenSeller> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreenSeller> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  void _loadInitialData() {
    final ordersViewModel = context.read<OrdersViewModel>();
    ordersViewModel.loadOrders();
    ordersViewModel.loadStats();
  }

  void _onSearchChanged() {
    final viewModel = context.read<OrdersViewModel>();
    viewModel.searchOrders(_searchController.text);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      appBar: CustomAppBar(
        title: AppStrings.orderManagement,
        showBackButton: false,
        backgroundColor: colorScheme.surface,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final ordersViewModel = context.read<OrdersViewModel>();
          await Future.wait([
            ordersViewModel.loadOrders(),
            ordersViewModel.loadStats(),
          ]);
        },
        color: colorScheme.onSurface,
        child: Column(
          children: [
            // Statistics Bar
            const _StatisticsBar(),

            // Search Bar
            _SearchBar(searchController: _searchController),

            // Status Filter Bar
            const StatusFilterBar(),

            // Orders List
            const Expanded(child: OrdersList()),
          ],
        ),
      ),
    );
  }
}

/// Statistics Bar Widget
class _StatisticsBar extends StatelessWidget {
  const _StatisticsBar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Consumer<OrdersViewModel>(
      builder: (context, viewModel, child) {
        return Container(
          padding: ScreenUtils.paddingOnly(top: 20, bottom: 20),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient.withOpacity(0.6),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(ScreenUtils.r(16)),
              bottomRight: Radius.circular(ScreenUtils.r(16)),
            ),
            boxShadow: [
              BoxShadow(
                color: theme.shadowColor.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                label: 'Total',
                value: '${viewModel.totalServices}',
                // i want when light mode it show white and black color it is also white in dark mode
                color: AppColors.white,
                icon: Icons.inventory_2_rounded,
              ),
              _StatItem(
                label: 'Active',
                value: '${viewModel.activeServices}',
                color: AppColors.white,
                icon: Icons.check_circle_outline_rounded,
              ),
              _StatItem(
                label: 'Pending',
                value: '${viewModel.pendingOrders}',
                color: AppColors.white,
                icon: Icons.pending_actions_rounded,
              ),
              _StatItem(
                label: 'Completed',
                value: '${viewModel.completedOrders}',
                color: AppColors.white,
                icon: Icons.check_circle_rounded,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Column(
      children: [
        Container(
          padding: ScreenUtils.paddingAll(12),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient.withOpacity(0.6),
            borderRadius: BorderRadius.circular(ScreenUtils.r(16)),
            border: Border.all(color: color.withOpacity(0.2), width: 1.5),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        SizedBox(height: ScreenUtils.space(8)),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
            fontSize: ScreenUtils.sp(18),
          ),
        ),
        SizedBox(height: ScreenUtils.space(2)),
        Text(
          label,
          style: TextStyle(
            fontSize: ScreenUtils.sp(12),
            fontWeight: FontWeight.w600,
            // like i want it show white color
            color: AppColors.white,
          ),
        ),
      ],
    );
  }
}

/// Search Bar Widget
class _SearchBar extends StatelessWidget {
  final TextEditingController searchController;

  const _SearchBar({required this.searchController});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: CustomTextFormField(
        controller: searchController,
        hintText: 'Search by name or order #',
        prefixIcon: Icon(Icons.search_rounded, color: colorScheme.onSurface),
        suffixIcon: searchController.text.isNotEmpty
            ? IconButton(
                icon: Icon(Icons.clear_rounded, color: colorScheme.onSurface),
                onPressed: () {
                  searchController.clear();
                  final viewModel = context.read<OrdersViewModel>();
                  viewModel.searchOrders('');
                },
              )
            : null,
      ),
    );
  }
}
