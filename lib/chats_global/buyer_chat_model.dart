import 'dart:developer';

// ==================== API RESPONSE WRAPPERS ====================

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  ApiResponse({required this.success, required this.message, this.data});

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromJson,
  ) {
    return ApiResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? fromJson(json['data']) : null,
    );
  }
}

class ChatsListResponse {
  final List<ChatRoom> chats;

  ChatsListResponse({required this.chats});

  factory ChatsListResponse.fromJson(Map<String, dynamic> json) {
    final chatsList = json['chats'] as List? ?? [];
    return ChatsListResponse(
      chats: chatsList.map((item) => ChatRoom.fromJson(item)).toList(),
    );
  }
}

class SingleChatResponse {
  final ChatRoom chat;

  SingleChatResponse({required this.chat});

  factory SingleChatResponse.fromJson(Map<String, dynamic> json) {
    return SingleChatResponse(chat: ChatRoom.fromJson(json['chat'] ?? {}));
  }
}

// ==================== CHAT ROOM MODEL ====================

class ChatRoom {
  final String id;
  final OrderData order;
  final ChatParticipant buyer;
  final ChatParticipant seller;
  final List<ChatMessage> messages;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Current user ID for determining sent by me and other participant
  String? _currentUserId;

  ChatRoom({
    required this.id,
    required this.order,
    required this.buyer,
    required this.seller,
    required this.messages,
    this.lastMessage,
    this.lastMessageAt,
    required this.createdAt,
    required this.updatedAt,
    String? currentUserId,
  }) : _currentUserId = currentUserId;

  factory ChatRoom.fromJson(
    Map<String, dynamic> json, {
    String? currentUserId,
  }) {
    log('📦 Parsing ChatRoom from JSON');

    try {
      // Parse messages if they exist
      List<ChatMessage> messages = [];
      if (json['messages'] != null && json['messages'] is List) {
        messages = (json['messages'] as List)
            .map(
              (msg) => ChatMessage.fromJson(
                msg,
                chatId: json['_id']?.toString() ?? '',
                currentUserId: currentUserId,
              ),
            )
            .toList();
      }

      // Parse dates
      DateTime parseDate(String? dateStr) {
        if (dateStr == null) return DateTime.now();
        try {
          return DateTime.parse(dateStr);
        } catch (e) {
          return DateTime.now();
        }
      }

      return ChatRoom(
        id: json['_id']?.toString() ?? '',
        order: OrderData.fromJson(json['orderId'] ?? {}),
        buyer: ChatParticipant.fromJson(
          json['buyerId'] ?? {},
          userType: 'Buyer',
        ),
        seller: ChatParticipant.fromJson(
          json['sellerId'] ?? {},
          userType: 'Seller',
        ),
        messages: messages,
        lastMessage: json['lastMessage']?.toString(),
        lastMessageAt: json['lastMessageAt'] != null
            ? parseDate(json['lastMessageAt'].toString())
            : null,
        createdAt: parseDate(json['createdAt']?.toString()),
        updatedAt: parseDate(json['updatedAt']?.toString()),
        currentUserId: currentUserId,
      );
    } catch (e, stackTrace) {
      log('❌ Error in ChatRoom.fromJson: $e');
      log('❌ Stack trace: $stackTrace');
      log('❌ JSON: $json');
      rethrow;
    }
  }

  // Get the other participant based on current user
  ChatParticipant getOtherParticipant(String currentUserId) {
    if (buyer.userId == currentUserId) {
      return seller;
    } else {
      return buyer;
    }
  }

  // Check if current user is buyer
  bool isBuyer(String currentUserId) => buyer.userId == currentUserId;

  // Check if current user is seller
  bool isSeller(String currentUserId) => seller.userId == currentUserId;

  // Get other participant name
  String getOtherUserName(String currentUserId) {
    return getOtherParticipant(currentUserId).name;
  }

  // Get other participant profile image
  String? getOtherParticipantProfileImage(String currentUserId) {
    return getOtherParticipant(currentUserId).profileImage;
  }

