import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/app/helper.dart';
import 'package:wood_service/chats_global/Buyer/buyer_chat_model.dart';
import 'package:wood_service/chats_global/Buyer/buyer_chat_provider.dart';
import 'package:wood_service/chats_global/Buyer/buyer_chating.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';

class BuyerOuterMessagesScreen extends StatefulWidget {
  const BuyerOuterMessagesScreen({super.key});

  @override
  State<BuyerOuterMessagesScreen> createState() =>
      _BuyerOuterMessagesScreenState();
}

class _BuyerOuterMessagesScreenState extends State<BuyerOuterMessagesScreen> {
  @override
  void initState() {
    super.initState();
    log('🎯 MessagesScreen initState - Buyer Chat List');

    // Trigger initial load after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chatProvider = context.read<BuyerChatProvider>();
      if (chatProvider.chats.isEmpty) {
        chatProvider.loadChats();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.messages,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: context.sp(18),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              Icons.refresh,
              size: context.sp(24),
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: () {
              final chatProvider = context.read<BuyerChatProvider>();
              chatProvider.loadChats();
            },
          ),
        ],
      ),
      body: Consumer<BuyerChatProvider>(
        builder: (context, chatProvider, child) {
          log(
            '🔄 Consumer rebuilt, chats count: ${chatProvider.chats.length}, isLoading: ${chatProvider.isLoading}',
          );

          // Show loading only when truly loading and empty
          if (chatProvider.isLoading && chatProvider.chats.isEmpty) {
            return Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
            );
          }

          if (chatProvider.error != null && chatProvider.chats.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error,
                    size: context.w(60),
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.primary
                        : AppColors.yellowButton,
                  ),
                  SizedBox(height: context.h(16)),
                  Text(
                    '${AppStrings.error}: ${chatProvider.error}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: context.sp(14),
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  SizedBox(height: context.h(16)),
                  ElevatedButton(
                    onPressed: () => chatProvider.loadChats(),
                    child: Text(
                      AppStrings.retry,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          // Show empty state or chat list
          return RefreshIndicator(
            onRefresh: () async {
              await chatProvider.loadChats();
            },
            child: chatProvider.chats.isEmpty
                ? _buildEmptyState()
                : _buildChatList(chatProvider),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Builder(
      builder: (context) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.chat_bubble_outline,
                size: context.w(100),
                color: colorScheme.onSurface.withOpacity(0.4),
              ),
              SizedBox(height: context.h(16)),
              Text(
                AppStrings.noConversationsYet,
                style: TextStyle(
                  fontSize: context.sp(16),
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              SizedBox(height: context.h(8)),
              Padding(
                padding: context.paddingSym(horizontal: 40),
                child: Text(
                  AppStrings.conversationsHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: context.sp(12),
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChatList(BuyerChatProvider chatProvider) {
    final chats = chatProvider.chats;
    final isSeller = userRole == 'seller';

    return ListView.builder(
      padding: context.paddingSym(vertical: 8),
      itemCount: chats.length,
      itemBuilder: (context, index) {
        final chat = chats[index];

        // Find the OTHER participant: buyer sees seller, seller sees buyer
        // In your widget where you display the chat
        ChatParticipant? otherParticipant;
        try {
          log('🔄 otherParticipant name: ${chat.otherUserName}');
          log(
            '🔄 otherParticipant profile image: ${chat.otherParticipantProfileImage}',
          );

          // Now you can directly use chat.otherParticipant which already has all the data
          otherParticipant = chat.otherParticipant;

          // Or if you need to create a new ChatParticipant for some reason:
          if (chat.otherParticipant == null) {
            otherParticipant = ChatParticipant(
              userId:
                  chat.otherUserName, // This is wrong - should use ID, not name
              userType: chat.isCurrentUserSeller ? 'Buyer' : 'Seller',
              name: chat.otherUserName,
              profileImage: chat.otherParticipantProfileImage,
              lastSeen: DateTime.now(),
            );
          }
        } catch (e) {
          log('🔄 Error: $e');
        }

        if (otherParticipant == null) {
          return const SizedBox();
        }

        return Card(
          margin: context.paddingSym(vertical: 4, horizontal: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.primary
                  : AppColors.yellowButton,
              backgroundImage:
                  otherParticipant.profileImage != null &&
                      otherParticipant.profileImage!.isNotEmpty
                  ? NetworkImage(otherParticipant.profileImage!)
                  : null,
              child:
                  otherParticipant.profileImage == null ||
                      otherParticipant.profileImage!.isEmpty
                  ? Text(
                      otherParticipant.name.isNotEmpty
                          ? otherParticipant.name[0].toUpperCase()
                          : (isSeller ? 'B' : 'S'),
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.white
                            : AppColors.black,
                        fontSize: context.sp(16),
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            title: Text(
              otherParticipant.name,
              style: TextStyle(
                fontSize: context.sp(16),
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            subtitle: Text(
              chat.lastMessageText ?? AppStrings.startConversation,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: chat.lastMessageText != null
                    ? Theme.of(context).colorScheme.onSurfaceVariant
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatTime(chat.updatedAt),
                  style: TextStyle(
                    fontSize: context.sp(12),
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                if (chat.orderDetails?['status'] != null) ...[
                  SizedBox(height: context.h(4)),
                  Container(
                    padding: context.paddingSym(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getStatusColor(chat.orderDetails!['status']),
                      borderRadius: context.borderRadius(10),
                    ),
                    child: Text(
                      '${chat.orderDetails!['status']}'.toUpperCase(),
                      style: TextStyle(
                        fontSize: context.sp(10),
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.white
                            : AppColors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BuyerChatScreen(
                    sellerId: isSeller ? otherParticipant!.userId : '',
                    sellerName: otherParticipant?.name ?? '',
                    buyerId: isSeller ? otherParticipant!.userId : null,
                    buyerName: isSeller ? otherParticipant!.name : null,
                    orderId: chat.orderId,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Theme.of(context).brightness == Brightness.dark
            ? AppColors.primary
            : AppColors.yellowButton;
      case 'pending':
        return Theme.of(context).brightness == Brightness.dark
            ? AppColors.primary
            : AppColors.yellowButton;
      case 'cancelled':
        return Theme.of(context).brightness == Brightness.dark
            ? AppColors.primary
            : AppColors.yellowButton;
      case 'accepted':
        return Theme.of(context).brightness == Brightness.dark
            ? AppColors.primary
            : AppColors.yellowButton;
      default:
        return Theme.of(context).colorScheme.onSurfaceVariant;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(Duration(days: 1));
    final chatDate = DateTime(time.year, time.month, time.day);

    if (chatDate == today) {
      return AppStrings.today;
    } else if (chatDate == yesterday) {
      return AppStrings.yesterday;
    } else if (now.difference(time).inDays < 7) {
      final weekdays = [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ];
      return weekdays[chatDate.weekday - 1];
    } else {
      return '${time.day}/${time.month}/${time.year % 100}';
    }
  }
}
