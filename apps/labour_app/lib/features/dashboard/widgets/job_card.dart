import 'package:flutter/material.dart';

import 'package:labour_app/core/theme/app_colors.dart';
import 'package:labour_app/core/theme/app_radius.dart';
import 'package:labour_app/core/theme/app_spacing.dart';
import 'package:labour_app/core/theme/app_text_styles.dart';
import 'package:labour_app/features/dashboard/models/job_model.dart';

class JobCard extends StatelessWidget {
  final JobModel job;
  final VoidCallback? onTap;

  const JobCard({
    super.key,
    required this.job,
    this.onTap,
  });

  Color get _statusColor {
    switch (job.status) {
      case JobStatus.accepted:
        return AppColors.success;
      case JobStatus.applied:
        return Colors.orange;
      case JobStatus.completed:
        return AppColors.primary;
      case JobStatus.rejected:
        return AppColors.error;
      case JobStatus.available:
        return AppColors.textSecondary;
    }
  }

  String get _statusLabel {
    switch (job.status) {
      case JobStatus.accepted:
        return 'Accepted';
      case JobStatus.applied:
        return 'Applied';
      case JobStatus.completed:
        return 'Completed';
      case JobStatus.rejected:
        return 'Rejected';
      case JobStatus.available:
        return 'Available';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: InkWell(
        borderRadius: AppRadius.lg,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor:
                        AppColors.primary.withValues(alpha: 0.12),
                    child: const Icon(
                      Icons.agriculture,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(width: AppSpacing.md),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.heading3,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          job.farmerName,
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor.withValues(alpha: 0.12),
                      borderRadius: AppRadius.pill,
                    ),
                    child: Text(
                      _statusLabel,
                      style: AppTextStyles.caption.copyWith(
                        color: _statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              /// Location
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: AppColors.error,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      job.location,
                      style: AppTextStyles.bodySmall,
                    ),
                  ),
                  Text(
                    "${job.distanceKm.toStringAsFixed(1)} km",
                    style: AppTextStyles.caption,
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.sm),

              /// Workers
              Row(
                children: [
                  const Icon(
                    Icons.groups_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "${job.workersNeeded} Workers Needed",
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              Divider(color: AppColors.border),

              const SizedBox(height: AppSpacing.md),

              /// Wage & Duration
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "₹${job.dailyWage.toStringAsFixed(0)} / day",
                          style: AppTextStyles.heading3.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${job.durationDays} Day${job.durationDays > 1 ? 's' : ''}",
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),

                  FilledButton.icon(
                    onPressed: onTap,
                    icon: const Icon(Icons.arrow_forward_ios, size: 16),
                    label: const Text("View"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}