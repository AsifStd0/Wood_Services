import 'dart:async';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:wood_service/app/ap_endpoint.dart';
import 'package:wood_service/core/Storage/new_storage/local_storage_service_impl.dart';
import 'package:wood_service/views/Buyer/Model/buyer_order_model.dart';

abstract class BuyerOrderRepository {
  Future<List<BuyerOrder>> getOrders({String? status});
  // Future<BuyerOrder> getOrderDetails(String orderId);
  Future<Map<String, int>> getOrderSummary();
  Future<void> cancelOrder(String orderId);
  Future<void> markAsReceived(String orderId);
  Future<void> submitReview(
    String orderId, {
    required int rating,
    String? comment,
    List<Map<String, dynamic>>? itemReviews,
  });
}

class ApiBuyerOrderRepository implements BuyerOrderRepository {
  final Dio dio;
  final localStorageServiceImpl storageService;

  ApiBuyerOrderRepository({required this.dio, required this.storageService});

  @override
  Future<List<BuyerOrder>> getOrders({String? status}) async {
    log('00000 🔄 Fetching buyer orders with status: $status');

    try {
      final response = await dio.get(
        ApiEndpoints.buyerOrders,
        queryParameters: status != null ? {'status': status} : null,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        log('📥 Orders response: buyer ${data['success']}');

        // 🔥 ADD THIS DEBUG
        log('📊 Full response data:');
        log('   success: ${data['success']}');

        if (data['success'] == true) {
          // New API structure: data.data.orders[]
          final List<dynamic> orders =
              data['data']?['orders'] ?? data['orders'] ?? [];
          log('✅ Found ${orders.length} orders');
          return orders.map((order) => BuyerOrder.fromJson(order)).toList();
        } else {
          throw Exception(data['message'] ?? 'Failed to load orders');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      log('❌ Error fetching orders: $e');
      rethrow;
    }
  }

  @override
  Future<Map<String, int>> getOrderSummary() async {
    try {
      // Calculate summary from orders list
      final orders = await getOrders();

      int pending = 0,
          accepted = 0,
          declined = 0,
          completed = 0,
          cancelled = 0,
          rejected = 0;

      for (var order in orders) {
        switch (order.status) {
          case OrderStatusBuyer.pending:
            pending++;
            break;
          case OrderStatusBuyer.accepted:
            accepted++;
            break;
          case OrderStatusBuyer.declined:
            declined++;
            break;
          case OrderStatusBuyer.completed:
            completed++;
            break;
          case OrderStatusBuyer.cancelled:
            cancelled++;
            break;
          case OrderStatusBuyer.rejected:
            rejected++;
            break;
        }
      }

      return {
        'pending': pending,
        'accepted': accepted,
        'declined': declined,
        'completed': completed,
        'cancelled': cancelled,
        'rejected': rejected,
        'total': orders.length,
      };
    } catch (e) {
      log('❌ Error fetching order summary: $e');
      return {
        'pending': 0,
        'accepted': 0,
        'declined': 0,
        'completed': 0,
        'cancelled': 0,
        'rejected': 0,
        'total': 0,
      };
    }
  }

  @override
  Future<void> cancelOrder(String orderId) async {
    try {
      log('❌ Cancelling order: $orderId');

      final response = await dio.put(
        ApiEndpoints.buyerOrderCancel(orderId),
        data: {'status': 'cancelled'},
      );

      log('📥 Response Status: ${response.statusCode}');
      log('📥 Response Body: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true) {
          log('✅ Order cancelled successfully');
          return;
        } else {
          throw Exception(data['message'] ?? 'Failed to cancel order');
        }
      } else if (response.statusCode == 404) {
        throw Exception('Order not found');
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      log('❌ Dio error cancelling order: ${e.message}');
      final errorMsg =
          e.response?.data?['message']?.toString() ??
          e.message ??
          'Failed to cancel order';
      throw Exception(errorMsg);
    } catch (e) {
      log('❌ Error cancelling order: $e');
      rethrow;
    }
  }

  @override
  Future<void> markAsReceived(String orderId) async {
    try {
      final response = await dio.post(
        ApiEndpoints.buyerOrderReceived(orderId),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          log('✅ Order marked as received');
          return;
        } else {
          throw Exception(data['message'] ?? 'Failed to mark as received');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      log('❌ Dio error marking received: ${e.message}');
      final errorMsg =
          e.response?.data?['message']?.toString() ??
          e.message ??
          'Failed to mark as received';
      throw Exception(errorMsg);
    } catch (e) {
      log('❌ Error marking order as received: $e');
      rethrow;
    }
  }

  @override
  Future<void> submitReview(
    String orderId, {
    required int rating,
    String? comment,
    List<Map<String, dynamic>>? itemReviews,
  }) async {
    try {
      final body = {
        'rating': rating,
        if (comment != null) 'comment': comment,
        if (itemReviews != null) 'itemReviews': itemReviews,
      };

      final response = await dio.post(
        ApiEndpoints.buyerOrderReview(orderId),
        data: body,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          log('✅ Review submitted successfully');
          return;
        } else {
          throw Exception(data['message'] ?? 'Failed to submit review');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      log('❌ Dio error submitting review: ${e.message}');
      final errorMsg =
          e.response?.data?['message']?.toString() ??
          e.message ??
          'Failed to submit review';
      throw Exception(errorMsg);
    } catch (e) {
      log('❌ Error submitting review: $e');
      rethrow;
    }
  }
}
