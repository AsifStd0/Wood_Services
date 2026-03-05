import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/views/Buyer/Model/buyer_order_model.dart';
import 'package:wood_service/views/Buyer/order_screen/buyer_order_provider.dart';
import 'package:wood_service/views/Buyer/order_screen/order_status/comman_widget.dart';

class AcceptedOrdersTab extends StatelessWidget {
  final List<BuyerOrder> orders;

  const AcceptedOrdersTab({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return OrderEmptyState(
        message: AppStrings.noAcceptedOrders,
        icon: Icons.check_circle_outline,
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
    final provider = context.read<BuyerOrderProvider>();

    return OrderCardWidget(
      order: order,
      status: OrderStatusBuyer.accepted,
      showProgressBar: true,
      customContent: OrderTimelineWidget(order: order),
      actionButtons: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _trackOrder(context, order),
            icon: Icon(Icons.track_changes_rounded, size: context.sp(18)),
            label: Text(AppStrings.track),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: context.w(14),
                vertical: context.h(10),
              ),
            ),
          ),
        ),
        SizedBox(width: context.w(8)),
        Expanded(
          child: FilledButton.icon(
            onPressed: () => provider.startChat(context, order),
            icon: Icon(Icons.chat_bubble_outline_rounded, size: context.sp(18)),
            label: Text(AppStrings.chat),
            style: FilledButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: context.w(14),
                vertical: context.h(10),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _trackOrder(BuildContext context, BuyerOrder order) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.trackOrderFormat.replaceAll('%s', order.orderId)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${AppStrings.statusLabel}: ${order.statusText}'),
            if (order.acceptedAt != null)
              Text(
                '${AppStrings.acceptedStatusLabel}: ${DateFormat('MMM dd, yyyy').format(order.acceptedAt!)}',
              ),
            if (order.processedAt != null)
              Text(
                order.deliveredAt == null
                    ? '${AppStrings.startedLabel}: ${DateFormat('MMM dd, yyyy').format(order.processedAt!)}'
                    : '${AppStrings.processingLabel}: ${DateFormat('MMM dd, yyyy').format(order.processedAt!)}',
              ),
            if (order.shippedAt != null)
              Text(
                '${AppStrings.shippedLabel}: ${DateFormat('MMM dd, yyyy').format(order.shippedAt!)}',
              ),
            if (order.deliveredAt != null)
              Text(
                '${AppStrings.deliveredLabel}: ${DateFormat('MMM dd, yyyy').format(order.deliveredAt!)}',
              ),
            SizedBox(height: context.h(16)),
            Text(AppStrings.estimatedDeliveryDays),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.close),
          ),
        ],
      ),
    );
  }

  void _contactSeller(BuildContext context, BuyerOrder order) {
    if (order.items.isEmpty) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.contactSeller),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${AppStrings.sellerLabelSimple}: ${order.items.first.sellerName}'),
            if (order.items.first.sellerEmail != null)
              Text('${AppStrings.email}: ${order.items.first.sellerEmail}'),
            if (order.items.first.sellerPhone != null)
              Text('${AppStrings.phone}: ${order.items.first.sellerPhone}'),
            SizedBox(height: context.h(16)),
            Text(AppStrings.youCanContactSellerRegarding),
            Text('• ${AppStrings.orderUpdates}'),
            Text('• ${AppStrings.deliveryInquiries}'),
            Text('• ${AppStrings.productQuestions}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.close),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
            },
            child: Text(AppStrings.contactNow),
          ),
        ],
      ),
    );
  }
}
