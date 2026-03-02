import 'package:flutter/material.dart';
import 'package:wood_service/Responsive/responsive_extensions.dart';
import 'package:wood_service/Responsive/screen_utils.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/Seller_Ads_Own_Products/seller_own_ad_model.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/uploaded_product/Seller_Ads_Own_Products/seller_own_ad_provider.dart';

/// Product Ads Statistics Bar Widget
class ProductAdsStatisticsBar extends StatelessWidget {
  final SellerOwnAdProvider provider;

  const ProductAdsStatisticsBar({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final paddingV = ScreenUtils.space(20);
    final paddingH = ScreenUtils.space(16);
    final radius = ScreenUtils.r(20);

    return Container(
      padding: EdgeInsets.symmetric(vertical: paddingV, horizontal: paddingH),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(radius),
          bottomRight: Radius.circular(radius),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(
            label: 'Total',
            value: '${provider.totalAds}',
            color: colorScheme.primary,
            icon: Icons.campaign_rounded,
          ),
          _StatItem(
            label: 'Pending',
            value: '${provider.pendingAds}',
            color: colorScheme.tertiary,
            icon: Icons.pending_rounded,
          ),
          _StatItem(
            label: 'Live',
            value: '${provider.liveAds}',
            color: colorScheme.tertiary,
            icon: Icons.check_circle_rounded,
          ),
          _StatItem(
            label: 'Rejected',
            value: '${provider.rejectedAds}',
            color: colorScheme.error,
            icon: Icons.cancel_rounded,
          ),
        ],
      ),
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
          padding: EdgeInsets.all(ScreenUtils.space(12)),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
            ),
            borderRadius: BorderRadius.circular(ScreenUtils.r(16)),
            border: Border.all(color: color.withOpacity(0.2), width: 1),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        SizedBox(height: ScreenUtils.space(8)),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: colorScheme.onSurface,
            height: 1.2,
          ),
        ),
        SizedBox(height: ScreenUtils.space(2)),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurfaceVariant,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

/// Product Ads Filter Bar Widget
class ProductAdsFilterBar extends StatelessWidget {
  final SellerOwnAdProvider provider;

