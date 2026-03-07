import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:wood_service/app/config.dart';
import 'package:wood_service/app/locator.dart';
import 'package:wood_service/chats_global/Buyer/buyer_chat_model.dart';
import 'package:wood_service/core/Storage/new_storage/unified_local_storage_service_impl.dart';

class BuyerChatService {
  final Dio _dio = locator<Dio>();
  final UnifiedLocalStorageServiceImpl _storage =
      locator<UnifiedLocalStorageServiceImpl>();

  // Base URL
  static final String _baseUrl = Config.baseUrl + '/api';

  Future<String?> _getAuthToken() async {
    try {
      return _storage.getToken();
    } catch (e) {
      log('Error getting auth token: $e');
      return null;
    }
  }

  Future<Options> _getRequestOptions() async {
    final token = await _getAuthToken();

    return Options(
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
    );
  }

  // Get chat by order ID
  Future<ChatSession> getChatByOrder(String orderId) async {
    try {
      log('📤 Getting chat by order: $orderId');

      final options = await _getRequestOptions();
      final response = await _dio.get(
        '$_baseUrl/chats/order/$orderId',
        options: options,
      );

      if (response.data['success'] == true) {
        final chatData = response.data['data']?['chat'] ?? response.data;

        // Get current user info
        final currentUserInfo = await _getCurrentUserInfo();
        final currentUserId = currentUserInfo['userId']?.toString();

        // Parse chat room
        final chat = ChatRoom.fromJson(chatData, currentUserId: currentUserId);

        // Parse messages
        final List<ChatMessage> messages = [];
        final messagesData = chatData['messages'] as List? ?? [];

        for (var msg in messagesData) {
          final message = ChatMessage.fromJson(
            msg,
            chatId: chat.id,
            currentUserId: currentUserId,
          );
          messages.add(message);
        }

        log('✅ Successfully loaded chat with ${messages.length} messages');
        return ChatSession(chat: chat, messages: messages);
      }

      throw Exception('Failed to get chat: ${response.data['message']}');
    } on DioException catch (e) {
      log('❌ DioError getting chat by order: ${e.response?.statusCode}');
      if (e.response?.statusCode == 404) {
        throw Exception('Chat not found for order: $orderId');
      }
      throw Exception(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      log('❌ Error getting chat by order: $e');
      rethrow;
    }
  }

  // Send message directly
  Future<ChatMessage> sendMessageDirect({
    required String orderId,
    required String message,
    required String otherParticipantId,
    List<Map<String, dynamic>>? attachments,
  }) async {
    try {
      log('📤 Sending message directly to order: $orderId');

      final token = await _getAuthToken();
      if (token == null) throw Exception('Not authenticated');

      // Prepare message
      String finalMessage = message;
      if (message.isEmpty && attachments != null && attachments.isNotEmpty) {
        finalMessage = '📷 Image'; // Default for images
      }

      // Create FormData
      FormData formData = FormData.fromMap({'message': finalMessage});

      // Add attachments if any
      if (attachments != null && attachments.isNotEmpty) {
        for (var attachment in attachments) {
          final file = attachment['file'] as File;
          final name = attachment['name'] as String? ?? 'file';

          formData.files.add(
            MapEntry(
              'attachments',
              await MultipartFile.fromFile(file.path, filename: name),
            ),
          );
        }
      }

      final response = await _dio.post(
        '$_baseUrl/chats/order/$orderId/message',
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.data['success'] == true) {
        final chatData = response.data['data']?['chat'] ?? response.data;

        // Get current user info
        final currentUserInfo = await _getCurrentUserInfo();
        final currentUserId = currentUserInfo['userId']?.toString();

        // Extract the last message (newly sent)
        final messagesData = chatData['messages'] as List? ?? [];
        if (messagesData.isNotEmpty) {
          final lastMessage = messagesData.last;

          return ChatMessage.fromJson(
            lastMessage,
            chatId: chatData['_id']?.toString() ?? '',
            currentUserId: currentUserId,
          );
        }

        throw Exception('No message in response');
      }

      throw Exception('Failed to send message: ${response.data['message']}');
    } on DioException catch (e) {
      log('❌ DioError sending message: ${e.message}');
      if (e.response?.statusCode == 404) {
        throw Exception('Chat not found. Please try sending a message first.');
      }
      throw Exception(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      log('❌ Error sending message: $e');
      rethrow;
    }
  }

  // Main send message method
  Future<ChatMessage> sendMessage({
    required String orderId,
    required String message,
    required String otherParticipantId,
    List<Map<String, dynamic>>? attachments,
  }) async {
    try {
      // Try to send message directly - API will handle chat creation if needed
      return await sendMessageDirect(
        orderId: orderId,
        message: message,
        otherParticipantId: otherParticipantId,
        attachments: attachments,
      );
    } catch (e) {
      log('❌ Error in sendMessage: $e');
      rethrow;
    }
  }

  // Open chat - get or create
  Future<ChatSession> openChat({
    required String otherParticipantId,
    required String orderId,
  }) async {
    try {
      log('🚀 Opening chat for order: $orderId');

      // Try to get existing chat
      try {
        return await getChatByOrder(orderId);
      } on Exception catch (e) {
        if (e.toString().contains('Chat not found')) {
          log('⚠️ Chat not found, returning empty chat session');

          // Get current user info
          final userInfo = await _getCurrentUserInfo();
          final currentUserId = userInfo['userId']?.toString() ?? '';
          final currentUserType = userInfo['userType']?.toString() ?? 'Buyer';
          final isSeller = currentUserType.toLowerCase() == 'seller';

          // Create a temporary chat room
          final chatRoom = ChatRoom(
            id: 'temp_$orderId',
            order: OrderData(
              id: orderId,
              status: 'pending',
              orderDetails: null,
            ),
            buyer: ChatParticipant(
              userId: isSeller ? otherParticipantId : currentUserId,
              userType: 'Buyer',
              name: isSeller ? 'Buyer' : userInfo['userName'] ?? 'Buyer',
              profileImage: null,
            ),
            seller: ChatParticipant(
              userId: isSeller ? currentUserId : otherParticipantId,
              userType: 'Seller',
              name: isSeller ? userInfo['userName'] ?? 'Seller' : 'Seller',
              profileImage: null,
            ),
            messages: [],
            lastMessage: null,
            lastMessageAt: null,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            currentUserId: currentUserId,
          );

          return ChatSession(chat: chatRoom, messages: []);
        }
        rethrow;
      }
    } catch (e) {
      log('❌ Error opening chat: $e');
      rethrow;
    }
  }

  // Get all chats
  Future<List<ChatRoom>> getChats() async {
    try {
      log('📤 Getting all chats...');

      final options = await _getRequestOptions();
      final response = await _dio.get('$_baseUrl/chats', options: options);

      if (response.data['success'] == true) {
        // Get current user info
        final currentUserInfo = await _getCurrentUserInfo();
        final currentUserId = currentUserInfo['userId']?.toString();

        // Extract chats array
        List<dynamic> chatsData;

        if (response.data['data'] != null &&
            response.data['data']['chats'] != null) {
          chatsData = response.data['data']['chats'];
          log('📊 Found ${chatsData.length} chats in data.data.chats');
        } else if (response.data['chats'] != null) {
          chatsData = response.data['chats'];
          log('📊 Found ${chatsData.length} chats in data.chats');
        } else {
          log('⚠️ No chats data found in response');
          return [];
        }

        // Parse chats
        List<ChatRoom> chatRooms = [];
        for (int i = 0; i < chatsData.length; i++) {
          try {
            log('\n📄 Parsing chat ${i + 1}/${chatsData.length}');
            final chatRoom = ChatRoom.fromJson(
              chatsData[i],
              currentUserId: currentUserId,
            );
            chatRooms.add(chatRoom);
            log('✅ Successfully parsed chat: ${chatRoom.id}');
          } catch (e) {
            log('❌ Error parsing chat ${i + 1}: $e');
            // Continue with other chats
          }
        }

        log(
          '✅ Successfully loaded ${chatRooms.length}/${chatsData.length} chats',
        );
        return chatRooms;
      }

      return [];
    } on DioException catch (e) {
      log('❌ DioError getting chats: ${e.message}');
      throw Exception(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      log('❌ Error getting chats: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _getCurrentUserInfo() async {
    try {
      final userData = _storage.getUserData();
      return {
        'userId':
            userData?['_id']?.toString() ?? userData?['id']?.toString() ?? '',
        'userType': userData?['userType']?.toString() ?? 'Buyer',
        'userName':
            userData?['fullName']?.toString() ??
            userData?['businessName']?.toString() ??
            userData?['name']?.toString() ??
            'User',
      };
    } catch (e) {
      log('Error getting current user info: $e');
      return {'userId': '', 'userType': 'Buyer', 'userName': 'User'};
    }
  }
}

class ChatSession {
  final ChatRoom chat;
  final List<ChatMessage> messages;

  ChatSession({required this.chat, required this.messages});
}
