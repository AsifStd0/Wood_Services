import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/app/helper.dart';
import 'package:wood_service/chats_global/Buyer/buyer_chat_model.dart';
import 'package:wood_service/chats_global/Buyer/buyer_chat_provider.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';

class BuyerChatScreen extends StatefulWidget {
  final String? sellerId;
  final String? sellerName;
  final String? buyerId;
  final String? buyerName;
  final String? otherParticipantId;
  final String? otherParticipantName;
  final String orderId;

  const BuyerChatScreen({
    super.key,
    this.sellerId,
    this.sellerName,
    this.buyerId,
    this.buyerName,
    this.otherParticipantId,
    this.otherParticipantName,
    required this.orderId,
  });

  @override
  State<BuyerChatScreen> createState() => _BuyerChatScreenState();
}

class _BuyerChatScreenState extends State<BuyerChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _messageFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  late BuyerChatProvider _chatProvider;

  // For file picking
  final ImagePicker _imagePicker = ImagePicker();

  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    print(
      'BuyerChatScreen init - Seller: ${widget.sellerId}, Order: ${widget.orderId}',
    );
    _chatProvider = Provider.of<BuyerChatProvider>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeChat();
      _startPolling();
    });
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) _chatProvider.refreshMessagesAndNotify();
    });
  }

  Future<void> _initializeChat() async {
    try {
      final userInfo = await _chatProvider.getCurrentUserInfo();
      final currentUserId = userInfo['userId'] as String?;

      if (currentUserId == null) {
        throw Exception(AppStrings.buyerIdNotFound);
      }

      final orderId = widget.orderId ?? '';
      final otherId = widget.otherParticipantId;

      print(
        'Opening chat - User: $currentUserId, Other: $otherId, Order: $orderId, Role: $userRole',
      );

      await _chatProvider.openChat(
        otherParticipantId: otherId ?? '',
        orderId: orderId,
      );

      // Scroll to bottom AFTER messages load
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
      });
    } catch (e) {
      print('Error initializing chat: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.error}: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();

    // Don't send if no message and no file
    if (message.isEmpty && _chatProvider.selectedFile == null) return;

    print(
      'Sending message: $message, OrderId: ${widget.orderId}, SellerId: ${widget.sellerId}',
    );

    try {
      List<Map<String, dynamic>>? attachments;

      // Prepare attachments if file is selected
      if (_chatProvider.selectedFile != null) {
        attachments = [
          {
            'file': _chatProvider.selectedFile!,
            'name': _chatProvider.selectedFileName ?? 'attachment',
            'type': _chatProvider.getFileType(_chatProvider.selectedFile!.path),
          },
        ];
      }

      _chatProvider.setIsUploading(true);

      await _chatProvider.sendMessage(
        message,
        orderId: widget.orderId,
        otherParticipantId: widget.otherParticipantId,
        attachments: attachments,
      );

      _messageController.clear();

      // Clear selected file
      _chatProvider.clearSelectedFile();
      _chatProvider.setIsUploading(false);

      // Scroll to bottom to show new message
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
      });
    } catch (e) {
      print('Error sending message: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.failedToSendMessage}: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      _chatProvider.setIsUploading(false);
    }
  }

  // File picking methods
  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        _chatProvider.setSelectedFile(File(image.path), image.name);

        // Show preview or indicator that file is selected
        _showFileSelectedSnackbar();
      }
    } catch (e) {
      print('Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.failedToPickImage}: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  // Future<void> _pickDocument() async {
  //   try {
  //     FilePickerResult? result = await FilePicker.platform.pickFiles(
  //       type: FileType.custom,
  //       allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'xls', 'xlsx'],
  //     );

  //     if (result != null && result.files.single.path != null) {
  //       setState(() {
  //         _selectedFile = File(result.files.single.path!);
  //         _selectedFileName = result.files.single.name;
  //       });

  //       _showFileSelectedSnackbar();
  //     }
  //   } catch (e) {
  //     print('Error picking document: $e');
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('Failed to pick document: $e'),
  //           backgroundColor: Colors.red,
  //         ),
  //       );
  //     }
  //   }
  // }

  Future<void> _takePhoto() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image != null) {
        _chatProvider.setSelectedFile(
          File(image.path),
          'photo_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );

        _showFileSelectedSnackbar();
      }
    } catch (e) {
      print('Error taking photo: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.failedToTakePhoto}: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showFileSelectedSnackbar() {
    if (mounted && _chatProvider.selectedFileName != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.fileSelected.replaceAll(
              '%s',
              _chatProvider.selectedFileName!,
            ),
          ),
          duration: const Duration(seconds: 2),
          action: SnackBarAction(
            label: AppStrings.remove,
            onPressed: () => _chatProvider.clearSelectedFile(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BuyerChatProvider>(
      builder: (context, chatProvider, child) {
        final currentChat = chatProvider.currentChat;
        final currentUserId = chatProvider.currentUserId;

        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
          appBar: _buildAppBar(context, chatProvider),
          body: Column(
            children: [
              if (currentChat != null) _buildOrderInfo(currentChat),

              // Show selected file preview
              if (chatProvider.selectedFile != null)
                _buildFilePreview(chatProvider),

              Expanded(
                child: chatProvider.isLoading
                    ? Center(
                        child: CircularProgressIndicator(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      )
                    : _buildChatMessages(chatProvider, currentUserId),
              ),
              SizedBox(height: context.h(60)),
            ],
          ),
          bottomSheet: _buildMessageInput(context, chatProvider),
        );
      },
    );
  }

  Widget _buildFilePreview(BuyerChatProvider chatProvider) {
    final fileType = chatProvider.getFileType(chatProvider.selectedFile!.path);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: context.paddingSym(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        border: Border(
          bottom: BorderSide(color: colorScheme.outline.withOpacity(0.3)),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: context.w(40),
            height: context.h(40),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLowest,
              borderRadius: context.borderRadius(8),
            ),
            child: Icon(
              fileType == 'image'
                  ? Icons.image
                  : fileType == 'video'
                  ? Icons.videocam
                  : fileType == 'document'
                  ? Icons.description
                  : Icons.insert_drive_file,
              color: colorScheme.primary,
              size: context.sp(20),
            ),
          ),
          SizedBox(width: context.w(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chatProvider.selectedFileName ?? AppStrings.fileLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    overflow: TextOverflow.ellipsis,
                  ),
                  maxLines: 1,
                ),
                Text(
                  AppStrings.fileSizeKb.replaceAll(
                    '%s',
                    (chatProvider.selectedFile!.lengthSync() / 1024)
                        .toStringAsFixed(1),
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.close,
              size: context.sp(20),
              color: colorScheme.onSurface,
            ),
            onPressed: () => chatProvider.clearSelectedFile(),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInfo(ChatRoom chat) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: colorScheme.outline.withOpacity(0.3)),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.shopping_bag_rounded,
            color: colorScheme.primary,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Order #${chat.order.id.substring(0, 8)}...',
              style: theme.textTheme.bodyMedium?.copyWith(
                // color: colorScheme.onSurface,
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getStatusColor(chat.order.status),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              chat.order.status.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                // color: colorScheme.onSurface,
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.black
                    : AppColors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    final colorScheme = Theme.of(context).colorScheme;
    switch (status.toLowerCase()) {
      case 'completed':
      case 'pending':
      case 'cancelled':
        return colorScheme.primary;
      default:
        return colorScheme.onSurfaceVariant;
    }
  }

  Widget _buildChatMessages(
    BuyerChatProvider chatProvider,
    String? currentUserId,
  ) {
    final messages = chatProvider.currentMessages;

    if (messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No messages yet',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Send a message to start the conversation',
              style: TextStyle(color: Colors.grey[500], fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.all(16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages.reversed.elementAt(index);
        final isMe = message.isSentByMe;

        return _buildMessageBubble(message, isMe);
      },
    );
  }

  Widget _buildMessageBubble(ChatMessage message, bool isMe) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isMe)
            CircleAvatar(
              radius: 16,
              backgroundImage: message.senderProfileImage != null
                  ? NetworkImage(message.senderProfileImage!)
                  : null,
              child: message.senderProfileImage == null
                  ? Text(message.senderName[0].toUpperCase())
                  : null,
            ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isMe
                    ? colorScheme.primary
                    : colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(16).copyWith(
                  bottomLeft: isMe
                      ? const Radius.circular(16)
                      : const Radius.circular(4),
                  bottomRight: isMe
                      ? const Radius.circular(4)
                      : const Radius.circular(16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.attachments.isNotEmpty)
                    ...message.attachments.map(
                      (attachment) => _buildAttachment(attachment, isMe),
                    ),
                  if (message.message.isNotEmpty)
                    Text(
                      message.message,
                      style: TextStyle(
                        color: isMe
                            ? colorScheme.onPrimary
                            : colorScheme.onSurface,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatTime(message.createdAt),
                        style: TextStyle(
                          fontSize: 10,
                          color: isMe
                              ? colorScheme.onPrimary.withOpacity(0.7)
                              : colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                      if (isMe) ...[
                        const SizedBox(width: 4),
                        Icon(
                          message.isRead ? Icons.done_all : Icons.done,
                          size: 12,
                          color: message.isRead
                              ? Colors.blue
                              : colorScheme.onPrimary.withOpacity(0.7),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isMe) const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildMessageInput(
    BuildContext context,
    BuyerChatProvider chatProvider,
  ) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _messageController,
      builder: (context, value, _) {
        final hasContent =
            value.text.trim().isNotEmpty || chatProvider.selectedFile != null;
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        return Container(
          padding: context.paddingSym(horizontal: 16, vertical: 8),
          color: colorScheme.surfaceContainerLowest,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (chatProvider.isUploading) _buildUploadingIndicator(),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: context.paddingSym(horizontal: 12),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerLowest,
                        borderRadius: context.borderRadius(15),
                        border: Border.all(
                          color: colorScheme.outline.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _messageController,
                              focusNode: _messageFocusNode,
                              // i dont want textfield border
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                focusedErrorBorder: InputBorder.none,
                                hintText: AppStrings.typeMessage,
                                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                filled: true,
                                fillColor: colorScheme.surfaceContainerLowest,
                              ),
                              maxLines: null,
                              onFieldSubmitted: (_) => _sendMessage(),
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.attach_file,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            onPressed: _showAttachmentOptions,
                          ),
                          if (chatProvider.selectedFile != null)
                            Container(
                              margin: context.marginOnly(right: 4),
                              child: CircleAvatar(
                                radius: context.r(12),
                                backgroundColor: colorScheme.primary,
                                child: Icon(
                                  Icons.attachment,
                                  size: context.sp(14),
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: context.w(8)),
                  Container(
                    width: context.w(50),
                    height: context.h(50),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.darkGrey
                          : AppColors.brightOrange,
                    ),
                    child: chatProvider.isUploading
                        ? Padding(
                            padding: context.paddingAll(12),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(
                                Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          )
                        : IconButton(
                            icon: Icon(
                              Icons.send,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                            onPressed: hasContent && !chatProvider.isSending
                                ? _sendMessage
                                : null,
                          ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUploadingIndicator() {
    final theme = Theme.of(context);
    return Container(
      padding: context.paddingSym(vertical: 8),
      child: Row(
        children: [
          SizedBox(width: context.w(8)),
          CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation(theme.colorScheme.primary),
          ),
          SizedBox(width: context.w(12)),
          Text(
            AppStrings.uploading,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, BuyerChatProvider chatProvider) {
    final currentChat = chatProvider.currentChat;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Get other participant info
    final otherParticipant = chatProvider.otherParticipant;
    final otherParticipantName = chatProvider.otherParticipantName;
    final otherParticipantImage = chatProvider.otherParticipantProfileImage;

    return AppBar(
      backgroundColor: colorScheme.surfaceContainerLowest,
      elevation: 1,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: colorScheme.onSurface),
        onPressed: () {
          chatProvider.clearCurrentChat();
          Navigator.pop(context);
        },
      ),
      title: Row(
        children: [
          CircleAvatar(
            backgroundColor: colorScheme.primary,
            backgroundImage: otherParticipantImage != null
                ? NetworkImage(otherParticipantImage)
                : null,
            child: otherParticipantImage == null
                ? Text(
                    otherParticipantName.isNotEmpty
                        ? otherParticipantName[0].toUpperCase()
                        : '?',
                    style: TextStyle(color: colorScheme.onPrimary),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                otherParticipantName,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Online', // You might want to implement actual online status
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAttachmentOptions() {
    final theme = Theme.of(context);
    final chatProvider = Provider.of<BuyerChatProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.r(16)),
        ),
      ),
      builder: (context) => Container(
        padding: context.paddingAll(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.sendFile,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            SizedBox(height: context.h(20)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAttachmentOption(
                  icon: Icons.image,
                  label: AppStrings.gallery,
                  onTap: () {
                    Navigator.pop(context);
                    _pickImageFromGallery();
                  },
                ),
                // _buildAttachmentOption(
                //   icon: Icons.description,
                //   label: 'Document',
                //   onTap: () {
                //     Navigator.pop(context);
                //     _pickDocument();
                //   },
                // ),
                _buildAttachmentOption(
                  icon: Icons.camera_alt,
                  label: AppStrings.camera,
                  onTap: () {
                    Navigator.pop(context);
                    _takePhoto();
                  },
                ),
              ],
            ),
            SizedBox(height: context.h(20)),
            if (chatProvider.selectedFile != null)
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  chatProvider.clearSelectedFile();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: AppColors.white,
                ),
                child: Text(
                  AppStrings.clearSelectedFile,
                  style: TextStyle(color: theme.colorScheme.onPrimary),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: context.w(60),
            height: context.h(60),
            decoration: BoxDecoration(
              color: colorScheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: context.sp(30), color: colorScheme.primary),
          ),
          SizedBox(height: context.h(8)),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _messageController.dispose();
    _messageFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildAttachment(ChatAttachment attachment, bool isMe) {
    final theme = Theme.of(context);

    if (attachment.type == 'image') {
      return GestureDetector(
        onTap: () {
          // Navigate to full screen image viewer
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            image: DecorationImage(
              image: NetworkImage(attachment.url),
              fit: BoxFit.cover,
            ),
          ),
          height: 150,
          width: 200,
        ),
      );
    } else {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              Icons.insert_drive_file,
              color: isMe
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    attachment.name,
                    style: TextStyle(
                      fontSize: 12,
                      color: isMe
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    _formatFileSize(attachment.size),
                    style: TextStyle(
                      fontSize: 10,
                      color: isMe
                          ? theme.colorScheme.onPrimary.withOpacity(0.7)
                          : theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inDays > 0) {
      return '${time.day}/${time.month}';
    } else {
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
