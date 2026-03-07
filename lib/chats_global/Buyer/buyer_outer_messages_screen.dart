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
        chatProvider.clearCurrentChat();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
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
                    color: Theme.of(context).colorScheme.primary,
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
    final currentUserId = chatProvider.currentUserId;

    if (chats.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No chats yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start a conversation by placing an order',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: chats.length,
      itemBuilder: (context, index) {
        final chat = chats[index];

        // Get the other participant based on current user
        ChatParticipant? otherParticipant;

        if (currentUserId != null) {
          try {
            // Use the getOtherParticipant method from ChatRoom
            otherParticipant = chat.getOtherParticipant(currentUserId);
            log('🔄 otherParticipant name: ${otherParticipant?.name}');
            log(
              '🔄 otherParticipant profile image: ${otherParticipant?.profileImage}',
            );
          } catch (e) {
            log('🔄 Error getting other participant: $e');
          }
        }

        // If still null, try to determine based on user role
        if (otherParticipant == null) {
          try {
            if (isSeller) {
              otherParticipant = chat.buyer;
            } else {
              otherParticipant = chat.seller;
            }
          } catch (e) {
            log('🔄 Error determining participant by role: $e');
          }
        }

        // If still no participant, return empty widget
        if (otherParticipant == null) {
          return const SizedBox.shrink();
        }

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.primary
                  : AppColors.yellowButton,
              backgroundImage:
                  (otherParticipant.profileImage != null &&
                      otherParticipant.profileImage!.isNotEmpty)
                  ? NetworkImage(otherParticipant.profileImage!)
                  : null,
              child:
                  (otherParticipant.profileImage == null ||
                      otherParticipant.profileImage!.isEmpty)
                  ? Text(
                      otherParticipant.name.isNotEmpty
                          ? otherParticipant.name[0].toUpperCase()
                          : (isSeller ? 'B' : 'S'),
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.white
                            : AppColors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            title: Text(
              otherParticipant.name,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  chat.lastMessage ?? AppStrings.startConversation,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: chat.lastMessage != null
                        ? Theme.of(context).colorScheme.onSurfaceVariant
                        : Theme.of(
                            context,
                          ).colorScheme.onSurfaceVariant.withOpacity(0.7),
                  ),
                ),
                if (chat.order.status != 'pending') ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(chat.order.status),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      chat.order.status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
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
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatTime(chat.updatedAt),
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                // Optional: Add unread count badge if you have that feature
                // if (chat.unreadCount > 0)
                //   Container(
                //     margin: const EdgeInsets.only(top: 4),
                //     padding: const EdgeInsets.all(6),
                //     decoration: BoxDecoration(
                //       color: Theme.of(context).colorScheme.primary,
                //       shape: BoxShape.circle,
                //     ),
                //     child: Text(
                //       '${chat.unreadCount}',
                //       style: TextStyle(
                //         fontSize: 10,
                //         color: Theme.of(context).colorScheme.onPrimary,
                //         fontWeight: FontWeight.bold,
                //       ),
                //     ),
                //   ),
              ],
            ),
            onTap: () {
              // Determine correct IDs for navigation
              final sellerId = isSeller
                  ? (currentUserId ?? '')
                  : chat.seller.userId;
              final sellerName = chat.seller.name;

              final buyerId = isSeller
                  ? chat.buyer.userId
                  : (currentUserId ?? '');
              final buyerName = chat.buyer.name;

              final otherId = otherParticipant?.userId;
              final otherName = otherParticipant?.name;

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BuyerChatScreen(
                    // Pass the other participant info
                    sellerId: sellerId,
                    sellerName: sellerName,
                    buyerId: buyerId,
                    buyerName: buyerName,
                    otherParticipantId: otherId,
                    otherParticipantName: otherName,
                    orderId: chat.order.id,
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
            ? Theme.of(context).colorScheme.primary
            : AppColors.yellowButton;
      case 'pending':
        return Theme.of(context).brightness == Brightness.dark
            ? Theme.of(context).colorScheme.onPrimary
            : AppColors.yellowButton;
      case 'cancelled':
        return Theme.of(context).brightness == Brightness.dark
            ? Theme.of(context).colorScheme.onPrimary
            : AppColors.yellowButton;
      case 'accepted':
        return Theme.of(context).brightness == Brightness.dark
            ? Theme.of(context).colorScheme.onPrimary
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
