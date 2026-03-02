import 'package:flutter/material.dart';
import 'package:wood_service/Responsive/screen_utils.dart';
import 'package:wood_service/core/index.dart';
import 'package:wood_service/views/Seller/data/views/seller_home/visit_requests_provider.dart';

/// Header Stats Section Widget
class HeaderStatsWidget extends StatelessWidget {
  final VisitRequestsProvider visitProvider;

  const HeaderStatsWidget({super.key, required this.visitProvider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: ScreenUtils.paddingOnly(
        bottom: 20,
        top: 12,
        left: 16,
        right: 16,
      ),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient, // colorScheme.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(ScreenUtils.r(24)),
          bottomRight: Radius.circular(ScreenUtils.r(24)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatChip(
            label: 'Total',
            value: visitProvider.totalRequests,
            icon: Icons.event_rounded,
            foregroundColor: AppColors.white,
          ),
          _StatChip(
            label: 'Pending',
            value: visitProvider.pendingCount,
            icon: Icons.pending_rounded,
            foregroundColor: AppColors.white,
          ),
          _StatChip(
            label: 'Accepted',
            value: visitProvider.acceptedCount,
            icon: Icons.check_circle_rounded,
            foregroundColor: AppColors.white,
          ),
          _StatChip(
            label: 'Rejected',
            value: visitProvider.rejectedCount,
            icon: Icons.cancel_rounded,
            foregroundColor: AppColors.white,
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final dynamic value;
  final IconData icon;
  final Color foregroundColor;

  const _StatChip({
    required this.label,
    required this.value,
    required this.icon,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Container(
          padding: ScreenUtils.paddingAll(10),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient.withOpacity(0.6),
            // color: foregroundColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(ScreenUtils.r(12)),
            border: Border.all(
              color: AppColors.white.withOpacity(0.4),
              width: 1.5,
            ),
          ),
          child: Icon(icon, color: foregroundColor, size: 22),
        ),
        SizedBox(height: ScreenUtils.space(8)),
        Text(
          value.toString(),
          style: theme.textTheme.titleMedium?.copyWith(
            color: foregroundColor,
            fontWeight: FontWeight.bold,
            fontSize: ScreenUtils.sp(18),
          ),
        ),
        SizedBox(height: ScreenUtils.space(2)),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.white.withOpacity(0.95),
            fontWeight: FontWeight.w500,
            fontSize: ScreenUtils.sp(11),
          ),
        ),
      ],
    );
  }
}

/// Filter Tabs Widget
class FilterTabsWidget extends StatelessWidget {
  final String selectedStatus;
  final Function(String) onStatusChanged;
  final VisitRequestsProvider visitProvider;

