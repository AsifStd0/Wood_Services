import 'package:flutter/material.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/views/Seller/data/views/seller_home/visit_requests_provider.dart';

/// Header Stats Section Widget
class HeaderStatsWidget extends StatelessWidget {
  final VisitRequestsProvider visitProvider;

  const HeaderStatsWidget({super.key, required this.visitProvider});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: context.paddingOnly(
        bottom: 20,
        top: 12,
        left: 16,
        right: 16,
      ),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(context.r(24)),
          bottomRight: Radius.circular(context.r(24)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatChip(
            label: AppStrings.total,
            value: visitProvider.totalRequests,
            icon: Icons.event_rounded,
            foregroundColor: AppColors.white,
          ),
          _StatChip(
            label: AppStrings.pending,
            value: visitProvider.pendingCount,
            icon: Icons.pending_rounded,
            foregroundColor: AppColors.white,
          ),
          _StatChip(
            label: AppStrings.accepted,
            value: visitProvider.acceptedCount,
            icon: Icons.check_circle_rounded,
            foregroundColor: AppColors.white,
          ),
          _StatChip(
            label: AppStrings.rejected,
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
          padding: context.paddingAll(10),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient.withOpacity(0.6),
            borderRadius: context.borderRadius(12),
            border: Border.all(
              color: AppColors.white.withOpacity(0.4),
              width: 1.5,
            ),
          ),
          child: Icon(icon, color: foregroundColor, size: context.sp(22)),
        ),
        SizedBox(height: context.h(8)),
        Text(
          value.toString(),
          style: theme.textTheme.titleMedium?.copyWith(
            color: foregroundColor,
            fontWeight: FontWeight.bold,
            fontSize: context.sp(18),
          ),
        ),
        SizedBox(height: context.h(2)),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.white.withOpacity(0.95),
            fontWeight: FontWeight.w500,
            fontSize: context.sp(11),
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
      {'label': AppStrings.filterAll, 'value': 'all', 'icon': Icons.list_rounded},
      {'label': AppStrings.pending, 'value': 'pending', 'icon': Icons.pending_rounded},
      {'label': AppStrings.accepted, 'value': 'accepted', 'icon': Icons.check_circle_rounded},
      {'label': AppStrings.rejected, 'value': 'rejected', 'icon': Icons.cancel_rounded},
      {'label': AppStrings.completed, 'value': 'completed', 'icon': Icons.done_all_rounded},
    ];

    return Container(
      height: context.h(56),
      padding: context.paddingSym(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.06),
            blurRadius: 4,
            offset: Offset(0, context.h(2)),
          ),
        ],
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: statuses.length,
        separatorBuilder: (_, __) => SizedBox(width: context.w(8)),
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
        borderRadius: context.borderRadius(12),
        child: Container(
          padding: context.paddingSym(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryGradient.colors.first
                : colorScheme.surfaceContainerHighest,
            borderRadius: context.borderRadius(12),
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
                size: context.sp(18),
                color: isSelected
                    ? colorScheme.onPrimary
                    : colorScheme.onSurfaceVariant,
              ),
              SizedBox(width: context.w(8)),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: isSelected
                      ? colorScheme.onPrimary
                      : colorScheme.onSurface,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: context.sp(14),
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

    return Container(
      margin: EdgeInsets.only(bottom: context.h(12)),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: context.borderRadius(16),
        border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.06),
            blurRadius: 10,
            offset: Offset(0, context.h(2)),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: context.borderRadius(16),
          onTap: () {},
          child: Padding(
            padding: context.paddingAll(16),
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
                            serviceId['title'] ?? AppStrings.customizeProduct,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface.withOpacity(0.8),
                              fontSize: context.sp(16),
                            ),
                          ),
                          Container(
                            padding: context.paddingSym(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: colorScheme.onSurface.withOpacity(0.12),
                              borderRadius: context.borderRadius(12),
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
                                  size: context.sp(12),
                                  color: colorScheme.onSurface.withOpacity(0.8),
                                ),
                                SizedBox(width: context.w(4)),
                                Text(
                                  status.toUpperCase(),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onSurface.withOpacity(0.8),
                                    fontWeight: FontWeight.w700,
                                    fontSize: context.sp(11),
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
                SizedBox(height: context.h(5)),
                Row(
                  children: [
                    Container(
                      width: context.w(48),
                      height: context.h(48),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: ClipRRect(
                        borderRadius: context.borderRadius(24),
                        child: Image.network(
                          featuredImage,
                          fit: BoxFit.cover,
                          width: context.w(48),
                          height: context.h(48),
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.person_rounded,
                              size: context.sp(24),
                              color: colorScheme.onSurfaceVariant,
                            );
                          },
                        ),
                      ),
                    ),
                    SizedBox(width: context.w(12)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            buyerId['name'] ?? AppStrings.unknownBuyer,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          if (buyerId['email'] != null) ...[
                            SizedBox(height: context.h(2)),
                            Row(
                              children: [
                                Icon(
                                  Icons.email_rounded,
                                  size: 12,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                SizedBox(width: context.w(4)),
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
                            SizedBox(height: context.h(2)),
                            Row(
                              children: [
                                Icon(
                                  Icons.phone_rounded,
                                  size: 12,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                SizedBox(width: context.w(4)),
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
                SizedBox(height: context.h(10)),
                Divider(color: colorScheme.outline.withOpacity(0.3), height: 1),
                SizedBox(height: context.h(10)),
                if (requestDetails['description'] != null) ...[
                  _InfoRow(
                    icon: Icons.description_rounded,
                    text: requestDetails['description'].toString(),
                  ),
                  SizedBox(height: context.h(10)),
                ],
                if (address['street'] != null || address['city'] != null) ...[
                  _InfoRow(
                    icon: Icons.location_on_rounded,
                    text: '${address['street'] ?? ''}, ${address['city'] ?? ''}'
                        .replaceAll(RegExp(r'^,\s*|,\s*$'), ''),
                  ),
                  SizedBox(height: context.h(10)),
                ],
                if (requestDetails['preferredDate'] != null) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      SizedBox(width: context.w(8)),
                      Text(
                        _formatDate(requestDetails['preferredDate']),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (requestDetails['preferredTime'] != null) ...[
                        SizedBox(width: context.w(16)),
                        Icon(
                          Icons.access_time_rounded,
                          size: 16,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        SizedBox(width: context.w(8)),
                        Text(
                          requestDetails['preferredTime'].toString(),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: context.h(10)),
                ],
                if (status == 'pending' && onAccept != null && onReject != null)
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: onAccept,
                          icon: Icon(Icons.check_rounded, size: context.sp(18)),
                          label: Text(AppStrings.accept),
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                AppColors.primaryGradient.colors.first,
                            foregroundColor: colorScheme.onPrimary,
                            padding: context.paddingSym(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: context.borderRadius(12),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: context.w(12)),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onReject,
                          icon: Icon(Icons.close_rounded, size: context.sp(18)),
                          label: Text(AppStrings.reject),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colorScheme.error,
                            side: BorderSide(color: colorScheme.error),
                            padding: context.paddingSym(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: context.borderRadius(12),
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
        Icon(icon, size: context.sp(16), color: colorScheme.onSurfaceVariant),
        SizedBox(width: context.w(8)),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
              fontSize: context.sp(13),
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
        padding: context.paddingAll(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: context.paddingAll(24),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: context.sp(56), color: colorScheme.onSurfaceVariant),
            ),
            SizedBox(height: context.h(24)),
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
                fontSize: context.sp(20),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: context.h(8)),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontSize: context.sp(14),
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
        padding: context.paddingAll(32),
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
              AppStrings.error,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
                fontSize: context.sp(20),
              ),
            ),
            SizedBox(height: context.h(8)),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontSize: context.sp(14),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: context.h(24)),
            FilledButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh_rounded, size: context.sp(20)),
              label: Text(AppStrings.retry),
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
}
