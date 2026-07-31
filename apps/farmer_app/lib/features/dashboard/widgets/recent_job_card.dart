import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

enum JobStatus { open,completed,cancelled, }

class RecentJobCard extends StatelessWidget {
  final String title;
  final String date;
  final int workersCount;
  final JobStatus status;
  final VoidCallback? onTap;

  const RecentJobCard({
    super.key,
    required this.title,
    required this.date,
    required this.workersCount,
    required this.status,
    this.onTap,
  });

  Color get _statusColor {
    switch (status) {
        case JobStatus.open:
            return AppColors.secondary;

        case JobStatus.completed:
            return AppColors.primary;

        case JobStatus.cancelled:
            return Colors.red;
    }
 }

  String get _statusLabel {
    switch (status) {
        case JobStatus.open:
      return "Open";

        case JobStatus.completed:
      return "Completed";

        case JobStatus.cancelled:
      return "Cancelled";
    }
 }

  @override
  Widget build(BuildContext context) {
    return Material(
        color: Colors.transparent,
        child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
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
                        Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                                Icons.agriculture_rounded,
                                color: AppColors.primary,
                            ),
                        ),
                        const SizedBox(width: 14),

                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    Text(
                                        title,
                                        style: AppTextStyles.bodyLarge.copyWith(
                                            fontWeight: FontWeight.w600,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                        '$date · $workersCount workers',
                                        style: AppTextStyles.caption,
                                    ),
                                ],
                            ),
                        ),

                        Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                            ),
                            decoration: BoxDecoration(
                                color: _statusColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                                _statusLabel,
                                style: AppTextStyles.caption.copyWith(
                                    color: _statusColor,
                                    fontWeight: FontWeight.w600,
                                ),
                            ),
                        ),
                        const SizedBox(width: 8),

                        const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.textSecondary,
                        ),
                    ],
                ),
            ),

        ),
    );
  }
}
