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
      return const OrderEmptyState(
        message: 'No completed orders',
        icon: Icons.verified_outlined,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
        OutlinedButton.icon(
          onPressed: () => _reorder(context, order),
          icon: const Icon(Icons.shopping_cart_outlined, size: 18),
          label: const Text('Reorder'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => _downloadInvoice(context, order),
          icon: const Icon(Icons.download_outlined, size: 18),
          label: const Text('Invoice'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ],
    );
  }

  void _rateOrder(BuildContext context, BuyerOrder order) {
    // Check if already reviewed
    // if (order.reviewed == true) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(
    //       content: Text('You have already reviewed this order'),
    //       backgroundColor: Colors.orange,
    //     ),
    //   );
    //   return;
    // }
    if (order.reviewed == true || order.review != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You have already reviewed this order'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    int selectedRating = 0;
    final reviewTextController = TextEditingController();
    final theme = Theme.of(context);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Rate Your Order'),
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
                  const SizedBox(height: 8),
                  if (order.items.isNotEmpty)
                    Text(
                      order.items.first.productName,
                      textAlign: TextAlign.center,
                    ),
                  const SizedBox(height: 16),
                  const Text('How would you rate this order?'),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedRating = index + 1;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            Icons.star_rounded,
                            size: 32,
                            color: index < selectedRating
                                ? Colors.amber
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  const Text('Add a review (optional)'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: reviewTextController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Share your experience...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: selectedRating > 0
                    ? () async {
                        try {
                          final provider = ctx.read<BuyerOrderProvider>();
                          await provider.submitReview(
                            order.orderId,
                            rating: selectedRating,
                            comment: reviewTextController.text.isNotEmpty
                                ? reviewTextController.text
                                : null,
                          );
                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(
                                content: Text('Thank you for your review!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        } catch (e) {
                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content: Text('Failed to submit review: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      }
                    : null,
                child: const Text('Submit Review'),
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
