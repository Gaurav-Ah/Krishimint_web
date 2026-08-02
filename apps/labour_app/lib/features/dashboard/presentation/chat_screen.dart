import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/empty_widget.dart';
import '../../../core/widgets/loading_widget.dart';

/// Chat tab shown in the Dashboard's bottom navigation.
///
/// Displays a list of conversations with farmers. Tapping a
/// conversation navigates to the individual chat detail screen.
///
/// NOTE: This screen currently uses local mock state. Once a chat
/// provider/service is available, replace `_loadConversations` with
/// real data.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  bool _isLoading = true;
  List<_ConversationEntry> _conversations = [];

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    setState(() => _isLoading = true);

    // NOTE: Replace with actual ChatProvider/ChatService call:
    // final data = await context.read<ChatProvider>().fetchConversations();
    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;
    setState(() {
      _conversations = [
        _ConversationEntry(
          id: 'conv_1',
          farmerName: 'Suresh Patil',
          farmerPhotoUrl: null,
          lastMessage: 'Sure, please reach the farm by 7 AM tomorrow',
          time: DateTime.now().subtract(const Duration(minutes: 12)),
          unreadCount: 2,
        ),
        _ConversationEntry(
          id: 'conv_2',
          farmerName: 'Anil Deshmukh',
          farmerPhotoUrl: null,
          lastMessage: 'Thank you for your work today',
          time: DateTime.now().subtract(const Duration(hours: 3)),
          unreadCount: 0,
        ),
        _ConversationEntry(
          id: 'conv_3',
          farmerName: 'Ravi More',
          farmerPhotoUrl: null,
          lastMessage: 'Can you start on Monday instead?',
          time: DateTime.now().subtract(const Duration(days: 2)),
          unreadCount: 0,
        ),
      ];
      _isLoading = false;
    });
  }

  String _formatTime(DateTime time) {
    final difference = DateTime.now().difference(time);

    if (difference.inMinutes < 60) return '${difference.inMinutes}m';
    if (difference.inHours < 24) return '${difference.inHours}h';
    return '${difference.inDays}d';
  }

  void _onConversationTap(_ConversationEntry conversation) {
    Navigator.of(context).pushNamed(
      '/chat-detail',
      arguments: {
        'conversationId': conversation.id,
        'farmerName': conversation.farmerName,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Chat', style: AppTextStyles.heading3),
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'Loading conversations...')
          : _conversations.isEmpty
              ? const EmptyWidget(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'No Conversations',
                  description: 'Your chats with farmers will appear here',
                )
              : RefreshIndicator(
                  onRefresh: _loadConversations,
                  color: AppColors.primary,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    itemCount: _conversations.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      indent: AppSpacing.lg + 48 + AppSpacing.sm,
                      color: AppColors.border,
                    ),
                    itemBuilder: (context, index) {
                      final conversation = _conversations[index];
                      return _ConversationTile(
                        conversation: conversation,
                        timeLabel: _formatTime(conversation.time),
                        onTap: () => _onConversationTap(conversation),
                      );
                    },
                  ),
                ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.conversation,
    required this.timeLabel,
    required this.onTap,
  });

  final _ConversationEntry conversation;
  final String timeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool hasUnread = conversation.unreadCount > 0;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              backgroundImage: conversation.farmerPhotoUrl != null
                  ? NetworkImage(conversation.farmerPhotoUrl!)
                  : null,
              child: conversation.farmerPhotoUrl == null
                  ? const Icon(Icons.person, color: AppColors.primary)
                  : null,
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.farmerName,
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: hasUnread ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    conversation.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: hasUnread ? AppColors.textPrimary : AppColors.textSecondary,
                      fontWeight: hasUnread ? FontWeight.w500 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  timeLabel,
                  style: AppTextStyles.caption.copyWith(
                    color: hasUnread ? AppColors.primary : AppColors.textSecondary,
                  ),
                ),
                if (hasUnread) ...[
                  SizedBox(height: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: AppRadius.pill,
                    ),
                    child: Text(
                      '${conversation.unreadCount}',
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationEntry {
  const _ConversationEntry({
    required this.id,
    required this.farmerName,
    required this.farmerPhotoUrl,
    required this.lastMessage,
    required this.time,
    required this.unreadCount,
  });

  final String id;
  final String farmerName;
  final String? farmerPhotoUrl;
  final String lastMessage;
  final DateTime time;
  final int unreadCount;
}