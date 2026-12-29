import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/empty_widget.dart';
import '../../../core/widgets/loading_widget.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _acceptedJobs = [];
  double _estimatedTotal = 0;

  @override
  void initState() {
    super.initState();
    _loadEarnings();
  }

  Future<void> _loadEarnings() async {
    setState(() => _loading = true);
    try {
      final res = await ApiClient.get('jobs/my-applications/');
      final raw = res['data'];
      final list = raw is List ? raw.whereType<Map<String, dynamic>>().toList() : <Map<String, dynamic>>[];
      final accepted = list.where((a) => (a['status'] ?? '').toString().toLowerCase() == 'accepted').toList();
      double total = 0;
      for (final a in accepted) {
        final job = a['job'] as Map<String, dynamic>?;
        total += (job?['wage_per_day'] as num?)?.toDouble() ?? 0;
      }
      if (mounted) {
        setState(() {
          _acceptedJobs = accepted;
          _estimatedTotal = total;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('Earnings & Work Log', style: AppTextStyles.heading3)),
      body: _loading
          ? const LoadingWidget(message: 'Loading earnings...')
          : RefreshIndicator(
              onRefresh: _loadEarnings,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: AppRadius.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Accepted Jobs Value', style: AppTextStyles.caption.copyWith(color: Colors.white70)),
                        const SizedBox(height: 6),
                        Text(
                          '₹ ${_estimatedTotal.toStringAsFixed(0)}',
                          style: AppTextStyles.heading1.copyWith(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (_acceptedJobs.isEmpty)
                    const EmptyWidget(
                      title: 'No completed/accepted jobs yet',
                      subtitle: 'Accepted farm jobs will show your daily wage breakdown here.',
                      icon: Icons.account_balance_wallet_outlined,
                    )
                  else
                    ..._acceptedJobs.map((app) {
                      final job = app['job'] as Map<String, dynamic>? ?? {};
                      return Card(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: ListTile(
                          leading: const Icon(Icons.payments_outlined, color: AppColors.primary),
                          title: Text((job['title'] ?? 'Farm Job').toString()),
                          subtitle: Text((job['work_type'] ?? '').toString()),
                          trailing: Text('₹ ${job['wage_per_day'] ?? 0}/day', style: AppTextStyles.heading3),
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}
