import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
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
            message: viewModel.errorMessage ?? AppStrings.anErrorOccurred,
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
          padding: EdgeInsets.fromLTRB(context.w(16), context.h(8), context.w(16), context.h(16)),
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
      margin: EdgeInsets.only(bottom: context.h(12)),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: context.borderRadius(16),
        border: Border.all(color: colorScheme.outline.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, context.h(2)),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: context.borderRadius(16),
          onTap: () => _showOrderDetails(context, order),
          child: Padding(
            padding: context.paddingAll(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                                padding: context.paddingSym(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: colorScheme.onSurface.withOpacity(0.1),
                                  borderRadius: context.borderRadius(8),
                                ),
                                child: Text(
                                  '#${order.orderId}',
                                  style: TextStyle(
                                    fontSize: context.sp(14),
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.onSurface.withOpacity(0.8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: context.h(4)),
                          Row(
                            children: [
                              Icon(
                                Icons.person_rounded,
                                size: context.sp(16),
                                color: colorScheme.onSurface.withOpacity(0.8),
                              ),
                              SizedBox(width: context.w(6)),
                              Expanded(
                                child: Text(
                                  order.buyerName,
                                  style: TextStyle(
                                    fontSize: context.sp(14),
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.onSurface.withOpacity(0.8),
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
                    SizedBox(width: context.w(12)),
                    Container(
                      padding: context.paddingSym(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: colorScheme.onSurface.withOpacity(0.1),
                        borderRadius: context.borderRadius(12),
                        border: Border.all(
                          color: colorScheme.onSurface.withOpacity(0.8),
                          width: context.w(1.5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getStatusIcon(order.status),
                            size: context.sp(12),
                            color: colorScheme.onSurface.withOpacity(0.8),
                          ),
                          SizedBox(width: context.w(4)),
                          Text(
                            order.status.displayName,
                            style: TextStyle(
                              color: colorScheme.onSurface.withOpacity(0.8),
                              fontWeight: FontWeight.w700,
                              fontSize: context.sp(10),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: context.h(16)),
                Divider(
                  color: colorScheme.outline.withOpacity(0.3),
                  height: context.h(1),
                ),
                SizedBox(height: context.h(12)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InfoRow(
                          icon: Icons.shopping_bag_rounded,
                          text: '${AppStrings.itemsLabel}: ${order.itemCountText}',
                        ),
                        SizedBox(height: context.h(6)),
                        _InfoRow(
                          icon: Icons.calendar_today_rounded,
                          text: order.formattedDate,
                        ),
                      ],
                    ),
                    Container(
                      padding: context.paddingSym(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withOpacity(0.1),
                        borderRadius: context.borderRadius(8),
                        border: Border.all(
                          color: colorScheme.primary.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        order.formattedAmount,
                        style: TextStyle(
                          fontSize: context.sp(16),
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface.withOpacity(0.8),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: context.h(16)),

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
                  text: AppStrings.accept,
                  icon: Icons.check_circle_rounded,
                  color: colorScheme.onSurface.withOpacity(0.8),
                  onPressed: () =>
                      _updateOrderStatus(context, order, OrderStatus.accepted),
                ),
              ),
              SizedBox(width: context.w(8)),
              Expanded(
                child: _ActionButton(
                  text: AppStrings.reject,
                  icon: Icons.cancel_rounded,
                  color: colorScheme.error.withOpacity(0.8),
                  onPressed: () =>
                      _updateOrderStatus(context, order, OrderStatus.rejected),
                ),
              ),
            ] else if (order.status == OrderStatus.accepted) ...[
              Expanded(
                child: _ActionButton(
                  text: AppStrings.startWork,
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
                  text: AppStrings.complete,
                  icon: Icons.check_circle_outline_rounded,
                  color: colorScheme.onSurface.withOpacity(0.8),
                  onPressed: () =>
                      _updateOrderStatus(context, order, OrderStatus.completed),
                ),
              ),
            ],
            SizedBox(width: context.w(8)),
            Expanded(
              child: _ActionButton(
                text: AppStrings.details,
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
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: context.borderRadius(16)),
        title: Row(
          children: [
            Icon(
              _getStatusIcon(newStatus),
              color: colorScheme.primary,
              size: context.sp(24),
            ),
            SizedBox(width: context.w(12)),
            Expanded(
              child: Text(
                AppStrings.updateOrderTo.replaceAll('%s', newStatus.displayName),
                style: TextStyle(fontSize: context.sp(16)),
              ),
            ),
          ],
        ),
        content: Text(
          AppStrings.updateOrderToConfirm
              .replaceFirst('%s', order.orderId)
              .replaceFirst('%s', newStatus.displayName),
          style: TextStyle(color: colorScheme.onSurface, fontSize: context.sp(14)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              AppStrings.cancel,
              style: TextStyle(color: colorScheme.onSurface, fontSize: context.sp(14)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              final localContext = context;

              try {
                final viewModel = localContext.read<OrdersViewModel>();
                await viewModel.updateOrderStatus(order.id, newStatus);

                if (!localContext.mounted) return;

                ScaffoldMessenger.of(localContext).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppStrings.orderUpdatedTo
                          .replaceFirst('%s', order.orderId)
                          .replaceFirst('%s', newStatus.displayName),
                    ),
                    backgroundColor: newStatus.color,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: context.borderRadius(12),
                    ),
                  ),
                );
              } catch (e) {
                if (!localContext.mounted) return;

                ScaffoldMessenger.of(localContext).showSnackBar(
                  SnackBar(
                    content: Text('${AppStrings.failedToUpdate}: $e'),
                    backgroundColor: colorScheme.error,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: context.borderRadius(12),
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: newStatus.color,
              foregroundColor: colorScheme.onSurface,
              shape: RoundedRectangleBorder(
                borderRadius: context.borderRadius(12),
              ),
            ),
            child: Text(
              AppStrings.confirm,
              style: TextStyle(color: colorScheme.onPrimary, fontSize: context.sp(14)),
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
      icon: Icon(icon, size: context.sp(18)),
      label: Text(text, style: TextStyle(fontSize: context.sp(14))),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: colorScheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: context.borderRadius(12)),
        padding: context.paddingSym(vertical: 12),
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
        Icon(icon, size: context.sp(14), color: colorScheme.onSurface),
        SizedBox(width: context.w(6)),
        Text(
          text,
          style: TextStyle(fontSize: context.sp(13), color: colorScheme.onSurface),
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
                margin: EdgeInsets.only(top: context.h(12)),
                width: context.w(40),
                height: context.h(4),
                decoration: BoxDecoration(
                  color: colorScheme.outline.withOpacity(0.3),
                  borderRadius: context.borderRadius(2),
                ),
              ),
              Padding(
                padding: context.paddingAll(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${order.orderId}',
                          style: TextStyle(
                            fontSize: context.sp(20),
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: context.h(4)),
                        Text(
                          order.formattedDate,
                          style: TextStyle(
                            fontSize: context.sp(13),
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: context.paddingSym(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withOpacity(0.1),
                        borderRadius: context.borderRadius(12),
                        border: Border.all(color: colorScheme.primary),
                      ),
                      child: Text(
                        order.status.displayName,
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: context.sp(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: context.paddingSym(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionTitle(AppStrings.customerInformation),
                      _DetailRow(AppStrings.name, order.buyerName),
                      _DetailRow(AppStrings.email, order.buyerEmail),
                      _DetailRow(AppStrings.phone, order.buyerPhone ?? AppStrings.notProvided),
                      if (order.buyerAddress != null)
                        _DetailRow(AppStrings.address.trimRight().replaceAll(' *', ''), order.buyerAddress!),

                      SizedBox(height: context.h(24)),

                      if (order.orderDetails != null) ...[
                        _SectionTitle(AppStrings.orderDetails),
                        if (order.orderDescription != null)
                          _DetailRow(AppStrings.description, order.orderDescription!),
                        if (order.orderLocation != null)
                          _DetailRow('Location', order.orderLocation!),
                        if (order.preferredDate != null)
                          _DetailRow(
                            AppStrings.preferredDate,
                            _formatDate(order.preferredDate!),
                          ),
                        if (order.estimatedDuration != null)
                          _DetailRow(
                            AppStrings.estimatedDuration,
                            order.estimatedDuration!,
                          ),
                        SizedBox(height: context.h(24)),
                      ],

                      _SectionTitle(AppStrings.orderSummary),
                      _DetailRow(AppStrings.itemsLabel, order.itemCountText),
                      if (order.pricing != null) ...[
                        if (order.unitPrice != null)
                          _DetailRow(
                            AppStrings.unitPrice,
                            '${order.currency ?? 'USD'} ${order.unitPrice!.toStringAsFixed(2)}',
                          ),
                        if (order.useSalePrice && order.salePrice != null)
                          _DetailRow(
                            AppStrings.salePrice,
                            '${order.currency ?? 'USD'} ${order.salePrice!.toStringAsFixed(2)}',
                          ),
                      ],
                      _DetailRow(
                        AppStrings.subtotal,
                        '${order.currency ?? 'USD'} ${order.subtotal.toStringAsFixed(2)}',
                      ),
                      _DetailRow(
                        AppStrings.shipping,
                        '${order.currency ?? 'USD'} ${order.shippingFee.toStringAsFixed(2)}',
                      ),
                      _DetailRow(
                        AppStrings.tax,
                        '${order.currency ?? 'USD'} ${order.taxAmount.toStringAsFixed(2)}',
                      ),
                      Divider(
                        color: colorScheme.outline.withOpacity(0.3),
                        height: context.h(24),
                      ),
                      _DetailRow(
                        AppStrings.total,
                        '${order.currency ?? 'USD'} ${order.totalAmount.toStringAsFixed(2)}',
                        isTotal: true,
                      ),

                      SizedBox(height: context.h(24)),

                      _SectionTitle(AppStrings.paymentInformation),
                      _DetailRow(AppStrings.method, order.paymentMethod.toUpperCase()),
                      _DetailRow(AppStrings.statusLabel, order.paymentStatus),

                      SizedBox(height: context.h(24)),

                      _SectionTitle(AppStrings.orderItemsCount.replaceAll('%s', '${order.items.length}')),
                      ...order.items.map(
                        (item) => _OrderItemCard(
                          item: item,
                          currency: order.currency,
                        ),
                      ),

                      SizedBox(height: context.h(24)),
                    ],
                  ),
                ),
              ),
              Container(
                padding: context.paddingAll(20),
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
                      padding: context.paddingSym(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: context.borderRadius(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      AppStrings.close,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: context.sp(16),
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
      padding: EdgeInsets.only(bottom: context.h(12)),
      child: Text(
        title,
        style: TextStyle(
          fontSize: context.sp(16),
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
      padding: context.paddingSym(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: context.sp(isTotal ? 15 : 14),
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: context.sp(isTotal ? 16 : 14),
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
        padding: context.paddingAll(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: context.sp(64),
              color: colorScheme.onSurface,
            ),
            SizedBox(height: context.h(16)),
            Text(
              AppStrings.error,
              style: TextStyle(
                fontSize: context.sp(20),
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(height: context.h(8)),
            Text(
              message,
              style: TextStyle(fontSize: context.sp(14), color: colorScheme.onSurface),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: context.h(24)),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh_rounded, color: colorScheme.onSurface, size: context.sp(20)),
              label: Text(
                AppStrings.retry,
                style: TextStyle(color: colorScheme.onSurface, fontSize: context.sp(14)),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onSurface,
                padding: context.paddingSym(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: context.borderRadius(12),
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
          padding: context.paddingAll(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: context.paddingAll(24),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.inbox_rounded,
                  size: context.sp(64),
                  color: colorScheme.onSurface,
                ),
              ),
              SizedBox(height: context.h(24)),
              Text(
                selectedStatus == null
                    ? AppStrings.noOrdersYet
                    : AppStrings.noStatusOrders.replaceAll('%s', selectedStatus!.displayName.toLowerCase()),
                style: TextStyle(
                  fontSize: context.sp(20),
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: context.h(8)),
              Text(
                AppStrings.ordersWillAppearHere,
                style: TextStyle(fontSize: context.sp(14), color: colorScheme.onSurface),
                textAlign: TextAlign.center,
              ),
              if (onViewAll != null) ...[
                SizedBox(height: context.h(24)),
                TextButton(
                  onPressed: onViewAll,
                  child: Text(
                    AppStrings.viewAllOrders,
                    style: TextStyle(color: colorScheme.onSurface, fontSize: context.sp(14)),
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
          height: context.h(56),
          padding: context.paddingSym(vertical: 8, horizontal: 16),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: theme.shadowColor.withOpacity(0.05),
                blurRadius: context.h(4),
                offset: Offset(0, context.h(2)),
              ),
            ],
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: AppStrings.filterAll,
                  isSelected: selectedStatus == null,
                  onSelected: () => viewModel.setStatusFilter(null),
                ),
                SizedBox(width: context.w(8)),
                ...OrderStatus.values.map((status) {
                  return Padding(
                    padding: EdgeInsets.only(right: context.w(8)),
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
        borderRadius: context.borderRadius(12),
        child: Container(
          constraints: BoxConstraints(minHeight: context.h(40), maxHeight: context.h(40)),
          padding: context.paddingSym(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? (color ?? colorScheme.primary)
                : colorScheme.surfaceContainerHighest,
            borderRadius: context.borderRadius(12),
            border: Border.all(
              color: isSelected
                  ? (color ?? colorScheme.primary)
                  : colorScheme.outline.withOpacity(0.3),
              width: isSelected ? context.w(2) : context.w(1),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: context.sp(12),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
