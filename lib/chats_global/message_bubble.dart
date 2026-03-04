import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/chats_global/Buyer/buyer_chat_model.dart';

class MessageBubble extends StatelessWidget {
  final BuyerChatModel message;
  final bool isSentByMe;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isSentByMe,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isSentByMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Container(
          margin: context.paddingSym(vertical: 4),
          padding: context.paddingAll(12),
          decoration: BoxDecoration(
            color: isSentByMe
                ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                : Theme.of(
                    context,
                  ).colorScheme.onSurfaceVariant.withOpacity(0.1),
            borderRadius: context.borderRadius(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Display attachments if any
              if (message.attachments.isNotEmpty) ...[
                ...message.attachments.map((attachment) {
                  return _buildAttachmentWidget(attachment, context);
                }),
                SizedBox(height: context.h(8)),
              ],
              if (message.message.isNotEmpty)
                Text(
                  message.message,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: context.sp(14),
                  ),
                ),
              SizedBox(height: context.h(4)),
              Text(
                _formatTime(message.createdAt),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: context.sp(10),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttachmentWidget(
    ChatAttachment attachment,
    BuildContext context,
  ) {
    if (attachment.type == 'image' ||
        attachment.url.endsWith('.jpg') ||
        attachment.url.endsWith('.jpeg') ||
        attachment.url.endsWith('.png')) {
      return GestureDetector(
        onTap: () {
          // Show image in full screen
          _showFullScreenImage(attachment.url, context);
        },
        child: Container(
          margin: context.marginOnly(bottom: 8),
          child: ClipRRect(
            borderRadius: context.borderRadius(8),
            child: CachedNetworkImage(
              imageUrl: attachment.url,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: double.infinity,
                height: 200,
                color: Colors.grey[200],
                child: Center(
                  child: CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                width: double.infinity,
                height: 200,
                color: Colors.grey[200],
                child: Icon(
                  Icons.broken_image,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      // Generic file attachment
      return Container(
        padding: context.paddingAll(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Theme.of(
              context,
            ).colorScheme.onSurfaceVariant.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              _getFileIcon(attachment.type),
              color: Theme.of(context).colorScheme.primary,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    attachment.name,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${(attachment.size / 1024).toStringAsFixed(1)} KB',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.download,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              onPressed: () {
                // Download file
                _downloadFile(attachment.url, attachment.name);
              },
            ),
          ],
        ),
      );
    }
  }

  IconData _getFileIcon(String type) {
    switch (type.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'document':
        return Icons.description;
      case 'video':
        return Icons.videocam;
      case 'audio':
        return Icons.audiotrack;
      default:
        return Icons.insert_drive_file;
    }
  }

  void _showFullScreenImage(String url, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
        insetPadding: EdgeInsets.zero,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            child: Center(
              child: CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.contain,
                placeholder: (context, url) => Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Theme.of(context).colorScheme.surfaceContainerLowest,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Icon(
                  Icons.broken_image,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _downloadFile(String url, String fileName) {
    // Implement file download logic
    // You can use dio or http to download the file
    print('Downloading file: $fileName from $url');
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
