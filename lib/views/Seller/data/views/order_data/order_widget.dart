import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_extensions.dart';
import 'package:wood_service/Responsive/screen_utils.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/views/Seller/data/models/order_model.dart';
import 'package:wood_service/views/Seller/data/views/order_data/order_provider.dart';

/// Orders List Widget
class OrdersList extends StatelessWidget {
  const OrdersList({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Consumer<OrdersViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.isLoading && viewModel.orders.isEmpty) {
          return Center(
            child: CircularProgressIndicator(color: colorScheme.primary),
          );
        }

        if (viewModel.hasError) {
          return _ErrorStateWidget(
            message: viewModel.errorMessage ?? 'An error occurred',
            onRetry: () => viewModel.loadOrders(),
          );
        }

        if (viewModel.filteredOrders.isEmpty) {
          return _EmptyStateWidget(
            selectedStatus: viewModel.selectedStatus,
            onViewAll: viewModel.selectedStatus != null
                ? () => viewModel.setStatusFilter(null)
                : null,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          itemCount: viewModel.filteredOrders.length,
          itemBuilder: (context, index) {
            return OrderCard(order: viewModel.filteredOrders[index]);
          },
        );
      },
    );
  }
}

/// Order Card Widget
class OrderCard extends StatelessWidget {
  final OrderModelSeller order;