  const ProductAdsFilterBar({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 56,
      padding: EdgeInsets.symmetric(
        vertical: ScreenUtils.space(8),
        horizontal: ScreenUtils.space(16),
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.05),
            blurRadius: 4,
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
              isSelected: provider.statusFilter == null,
              onSelected: () {
                provider.setStatusFilter(null);
                provider.loadAds();
              },
            ),
            SizedBox(width: ScreenUtils.space(8)),
            ...ProductAdStatus.values.map((status) {
              return Padding(
                padding: EdgeInsets.only(right: ScreenUtils.space(8)),
                child: _FilterChip(
                  label: status.displayName,
                  isSelected: provider.statusFilter == status,
                  color: status.color,
                  icon: status.icon,
                  onSelected: () {
                    provider.setStatusFilter(status);
                    provider.loadAds(status: status);
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? color;
  final IconData? icon;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    this.color,
    this.icon,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final chipColor = color ?? colorScheme.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onSelected,
        borderRadius: BorderRadius.circular(ScreenUtils.r(12)),
        child: Container(
          constraints: BoxConstraints(minHeight: 40, maxHeight: 40),
          padding: EdgeInsets.symmetric(
            horizontal: ScreenUtils.space(14),
            vertical: ScreenUtils.space(8),
          ),
          decoration: BoxDecoration(
            color: isSelected ? chipColor : colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(ScreenUtils.r(12)),
            border: Border.all(
              color: isSelected
                  ? chipColor
                  : colorScheme.outline.withOpacity(0.3),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: isSelected
                      ? colorScheme.onPrimary
                      : colorScheme.onSurfaceVariant,
                ),
                SizedBox(width: ScreenUtils.space(6)),
              ],
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isSelected
                      ? colorScheme.onPrimary
                      : colorScheme.onSurface,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Product Ad Card Widget
class ProductAdCard extends StatelessWidget {
  final SellerOwnAdModel ad;

  const ProductAdCard({super.key, required this.ad});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final radius = ScreenUtils.r(16);
    final padding = ScreenUtils.space(16);

    return Container(
      margin: EdgeInsets.only(bottom: ScreenUtils.space(12)),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: colorScheme.outline.withOpacity(0.15)),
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
          borderRadius: BorderRadius.circular(radius),
          onTap: () => _showAdDetails(context, ad),
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(ScreenUtils.r(12)),
                        border: Border.all(
                          color: colorScheme.outline.withOpacity(0.2),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(ScreenUtils.r(12)),
                        child: ad.productImage.isNotEmpty
                            ? Image.network(
                                ad.productImage,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) {
                                  return Container(
                                    color: colorScheme.surfaceContainerLow,
                                    child: Icon(
                                      Icons.image_rounded,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  );
                                },
                              )
                            : Container(
                                color: colorScheme.surfaceContainerLow,
                                child: Icon(
                                  Icons.inventory_2_rounded,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                      ),
                    ),
                    SizedBox(width: ScreenUtils.space(12)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ad.productTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: ScreenUtils.space(6)),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: ScreenUtils.space(10),
                              vertical: ScreenUtils.space(4),
                            ),
                            decoration: BoxDecoration(
                              color: ad.status.color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(
                                ScreenUtils.r(12),
                              ),
                              border: Border.all(
                                color: ad.status.color,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  ad.status.icon,
                                  size: 12,
                                  color: ad.status.color,
                                ),
                                SizedBox(width: ScreenUtils.space(4)),
                                Text(
                                  ad.status.displayName,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: ad.status.color,
                                    fontWeight: FontWeight.w700,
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
                SizedBox(height: ScreenUtils.space(12)),
                Divider(color: colorScheme.outline.withOpacity(0.2), height: 1),
                SizedBox(height: ScreenUtils.space(12)),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    SizedBox(width: ScreenUtils.space(8)),
                    Expanded(
                      child: Text(
                        '${ad.formattedStartDate} - ${ad.formattedEndDate}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (ad.isActive && ad.daysRemaining > 0)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: ScreenUtils.space(8),
                          vertical: ScreenUtils.space(4),
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.tertiaryContainer.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(ScreenUtils.r(8)),
                        ),
                        child: Text(
                          '${ad.daysRemaining} days left',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.tertiary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                if (ad.impressions != null || ad.clicks != null) ...[
                  SizedBox(height: ScreenUtils.space(12)),
                  Row(
                    children: [
                      if (ad.impressions != null) ...[
                        _InfoChip(
                          icon: Icons.visibility_rounded,
                          text: '${ad.impressions} views',
                        ),
                        SizedBox(width: ScreenUtils.space(8)),
                      ],
                      if (ad.clicks != null)
                        _InfoChip(
                          icon: Icons.touch_app_rounded,
                          text: '${ad.clicks} clicks',
                        ),
                    ],
                  ),
                ],
                if (ad.isRejected && ad.rejectionReason != null) ...[
                  SizedBox(height: ScreenUtils.space(12)),
                  Container(
                    padding: EdgeInsets.all(ScreenUtils.space(12)),
                    decoration: BoxDecoration(
                      color: colorScheme.errorContainer.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(ScreenUtils.r(8)),
                      border: Border.all(
                        color: colorScheme.error.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: AppColors.white,
                        ),
                        SizedBox(width: ScreenUtils.space(8)),
                        Expanded(
                          child: Text(
                            'Rejected: ${ad.rejectionReason}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAdDetails(BuildContext context, SellerOwnAdModel ad) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProductAdDetailsSheet(ad: ad),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ScreenUtils.space(8),
        vertical: ScreenUtils.space(4),
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(ScreenUtils.r(8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colorScheme.onSurfaceVariant),
          SizedBox(width: ScreenUtils.space(4)),
          Text(
            text,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Product Ad Details Bottom Sheet
class ProductAdDetailsSheet extends StatelessWidget {
  final SellerOwnAdModel ad;

  const ProductAdDetailsSheet({super.key, required this.ad});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final radius = ScreenUtils.r(24);
    final padding = ScreenUtils.space(20);

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
          ),
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.only(top: ScreenUtils.space(12)),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outline.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(padding),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ad.productTitle,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          SizedBox(height: ScreenUtils.space(4)),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: ScreenUtils.space(12),
                              vertical: ScreenUtils.space(6),
                            ),
                            decoration: BoxDecoration(
                              color: ad.status.color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(
                                ScreenUtils.r(12),
                              ),
                              border: Border.all(color: ad.status.color),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  ad.status.icon,
                                  size: 14,
                                  color: ad.status.color,
                                ),
                                SizedBox(width: ScreenUtils.space(6)),
                                Text(
                                  ad.status.displayName,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: ad.status.color,
                                    fontWeight: FontWeight.w600,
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
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: EdgeInsets.symmetric(horizontal: padding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (ad.productImage.isNotEmpty)
                        Container(
                          width: double.infinity,
                          height: 200,
                          margin: EdgeInsets.only(bottom: padding),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              ScreenUtils.r(12),
                            ),
                            border: Border.all(
                              color: colorScheme.outline.withOpacity(0.2),
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              ScreenUtils.r(12),
                            ),
                            child: Image.network(
                              ad.productImage,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) {
                                return Container(
                                  color: colorScheme.surfaceContainerLow,
                                  child: Icon(
                                    Icons.image_rounded,
                                    size: 48,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      _SectionTitle('Ad Information'),
                      _DetailRow('Service ID', ad.serviceId),
                      _DetailRow('Created', ad.formattedDate),
                      if (ad.approvedAt != null)
                        _DetailRow(
                          'Approved',
                          '${ad.approvedAt!.day}/${ad.approvedAt!.month}/${ad.approvedAt!.year}',
                        ),
                      _DetailRow('Start Date', ad.formattedStartDate),
                      _DetailRow('End Date', ad.formattedEndDate),
                      if (ad.isActive && ad.daysRemaining > 0)
                        _DetailRow('Days Remaining', '${ad.daysRemaining}'),
                      SizedBox(height: ScreenUtils.space(24)),
                      _SectionTitle('Performance'),
                      if (ad.impressions != null)
                        _DetailRow('Impressions', '${ad.impressions}'),
                      if (ad.clicks != null)
                        _DetailRow('Clicks', '${ad.clicks}'),
                      if (ad.clicks != null && ad.impressions != null)
                        _DetailRow(
                          'CTR',
                          '${((ad.clicks! / ad.impressions!) * 100).toStringAsFixed(2)}%',
                        ),
                      SizedBox(height: ScreenUtils.space(24)),
                      if (ad.isRejected && ad.rejectionReason != null) ...[
                        Container(
                          padding: EdgeInsets.all(ScreenUtils.space(12)),
                          decoration: BoxDecoration(
                            color: colorScheme.errorContainer.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(
                              ScreenUtils.r(8),
                            ),
                            border: Border.all(
                              color: colorScheme.error.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 20,
                                color: colorScheme.error,
                              ),
                              SizedBox(width: ScreenUtils.space(12)),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Rejection Reason',
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: colorScheme.error,
                                          ),
                                    ),
                                    SizedBox(height: ScreenUtils.space(4)),
                                    Text(
                                      ad.rejectionReason!,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(color: colorScheme.error),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: ScreenUtils.space(24)),
                      ],
                    ],
                  ),
                ),
              ),
              Container(
                // AppColors.orange
                padding: EdgeInsets.all(padding),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            vertical: ScreenUtils.space(14),
                          ),
                          // backgroundColor: AppColors.brightOrange,
                          shape: RoundedRectangleBorder(
                            // side: BorderSide(color: AppColors.brightOrange),
                            borderRadius: BorderRadius.circular(
                              ScreenUtils.r(12),
                            ),
                          ),
                        ),
                        child: Text(
                          'Close',
                          style: TextStyle(
                            // color be like white
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 16.0.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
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
      padding: EdgeInsets.only(bottom: ScreenUtils.space(12)),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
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

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: ScreenUtils.space(6)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Empty State Widget
class ProductAdsEmptyState extends StatelessWidget {
  final ProductAdStatus? statusFilter;
  final VoidCallback? onViewAll;

  const ProductAdsEmptyState({
    super.key,
    required this.statusFilter,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final padding = ScreenUtils.space(32);

    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(ScreenUtils.space(24)),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.campaign_rounded,
                  size: 64,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: ScreenUtils.space(24)),
              Text(
                statusFilter == null
                    ? 'No ads found'
                    : 'No ${statusFilter!.displayName.toLowerCase()} ads',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: ScreenUtils.space(8)),
              Text(
                'Create ads for your products to reach more customers',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              if (onViewAll != null) ...[
                SizedBox(height: ScreenUtils.space(24)),
                TextButton(
                  onPressed: onViewAll,
                  child: Text(
                    'View all ads',
                    style: TextStyle(color: colorScheme.primary),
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

/// Error State Widget
class ProductAdsErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ProductAdsErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final padding = ScreenUtils.space(32);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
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
              icon: const Icon(Icons.refresh_rounded),
              label: const Text(AppStrings.retry),
              style: FilledButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: ScreenUtils.space(24),
                  vertical: ScreenUtils.space(12),
                ),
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
