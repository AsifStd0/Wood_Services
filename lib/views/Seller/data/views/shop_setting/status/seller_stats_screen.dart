import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/app/locator.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/status/seller_stats_provider.dart';
import 'package:wood_service/widgets/custom_appbar.dart';

class SellerStatsScreen extends StatefulWidget {
  const SellerStatsScreen({super.key});

  @override
  State<SellerStatsScreen> createState() => _SellerStatsScreenState();
}

class _SellerStatsScreenState extends State<SellerStatsScreen> {
  late SellerStatsProvider _statsProvider;

  @override
  void initState() {
    super.initState();
    _statsProvider = locator<SellerStatsProvider>();

    // Load stats on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_statsProvider.hasStats && !_statsProvider.isLoading) {
        _statsProvider.loadSellerStats();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return ChangeNotifierProvider.value(
      value: _statsProvider,
      child: Consumer<SellerStatsProvider>(
        builder: (context, statsProvider, child) {
          // Debug: Log stats data
          if (statsProvider.hasStats) {
            log(
              '📊 Stats loaded - Total Services: ${statsProvider.totalServices}, Total Orders: ${statsProvider.totalOrders}, Revenue: ${statsProvider.totalRevenue}',
            );
          }

          return Scaffold(
            backgroundColor: colorScheme.surface,
            appBar: CustomAppBar(
              title: AppStrings.sellerDashboard,
              showBackButton: true,
            ),
            body: _buildBody(context, statsProvider),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, SellerStatsProvider statsProvider) {
    // Show loading only on initial load
    if (statsProvider.isLoading && !statsProvider.hasStats) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: context.h(16)),
            Text(AppStrings.loadingStatistics),
          ],
        ),
      );
    }

