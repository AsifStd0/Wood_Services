import 'package:flutter/material.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/views/Buyer/Model/buyer_order_model.dart';
import 'package:wood_service/views/Buyer/order_screen/buyer_order_provider.dart';
import 'package:wood_service/views/Buyer/order_screen/order_status/comman_widget.dart';

class CompletedOrdersTab extends StatelessWidget {
  final List<BuyerOrder> orders;

  const CompletedOrdersTab({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return OrderEmptyState(
        message: AppStrings.noCompletedOrders,
        icon: Icons.verified_outlined,
      );
    }

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(context.w(16), context.h(16), context.w(16), context.h(24)),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        return _buildOrderCard(context, orders[index]);
      },
    );
  }

  Widget _buildOrderCard(BuildContext context, BuyerOrder order) {
    return OrderCardWidget(
      order: order,
      status: OrderStatusBuyer.completed,
      showReviewSection: true,
      onRateOrder: () => _rateOrder(context, order),
      actionButtons: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _reorder(context, order),
            icon: Icon(Icons.shopping_cart_outlined, size: context.sp(18)),
            label: Text(AppStrings.reorder),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: context.w(12),
                vertical: context.h(10),
              ),
            ),
          ),
        ),
        SizedBox(width: context.w(8)),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _downloadInvoice(context, order),
            icon: Icon(Icons.download_outlined, size: context.sp(18)),
            label: Text(AppStrings.invoice),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: context.w(12),
                vertical: context.h(10),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _rateOrder(BuildContext context, BuyerOrder order) {
    int selectedRating = 0;
    final reviewTextController = TextEditingController();

    final theme = Theme.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(AppStrings.rateYourOrder),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '#${order.orderId}',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: context.h(8)),
                  if (order.items.isNotEmpty)
                    Text(
                      order.items.first.productName,
                      textAlign: TextAlign.center,
                    ),
                  SizedBox(height: context.h(16)),

                  Text(AppStrings.howWouldYouRateOrder),
                  SizedBox(height: context.h(8)),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: List.generate(5, (index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedRating = index + 1;
                          });
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: context.w(4)),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            child: Icon(
                              Icons.star_rounded,
                              size: context.sp(32),
                              color: index < selectedRating
                                  ? AppColors.warning
                                  : theme.colorScheme.onSurfaceVariant,
                              shadows: index < selectedRating
                                  ? [
                                      BoxShadow(
                                        color: AppColors.warning.withOpacity(0.4),
                                        blurRadius: 8,
                                        spreadRadius: 0,
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: context.h(16)),
                  Text(AppStrings.addReviewOptional),
                  SizedBox(height: context.h(8)),
                  TextField(
                    controller: reviewTextController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: AppStrings.shareExperienceHint,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(AppStrings.cancel),
              ),
              ElevatedButton(
                onPressed: selectedRating > 0
                    ? () {
                        final provider = ctx.read<BuyerOrderProvider>();
                        provider.submitReview(
                          order.orderId,
                          rating: selectedRating,
                          comment: reviewTextController.text.isNotEmpty
                              ? reviewTextController.text
                              : null,
                        );
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(
                            content: Text(AppStrings.thankYouForReview),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    : null,
                child: Text(AppStrings.submitReview),
              ),
            ],
          );
        },
      ),
    );
  }

  void _reorder(BuildContext context, BuyerOrder order) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.reorder),
        content: Text(
          AppStrings.addItemsFromOrderToCart
              .replaceFirst('%s', '${order.itemsCount}')
              .replaceFirst('%s', order.orderId),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(
                  content: Text(AppStrings.itemsAddedToCart),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: Text(AppStrings.addToCart),
          ),
        ],
      ),
    );
  }

  void _downloadInvoice(BuildContext context, BuyerOrder order) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.downloadInvoice),
        content: Text(AppStrings.invoiceWillBeDownloaded),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(
                  content: Text(AppStrings.invoiceDownloadedSuccessfully),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: Text(AppStrings.download),
          ),
        ],
      ),
    );
  }

  void _viewDetails(BuildContext context, BuyerOrder order) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => OrderDetailsScreen(order: order)),
    );
  }
}

// Reuse the OrderDetailsScreen from PendingOrdersTab
class OrderDetailsScreen extends StatelessWidget {
  final BuyerOrder order;

  const OrderDetailsScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Order #${order.orderId}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ... same as in PendingOrdersTab
        ],
      ),
    );
  }
}