  const FilterTabsWidget({
    super.key,
    required this.selectedStatus,
    required this.onStatusChanged,
    required this.visitProvider,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final statuses = [
      {'label': 'All', 'value': 'all', 'icon': Icons.list_rounded},
      {'label': 'Pending', 'value': 'pending', 'icon': Icons.pending_rounded},
      {
        'label': 'Accepted',
        'value': 'accepted',
        'icon': Icons.check_circle_rounded,
      },
      {'label': 'Rejected', 'value': 'rejected', 'icon': Icons.cancel_rounded},
      {
        'label': 'Completed',
        'value': 'completed',
        'icon': Icons.done_all_rounded,
      },
    ];

    return Container(
      height: 56,
      padding: ScreenUtils.paddingSym(h: 16, v: 8),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.06),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: statuses.length,
        separatorBuilder: (_, __) => SizedBox(width: ScreenUtils.space(8)),
        itemBuilder: (context, index) {
          final status = statuses[index];
          final statusValue = status['value'] as String;
          final isSelected = selectedStatus == statusValue;
          return _FilterChip(
            label: status['label'] as String,
            value: statusValue,
            icon: status['icon'] as IconData,
            isSelected: isSelected,
            onTap: () {
              onStatusChanged(statusValue);
              visitProvider.loadVisitRequests(
                status: statusValue == 'all' ? null : statusValue,
                refresh: true,
              );
            },
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.value,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ScreenUtils.r(12)),
        child: Container(
          padding: ScreenUtils.paddingSym(h: 16, v: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryGradient.colors.first
                : colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(ScreenUtils.r(12)),
            border: Border.all(
              color: isSelected
                  ? AppColors.primaryGradient.colors.first
                  : colorScheme.outline.withOpacity(0.3),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: ScreenUtils.sp(18),
                color: isSelected
                    ? colorScheme.onPrimary
                    : colorScheme.onSurfaceVariant,
              ),
              SizedBox(width: ScreenUtils.space(8)),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: isSelected
                      ? colorScheme.onPrimary
                      : colorScheme.onSurface,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: ScreenUtils.sp(14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Visit Request Card Widget
class VisitRequestCard extends StatelessWidget {
  final Map<String, dynamic> request;
  final VisitRequestsProvider visitProvider;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  const VisitRequestCard({
    super.key,
    required this.request,
    required this.visitProvider,
    this.onAccept,
    this.onReject,
  });

  Color _getStatusColor(BuildContext context, String status) {
    final colorScheme = Theme.of(context).colorScheme;
    switch (status.toLowerCase()) {
      case 'pending':
        return colorScheme.tertiary;
      case 'accepted':
        return colorScheme.tertiary;
      case 'rejected':
      case 'declined':
        return colorScheme.error;
      case 'completed':
        return colorScheme.primary;
      default:
        return colorScheme.onSurfaceVariant;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final requestDetails = request['requestDetails'] ?? {};
    final address = requestDetails['address'] ?? {};
    final buyerId = request['buyerId'] ?? {};
    final serviceId = request['serviceId'] ?? {};
    final featuredImage = serviceId['featuredImage']?.toString() ?? '';
    final status = request['status']?.toString().toLowerCase() ?? 'pending';
    final statusColor = _getStatusColor(context, status);

    return Container(
      margin: ScreenUtils.marginOnly(bottom: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(ScreenUtils.r(16)),
        border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(ScreenUtils.r(16)),
          onTap: () {},
          child: Padding(
            padding: ScreenUtils.paddingAll(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            serviceId['title'] ?? 'Customize Product',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              // color: AppColors.primaryGradient.colors.first,
                              color: colorScheme.onSurface.withOpacity(0.8),
                              // colorScheme.onSurface,
                              fontSize: ScreenUtils.sp(16),
                            ),
                          ),
                          // SizedBox(height: ScreenUtils.space(4)),
                          Container(
                            padding: ScreenUtils.paddingSym(h: 10, v: 4),
                            decoration: BoxDecoration(
                              color: colorScheme.onSurface.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(
                                ScreenUtils.r(12),
                              ),
                              border: Border.all(
                                color: colorScheme.onSurface.withOpacity(0.8),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _getStatusIcon(status),
                                  size: 12,
                                  color: colorScheme.onSurface.withOpacity(0.8),
                                ),
                                SizedBox(width: ScreenUtils.space(4)),
                                Text(
                                  status.toUpperCase(),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    // color: statusColor,
                                    color: colorScheme.onSurface.withOpacity(
                                      0.8,
                                    ),
                                    fontWeight: FontWeight.w700,
                                    fontSize: ScreenUtils.sp(11),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: ScreenUtils.space(5)),
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(ScreenUtils.r(24)),
                        child: Image.network(
                          featuredImage,
                          fit: BoxFit.cover,
                          width: 48,
                          height: 48,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.person_rounded,
                              size: 24,
                              color: colorScheme.onSurfaceVariant,
                            );
                          },
                        ),
                      ),
                    ),

                    SizedBox(width: ScreenUtils.space(12)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            buyerId['name'] ?? 'Unknown Buyer',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          if (buyerId['email'] != null) ...[
                            SizedBox(height: ScreenUtils.space(2)),
                            Row(
                              children: [
                                Icon(
                                  Icons.email_rounded,
                                  size: 12,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                SizedBox(width: ScreenUtils.space(4)),
                                Expanded(
                                  child: Text(
                                    buyerId['email'].toString(),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (buyerId['phone'] != null) ...[
                            SizedBox(height: ScreenUtils.space(2)),
                            Row(
                              children: [
                                Icon(
                                  Icons.phone_rounded,
                                  size: 12,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                SizedBox(width: ScreenUtils.space(4)),
                                Text(
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.start,
                                  // show only the country code and the phone number
                                  '${buyerId['phone'].toString().substring(0, 3)} ${buyerId['phone'].toString().substring(3)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: ScreenUtils.space(10)),
                Divider(color: colorScheme.outline.withOpacity(0.3), height: 1),
                SizedBox(height: ScreenUtils.space(10)),
                if (requestDetails['description'] != null) ...[
                  _InfoRow(
                    icon: Icons.description_rounded,
                    text: requestDetails['description'].toString(),
                  ),
                  SizedBox(height: ScreenUtils.space(10)),
                ],
                if (address['street'] != null || address['city'] != null) ...[
                  _InfoRow(
                    icon: Icons.location_on_rounded,
                    text: '${address['street'] ?? ''}, ${address['city'] ?? ''}'
                        .replaceAll(RegExp(r'^,\s*|,\s*$'), ''),
                  ),
                  SizedBox(height: ScreenUtils.space(10)),
                ],
                if (requestDetails['preferredDate'] != null) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      SizedBox(width: ScreenUtils.space(8)),
                      Text(
                        _formatDate(requestDetails['preferredDate']),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (requestDetails['preferredTime'] != null) ...[
                        SizedBox(width: ScreenUtils.space(16)),
                        Icon(
                          Icons.access_time_rounded,
                          size: 16,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        SizedBox(width: ScreenUtils.space(8)),
                        Text(
                          requestDetails['preferredTime'].toString(),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: ScreenUtils.space(10)),
                ],
                if (status == 'pending' && onAccept != null && onReject != null)
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: onAccept,
                          icon: const Icon(Icons.check_rounded, size: 18),
                          label: const Text('Accept'),
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                AppColors.primaryGradient.colors.first,
                            foregroundColor: colorScheme.onPrimary,
                            padding: ScreenUtils.paddingSym(v: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                ScreenUtils.r(12),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: ScreenUtils.space(12)),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onReject,
                          icon: const Icon(Icons.close_rounded, size: 18),
                          label: const Text('Reject'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colorScheme.error,
                            side: BorderSide(color: colorScheme.error),
                            padding: ScreenUtils.paddingSym(v: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                ScreenUtils.r(12),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.pending_rounded;
      case 'accepted':
        return Icons.check_circle_rounded;
      case 'rejected':
      case 'declined':
        return Icons.cancel_rounded;
      case 'completed':
        return Icons.done_all_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  String _formatDate(dynamic date) {
    try {
      if (date is String) {
        final parsed = DateTime.parse(date);
        return '${parsed.day}/${parsed.month}/${parsed.year}';
      }
      return date.toString();
    } catch (e) {
      return date.toString();
    }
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
        SizedBox(width: ScreenUtils.space(8)),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
              fontSize: ScreenUtils.sp(13),
            ),
          ),
        ),
      ],
    );
  }
}

/// Empty State Widget
class EmptyStateWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const EmptyStateWidget({
    super.key,
    this.title = 'No visit requests found',
    this.subtitle = 'Visit requests will appear here',
    this.icon = Icons.event_busy_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: ScreenUtils.paddingAll(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: ScreenUtils.paddingAll(24),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 56, color: colorScheme.onSurfaceVariant),
            ),
            SizedBox(height: ScreenUtils.space(24)),
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
                fontSize: ScreenUtils.sp(20),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: ScreenUtils.space(8)),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontSize: ScreenUtils.sp(14),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Error State Widget
class ErrorStateWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorStateWidget({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: ScreenUtils.paddingAll(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 56,
              color: colorScheme.error,
            ),
            SizedBox(height: ScreenUtils.space(16)),
            Text(
              'Error',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(height: ScreenUtils.space(8)),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: ScreenUtils.space(24)),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: const Text(AppStrings.retry),
              style: FilledButton.styleFrom(
                padding: ScreenUtils.paddingSym(h: 24, v: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(ScreenUtils.r(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
