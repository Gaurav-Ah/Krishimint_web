import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth > 600 ? screenWidth * 0.1 : 20.0;

    return Column(
      children: [
        Padding(
  padding: EdgeInsets.fromLTRB(
    horizontalPadding,
    20,
    horizontalPadding,
    12,
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Messages',
        style: AppTextStyles.heading1,
      ),

      const SizedBox(height: 16),

      TextField(
        decoration: InputDecoration(
          hintText: 'Search chats...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    ],
  ),
),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            itemCount: _mockChats.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final chat = _mockChats[index];
              return _ChatTile(chat: chat);
            },
          ),
        ),
      ],
    );
  }
}

class _ChatData {
  final String name;
  final String lastMessage;
  final String time;
  final int unreadCount;

  const _ChatData({
    required this.name,
    required this.lastMessage,
    required this.time,
    this.unreadCount = 0,
  });
}

class _ChatTile extends StatelessWidget {
  final _ChatData chat;

  const _ChatTile({required this.chat});

  @override
  Widget build(BuildContext context) {
    final hasUnread = chat.unreadCount > 0;

    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha:0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primary.withValues(alpha:0.1),
              child: Icon(Icons.person, color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chat.name,
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    chat.lastMessage,
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: hasUnread ? FontWeight.w600 : FontWeight.w400,
                      color: hasUnread
                          ? AppColors.textPrimary
                          : AppColors.textPrimary.withValues(alpha:0.5),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  chat.time,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textPrimary.withValues(alpha:0.4),
                  ),
                ),
                const SizedBox(height: 6),
                if (hasUnread)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${chat.unreadCount}',
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

const List<_ChatData> _mockChats = [
  _ChatData(
    name: 'Ramesh Patil',
    lastMessage: 'I will reach the field by 9 AM',
    time: '09:24',
    unreadCount: 2,
  ),
  _ChatData(
    name: 'Suresh Jadhav',
    lastMessage: 'Payment received, thank you!',
    time: 'Yesterday',
  ),
  _ChatData(
    name: 'Ganesh More',
    lastMessage: 'Can we reschedule to tomorrow?',
    time: 'Yesterday',
    unreadCount: 1,
  ),
  _ChatData(
    name: 'Vishal Pawar',
    lastMessage: 'Job completed successfully',
    time: 'Jul 06',
  ),
];