    // Show error only if no stats available
    if (statsProvider.errorMessage != null && !statsProvider.hasStats) {
      return Center(
        child: Padding(
          padding: context.paddingAll(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: context.sp(60), color: Colors.red.shade300),
              SizedBox(height: context.h(16)),
              Text(
                statsProvider.errorMessage!,
                style: TextStyle(color: Colors.red.shade700),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // Show empty state if no stats
    if (!statsProvider.hasStats && !statsProvider.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bar_chart_outlined,
              size: context.sp(80),
              color: Colors.grey.shade300,
            ),
            SizedBox(height: context.h(16)),
            Text(
              AppStrings.noStatisticsAvailable,
              style: TextStyle(fontSize: context.sp(18), color: Colors.grey.shade600),
            ),
            SizedBox(height: context.h(8)),
            Text(
              AppStrings.startSellingToSeeStats,
              style: TextStyle(fontSize: context.sp(14), color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      // ✅ ADD THIS
      physics: const AlwaysScrollableScrollPhysics(), // ✅ ADD THIS
      child: Padding(
        // ✅ ADD PADDING
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            _buildHeaderCard(context, statsProvider),
            SizedBox(height: context.h(20)),

            // Orders Section
            _buildOrdersSection(context, statsProvider),
            SizedBox(height: context.h(20)),

            // Revenue & Rating Section
            _buildRevenueRatingSection(context, statsProvider),
            SizedBox(height: context.h(20)),

            // Stats Summary
            _buildStatsSummary(context, statsProvider),
            SizedBox(height: context.h(40)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context, SellerStatsProvider statsProvider) {
    return Container(
      padding: context.paddingAll(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade700,
            Colors.indigo.shade600,
            Colors.purple.shade600,
          ],
        ),
        borderRadius: context.borderRadius(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white.withOpacity(0.2),
                child: const Icon(
                  Icons.bar_chart_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.performanceOverview,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat(
                        'MMM dd, yyyy • hh:mm a',
                      ).format(DateTime.now()),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatTile(
                context,
                AppStrings.totalServices,
                statsProvider.totalServices.toString(),
                Icons.widgets_rounded,
                Colors.white.withOpacity(0.9),
              ),
              _buildStatTile(
                context,
                AppStrings.activeOrders,
                statsProvider.pendingOrders.toString(),
                Icons.shopping_cart_rounded,
                Colors.white.withOpacity(0.9),
              ),
              _buildStatTile(
                context,
                AppStrings.revenue,
                '\$${statsProvider.totalRevenue.toStringAsFixed(2)}',
                Icons.attach_money_rounded,
                Colors.white.withOpacity(0.9),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersSection(BuildContext context, SellerStatsProvider statsProvider) {
    final orderStats = [
      {
        'title': 'Total Orders',
        'value': statsProvider.totalOrders.toString(),
        'icon': Icons.shopping_bag_rounded,
        'color': Colors.purple,
      },
      {
        'title': 'Pending',
        'value': statsProvider.pendingOrders.toString(),
        'icon': Icons.pending_actions_rounded,
        'color': Colors.orange,
      },
      {
        'title': 'In Progress',
        'value': statsProvider.inProgressOrders.toString(),
        'icon': Icons.hourglass_bottom_rounded,
        'color': Colors.blue,
      },
      {
        'title': 'Completed',
        'value': statsProvider.completedOrders.toString(),
        'icon': Icons.check_circle_rounded,
        'color': Colors.green,
      },
    ];

    return _buildSection(
      context,
      title: AppStrings.orders,
      icon: Icons.shopping_cart_rounded,
      color: Colors.purple,
      children: [
        // Order stats cards in a grid (2x2)
        Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildOrderStatCard(
                    context,
                    orderStats[0]['title'] as String,
                    orderStats[0]['value'] as String,
                    orderStats[0]['icon']! as IconData,
                    orderStats[0]['color']! as Color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildOrderStatCard(
                    context,
                    orderStats[1]['title'] as String,
                    orderStats[1]['value'] as String,
                    orderStats[1]['icon']! as IconData,
                    orderStats[1]['color']! as Color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildOrderStatCard(
                    context,
                    orderStats[2]['title'] as String,
                    orderStats[2]['value'] as String,
                    orderStats[2]['icon']! as IconData,
                    orderStats[2]['color']! as Color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildOrderStatCard(
                    context,
                    orderStats[3]['title'] as String,
                    orderStats[3]['value'] as String,
                    orderStats[3]['icon']! as IconData,
                    orderStats[3]['color']! as Color,
                  ),
                ),
              ],
            ),
          ],
        ),

        // const SizedBox(height: 16),
        // // Progress bar for order completion
        // Container(
        //   padding: const EdgeInsets.all(20),
        //   decoration: BoxDecoration(
        //     gradient: LinearGradient(
        //       begin: Alignment.topLeft,
        //       end: Alignment.bottomRight,
        //       colors: [Colors.white, Colors.grey.shade50],
        //     ),
        //     borderRadius: BorderRadius.circular(16),
        //     border: Border.all(color: Colors.grey.shade200, width: 1.5),
        //     boxShadow: [
        //       BoxShadow(
        //         color: Colors.grey.withOpacity(0.1),
        //         blurRadius: 10,
        //         offset: const Offset(0, 4),
        //       ),
        //     ],
        //   ),
        //   child: Column(
        //     children: [
        //       // Row(
        //       //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //       //   children: [
        //       //     Text(
        //       //       'Order Completion',
        //       //       style: TextStyle(
        //       //         fontSize: 14,
        //       //         fontWeight: FontWeight.w600,
        //       //         color: Colors.grey.shade800,
        //       //       ),
        //       //     ),
        //       //     Text(
        //       //       statsProvider.totalOrders > 0
        //       //           ? '${((statsProvider.completedOrders / statsProvider.totalOrders) * 100).toStringAsFixed(1)}%'
        //       //           : '0%',
        //       //       style: const TextStyle(
        //       //         fontSize: 14,
        //       //         fontWeight: FontWeight.w700,
        //       //         color: Colors.green,
        //       //       ),
        //       //     ),
        //       //   ],
        //       // ),
        //       //       const SizedBox(height: 12),
        //       //       ClipRRect(
        //       //         borderRadius: BorderRadius.circulacontext.r(8),
        //       //         child: LinearProgressIndicator(
        //       //           value: statsProvider.totalOrders > 0
        //       //               ? statsProvider.completedOrders /
        //       //                     statsProvider.totalOrders
        //       //               : 0,
        //       //           backgroundColor: Colors.grey.shade200,
        //       //           valueColor: AlwaysStoppedAnimation<Color>(
        //       //             Colors.green.shade600,
        //       //           ),
        //       //           minHeight: 12,
        //       //         ),
        //       //       ),
        //       //       const SizedBox(height: 8),
        //       //       Row(
        //       //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //       //         children: [
        //       //           Text(
        //       //             '${statsProvider.completedOrders} completed',
        //       //             style: TextStyle(
        //       //               fontSize: 12,
        //       //               color: Colors.grey.shade600,
        //       //               fontWeight: FontWeight.w500,
        //       //             ),
        //       //           ),
        //       //           Text(
        //       //             '${statsProvider.totalOrders - statsProvider.completedOrders} remaining',
        //       //             style: TextStyle(
        //       //               fontSize: 12,
        //       //               color: Colors.grey.shade600,
        //       //               fontWeight: FontWeight.w500,
        //       //             ),
        //       //           ),
        //       //         ],
        //       //       ),
        //     ],
        //   ),
        // ),
      ],
    );
  }

  Widget _buildRevenueRatingSection(BuildContext context, SellerStatsProvider statsProvider) {
    return ConstrainedBox(
      // ✅ ADD CONSTRAINT
      constraints: BoxConstraints(
        minHeight: context.r(200),
        maxWidth: double.infinity,
      ),
      child: IntrinsicHeight(
        // ✅ ADD THIS for equal height children
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch, // ✅ ADD THIS
          children: [
            Expanded(child: _buildRevenueCard(context, statsProvider)),
            SizedBox(width: context.w(12)),
            Expanded(child: _buildRatingCard(context, statsProvider)),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueCard(BuildContext context, SellerStatsProvider statsProvider) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      padding: context.paddingAll(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.surface,
            Colors.green.shade50.withOpacity(0.5),
          ],
        ),
        borderRadius: context.borderRadius(16),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.5),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.15),
            blurRadius: context.r(12),
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.attach_money_rounded,
                color: theme.colorScheme.primary,
                size: 20,
              ),
              Text(
                'Total Revenue',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '\$${statsProvider.totalRevenue.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'All time revenue from completed orders',
            style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingCard(BuildContext context, SellerStatsProvider statsProvider) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      padding: context.paddingAll(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.surface,
            Colors.amber.shade50.withOpacity(0.5),
          ],
        ),
        borderRadius: context.borderRadius(16),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.5),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.star_rounded,
                color: theme.colorScheme.primary,
                size: context.sp(15),
              ),
              Text(
                'Average Rating',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            statsProvider.averageRating.toStringAsFixed(1),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
          Row(
            children: [
              const SizedBox(width: 8),
              Icon(
                Icons.star_rounded,
                color: theme.colorScheme.primary,
                size: context.sp(20),
              ),
              Icon(
                Icons.star_rounded,
                color: statsProvider.averageRating >= 2
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
                size: 20,
              ),
              Icon(
                Icons.star_rounded,
                color: statsProvider.averageRating >= 3
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
                size: 20,
              ),
              Icon(
                Icons.star_rounded,
                color: statsProvider.averageRating >= 4
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
                size: 20,
              ),
              Icon(
                Icons.star_rounded,
                color: statsProvider.averageRating >= 5
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Based on customer reviews',
            style: TextStyle(
              fontSize: context.sp(12),
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSummary(BuildContext context, SellerStatsProvider statsProvider) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      padding: context.paddingAll(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.surface,
            colorScheme.surfaceContainerHighest.withOpacity(0.1),
          ],
        ),
        borderRadius: context.borderRadius(16),
        border: Border.all(
          color: colorScheme.primary.withOpacity(0.1),
          width: context.r(1.5),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: context.paddingAll(8),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.1),
                  borderRadius: context.borderRadius(10),
                ),
                child: Icon(
                  Icons.insights_rounded,
                  color: colorScheme.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Performance Summary',
                style: TextStyle(
                  fontSize: context.sp(18),
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildSummaryItem(
            context,
            'Order Completion Rate',
            statsProvider.totalOrders > 0
                ? '${((statsProvider.completedOrders / statsProvider.totalOrders) * 100).toStringAsFixed(1)}%'
                : '0%',
            colorScheme.primary,
          ),
          _buildSummaryItem(
            context,
            'Service Activation Rate',
            statsProvider.totalServices > 0
                ? '${((statsProvider.activeServices / statsProvider.totalServices) * 100).toStringAsFixed(1)}%'
                : '0%',
            colorScheme.primary,
          ),
          _buildSummaryItem(
            context,
            'Average Order Value',
            statsProvider.completedOrders > 0
                ? '\$${(statsProvider.totalRevenue / statsProvider.completedOrders).toStringAsFixed(2)}'
                : '\$0.00',
            Colors.purple,
          ),
        ],
      ),
    );
  }

  // Helper Widgets
  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Column(
          children: children,
          crossAxisAlignment: CrossAxisAlignment.start,
        ),
      ],
    );
  }

  Widget _buildStatTile(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          padding: context.paddingAll(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurfaceVariant.withOpacity(0.2),
            borderRadius: context.borderRadius(10),
          ),
          child: Icon(icon, color: color, size: context.sp(20)),
        ),
        SizedBox(height: context.h(8)),
        Text(
          value,
          style: TextStyle(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: context.sp(16),
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            color: theme.colorScheme.onSurfaceVariant.withOpacity(0.8),
            fontSize: context.sp(12),
          ),
        ),
      ],
    );
  }

  // Widget _buildStatCard(
  //   String title,
  //   String value,
  //   IconData icon,
  //   Color iconColor,
  //   Color backgroundColor,
  // ) {
  //   return Container(
  //     padding: const EdgeInsets.all(20),
  //     decoration: BoxDecoration(
  //       gradient: LinearGradient(
  //         begin: Alignment.topLeft,
  //         end: Alignment.bottomRight,
  //         colors: [backgroundColor, backgroundColor.withOpacity(0.7)],
  //       ),
  //       borderRadius: BorderRadius.circular(16),
  //       border: Border.all(color: iconColor.withOpacity(0.3), width: 1.5),
  //       boxShadow: [
  //         BoxShadow(
  //           color: iconColor.withOpacity(0.15),
  //           blurRadius: 10,
  //           offset: const Offset(0, 4),
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       mainAxisSize: MainAxisSize.min,
  //       children: [
  //         Container(
  //           padding: const EdgeInsets.all(12),
  //           decoration: BoxDecoration(
  //             color: iconColor.withOpacity(0.2),
  //             borderRadius: BorderRadius.circulacontext.sp(12),
  //           ),
  //           child: Icon(icon, color: iconColor, size: 28),
  //         ),
  //         const SizedBox(height: 12),
  //         Text(
  //           value,
  //           style: TextStyle(
  //             fontSize: 28,
  //             fontWeight: FontWeight.w800,
  //             color: Colors.grey.shade800,
  //           ),
  //         ),
  //         const SizedBox(height: 6),
  //         Text(
  //           title,
  //           textAlign: TextAlign.center,
  //           style: TextStyle(
  //             fontSize: 13,
  //             fontWeight: FontWeight.w600,
  //             color: Colors.grey.shade700,
  //           ),
  //           maxLines: 2,
  //           overflow: TextOverflow.ellipsis,
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildOrderStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Flexible(
      // Use Flexible instead of fixed width
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: context.borderRadius(16),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: context.r(1.5),
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: context.r(8),
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: context.borderRadius(12),
              ),
              child: Icon(icon, color: color, size: context.sp(24)),
            ),
            const SizedBox(height: 12),
            FittedBox(
              // This ensures text scales properly
              child: Text(
                value,
                style: TextStyle(
                  fontSize: context.sp(24),
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(12),
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(BuildContext context, String label, String value, Color color) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: context.paddingSym(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: context.sp(14),
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
