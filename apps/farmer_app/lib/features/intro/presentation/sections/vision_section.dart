import 'package:flutter/material.dart';
import '../../../../core/constants/media_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/cinematic_background.dart';

class VisionSection extends StatelessWidget {
  const VisionSection({super.key});

  @override
  Widget build(BuildContext context) {
    return CinematicBackground(
      imagePath: MediaAssets.vision,
      overlayGradient: LinearGradient(
        colors: [
          AppColors.darkBackground.withValues(alpha: 0.55),
          AppColors.darkBackground.withValues(alpha: 0.88),
          AppColors.darkBackground.withValues(alpha: 0.98),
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

              // Section Pill
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 18,
                    decoration: BoxDecoration(
                      color: const Color(0xFF34D399),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'OUR VISION',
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
                'Empowering Farmers.\nEnriching Communities.',
                style: AppTextStyles.heading1.copyWith(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  height: 1.22,
                ),
              ),

              const SizedBox(height: 20),

              // Vision Grid / Cards
              _VisionItem(
                title: 'Sustainable Agriculture',
                description:
                    'Encouraging seasonal efficiency, smart resource utilization, and sustainable farming methods.',
                icon: Icons.eco_rounded,
                iconColor: const Color(0xFF34D399),
              ),

              const SizedBox(height: 12),

              _VisionItem(
                title: 'Better Opportunities',
                description:
                    'Enabling fair wages, reliable work schedules, and transparent collaboration for every worker.',
                icon: Icons.work_outline_rounded,
                iconColor: AppColors.secondary,
              ),

              const SizedBox(height: 12),

              _VisionItem(
                title: 'Stronger Rural Economy',
                description:
                    'Eliminating middlemen and boosting disposable income directly into farming villages.',
                icon: Icons.account_balance_rounded,
                iconColor: AppColors.teal,
              ),

              const SizedBox(height: 12),

              _VisionItem(
                title: 'Technology for Social Good',
                description:
                    'Democratizing AI and mobile connectivity so every farmer can thrive in modern India.',
                icon: Icons.lightbulb_outline_rounded,
                iconColor: const Color(0xFFA78BFA),
              ),

              const SizedBox(height: 22),

              // Emotional statement
              Center(
                child: Column(
                  children: [
                    Text(
                      '"Technology that connects, not replaces."',
                      style: AppTextStyles.quoteStyle.copyWith(
                        color: const Color(0xFFFDE68A),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Together for a Greener Tomorrow',
                      style: AppTextStyles.caption.copyWith(
                        color: const Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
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

class _VisionItem extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;

  const _VisionItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: iconColor.withValues(alpha: 0.3),
              ),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: const Color(0xFFCBD5E1),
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
