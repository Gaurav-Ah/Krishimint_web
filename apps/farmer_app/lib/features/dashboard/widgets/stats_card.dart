import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class StatsCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const StatsCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.color = AppColors.primary,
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
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    //crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                                color: color.withValues(alpha:0.1),
                                shape: BoxShape.circle,
                            ),
                            child: Icon(icon, color: color, size: 20),
                        ),
                        const SizedBox(height: 12),
                        AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: Text(
                                value,
                                key: ValueKey(value),
                                style: AppTextStyles.heading2.copyWith(
                                    fontSize: 20,
                                ),
                            ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                            label,
                            style: AppTextStyles.caption,
                        ),
                    ],
                ),
            ),
        ),
    );
  }
}