import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/empty_widget.dart';
import '../../../core/widgets/loading_widget.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _requests = [];

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiClient.get(ApiConstants.incomingRequests);
      final raw = res['data'];
      if (mounted) {
        setState(() {
          _requests = raw is List ? raw.whereType<Map<String, dynamic>>().toList() : [];
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const LoadingWidget(message: 'Loading farmer requests...');
    }
    if (_requests.isEmpty) {
      return const EmptyWidget(
        title: 'No incoming farmer requests',
        subtitle: 'Browse open farm jobs or check back when farmers send you work invites.',
        icon: Icons.forum_outlined,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadRequests,
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: _requests.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          final item = _requests[index];
          return Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: AppRadius.md),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE8F5E9),
                child: Icon(Icons.agriculture, color: AppColors.primary),
              ),
              title: Text((item['job_title'] ?? 'Farm Work Request').toString(), style: AppTextStyles.bodyLarge),
              subtitle: Text('Status: ${item['status'] ?? 'pending'}', style: AppTextStyles.caption),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).pushNamed('/incoming-requests'),
            ),
          );
        },
      ),
    );
  }
}
