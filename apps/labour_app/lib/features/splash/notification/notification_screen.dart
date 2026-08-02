import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/empty_widget.dart';
import '../../../core/widgets/loading_widget.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _loading = true;

  List<AppNotification> notifications = [];

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    await Future.delayed(const Duration(milliseconds: 700));

    setState(() {
      notifications = [
        AppNotification(
          title: "Job Accepted",
          message: "Your application for Wheat Harvesting has been accepted.",
          icon: Icons.check_circle,
          color: AppColors.success,
          time: "10 min ago",
        ),
        AppNotification(
          title: "New Job Posted",
          message: "A Cotton Picking job is available near you.",
          icon: Icons.work_outline,
          color: AppColors.primary,
          time: "30 min ago",
        ),
        AppNotification(
          title: "Payment Received",
          message: "₹550 has been credited to your account.",
          icon: Icons.payments,
          color: Colors.orange,
          time: "Yesterday",
        ),
      ];

      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          "Notifications",
          style: AppTextStyles.heading3,
        ),
      ),
      body: _loading
          ? const LoadingWidget(message: "Loading Notifications...")
          : notifications.isEmpty
              ? const EmptyWidget(
                  icon: Icons.notifications_off_outlined,
                  title: "No Notifications",
                  description: "You're all caught up.",
                )
              : RefreshIndicator(
                  onRefresh: loadNotifications,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: notifications.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (_, index) {
                      final item = notifications[index];

                      return Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: AppRadius.lg,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor:
                                  item.color.withOpacity(.15),
                              child: Icon(
                                item.icon,
                                color: item.color,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: AppTextStyles.bodyLarge,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.message,
                                    style:
                                        AppTextStyles.bodySmall,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.time,
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

class AppNotification {
  final String title;
  final String message;
  final IconData icon;
  final Color color;
  final String time;

  AppNotification({
    required this.title,
    required this.message,
    required this.icon,
    required this.color,
    required this.time,
  });
}