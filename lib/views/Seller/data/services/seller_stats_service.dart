// seller_stats_service.dart
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:wood_service/app/locator.dart';
import 'package:wood_service/core/Storage/new_storage/unified_local_storage_service_impl.dart';
import 'package:wood_service/views/Seller/data/models/seller_stats_model.dart';

class SellerStatsService {
  final Dio _dio = locator<Dio>();
  final UnifiedLocalStorageServiceImpl _storage =
      locator<UnifiedLocalStorageServiceImpl>();
  // services/seller_stats_service.dart - FIXED VERSION
  Future<SellerStatsModel> getSellerStats() async {
    try {
      final token = _storage.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Seller not authenticated');
      }

      log('📊 Fetching seller stats...');

      final response = await _dio.get(
        '/seller/stats',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      log('📥 Stats Response Status: ${response.statusCode}');
      log('📥 Stats Response Data: ${response.data}');

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];

        // Handle different response structures
        if (data != null) {
          if (data is Map<String, dynamic>) {
            if (data.containsKey('stats')) {
              // Case 1: Direct 'stats' key in data
              return SellerStatsModel.fromJson({'stats': data['stats']});
            } else {
              // Case 2: Data itself is stats
              return SellerStatsModel.fromJson({'stats': data});
            }
          } else {
            throw Exception('Invalid response format');
          }
        } else {
          throw Exception('No data received from server');
        }
      } else {
        throw Exception(
          response.data['message']?.toString() ??
              'Failed to fetch stats: Status ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      log('❌ Stats API Dio error: ${e.message}');
      log('❌ Response: ${e.response?.data}');

      if (e.response != null) {
        final errorMsg =
            e.response?.data['message']?.toString() ??
            'Failed to get statistics';
        throw Exception(errorMsg);
      }
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      log('❌ Error getting stats: $e');
      rethrow;
    }
  }
}