  const OrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      margin: EdgeInsets.only(bottom: ScreenUtils.space(12).h),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(ScreenUtils.r(16)),
        border: Border.all(color: colorScheme.outline.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(ScreenUtils.r(16)),
          onTap: () => _showOrderDetails(context, order),
          child: Padding(
            padding: ScreenUtils.paddingAll(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.onSurface.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(
                                    ScreenUtils.r(8),
                                  ),
                                ),
                                child: Text(
                                  '#${order.orderId}',
                                  style: TextStyle(
                                    fontSize: ScreenUtils.sp(14),
                                    fontWeight: FontWeight.w700,
                                    // color: colorScheme.primary,
                                    color: colorScheme.onSurface.withOpacity(
                                      0.8,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: ScreenUtils.space(4).h),
                          Row(
                            children: [
                              Icon(
                                Icons.person_rounded,
                                size: ScreenUtils.sp(16),
                                color: colorScheme.onSurface.withOpacity(0.8),
                              ),
                              SizedBox(width: ScreenUtils.space(6).w),
                              Expanded(
                                child: Text(
                                  order.buyerName,
                                  style: TextStyle(
                                    fontSize: ScreenUtils.sp(14),
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.onSurface.withOpacity(
                                      0.8,
                                    ),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.fade,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: ScreenUtils.space(12).w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 6.w,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.onSurface.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(ScreenUtils.r(12)),
                        border: Border.all(
                          color: colorScheme.onSurface.withOpacity(0.8),
                          width: 1.5.w,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getStatusIcon(order.status),
                            size: ScreenUtils.sp(12),
                            color: colorScheme.onSurface.withOpacity(0.8),
                          ),
                          SizedBox(width: ScreenUtils.space(4).w),
                          Text(
                            order.status.displayName,
                            style: TextStyle(
                              color: colorScheme.onSurface.withOpacity(0.8),
                              fontWeight: FontWeight.w700,
                              fontSize: ScreenUtils.sp(10),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: ScreenUtils.space(16).h),
                Divider(
                  color: colorScheme.outline.withOpacity(0.3),
                  height: 1.h,
                ),
                SizedBox(height: ScreenUtils.space(12).h),

                // Order Details
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InfoRow(
                          icon: Icons.shopping_bag_rounded,
                          text: 'Items: ${order.itemCountText}',
                        ),
                        SizedBox(height: ScreenUtils.space(6).h),
                        _InfoRow(
                          icon: Icons.calendar_today_rounded,
                          text: order.formattedDate,
                        ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 8.w,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(ScreenUtils.r(8)),
                        border: Border.all(
                          color: colorScheme.primary.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        order.formattedAmount,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface.withOpacity(0.8),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: ScreenUtils.space(16).h),

                // Action Buttons
                if (_shouldShowActions(order.status))
                  _buildActionButtons(context, order),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _shouldShowActions(OrderStatus status) {
    return status == OrderStatus.pending ||
        status == OrderStatus.accepted ||
        status == OrderStatus.inProgress;
  }

  Widget _buildActionButtons(BuildContext context, OrderModelSeller order) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Column(
      children: [
        Row(
          children: [
            if (order.status == OrderStatus.pending) ...[
              Expanded(
                child: _ActionButton(
                  text: 'Accept',
                  icon: Icons.check_circle_rounded,
                  color: colorScheme.onSurface.withOpacity(0.8),
                  onPressed: () =>
                      _updateOrderStatus(context, order, OrderStatus.accepted),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionButton(
                  text: 'Reject',
                  icon: Icons.cancel_rounded,
                  color: colorScheme.error.withOpacity(0.8),
                  onPressed: () =>
                      _updateOrderStatus(context, order, OrderStatus.rejected),
                ),
              ),
            ] else if (order.status == OrderStatus.accepted) ...[
              Expanded(
                child: _ActionButton(
                  text: 'Start Work',
                  icon: Icons.play_circle_rounded,
                  color: colorScheme.onSurface.withOpacity(0.8),
                  onPressed: () => _updateOrderStatus(
                    context,
                    order,
                    OrderStatus.inProgress,
                  ),
                ),
              ),
            ] else if (order.status == OrderStatus.inProgress) ...[
              Expanded(
                child: _ActionButton(
                  text: 'Complete',
                  icon: Icons.check_circle_outline_rounded,
                  color: colorScheme.onSurface.withOpacity(0.8),
                  onPressed: () =>
                      _updateOrderStatus(context, order, OrderStatus.completed),
                ),
              ),
            ],
            SizedBox(width: ScreenUtils.space(8).w),
            Expanded(
              child: _ActionButton(
                text: 'Details',
                icon: Icons.visibility_rounded,
                color: colorScheme.onSurface.withOpacity(0.8),
                onPressed: () => _showOrderDetails(context, order),
              ),
            ),
          ],
        ),
      ],
    );
  }

  IconData _getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.pending_rounded;
      case OrderStatus.accepted:
        return Icons.check_circle_rounded;
      case OrderStatus.inProgress:
        return Icons.autorenew_rounded;
      case OrderStatus.completed:
        return Icons.done_all_rounded;
      case OrderStatus.cancelled:
        return Icons.cancel_rounded;
      case OrderStatus.rejected:
        return Icons.close_rounded;
    }
  }

  void _updateOrderStatus(
    BuildContext context,
    OrderModelSeller order,
    OrderStatus newStatus,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              _getStatusIcon(newStatus),
              color: colorScheme.primary,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text('Update to ${newStatus.displayName}?')),
          ],
        ),
        content: Text(
          'Update order #${order.orderId} to ${newStatus.displayName}?',
          style: TextStyle(color: colorScheme.onSurface),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppStrings.cancel,
              style: TextStyle(color: colorScheme.onSurface),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final localContext = context;

              try {
                final viewModel = localContext.read<OrdersViewModel>();
                await viewModel.updateOrderStatus(order.id, newStatus);

                if (!localContext.mounted) return;

                ScaffoldMessenger.of(localContext).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Order #${order.orderId} updated to ${newStatus.displayName}',
                    ),
                    backgroundColor: newStatus.color,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              } catch (e) {
                if (!localContext.mounted) return;

                ScaffoldMessenger.of(localContext).showSnackBar(
                  SnackBar(
                    content: Text('Failed to update: $e'),
                    backgroundColor: colorScheme.error,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: newStatus.color,
              foregroundColor: colorScheme.onSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Confirm',
              style: TextStyle(color: colorScheme.onPrimary),
            ),
          ),
        ],
      ),
    );
  }

  void _showOrderDetails(BuildContext context, OrderModelSeller order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => OrderDetailsSheet(order: order),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.text,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: colorScheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: EdgeInsets.symmetric(vertical: 12),
        elevation: 0,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Row(
      children: [
        Icon(icon, size: 14, color: colorScheme.onSurface),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(fontSize: 13, color: colorScheme.onSurface),
        ),
      ],
    );
  }
}

/// Order Details Bottom Sheet
class OrderDetailsSheet extends StatelessWidget {
  final OrderModelSeller order;

  const OrderDetailsSheet({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Drag Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outline.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${order.orderId}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.formattedDate,
                          style: TextStyle(
                            fontSize: 13,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colorScheme.primary),
                      ),
                      child: Text(
                        order.status.displayName,
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionTitle('Customer Information'),
                      _DetailRow('Name', order.buyerName),
                      _DetailRow('Email', order.buyerEmail),
                      _DetailRow('Phone', order.buyerPhone ?? 'Not provided'),
                      if (order.buyerAddress != null)
                        _DetailRow('Address', order.buyerAddress!),

                      const SizedBox(height: 24),

                      if (order.orderDetails != null) ...[
                        _SectionTitle('Order Details'),
                        if (order.orderDescription != null)
                          _DetailRow('Description', order.orderDescription!),
                        if (order.orderLocation != null)
                          _DetailRow('Location', order.orderLocation!),
                        if (order.preferredDate != null)
                          _DetailRow(
                            'Preferred Date',
                            _formatDate(order.preferredDate!),
                          ),
                        if (order.estimatedDuration != null)
                          _DetailRow(
                            'Estimated Duration',
                            order.estimatedDuration!,
                          ),
                        const SizedBox(height: 24),
                      ],

                      _SectionTitle('Order Summary'),
                      _DetailRow('Items', order.itemCountText),
                      if (order.pricing != null) ...[
                        if (order.unitPrice != null)
                          _DetailRow(
                            'Unit Price',
                            '${order.currency ?? 'USD'} ${order.unitPrice!.toStringAsFixed(2)}',
                          ),
                        if (order.useSalePrice && order.salePrice != null)
                          _DetailRow(
                            'Sale Price',
                            '${order.currency ?? 'USD'} ${order.salePrice!.toStringAsFixed(2)}',
                          ),
                      ],
                      _DetailRow(
                        'Subtotal',
                        '${order.currency ?? 'USD'} ${order.subtotal.toStringAsFixed(2)}',
                      ),
                      _DetailRow(
                        'Shipping',
                        '${order.currency ?? 'USD'} ${order.shippingFee.toStringAsFixed(2)}',
                      ),
                      _DetailRow(
                        'Tax',
                        '${order.currency ?? 'USD'} ${order.taxAmount.toStringAsFixed(2)}',
                      ),
                      Divider(
                        color: colorScheme.outline.withOpacity(0.3),
                        height: 24,
                      ),
                      _DetailRow(
                        'Total',
                        '${order.currency ?? 'USD'} ${order.totalAmount.toStringAsFixed(2)}',
                        isTotal: true,
                      ),

                      const SizedBox(height: 24),

                      _SectionTitle('Payment Information'),
                      _DetailRow('Method', order.paymentMethod.toUpperCase()),
                      _DetailRow('Status', order.paymentStatus),

                      const SizedBox(height: 24),

                      _SectionTitle('Order Items (${order.items.length})'),
                      ...order.items.map(
                        (item) => _OrderItemCard(
                          item: item,
                          currency: order.currency,
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Close Button
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onSurface,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Close',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: colorScheme.onSurface,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _DetailRow(this.label, this.value, {this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: isTotal ? 15 : 14,
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderItemCard extends StatelessWidget {
  final OrderItem item;
  final String? currency;

  const _OrderItemCard({required this.item, this.currency});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outline.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          if (item.productImage != null)
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: NetworkImage(item.productImage!),
                  fit: BoxFit.cover,
                ),
              ),
            )
          else
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: colorScheme.outline.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.image_rounded, color: colorScheme.onSurface),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: colorScheme.onSurface,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  'Qty: ${item.quantity} × ${currency ?? 'USD'} ${item.unitPrice.toStringAsFixed(2)}',
                  style: TextStyle(color: colorScheme.onSurface, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '${currency ?? 'USD'} ${item.subtotal.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

/// Error State Widget
class _ErrorStateWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorStateWidget({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: colorScheme.onSurface,
            ),
            const SizedBox(height: 16),
            Text(
              'Error',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(fontSize: 14, color: colorScheme.onSurface),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh_rounded, color: colorScheme.onSurface),
              label: Text(
                AppStrings.retry,
                style: TextStyle(color: colorScheme.onSurface),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onSurface,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty State Widget
class _EmptyStateWidget extends StatelessWidget {
  final OrderStatus? selectedStatus;
  final VoidCallback? onViewAll;

  const _EmptyStateWidget({required this.selectedStatus, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.inbox_rounded,
                  size: 64,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                selectedStatus == null
                    ? 'No orders yet'
                    : 'No ${selectedStatus!.displayName.toLowerCase()} orders',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Orders will appear here when customers place them',
                style: TextStyle(fontSize: 14, color: colorScheme.onSurface),
                textAlign: TextAlign.center,
              ),
              if (onViewAll != null) ...[
                const SizedBox(height: 24),
                TextButton(
                  onPressed: onViewAll,
                  child: Text(
                    'View all orders',
                    style: TextStyle(color: colorScheme.onSurface),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Status Filter Bar Widget
class StatusFilterBar extends StatelessWidget {
  const StatusFilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Consumer<OrdersViewModel>(
      builder: (context, viewModel, child) {
        final selectedStatus = viewModel.selectedStatus;

        return Container(
          height: 56,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: theme.shadowColor.withOpacity(0.05),

                blurRadius: 4.h,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  isSelected: selectedStatus == null,
                  onSelected: () => viewModel.setStatusFilter(null),
                ),
                const SizedBox(width: 8),
                ...OrderStatus.values.map((status) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _FilterChip(
                      label: status.displayName,
                      isSelected: selectedStatus == status,
                      color: status.color,
                      onSelected: () => viewModel.setStatusFilter(status),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? color;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    this.color,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onSelected,
        borderRadius: BorderRadius.circular(ScreenUtils.r(12)),
        child: Container(
          constraints: BoxConstraints(minHeight: 40.h.h, maxHeight: 40.h.h),
          padding: ScreenUtils.paddingSym(h: 14, v: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? (color ?? colorScheme.primary)
                : colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(ScreenUtils.r(12)),
            border: Border.all(
              color: isSelected
                  ? (color ?? colorScheme.primary)
                  : colorScheme.outline.withOpacity(0.3),
              width: isSelected ? 2.w : 1.w,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? colorScheme.onSurface
                    : colorScheme.onSurface,
                fontSize: ScreenUtils.sp(12),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