  ChatRoom copyWith({
    String? id,
    OrderData? order,
    ChatParticipant? buyer,
    ChatParticipant? seller,
    List<ChatMessage>? messages,
    String? lastMessage,
    DateTime? lastMessageAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? currentUserId,
  }) {
    return ChatRoom(
      id: id ?? this.id,
      order: order ?? this.order,
      buyer: buyer ?? this.buyer,
      seller: seller ?? this.seller,
      messages: messages ?? this.messages,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      currentUserId: currentUserId ?? _currentUserId,
    );
  }
}

// ==================== ORDER DATA MODEL ====================

class OrderData {
  final String id;
  final String status;
  final OrderDetails? orderDetails;

  OrderData({required this.id, required this.status, this.orderDetails});

  factory OrderData.fromJson(Map<String, dynamic> json) {
    return OrderData(
      id: json['_id']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      orderDetails: json['orderDetails'] != null
          ? OrderDetails.fromJson(json['orderDetails'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'status': status,
      if (orderDetails != null) 'orderDetails': orderDetails!.toJson(),
    };
  }
}

class OrderDetails {
  final String? description;
  final String? location;
  final DateTime? preferredDate;
  final String? estimatedDuration;
  final String? specialRequirements;

  OrderDetails({
    this.description,
    this.location,
    this.preferredDate,
    this.estimatedDuration,
    this.specialRequirements,
  });

  factory OrderDetails.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(String? dateStr) {
      if (dateStr == null) return null;
      try {
        return DateTime.parse(dateStr);
      } catch (e) {
        return null;
      }
    }

    return OrderDetails(
      description: json['description']?.toString(),
      location: json['location']?.toString(),
      preferredDate: parseDate(json['preferredDate']?.toString()),
      estimatedDuration: json['estimatedDuration']?.toString(),
      specialRequirements: json['specialRequirements']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (description != null) 'description': description,
      if (location != null) 'location': location,
      if (preferredDate != null)
        'preferredDate': preferredDate!.toIso8601String(),
      if (estimatedDuration != null) 'estimatedDuration': estimatedDuration,
      if (specialRequirements != null)
        'specialRequirements': specialRequirements,
    };
  }
}

// ==================== CHAT PARTICIPANT MODEL ====================

class ChatParticipant {
  final String userId;
  final String userType; // 'Buyer' or 'Seller'
  final String name;
  final String? profileImage;
  final DateTime? lastSeen; // Optional, may not be in all responses

  ChatParticipant({
    required this.userId,
    required this.userType,
    required this.name,
    this.profileImage,
    this.lastSeen,
  });

