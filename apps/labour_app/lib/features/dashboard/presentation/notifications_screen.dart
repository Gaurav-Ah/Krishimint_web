import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_constants.dart';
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
  bool _isLoading = true;
  List<Map<String, dynamic>> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiClient.get(ApiConstants.notifications);
      final raw = res['data'];
      if (mounted) {
        setState(() {
          _notifications = raw is List ? raw.whereType<Map<String, dynamic>>().toList() : [];
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('Notifications', style: AppTextStyles.heading3)),
      body: _isLoading
          ? const LoadingWidget(message: 'Loading notifications...')
          : _notifications.isEmpty
              ? const EmptyWidget(
                  title: 'No notifications yet',
                  subtitle: 'Job updates and farmer requests will appear here.',
                  icon: Icons.notifications_none_rounded,
                )
              : RefreshIndicator(
                  onRefresh: _loadNotifications,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: _notifications.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final n = _notifications[index];
                      return Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: AppRadius.md,
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.notifications_active_outlined, color: AppColors.primary),
                          title: Text((n['title'] ?? 'Update').toString(), style: AppTextStyles.bodyLarge),
                          subtitle: Text((n['message'] ?? '').toString(), style: AppTextStyles.caption),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
