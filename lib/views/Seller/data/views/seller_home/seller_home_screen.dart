import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/app/index.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/views/Seller/data/views/noification_seller/seller_notificaion_screen.dart';
import 'package:wood_service/views/Seller/data/views/seller_home/seller_widgets.dart';
import 'package:wood_service/views/Seller/data/views/seller_home/visit_requests_provider.dart';
import 'package:wood_service/widgets/custom_appbar.dart';
      
      class SellerHomeScreen extends StatefulWidget {
  const SellerHomeScreen({super.key});

  @override
  State<SellerHomeScreen> createState() => _SellerHomeScreenState();
}

class _SellerHomeScreenState extends State<SellerHomeScreen> {
  String _selectedStatus = 'all';
  late VisitRequestsProvider _visitProvider;

  @override
  void initState() {
    super.initState();
    _visitProvider = locator<VisitRequestsProvider>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_visitProvider.visitRequests.isEmpty && !_visitProvider.isLoading) {
        _visitProvider.loadVisitRequests();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: CustomAppBar(
        title: AppStrings.home,
        showBackButton: false,
        actions: [
          IconButton(
            icon: Icon(
              Icons.notifications_outlined,
              color: colorScheme.onSurface,
              size: context.sp(24),
            ),
            tooltip: AppStrings.notifications,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SellerNotificaionScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListenableProvider.value(
        value: _visitProvider,
        child: Consumer<VisitRequestsProvider>(
          builder: (context, visitProvider, child) {
          return Column(
            children: [
              // Header with Stats
                HeaderStatsWidget(visitProvider: visitProvider),

              // Filter Tabs
                FilterTabsWidget(
                  selectedStatus: _selectedStatus,
                  onStatusChanged: (status) {
                    setState(() {
                      _selectedStatus = status;
                    });
                  },
                  visitProvider: visitProvider,
                ),

                // Visit Requests List
                Expanded(child: _buildVisitList(visitProvider)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildVisitList(VisitRequestsProvider visitProvider) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (visitProvider.isLoading && visitProvider.visitRequests.isEmpty) {
      return Center(
        child: SizedBox(
          width: context.w(48),
          height: context.h(48),
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            // AppColors.brightOrange,
            color: colorScheme.primary,
          ),
        ),
      );
    }

    if (visitProvider.hasError) {
      return ErrorStateWidget(
        message: visitProvider.errorMessage ?? AppStrings.anErrorOccurred,
        onRetry: () => visitProvider.loadVisitRequests(
          status: _selectedStatus == 'all' ? null : _selectedStatus,
        ),
      );
    }

    final requests = _getFilteredRequests(visitProvider);

    if (requests.isEmpty) {
      return const EmptyStateWidget();
    }

    return RefreshIndicator(
      onRefresh: () => visitProvider.refresh(),
      color: colorScheme.primary,
      child: ListView.builder(
        padding: context.paddingAll(16),
        itemCount: requests.length,
        itemBuilder: (context, index) {
          final request = requests[index];
          return VisitRequestCard(
            request: request,
            visitProvider: visitProvider,
            onAccept: () =>
                _acceptRequest(request['_id']?.toString() ?? '', visitProvider),
            onReject: () =>
                _rejectRequest(request['_id']?.toString() ?? '', visitProvider),
          );
        },
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredRequests(
    VisitRequestsProvider visitProvider,
  ) {
    switch (_selectedStatus) {
      case 'pending':
        return visitProvider.pendingRequests;
      case 'accepted':
        return visitProvider.acceptedRequests;
      case 'rejected':
        return visitProvider.rejectedRequests;
      case 'completed':
        return visitProvider.completedRequests;
      default:
        return visitProvider.visitRequests;
    }
  }

  Future<void> _acceptRequest(
    String requestId,
    VisitRequestsProvider visitProvider,
  ) async {
    final estimatedCost = await _showEstimatedCostDialog(context);

    if (estimatedCost == null) {
      return;
    }

    final result = await visitProvider.acceptRequest(
      requestId: requestId,
      estimatedCost: estimatedCost,
    );

    if (result && mounted) {
      final cs = Theme.of(context).colorScheme;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.visitRequestAcceptedSuccessfully),
          backgroundColor: cs.tertiary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } else if (mounted) {
      final cs = Theme.of(context).colorScheme;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            visitProvider.errorMessage ?? AppStrings.failedToAcceptRequest,
          ),
          backgroundColor: cs.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  Future<void> _rejectRequest(
    String requestId,
    VisitRequestsProvider visitProvider,
  ) async {
    final result = await visitProvider.rejectRequest(requestId);

    if (result && mounted) {
      final cs = Theme.of(context).colorScheme;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.visitRequestRejected),
          backgroundColor: cs.tertiary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } else if (mounted) {
      final cs = Theme.of(context).colorScheme;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            visitProvider.errorMessage ?? AppStrings.failedToRejectRequest,
          ),
          backgroundColor: cs.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  Future<double?> _showEstimatedCostDialog(BuildContext context) async {
    final costController = TextEditingController();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: context.borderRadius(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.attach_money_rounded,
              color: colorScheme.primary,
              size: context.sp(24),
            ),
            SizedBox(width: context.w(12)),
            Text(
              AppStrings.enterEstimatedCost,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: costController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: AppStrings.estimatedCostUsd,
                prefixText: '\$ ',
                border: OutlineInputBorder(
                  borderRadius: context.borderRadius(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: context.borderRadius(12),
                  borderSide: BorderSide(color: colorScheme.primary, width: 2),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return AppStrings.pleaseEnterEstimatedCost;
                }
                final cost = double.tryParse(value);
                if (cost == null || cost <= 0) {
                  return AppStrings.pleaseEnterValidAmount;
                }
                return null;
              },
            ),
            SizedBox(height: context.h(12)),
            Container(
              padding: context.paddingAll(12),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withOpacity(0.5),
                borderRadius: context.borderRadius(8),
                border: Border.all(color: colorScheme.primary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: context.sp(16),
                    color: colorScheme.primary,
                  ),
                  SizedBox(width: context.w(8)),
                  Expanded(
                    child: Text(
                      AppStrings.estimatedCostRequiredAccepting,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, null),
            child: Text(
              AppStrings.cancel,
              style: TextStyle(color: colorScheme.primary),
            ),
          ),
          FilledButton(
            onPressed: () {
              final cost = double.tryParse(costController.text);
              if (cost != null && cost > 0) {
                Navigator.pop(ctx, cost);
              }
            },
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: context.borderRadius(12),
              ),
            ),
            child: Text(AppStrings.accept),
          ),
        ],
      ),
    );
  }
}
