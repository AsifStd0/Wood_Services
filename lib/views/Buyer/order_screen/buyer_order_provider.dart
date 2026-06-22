import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:wood_service/chats_global/buyer_chating.dart';
import 'package:wood_service/views/Buyer/Model/buyer_order_model.dart';
import 'package:wood_service/views/Buyer/order_screen/buyer_order_repository.dart';

class BuyerOrderProvider with ChangeNotifier {
  final BuyerOrderRepository _repository;

  List<BuyerOrder> _orders = [];
  List<BuyerOrder> get orders => _orders;

  Map<String, int> _summary = {
    'pending': 0,
    'accepted': 0,
    'declined': 0,
    'completed': 0,
    'total': 0,
  };
  Map<String, int> get summary => _summary;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;
  bool get hasError => _errorMessage.isNotEmpty;

  OrderStatusBuyer? _currentFilter;
  OrderStatusBuyer? get currentFilter => _currentFilter;

  BuyerOrderProvider(this._repository);

  Future<void> loadOrders({OrderStatusBuyer? status}) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      log('🔄 Loading orders with filter: $status');

      String? statusParam;
      if (status != null) {
        statusParam = status.toString().split('.').last;
      }
      log('1111');
      _orders = await _repository.getOrders(status: statusParam);
      _currentFilter = status;

      // Load summary if not already loaded
      if (_summary['total'] == 0) {
        await loadOrderSummary();
      }

      log('✅ Loaded ${_orders.length} orders');
    } catch (e) {
      _errorMessage = 'Failed to load orders: $e';
      log('❌ Error loading orders: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadOrderSummary() async {
    try {
      _summary = await _repository.getOrderSummary();
      log('📊 Order summary loaded: $_summary');
    } catch (e) {
      log('❌ Error loading order summary: $e');
    }
  }

  /// Refresh orders for the current filter
  Future<void> refreshOrders() async {
    await loadOrders(status: _currentFilter);
    await loadOrderSummary();
  }

  Future<bool> cancelOrder(String orderId) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _repository.cancelOrder(orderId);

      // Remove the cancelled order from the current list
      // Use order.orderId instead of order.id
      _orders.removeWhere((order) => order.orderId == orderId);

      // Refresh the summary counts
      await loadOrderSummary();

      _isLoading = false;
      notifyListeners();

      log('✅ Order cancelled: $orderId');
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to cancel order: $e';
      notifyListeners();

      log('❌ Error cancelling order: $e');
      return false;
    }
  }

  Future<void> markAsReceived(String orderId) async {
    try {
      await _repository.markAsReceived(orderId);
      log('✅ Order marked as received: $orderId');
    } catch (e) {
      log('❌ Error marking order as received: $e');
      rethrow;
    }
  }
Future<void> submitReview(
  String orderId, {
  required int rating,
  String? comment,
}) async {
  try {
    log('📝 Submitting review for order: $orderId');
    
    // Find the order index
    final orderIndex = _orders.indexWhere((o) => o.orderId == orderId);
    if (orderIndex == -1) {
      log('❌ Order not found locally');
      throw Exception('Order not found');
    }
    
    final order = _orders[orderIndex];
    
    // Check if already reviewed
    if (order.reviewed == true) {
      log('⚠️ Order already reviewed locally');
      // Instead of throwing, show a user-friendly message
      throw Exception('You have already reviewed this order');
    }

    // Submit the review to API
    await _repository.submitReview(
      orderId,
      rating: rating,
      comment: comment,
    );
    
    // Update local order state after successful review
    _orders[orderIndex] = _orders[orderIndex].copyWith(
      reviewed: true,
      review: {
        'rating': rating,
        'comment': comment ?? '',
        'submittedAt': DateTime.now().toIso8601String(),
      },
    );
    
    // Notify listeners to update the UI
    notifyListeners();
    
    log('✅ Review submitted successfully for order: $orderId');
  } catch (e) {
    log('❌ Error submitting review: $e');
    // Rethrow so the UI can handle it
    rethrow;
  }
}

  // Add this method to filter orders by status
  List<BuyerOrder> getFilteredOrders(OrderStatusBuyer status) {
    return _orders.where((order) => order.status == status).toList();
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  void startChat(BuildContext context, BuyerOrder order) {
    log('🔍 Starting chat for order:');
    log('   Order ID: ${order.id}');
    log('   Order Display ID: ${order.orderId}');
    log('   Seller ID: ${order.items.first.sellerId}');
    log('   Seller Name: ${order.items.first.sellerName}');
    log('   Product ID: ${order.items.first.productId}');
    log('   Product Name: ${order.items.first.productName}');

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BuyerChatScreen(
          orderId: order.orderId,
          sellerId: order.items.first.sellerId,
          sellerName: order.items.first.sellerName,
        ),
      ),
    );
  }
}
