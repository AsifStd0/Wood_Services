import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:wood_service/app/locator.dart';
import 'package:wood_service/chats_global/Buyer/buyer_chat_model.dart';
import 'package:wood_service/chats_global/Buyer/buyer_chat_service.dart';
import 'package:wood_service/core/Storage/new_storage/unified_local_storage_service_impl.dart';
import 'package:wood_service/core/constants/app_strings.dart';

class BuyerChatProvider extends ChangeNotifier {
  final BuyerChatService _chatService;
  final UnifiedLocalStorageServiceImpl _storage =
      locator<UnifiedLocalStorageServiceImpl>();

  List<ChatRoom> _chats = [];
  List<ChatMessage> _currentMessages = [];
  ChatRoom? _currentChat;
  bool _isLoading = false;
  bool _isSending = false;
  String? _error;

  // Current user info
  Map<String, dynamic>? _currentUser;
  String? _currentUserId;

  // Selected file for attachment (UI state)
  File? _selectedFile;
  String? _selectedFileName;
  bool _isUploading = false;

  // Getters
  List<ChatRoom> get chats => _chats;
  List<ChatMessage> get currentMessages => _currentMessages;
  ChatRoom? get currentChat => _currentChat;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  bool get isUploading => _isUploading;
  File? get selectedFile => _selectedFile;
  String? get selectedFileName => _selectedFileName;
  String? get error => _error;
  String? get currentUserId => _currentUserId;

  // Get other participant from current chat
  ChatParticipant? get otherParticipant {
    if (_currentChat == null || _currentUserId == null) return null;
    return _currentChat!.getOtherParticipant(_currentUserId!);
  }

  // Get other participant name
  String get otherParticipantName {
    return otherParticipant?.name ?? 'Unknown';
  }

  // Get other participant profile image
  String? get otherParticipantProfileImage {
    return otherParticipant?.profileImage;
  }

  /// Set selected file for attachment
  void setSelectedFile(File? file, [String? fileName]) {
    _selectedFile = file;
    _selectedFileName = fileName ?? file?.path.split('/').last;
    notifyListeners();
  }

  /// Clear selected file
  void clearSelectedFile() {
    _selectedFile = null;
    _selectedFileName = null;
    notifyListeners();
  }

  /// Set uploading state
  void setIsUploading(bool value) {
    _isUploading = value;
    notifyListeners();
  }

