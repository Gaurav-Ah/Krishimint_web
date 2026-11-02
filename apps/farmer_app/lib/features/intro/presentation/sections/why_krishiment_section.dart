import 'package:flutter/material.dart';
import '../../../../core/constants/media_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/cinematic_background.dart';

class WhyKrishimentSection extends StatelessWidget {
  const WhyKrishimentSection({super.key});

  @override
  Widget build(BuildContext context) {
    return CinematicBackground(
      imagePath: MediaAssets.farmerField,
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

              // Section Label
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 18,
                    decoration: BoxDecoration(
                      color: AppColors.teal,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'WHY KRISHIMENT',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.teal,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                'Built for Every Farmer',
                style: AppTextStyles.heading1.copyWith(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 20),

              // Feature Card 1: Save Time
              _WhyCard(
                index: '01',
                title: 'SAVE TIME',
                subtitle: 'Find the right workers quickly.',
                description:
                    'Post requirements in seconds and eliminate manual broker searches during crucial harvest windows.',
                icon: Icons.flash_on_rounded,
                accentColor: AppColors.secondary,
              ),

              const SizedBox(height: 14),

              // Feature Card 2: Trusted Workforce
              _WhyCard(
                index: '02',
                title: 'TRUSTED WORKFORCE',
                subtitle: 'Connect with skilled labour.',
                description:
                    'Access background-verified, skilled agricultural labourers with genuine community reviews.',
                icon: Icons.verified_user_rounded,
                accentColor: const Color(0xFF34D399),
              ),

              const SizedBox(height: 14),

              // Feature Card 3: Grow More
              _WhyCard(
                index: '03',
                title: 'GROW MORE',
                subtitle: 'Focus on farming, we handle the workforce.',
                description:
                    'Manage attendance, tasks, and payments effortlessly so your energy stays on crop yield.',
                icon: Icons.trending_up_rounded,
                accentColor: AppColors.teal,
              ),

              const SizedBox(height: 22),

              // Emotional Bottom Tagline
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Text(
                    '"Strong Farmers Build Stronger India"',
                    style: AppTextStyles.quoteStyle.copyWith(
                      color: const Color(0xFFFDE68A),
                      fontSize: 13,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 70), // Spacing for bottom navigation bar
            ],
          ),
        ),
      ),
    );
  }
}

class _WhyCard extends StatelessWidget {
  final String index;
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final Color accentColor;

  const _WhyCard({
    required this.index,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.3),
              ),
            ),
            child: Icon(
              icon,
              color: accentColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.heading3.copyWith(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      index,
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white38,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTextStyles.caption.copyWith(
                    color: const Color(0xFF94A3B8),
                    height: 1.35,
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
