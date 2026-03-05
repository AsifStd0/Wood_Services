import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/app/helper.dart';
import 'package:wood_service/chats_global/Buyer/buyer_chat_model.dart';
import 'package:wood_service/chats_global/Buyer/buyer_chat_provider.dart';
import 'package:wood_service/chats_global/message_bubble.dart'
    show MessageBubble;
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';

class BuyerChatScreen extends StatefulWidget {
  final String sellerId;
  final String sellerName;
  final String? buyerId;
  final String? buyerName;
  final String? productId;
  final String? productName;
  final String? orderId;

  const BuyerChatScreen({
    super.key,
    required this.sellerId,
    required this.sellerName,
    this.buyerId,
    this.buyerName,
    this.productId,
    this.productName,
    this.orderId,
  });

  /// Other participant ID (seller when buyer, buyer when seller)
  String get otherParticipantId =>
      userRole == 'seller' ? (buyerId ?? '') : sellerId;
  String get otherParticipantName =>
      userRole == 'seller' ? (buyerName ?? '') : sellerName;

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
  File? _selectedFile;
  String? _selectedFileName;
  bool _isUploading = false;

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
        otherParticipantId: otherId,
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
    if (message.isEmpty && _selectedFile == null) return;

    print(
      'Sending message: $message, OrderId: ${widget.orderId}, SellerId: ${widget.sellerId}',
    );

    try {
      List<Map<String, dynamic>>? attachments;

      // Prepare attachments if file is selected
      if (_selectedFile != null) {
        attachments = [
          {
            'file': _selectedFile!,
            'name': _selectedFileName ?? 'attachment',
            'type': _getFileType(_selectedFile!.path),
          },
        ];
      }

      setState(() {
        _isUploading = true;
      });

      await _chatProvider.sendMessage(
        message,
        orderId: widget.orderId,
        otherParticipantId: widget.otherParticipantId,
        attachments: attachments,
      );

      _messageController.clear();

      // Clear selected file
      setState(() {
        _selectedFile = null;
        _selectedFileName = null;
        _isUploading = false;
      });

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
      setState(() {
        _isUploading = false;
      });
    }
  }

  String _getFileType(String path) {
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

  // File picking methods
  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedFile = File(image.path);
          _selectedFileName = image.name;
        });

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
        setState(() {
          _selectedFile = File(image.path);
          _selectedFileName =
              'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
        });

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
    if (mounted && _selectedFileName != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.fileSelected.replaceAll('%s', _selectedFileName!),
          ),
          duration: const Duration(seconds: 2),
          action: SnackBarAction(
            label: AppStrings.remove,
            onPressed: () {
              setState(() {
                _selectedFile = null;
                _selectedFileName = null;
              });
            },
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

        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
          appBar: _buildAppBar(context, chatProvider),
          body: Column(
            children: [
              if (currentChat?.orderId != null) _buildOrderInfo(currentChat!),

              // Show selected file preview
              if (_selectedFile != null) _buildFilePreview(),

              Expanded(
                child: chatProvider.isLoading
                    ? Center(
                        child: CircularProgressIndicator(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      )
                    : _buildChatMessages(chatProvider),
              ),
            ],
          ),
          bottomSheet: _buildMessageInput(chatProvider),
        );
      },
    );
  }

  Widget _buildFilePreview() {
    final fileType = _getFileType(_selectedFile!.path);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: context.paddingSym(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withOpacity(0.3),
          ),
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
                  _selectedFileName ?? AppStrings.fileLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    overflow: TextOverflow.ellipsis,
                  ),
                  maxLines: 1,
                ),
                Text(
                  AppStrings.fileSizeKb.replaceAll(
                    '%s',
                    (_selectedFile!.lengthSync() / 1024).toStringAsFixed(1),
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
            onPressed: () {
              setState(() {
                _selectedFile = null;
                _selectedFileName = null;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInfo(ChatRoom chat) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: context.paddingAll(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withOpacity(0.3),
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.shopping_bag_rounded,
            color: colorScheme.primary,
            size: context.sp(20),
          ),
          SizedBox(width: context.w(8)),
          Expanded(
            child: Text(
              AppStrings.orderLabel.replaceAll(
                '%s',
                chat.orderId ?? AppStrings.unknown,
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (chat.orderDetails?['status'] != null)
            Container(
              padding: context.paddingSym(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(chat.orderDetails!['status']),
                borderRadius: context.borderRadius(12),
              ),
              child: Text(
                '${chat.orderDetails!['status']}'.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurface,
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

  Widget _buildChatMessages(BuyerChatProvider chatProvider) {
    final messages = chatProvider.currentMessages;

    if (messages.isEmpty) {
      final theme = Theme.of(context);
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: context.w(60),
              color: theme.colorScheme.onSurfaceVariant,
            ),
            SizedBox(height: context.h(16)),
            Text(
              AppStrings.noMessages,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: context.h(8)),
            Text(
              AppStrings.startConversation,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: context.paddingOnly(bottom: 80),
      child: ListView.builder(
        controller: _scrollController,
        padding: context.paddingAll(16),
        reverse: true,
        itemCount: messages.length,
        itemBuilder: (context, index) {
          final messageIndex = messages.length - 1 - index;
          final message = messages[messageIndex];

          return Padding(
            padding: context.paddingSym(vertical: 8),
            child: MessageBubble(
              message: message,
              isSentByMe: message.isSentByMe,
            ),
          );
        },
      ),
    );
  }

  Widget _buildMessageInput(BuyerChatProvider chatProvider) {
    final hasContent =
        _messageController.text.trim().isNotEmpty || _selectedFile != null;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: context.paddingSym(horizontal: 16, vertical: 8),
      color: colorScheme.surfaceContainerLowest,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isUploading) _buildUploadingIndicator(),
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
                          onChanged: (value) {
                            setState(() {});
                          },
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
                      if (_selectedFile != null)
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
                  color: hasContent
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                child: _isUploading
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
            valueColor: AlwaysStoppedAnimation(
              theme.colorScheme.primary,
            ),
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

    return AppBar(
      backgroundColor: colorScheme.surfaceContainerLowest,
      elevation: 1,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back,
          color: colorScheme.onSurface,
        ),
        onPressed: () {
          chatProvider.clearCurrentChat();
          Navigator.pop(context);
        },
      ),
      title: Row(
        children: [
          CircleAvatar(
            backgroundColor: colorScheme.primary,
            child: Text(
              (currentChat?.otherUserName ?? widget.otherParticipantName)
                      .isNotEmpty
                  ? (currentChat?.otherUserName ?? widget.otherParticipantName)[0]
                      .toUpperCase()
                  : 'S',
              style: TextStyle(color: colorScheme.onPrimary),
            ),
          ),
          SizedBox(width: context.w(12)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                currentChat?.otherUserName ?? widget.otherParticipantName,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                AppStrings.online,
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
            if (_selectedFile != null)
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    _selectedFile = null;
                    _selectedFileName = null;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: AppColors.white,
                ),
                child: Text(
                  AppStrings.clearSelectedFile,
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary,
                  ),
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
            child: Icon(
              icon,
              size: context.sp(30),
              color: colorScheme.primary,
            ),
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
}
