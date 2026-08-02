import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/empty_widget.dart';
import '../../../core/widgets/loading_widget.dart';

/// Displays the labourer's notifications: job accepted, new job
/// posted, payment received, application approved.
///
/// NOTE: This screen currently uses local mock state. Once
/// `notification_provider.dart` is available, replace `_loadNotifications`
/// with data from `context.watch<NotificationProvider>()`.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

enum NotificationType {
  jobAccepted,
  newJobPosted,
  paymentReceived,
  applicationApproved,
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _isLoading = true;
  List<_NotificationEntry> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);

    // NOTE: Replace with actual NotificationProvider/NotificationService call:
    // final data = await context.read<NotificationProvider>().fetchNotifications();
    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;
    setState(() {
      _notifications = [
        _NotificationEntry(
          type: NotificationType.jobAccepted,
          title: 'Job Accepted',
          message: 'Suresh Patil accepted your application for Wheat Harvesting',
          time: DateTime.now().subtract(const Duration(minutes: 30)),
          isRead: false,
        ),
        _NotificationEntry(
          type: NotificationType.paymentReceived,
          title: 'Payment Received',
          message: 'You received ₹550 for Wheat Harvesting',
          time: DateTime.now().subtract(const Duration(hours: 2)),
          isRead: false,
        ),
        _NotificationEntry(
          type: NotificationType.newJobPosted,
          title: 'New Job Posted',
          message: 'A new job "Cotton Picking" was posted 3 km away',
          time: DateTime.now().subtract(const Duration(hours: 5)),
          isRead: true,
        ),
        _NotificationEntry(
          type: NotificationType.applicationApproved,
          title: 'Application Approved',
          message: 'Your application for Field Preparation was approved',
          time: DateTime.now().subtract(const Duration(days: 1)),
          isRead: true,
        ),
      ];
      _isLoading = false;
    });
  }

  IconData _iconFor(NotificationType type) {
    switch (type) {
      case NotificationType.jobAccepted:
        return Icons.check_circle_outline_rounded;
      case NotificationType.newJobPosted:
        return Icons.work_outline_rounded;
      case NotificationType.paymentReceived:
        return Icons.payments_outlined;
      case NotificationType.applicationApproved:
        return Icons.task_alt_rounded;
    }
  }

  Color _colorFor(NotificationType type) {
    switch (type) {
      case NotificationType.jobAccepted:
        return AppColors.success;
      case NotificationType.newJobPosted:
        return AppColors.secondary;
      case NotificationType.paymentReceived:
        return AppColors.primary;
      case NotificationType.applicationApproved:
        return AppColors.success;
    }
  }

  String _formatTime(DateTime time) {
    final difference = DateTime.now().difference(time);

    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    return '${difference.inDays}d ago';
  }

  void _onNotificationTap(_NotificationEntry entry) {
    setState(() => entry.isRead = true);
    // NOTE: Navigate to relevant screen based on notification type once
    // routing/deep-link targets are defined (e.g. job details, earnings).
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Notifications', style: AppTextStyles.heading3),
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'Loading notifications...')
          : _notifications.isEmpty
              ? const EmptyWidget(
                  icon: Icons.notifications_none_rounded,
                  title: 'No Notifications',
                  description: 'You\'re all caught up! New updates will appear here',
                )
              : RefreshIndicator(
                  onRefresh: _loadNotifications,
                  color: AppColors.primary,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.all(AppSpacing.lg),
                    itemCount: _notifications.length,
                    separatorBuilder: (_, __) => SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final entry = _notifications[index];
                      return _NotificationTile(
                        entry: entry,
                        icon: _iconFor(entry.type),
                        color: _colorFor(entry.type),
                        timeLabel: _formatTime(entry.time),
                        onTap: () => _onNotificationTap(entry),
                      );
                    },
                  ),
                ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.entry,
    required this.icon,
    required this.color,
    required this.timeLabel,
    required this.onTap,
  });

  final _NotificationEntry entry;
  final IconData icon;
  final Color color;
  final String timeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.lg,
      child: Container(
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: entry.isRead ? AppColors.surface : AppColors.primary.withOpacity(0.04),
          borderRadius: AppRadius.lg,
          border: Border.all(
            color: entry.isRead ? AppColors.border : AppColors.primary.withOpacity(0.3),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.title,
                          style: AppTextStyles.bodyLarge.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (!entry.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 2),
                  Text(
                    entry.message,
                    style: AppTextStyles.bodySmall,
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    timeLabel,
                    style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationEntry {
  _NotificationEntry({
    required this.type,
    required this.title,
    required this.message,
    required this.time,
    required this.isRead,
  });

  final NotificationType type;
  final String title;
  final String message;
  final DateTime time;
  bool isRead;
}