  /// Get file type from path
  String getFileType(String path) {
    final ext = path.split('.').last.toLowerCase();
    if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'].contains(ext)) {
      return 'image';
    } else if (['mp4', 'mov', 'avi', 'mkv'].contains(ext)) {
      return 'video';
    } else if (['pdf', 'doc', 'docx', 'txt'].contains(ext)) {
      return 'document';
    } else {
      return 'file';
    }
  }

  BuyerChatProvider({required BuyerChatService chatService})
    : _chatService = chatService;

  Future<void> initialize() async {
    try {
      await _loadCurrentUser();
      await loadChats();
    } catch (e) {
      _error = AppStrings.failedToInitialize.replaceAll('%s', e.toString());
      log('Error initializing chat: $e');
      notifyListeners();
    }
  }

  Future<void> _loadCurrentUser() async {
    try {
      final userData = _storage.getUserData();
      _currentUserId =
          userData?['_id']?.toString() ?? userData?['id']?.toString() ?? '';

      _currentUser = {
        'userId': _currentUserId,
        'userType': userData?['userType']?.toString() ?? 'Buyer',
        'userName':
            userData?['fullName']?.toString() ??
            userData?['businessName']?.toString() ??
            userData?['name']?.toString() ??
            'User',
      };
      log('Current user loaded: $_currentUserId');
    } catch (e) {
      log('Error loading current user: $e');
    }
  }

  Future<void> loadChats() async {
    _isLoading = true;
    notifyListeners();

    try {
      _chats = await _chatService.getChats();
      _chats.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      log('Loaded ${_chats.length} chats');
    } catch (e) {
      _error = AppStrings.failedToLoadChats.replaceAll('%s', e.toString());
      log('Error loading chats: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> openChat({
    required String otherParticipantId,
    required String orderId,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      log('🔄 Opening chat - Other: $otherParticipantId, Order: $orderId');

      final session = await _chatService.openChat(
        otherParticipantId: otherParticipantId,
        orderId: orderId,
      );

      _currentChat = session.chat;
      _currentMessages = session.messages;

      log(
        '✅ Opened chat ${_currentChat?.id} with ${_currentMessages.length} messages',
      );
    } catch (e) {
      _error = AppStrings.failedToOpenChat.replaceAll('%s', e.toString());
      log('❌ Error opening chat: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendMessage(
    String message, {
    String? orderId,
    String? otherParticipantId,
    List<Map<String, dynamic>>? attachments,
  }) async {
    if (message.trim().isEmpty &&
        (attachments == null || attachments.isEmpty)) {
      return;
    }

    // Use current chat's orderId or provided orderId
    final targetOrderId = _currentChat?.order.id ?? orderId;
    if (targetOrderId == null) {
      _error = 'No orderId available for sending message';
      notifyListeners();
      return;
    }

    // Get other participant ID from current chat or parameter
    final targetOtherId = _getOtherParticipantId() ?? otherParticipantId;
    if (targetOtherId == null || targetOtherId.isEmpty) {
      _error = 'No chat participant available for sending message';
      notifyListeners();
      return;
    }

    _isSending = true;
    notifyListeners();

    try {
      final sentMessage = await _chatService.sendMessage(
        orderId: targetOrderId,
        otherParticipantId: targetOtherId,
        message: message.trim(),
        attachments: attachments,
      );

      _currentMessages.add(sentMessage);

      // Update chat list
      _updateChatList(
        message.trim(),
        attachments != null && attachments.isNotEmpty,
      );

      log('✅ Message sent successfully');
    } catch (e) {
      _error = 'Failed to send message: $e';
      log('❌ Error sending message: $e');
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  /// Get the "other" participant ID (seller when we're buyer, buyer when we're seller)
  String? _getOtherParticipantId() {
    if (_currentChat == null || _currentUserId == null) return null;

    try {
      if (_currentChat!.buyer.userId == _currentUserId) {
        return _currentChat!.seller.userId;
      } else {
        return _currentChat!.buyer.userId;
      }
    } catch (e) {
      log('Error getting other participant ID: $e');
      return null;
    }
  }

  void _updateChatList(String lastMessage, bool hasAttachments) {
    if (_currentChat == null) return;

    final index = _chats.indexWhere((c) => c.id == _currentChat!.id);

    if (index != -1) {
      String displayText = lastMessage;
      if (lastMessage.isEmpty && hasAttachments) {
        displayText = '📷 Image'; // or '📎 Attachment' for files
      }

      // Create updated chat with new last message
      final updatedChat = _currentChat!.copyWith(
        lastMessage: displayText,
        lastMessageAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      _chats[index] = updatedChat;
      _chats.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }
  }

  Future<Map<String, dynamic>> getCurrentUserInfo() async {
    if (_currentUser != null) return _currentUser!;
    await _loadCurrentUser();
    return _currentUser ?? {};
  }

  Future<String?> getCurrentUserId() async {
    if (_currentUserId != null) return _currentUserId;
    await _loadCurrentUser();
    return _currentUserId;
  }

  Future<String?> getCurrentUserName() async {
    final user = await getCurrentUserInfo();
    return user['userName'];
  }

  void clearCurrentChat() {
    _currentChat = null;
    _currentMessages.clear();
    clearSelectedFile();
    notifyListeners();
  }

  /// Poll for new messages. If new message from other, return true.
  Future<bool> refreshMessagesAndNotify() async {
    final orderId = _currentChat?.order.id ?? '';
    if (_currentChat == null || orderId.isEmpty || _currentUserId == null) {
      return false;
    }

    try {
      final session = await _chatService.getChatByOrder(orderId);

      final newMessages = session.messages;
      if (newMessages.isEmpty) return false;

      final prevCount = _currentMessages.length;
      if (newMessages.length <= prevCount) return false;

      final newlyAdded = newMessages.sublist(prevCount);
      final fromOther = newlyAdded.any((m) => !m.isSentByMe);

      _currentMessages = newMessages;
      _currentChat = session.chat;

      notifyListeners();

      if (fromOther) {
        // ! for Notification sound i will enable it later
        // SoundService().playChatTone();
        return true;
      }

      return newlyAdded.isNotEmpty;
    } catch (e) {
      log('refreshMessagesAndNotify: $e');
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
