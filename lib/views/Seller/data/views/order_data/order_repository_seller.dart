import 'dart:async';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:wood_service/app/ap_endpoint.dart';
import 'package:wood_service/core/Storage/new_storage/local_storage_service_impl.dart';
import 'package:wood_service/views/Seller/data/models/order_model.dart';

abstract class SellerOrderRepository {
  Future<List<OrderModelSeller>> getOrders({String? status, String? type});
  Future<OrderModelSeller> updateOrderStatus(String orderId, String status);
  Future<OrderModelSeller> getOrderDetails(String orderId);
  Future<Map<String, dynamic>> getOrderStatistics();
  Future<OrderModelSeller> addOrderNote(String orderId, String message);
}

class ApiOrderRepositorySeller implements SellerOrderRepository {
  final Dio dio;
  final localStorageServiceImpl storageService;

  ApiOrderRepositorySeller({required this.dio, required this.storageService});

  @override
  Future<List<OrderModelSeller>> getOrders({
    String? status,
    String? type,
  }) async {
    log('🔄 ========== getOrders (Dio) START ==========');

    try {
      final response = await dio.get(
        ApiEndpoints.sellerOrders,
        queryParameters: {
          if (status != null) 'status': status,
          if (type != null) 'type': type,
          'page': '1',
          'limit': '50',
        },
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        log('🎯 Success flag: ${responseData['success']}');

        if (responseData['success'] == true) {
          final data = responseData['data'] ?? responseData;
          final List<dynamic> orders = data['orders'] ?? [];
          log('📊 Found ${orders.length} orders');

          if (orders.isEmpty) {
            return [];
          }

          List<OrderModelSeller> parsedOrders = [];
          for (var i = 0; i < orders.length; i++) {
            try {
              final parsedOrder = OrderModelSeller.fromJson(orders[i]);
              parsedOrders.add(parsedOrder);
            } catch (e) {
              log('     ❌ Error: $e');
            }
          }

          return parsedOrders;
        } else {
          throw Exception(responseData['message'] ?? 'Failed to load orders');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      log('❌ Dio Error: ${e.message}');
      throw Exception(
        e.response?.data?['message'] ?? 'Network error: ${e.message}',
      );
    } catch (e) {
      log('❌ UNEXPECTED ERROR: $e');
      rethrow;
    }
  }

  @override
  Future<OrderModelSeller> updateOrderStatus(
    String orderId,
    String status,
  ) async {
    log('🔄 ========== updateOrderStatus START ==========');
    log('📋 Parameters: orderId=$orderId, status=$status');

    try {
      // Check current status before update
      String currentStatus = 'unknown';
      try {
        final checkResponse = await dio.get(
          ApiEndpoints.sellerOrderById(orderId),
        );

        if (checkResponse.statusCode == 200) {
          final checkData = checkResponse.data;
          if (checkData['success'] == true) {
            final orderData = checkData['data']?['order'] ?? checkData['order'];
            currentStatus =
                orderData['status']?.toString().toLowerCase() ?? 'unknown';

            if (currentStatus != 'pending' &&
                status.toLowerCase() == 'accepted') {
              throw Exception(
                'Order is already $currentStatus. Cannot accept.',
              );
            }

            if (currentStatus != 'pending' &&
                status.toLowerCase() == 'rejected') {
              throw Exception(
                'Order is already $currentStatus. Cannot reject.',
              );
            }

            if (currentStatus == 'cancelled') {
              throw Exception(
                'Order has been cancelled by buyer. Cannot update.',
              );
            }

            if (currentStatus == 'completed') {
              throw Exception('Order is already completed. Cannot update.');
            }
          }
        }
      } catch (e) {
        log('❌ Order check failed: $e');
        rethrow;
      }

      // Map status to endpoint using ApiEndpoints
      final endpointMap = {
        'accepted': ApiEndpoints.sellerOrderAccept(orderId),
        'rejected': ApiEndpoints.sellerOrderReject(orderId),
        'in-progress': ApiEndpoints.sellerOrderStart(orderId),
        'inprogress': ApiEndpoints.sellerOrderStart(orderId),
        'processing': ApiEndpoints.sellerOrderStart(orderId),
        'started': ApiEndpoints.sellerOrderStart(orderId),
        'completed': ApiEndpoints.sellerOrderComplete(orderId),
        'delivered': ApiEndpoints.sellerOrderComplete(orderId),
      };

      final endpoint = endpointMap[status.toLowerCase()];

      if (endpoint == null) {
        throw Exception('Invalid status: $status');
      }

      final response = await dio.put(
        endpoint,
        data: {},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data['success'] == true) {
          final orderData = data['data']?['order'] ?? data['order'];
          if (orderData != null) {
            return OrderModelSeller.fromJson(orderData);
          } else {
            return await getOrderDetails(orderId);
          }
        } else {
          throw Exception(data['message'] ?? 'Failed to update status');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      log('❌ Dio Error: ${e.message}');
      throw Exception(
        e.response?.data?['message'] ?? 'Failed to update status',
      );
    } catch (e) {
      log('❌ Error: $e');
      rethrow;
    }
  }

  @override
  Future<OrderModelSeller> addOrderNote(String orderId, String message) async {
    try {
      final response = await dio.put(
        ApiEndpoints.sellerOrderNotes(orderId),
        data: {'message': message},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data['success'] == true) {
          final orderData = data['data']?['order'] ?? data['order'];
          if (orderData != null) {
            return OrderModelSeller.fromJson(orderData);
          } else {
            return await getOrderDetails(orderId);
          }
        } else {
          throw Exception(data['message'] ?? 'Failed to add note');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      log('❌ Dio Error: ${e.message}');
      throw Exception(e.response?.data?['message'] ?? 'Failed to add note');
    } catch (e) {
      log('Error adding note: $e');
      rethrow;
    }
  }

  @override
  Future<OrderModelSeller> getOrderDetails(String orderId) async {
    log('🔄 ========== getOrderDetails START ==========');

    try {
      final response = await dio.get(
        ApiEndpoints.sellerOrderById(orderId),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return OrderModelSeller.fromJson(data['order']);
        } else {
          throw Exception(data['message'] ?? 'Failed to fetch order details');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      log('❌ Dio Error: ${e.message}');
      throw Exception(
        e.response?.data?['message'] ?? 'Failed to get details',
      );
    } catch (e) {
      log('❌ Error: $e');
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> getOrderStatistics() async {
    try {
      final response = await dio.get(
        ApiEndpoints.sellerOrders,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return data['statistics'] ?? _defaultStatistics();
        }
      }
      return _defaultStatistics();
    } catch (e) {
      log('❌ Error getting statistics: $e');
      return _defaultStatistics();
    }
  }

  Map<String, dynamic> _defaultStatistics() {
    return {
      'totalOrders': 0,
      'pendingOrders': 0,
      'acceptedOrders': 0,
      'completedOrders': 0,
    };
  }
}
