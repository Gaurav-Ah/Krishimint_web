import 'package:flutter/material.dart';
import '../../../../core/constants/media_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/cinematic_background.dart';

class HowItWorksSection extends StatelessWidget {
  const HowItWorksSection({super.key});

  @override
  Widget build(BuildContext context) {
    return CinematicBackground(
      imagePath: MediaAssets.tractor,
      overlayGradient: LinearGradient(
        colors: [
          AppColors.darkBackground.withValues(alpha: 0.55),
          AppColors.darkBackground.withValues(alpha: 0.85),
          AppColors.darkBackground.withValues(alpha: 0.96),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              // Header Tag
              Row(
                children: [
                  const Icon(
                    Icons.eco_rounded,
                    color: Color(0xFF34D399),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'HOW IT WORKS',
                    style: AppTextStyles.caption.copyWith(
                      color: const Color(0xFF34D399),
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                'Simple.\nReliable.\nEffective.',
                style: AppTextStyles.heading1.copyWith(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 24),

              // Step 1
              _StepCard(
                stepNumber: '01',
                title: 'POST A JOB',
                description:
                    'Describe your crop work, date, location and daily wage requirements in under a minute.',
                icon: Icons.edit_note_rounded,
                isCompleted: true,
              ),

              const SizedBox(height: 16),

              // Step 2
              _StepCard(
                stepNumber: '02',
                title: 'GET APPLICATIONS',
                description:
                    'Receive applications from skilled, verified labourers available in your surrounding villages.',
                icon: Icons.person_search_rounded,
                isCompleted: false,
              ),

              const SizedBox(height: 16),

              // Step 3
              _StepCard(
                stepNumber: '03',
                title: 'HIRE & MANAGE',
                description:
                    'Select the workers you need, track attendance on farm days, and manage payments safely.',
                icon: Icons.task_alt_rounded,
                isCompleted: false,
              ),

              const SizedBox(height: 70), // Spacing for bottom nav
            ],
          ),
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String stepNumber;
  final String title;
  final String description;
  final IconData icon;
  final bool isCompleted;

  const _StepCard({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.icon,
    this.isCompleted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step Number Badge
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.teal.withValues(alpha: 0.8),
                  AppColors.primary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.teal.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Text(
                stepNumber,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.heading3.copyWith(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      icon,
                      size: 20,
                      color: const Color(0xFF94A3B8),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: const Color(0xFFCBD5E1),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