  factory ChatParticipant.fromJson(
    Map<String, dynamic> json, {
    String? userType,
  }) {
    return ChatParticipant(
      userId: json['_id']?.toString() ?? '',
      userType: userType ?? (json['userType']?.toString() ?? 'Unknown'),
      name: json['name']?.toString() ?? 'Unknown',
      profileImage: json['profileImage']?.toString(),
      lastSeen: json['lastSeen'] != null
          ? DateTime.tryParse(json['lastSeen'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': userId,
      'name': name,
      if (profileImage != null) 'profileImage': profileImage,
      if (userType != null) 'userType': userType,
      if (lastSeen != null) 'lastSeen': lastSeen!.toIso8601String(),
    };
  }

  ChatParticipant copyWith({
    String? userId,
    String? userType,
    String? name,
    String? profileImage,
    DateTime? lastSeen,
  }) {
    return ChatParticipant(
      userId: userId ?? this.userId,
      userType: userType ?? this.userType,
      name: name ?? this.name,
      profileImage: profileImage ?? this.profileImage,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }
}

// ==================== CHAT MESSAGE MODEL ====================

class ChatMessage {
  final String id;
  final String chatId;
  final String senderId;
  final String senderName;
  final String? senderProfileImage;
  final String message;
  final List<ChatAttachment> attachments;
  final bool isRead;
  final bool isSentByMe;
  final DateTime createdAt;

  ChatMessage({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    this.senderProfileImage,
    required this.message,
    this.attachments = const [],
    this.isRead = false,
    required this.isSentByMe,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(
    Map<String, dynamic> json, {
    required String chatId,
    required String? currentUserId,
  }) {
    final senderId = json['senderId']?.toString() ?? '';
    final isSentByMe = senderId == currentUserId;

    // Parse attachments
    List<ChatAttachment> attachments = [];
    if (json['attachments'] != null) {
      if (json['attachments'] is List) {
        attachments = (json['attachments'] as List)
            .map((item) => ChatAttachment.fromJson(item))
            .where((a) => a.url.isNotEmpty)
            .toList();
      } else if (json['attachments'] is String) {
        // Handle case where attachments is a single URL string
        attachments = [ChatAttachment.fromJson(json['attachments'])];
      }
    }

    DateTime createdAt = DateTime.now();
    if (json['createdAt'] != null) {
      try {
        createdAt = DateTime.parse(json['createdAt'].toString());
      } catch (e) {
        log('Error parsing createdAt: $e');
      }
    }

    return ChatMessage(
      id: json['_id']?.toString() ?? '',
      chatId: chatId,
      senderId: senderId,
      senderName: json['senderName']?.toString() ?? 'Unknown',
      senderProfileImage: json['senderProfileImage']?.toString(),
      message: json['message']?.toString() ?? '',
      attachments: attachments,
      isRead: json['isRead'] ?? false,
      isSentByMe: isSentByMe,
      createdAt: createdAt,
    );
  }

  // For sending new messages
  Map<String, dynamic> toJsonForSend() {
    return {
      'message': message,
      if (attachments.isNotEmpty)
        'attachments': attachments.map((a) => a.toJson()).toList(),
    };
  }

  ChatMessage copyWith({
    String? id,
    String? chatId,
    String? senderId,
    String? senderName,
    String? senderProfileImage,
    String? message,
    List<ChatAttachment>? attachments,
    bool? isRead,
    bool? isSentByMe,
    DateTime? createdAt,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderProfileImage: senderProfileImage ?? this.senderProfileImage,
      message: message ?? this.message,
      attachments: attachments ?? this.attachments,
      isRead: isRead ?? this.isRead,
      isSentByMe: isSentByMe ?? this.isSentByMe,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

// ==================== ATTACHMENT MODEL ====================

class ChatAttachment {
  final String url;
  final String type; // 'image', 'video', 'document', 'file'
  final String name;
  final int size;

  ChatAttachment({
    required this.url,
    required this.type,
    required this.name,
    this.size = 0,
  });

  factory ChatAttachment.fromJson(dynamic json) {
    if (json is String) {
      // If attachment is just a URL string
      return ChatAttachment(
        url: json,
        type: _extractFileType(json),
        name: _extractFileName(json),
        size: 0,
      );
    } else if (json is Map<String, dynamic>) {
      return ChatAttachment(
        url: json['url']?.toString() ?? '',
        type:
            json['type']?.toString() ??
            json['fileType']?.toString() ??
            _extractFileType(json['url']?.toString() ?? ''),
        name:
            json['name']?.toString() ??
            json['fileName']?.toString() ??
            _extractFileName(json['url']?.toString() ?? ''),
        size: json['size'] as int? ?? 0,
      );
    } else {
      return ChatAttachment(url: '', type: '', name: '', size: 0);
    }
  }

  static String _extractFileType(String url) {
    if (url.isEmpty) return 'file';
    final extension = url.split('.').last.toLowerCase();
    if (['jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'].contains(extension)) {
      return 'image';
    } else if (['mp4', 'avi', 'mov', 'wmv', 'mkv'].contains(extension)) {
      return 'video';
    } else if ([
      'pdf',
      'doc',
      'docx',
      'txt',
      'xls',
      'xlsx',
    ].contains(extension)) {
      return 'document';
    }
    return 'file';
  }

  static String _extractFileName(String url) {
    if (url.isEmpty) return 'file';
    final segments = url.split('/');
    return segments.last;
  }

  Map<String, dynamic> toJson() {
    return {'url': url, 'type': type, 'name': name, 'size': size};
  }
}

// ==================== CHAT SESSION MODEL ====================

class ChatSession {
  final ChatRoom chat;
  final List<ChatMessage> messages;

  ChatSession({required this.chat, required this.messages});

  // Get messages sorted by date (oldest first for chat display)
  List<ChatMessage> get sortedMessages {
    List<ChatMessage> sorted = List.from(messages);
    sorted.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return sorted;
  }

  // Get messages sorted by date (newest first for preview)
  List<ChatMessage> get sortedMessagesNewestFirst {
    List<ChatMessage> sorted = List.from(messages);
    sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }
}
