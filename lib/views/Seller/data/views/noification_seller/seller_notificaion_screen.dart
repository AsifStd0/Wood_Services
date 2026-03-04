import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/app/locator.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/views/Seller/data/models/seller_notificaion_model.dart';
import 'package:wood_service/views/Seller/data/services/notification_service.dart';
import 'package:wood_service/views/Seller/data/views/noification_seller/notification_provider.dart';
import 'package:wood_service/widgets/custom_appbar.dart';

class SellerNotificaionScreen extends StatefulWidget {
  const SellerNotificaionScreen({super.key});

  @override
  State<SellerNotificaionScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<SellerNotificaionScreen> {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ChangeNotifierProvider(
      create: (_) =>
          NotificationsViewModel(service: locator<NotificationService>()),
      child: Scaffold(
        appBar: CustomAppBar(
          title: AppStrings.notifications,
          showBackButton: true,
          actions: [
            Builder(
              builder: (context) {
                return IconButton(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: colorScheme.onSurface,
                  ),
                  onPressed: () {
                    final viewModel = context.read<NotificationsViewModel>();
                    _showMoreOptions(context, viewModel);
                  },
                );
              },
            ),
          ],
        ),
        body: Consumer<NotificationsViewModel>(
          builder: (context, viewModel, child) {
            return Column(
              children: [
                // Filter Tabs
                _buildFilterTabs(viewModel),

                // Notifications List
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => viewModel.loadNotifications(),
                    child: _buildContent(viewModel),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(NotificationsViewModel viewModel) {
    if (viewModel.isLoading && viewModel.notifications.isEmpty) {
      return _buildLoadingState();
    }

    if (viewModel.errorMessage != null && viewModel.notifications.isEmpty) {
      return _buildErrorState(viewModel);
    }

    final notifications = viewModel.filteredNotifications;

    if (notifications.isEmpty) {
      return _buildEmptyState(viewModel);
    }

    return _buildNotificationsList(notifications, viewModel);
  }

  Widget _buildErrorState(NotificationsViewModel viewModel) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: context.paddingSym(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: context.sp(56),
              color: colorScheme.error,
            ),
            SizedBox(height: context.h(16)),
            Text(
              viewModel.errorMessage ?? AppStrings.failedToLoadNotifications,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.error,
                fontSize: context.sp(theme.textTheme.bodyLarge?.fontSize ?? 16),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: context.h(20)),
            FilledButton.icon(
              onPressed: () => viewModel.loadNotifications(),
              icon: Icon(Icons.refresh_rounded, size: context.sp(20)),
              label: Text(AppStrings.retry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs(NotificationsViewModel viewModel) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.fromLTRB(
        context.w(20),
        context.h(24),
        context.w(20),
        context.h(16),
      ),
      padding: context.paddingAll(6),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.6),
        borderRadius: context.borderRadius(20),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.08),
            blurRadius: 12,
            offset: Offset(0, context.h(4)),
          ),
        ],
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          _buildFilterTab(
            AppStrings.filterAll,
            NotificationType.all,
            viewModel,
          ),
          _buildFilterTab(
            AppStrings.filterUnread,
            NotificationType.unread,
            viewModel,
          ),
          _buildFilterTab(
            AppStrings.filterVisits,
            NotificationType.visits,
            viewModel,
          ),
          _buildFilterTab(
            AppStrings.filterOrders,
            NotificationType.contracts,
            viewModel,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTab(
    String text,
    NotificationType type,
    NotificationsViewModel viewModel,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = viewModel.selectedFilter == type;

    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: context.paddingSym(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryGradient.colors.first
              : Colors.transparent,
          borderRadius: context.borderRadius(14),
        ),
        child: GestureDetector(
          onTap: () => viewModel.setFilter(type),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              color: isSelected
                  ? AppColors.white
                  : colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              fontSize: context.sp(theme.textTheme.labelLarge?.fontSize ?? 14),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: context.w(48),
            height: context.h(48),
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.primaryGradient.colors.first,
              ),
            ),
          ),
          SizedBox(height: context.h(20)),
          Text(
            AppStrings.loadingNotifications,
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: context.sp(theme.textTheme.titleMedium?.fontSize ?? 16),
            ),
          ),
          SizedBox(height: context.h(8)),
          Text(
            AppStrings.pleaseWaitFetchNotifications,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              fontSize: context.sp(theme.textTheme.bodyMedium?.fontSize ?? 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(NotificationsViewModel viewModel) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filterName = _getFilterName(viewModel.selectedFilter);

    return Center(
      child: Padding(
        padding: context.paddingAll(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: context.w(120),
              height: context.h(120),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.notifications_off_rounded,
                size: context.sp(56),
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: context.h(24)),
            Text(
              viewModel.selectedFilter == NotificationType.all
                  ? AppStrings.noNotificationsTitle
                  : AppStrings.noXNotifications.replaceAll('%s', filterName),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
                fontSize: context.sp(
                  theme.textTheme.titleLarge?.fontSize ?? 22,
                ),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: context.h(12)),
            Text(
              viewModel.selectedFilter == NotificationType.all
                  ? AppStrings.whenYouReceiveNotifications
                  : AppStrings.noXNotificationsFound.replaceAll(
                      '%s',
                      filterName.toLowerCase(),
                    ),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.4,
                fontSize: context.sp(
                  theme.textTheme.bodyMedium?.fontSize ?? 14,
                ),
              ),
            ),
            SizedBox(height: context.h(24)),
            FilledButton.icon(
              onPressed: () => viewModel.loadNotifications(),
              icon: Icon(Icons.refresh_rounded, size: context.sp(20)),
              label: Text(AppStrings.refresh),
              style: FilledButton.styleFrom(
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

  String _getFilterName(NotificationType type) {
    switch (type) {
      case NotificationType.all:
        return AppStrings.filterAll;
      case NotificationType.unread:
        return AppStrings.filterUnread;
      case NotificationType.visits:
        return AppStrings.filterVisits;
      case NotificationType.contracts:
        return AppStrings.filterOrders;
    }
  }

  Widget _buildNotificationsList(
    List<SellerNotificaionModel> notifications,
    NotificationsViewModel viewModel,
  ) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        context.w(20),
        0,
        context.w(20),
        context.h(20),
      ),
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        return _NotificationCard(
          notification: notifications[index],
          onTap: () {
            viewModel.markAsRead(notifications[index].id);
            _handleNotificationTap(notifications[index]);
          },
          onDismiss: () =>
              _handleDismissNotification(notifications[index].id, viewModel),
        );
      },
    );
  }

  Widget _buildNotificationIcon(SellerNotificaionModel notification) {
    Color iconColor;
    Color backgroundColor;
    IconData icon;

    switch (notification.type) {
      case NotificationType.visits:
        iconColor = AppColors.primaryGradient.colors.first;
        backgroundColor = AppColors.primaryGradient.colors.first.withOpacity(
          0.6,
        );
        icon = Icons.assignment_turned_in_rounded;
        break;
      case NotificationType.contracts:
        iconColor = AppColors.primaryGradient.colors.last;
        backgroundColor = AppColors.primaryGradient.colors.last.withOpacity(
          0.6,
        );
        icon = Icons.control_camera_outlined;
        break;
      case NotificationType.unread:
        iconColor = AppColors.error;
        backgroundColor = AppColors.error.withOpacity(0.6);
        icon = Icons.mark_email_unread_rounded;
        break;
      default:
        iconColor = AppColors.primaryGradient.colors.first;
        backgroundColor = AppColors.primaryGradient.colors.first.withOpacity(
          0.6,
        );
        icon = Icons.notifications_rounded;
    }

    return Container(
      width: context.w(44),
      height: context.h(44),
      decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
      child: Icon(icon, color: iconColor, size: context.sp(20)),
    );
  }

  void _handleNotificationTap(SellerNotificaionModel notification) {
    // Handle navigation based on notification type
    switch (notification.type) {
      case NotificationType.visits:
        // Navigate to visit requests screen
        break;
      case NotificationType.contracts:
        // Navigate to contracts screen
        break;
      default:
        // Show notification details
        _showNotificationDetails(notification);
    }
  }

  void _showNotificationDetails(SellerNotificaionModel notification) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: context.borderRadius(24)),
        backgroundColor: colorScheme.surface,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildNotificationIcon(notification),
                SizedBox(width: context.w(12)),
                Expanded(
                  child: Text(
                    notification.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                      fontSize: context.sp(
                        theme.textTheme.titleMedium?.fontSize ?? 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: context.h(16)),
            Text(
              notification.description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.4,
                fontSize: context.sp(
                  theme.textTheme.bodyMedium?.fontSize ?? 14,
                ),
              ),
            ),
            SizedBox(height: context.h(16)),
            Text(
              AppStrings.received.replaceAll('%s', notification.timeAgo),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
                fontSize: context.sp(theme.textTheme.bodySmall?.fontSize ?? 12),
              ),
            ),
            SizedBox(height: context.h(24)),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx),
                style: FilledButton.styleFrom(
                  padding: context.paddingSym(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: context.borderRadius(12),
                  ),
                ),
                child: Text(AppStrings.close),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleDismissNotification(
    String notificationId,
    NotificationsViewModel viewModel,
  ) async {
    final success = await viewModel.deleteNotification(notificationId);
    if (context.mounted) {
      final colorScheme = Theme.of(context).colorScheme;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? AppStrings.notificationDeleted
                : AppStrings.failedToDeleteNotification,
          ),
          backgroundColor: success ? colorScheme.tertiary : colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: context.borderRadius(12)),
        ),
      );
    }
  }

  void _showMoreOptions(
    BuildContext context,
    NotificationsViewModel viewModel,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: context.paddingSym(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  Icons.mark_email_read_rounded,
                  color: colorScheme.primary,
                  size: context.sp(24),
                ),
                title: Text(
                  AppStrings.markAllAsRead,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface,
                    fontSize: context.sp(
                      theme.textTheme.bodyLarge?.fontSize ?? 16,
                    ),
                  ),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  final success = await viewModel.markAllAsRead();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? AppStrings.allNotificationsMarkedAsRead
                              : AppStrings.failedToMarkAsRead,
                        ),
                        backgroundColor: success
                            ? colorScheme.tertiary
                            : colorScheme.error,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.delete_outline_rounded,
                  color: colorScheme.error,
                  size: context.sp(24),
                ),
                title: Text(
                  AppStrings.clearAllNotifications,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface,
                    fontSize: context.sp(
                      theme.textTheme.bodyLarge?.fontSize ?? 16,
                    ),
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  viewModel.clearAllNotifications();
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.refresh_rounded,
                  color: colorScheme.onSurfaceVariant,
                  size: context.sp(24),
                ),
                title: Text(
                  AppStrings.refresh,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface,
                    fontSize: context.sp(
                      theme.textTheme.bodyLarge?.fontSize ?? 16,
                    ),
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  viewModel.loadNotifications();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final SellerNotificaionModel notification;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _NotificationCard({
    required this.notification,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: EdgeInsets.only(bottom: context.h(12)),
        decoration: BoxDecoration(
          color: colorScheme.error.withOpacity(0.5),
          borderRadius: context.borderRadius(16),
        ),
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: context.w(20)),
        child: Icon(
          Icons.delete_rounded,
          color: colorScheme.error,
          size: context.sp(24),
        ),
      ),
      onDismissed: (direction) => onDismiss(),
      child: Container(
        margin: EdgeInsets.only(bottom: context.h(12)),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: context.borderRadius(16),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withOpacity(0.06),
              blurRadius: 12,
              offset: Offset(0, context.h(4)),
            ),
          ],
          border: Border.all(
            color: colorScheme.shadow.withOpacity(0.12),
            width: 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: context.borderRadius(16),
            onTap: onTap,
            child: Padding(
              padding: context.paddingAll(16),
              child: Row(
                children: [
                  _buildNotificationIcon(context, notification),
                  SizedBox(width: context.w(16)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                notification.title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: notification.isRead
                                      ? colorScheme.onSurfaceVariant
                                      : colorScheme.onSurface,
                                  fontSize: context.sp(
                                    theme.textTheme.titleSmall?.fontSize ?? 14,
                                  ),
                                ),
                              ),
                            ),
                            if (!notification.isRead)
                              Container(
                                width: context.w(8),
                                height: context.h(8),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary.withOpacity(0.6),
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: context.h(6)),
                        Text(
                          notification.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            height: 1.3,
                            fontSize: context.sp(
                              theme.textTheme.bodySmall?.fontSize ?? 12,
                            ),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: context.h(8)),
                        Text(
                          notification.timeAgo,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                            fontSize: context.sp(
                              theme.textTheme.labelSmall?.fontSize ?? 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationIcon(
    BuildContext context,
    SellerNotificaionModel notification,
  ) {
    Color iconColor;
    IconData icon;

    switch (notification.type) {
      case NotificationType.visits:
        iconColor = AppColors.extraLightGrey;
        icon = Icons.assignment_turned_in_rounded;
        break;
      case NotificationType.contracts:
        iconColor = AppColors.extraLightGrey;
        icon = Icons.control_camera_outlined;
        break;
      case NotificationType.unread:
        iconColor = AppColors.extraLightGrey;
        icon = Icons.mark_email_unread_rounded;
        break;
      default:
        iconColor = AppColors.extraLightGrey;
        icon = Icons.notifications_rounded;
    }

    return Container(
      width: context.w(44),
      height: context.h(44),
      decoration: BoxDecoration(
        color: AppColors.primaryGradient.colors.first,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: iconColor, size: context.sp(20)),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}
