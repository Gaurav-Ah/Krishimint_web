import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class LabourCard extends StatelessWidget {
  final String name;
  final String skill;
  final double rating;
  final double distanceKm;
  final bool isAvailable;
  final VoidCallback? onTap;

  const LabourCard({
    super.key,
    required this.name,
    required this.skill,
    required this.rating,
    required this.distanceKm,
    this.isAvailable = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
        color: Colors.transparent,
        child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
                width: 160,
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
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        Row(
                            children: [
                                CircleAvatar(
                                    radius: 22,
                                    backgroundColor: AppColors.primary.withValues(alpha:0.1),
                                    backgroundImage: null, // Later: NetworkImage(...)
                                    child: const Icon(Icons.person),
                                ),
                                const Spacer(),
                                Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                        color: isAvailable
                                            ? AppColors.primary.withValues(alpha: 0.1)
                                            : Colors.grey.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                        isAvailable ? 'Available' : 'Busy',
                                        style: AppTextStyles.caption.copyWith(
                                            color: isAvailable ? AppColors.primary : Colors.grey,
                                            fontWeight: FontWeight.w600,
                                        ),
                                    ),
                                ),
                            ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                            name,
                            style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                            skill,
                            style: AppTextStyles.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        Row(
                            children: [
                                Icon(Icons.star_rounded, size: 16, color: AppColors.secondary),
                                const SizedBox(width: 2),
                                Text(
                                    rating.toStringAsFixed(1),
                                    style: AppTextStyles.caption.copyWith(
                                    fontWeight: FontWeight.w600,
                                    ),
                                ),
                                const Spacer(),
                                Icon(
                                    Icons.location_on_rounded,
                                    size: 14,
                                    color: AppColors.textPrimary.withValues(alpha:0.4),
                                ),
                                Text(
                                    '${distanceKm.toStringAsFixed(1)}km',
                                    style: AppTextStyles.caption,
                                ),
                            ],
                        ),
                        const SizedBox(height: 12),

                        SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                                onPressed: onTap,
                                child: const Text('View'),
                            ),
                        ),
                    ],
                ),
            ),
        ),
    );
  }
}