import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _jobContacts = [];
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadContacts() async {
    try {
      final res = await ApiClient.get(ApiConstants.jobs);
      final raw = res['data'];
      if (mounted && raw is List) {
        setState(() {
          _jobContacts = raw.whereType<Map<String, dynamic>>().toList();
          _loading = false;
        });
      } else if (mounted) {
        setState(() => _loading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth > 600 ? screenWidth * 0.1 : 20.0;

    final filtered = _jobContacts.where((item) {
      if (_query.isEmpty) return true;
      final title = (item['title'] ?? '').toString().toLowerCase();
      final work = (item['work_type'] ?? '').toString().toLowerCase();
      return title.contains(_query) || work.contains(_query);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(horizontalPadding, 20, horizontalPadding, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Direct Contacts', style: AppTextStyles.heading1),
              const SizedBox(height: 6),
              Text(
                'Connect with workers from your active job postings.',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search by job title or work type...',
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
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : filtered.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.forum_outlined, size: 48, color: AppColors.primary.withValues(alpha: 0.5)),
                            const SizedBox(height: 12),
                            Text('No active job threads yet', style: AppTextStyles.heading3),
                            const SizedBox(height: 6),
                            Text(
                              'Post a job or review incoming worker applications to start coordinating.',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.caption,
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton(
                              onPressed: () => context.push('/hire-labour'),
                              child: const Text('Hire Labour'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadContacts,
                      child: ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final job = filtered[index];
                          return ListTile(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            tileColor: Colors.white,
                            leading: CircleAvatar(
                              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                              child: const Icon(Icons.work_outline, color: AppColors.primary),
                            ),
                            title: Text((job['title'] ?? 'Farm Job').toString(), style: AppTextStyles.bodyLarge),
                            subtitle: Text(
                              '${job['work_type'] ?? 'General'} · ₹${job['wage_per_day'] ?? 0}/day',
                              style: AppTextStyles.caption,
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push('/hire-labour'),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }
}
