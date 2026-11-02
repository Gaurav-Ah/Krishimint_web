import 'package:flutter/material.dart';
import '../../../../core/constants/media_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/cinematic_background.dart';
import '../../../../core/widgets/cinematic_button.dart';

class ContactSection extends StatelessWidget {
  final VoidCallback onGetStarted;

  const ContactSection({
    super.key,
    required this.onGetStarted,
  });

  @override
  Widget build(BuildContext context) {
    return CinematicBackground(
      imagePath: MediaAssets.loginBackground,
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

              // Header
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
                    'CONTACT & COLLABORATE',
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
                "Let's Build a\nBetter Tomorrow",
                style: AppTextStyles.heading1.copyWith(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                "Have questions, suggestions or want to collaborate? We'd love to hear from you.",
                style: AppTextStyles.bodySmall.copyWith(
                  color: const Color(0xFFCBD5E1),
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 20),

              // Contact Information Cards
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Column(
                  children: [
                    _ContactItem(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      value: 'krishiment@gmail.com',
                      accentColor: const Color(0xFF34D399),
                    ),
                    const Divider(color: Colors.white12, height: 20),
                    _ContactItem(
                      icon: Icons.phone_outlined,
                      label: 'Phone',
                      value: '+91 95118 58750',
                      accentColor: AppColors.secondary,
                    ),
                    const Divider(color: Colors.white12, height: 20),
                    _ContactItem(
                      icon: Icons.location_on_outlined,
                      label: 'Location',
                      value: 'Nashik, Maharashtra',
                      accentColor: AppColors.teal,
                    ),
                    const Divider(color: Colors.white12, height: 20),
                    _ContactItem(
                      icon: Icons.language_rounded,
                      label: 'Website',
                      value: 'www.krishiment.in',
                      accentColor: const Color(0xFF60A5FA),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Social Links Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _SocialPill(label: 'LinkedIn', icon: Icons.work_outline_rounded),
                  const SizedBox(width: 8),
                  _SocialPill(label: 'GitHub', icon: Icons.code_rounded),
                  const SizedBox(width: 8),
                  _SocialPill(label: 'YouTube', icon: Icons.play_circle_outline_rounded),
                  const SizedBox(width: 8),
                  _SocialPill(label: 'Instagram', icon: Icons.camera_alt_outlined),
                ],
              ),

              const SizedBox(height: 24),

              // Big "Get Started →" CTA button
              CinematicButton(
                label: 'Get Started',
                icon: Icons.arrow_forward_rounded,
                gradient: const LinearGradient(
                  colors: [Color(0xFF0D9488), Color(0xFF14B8A6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onPressed: onGetStarted,
              ),

              const SizedBox(height: 16),

              // Footer tagline
              Center(
                child: Text(
                  'Farming People • Stronger India',
                  style: AppTextStyles.caption.copyWith(
                    color: const Color(0xFF94A3B8),
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;

  const _ContactItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: accentColor, size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: Colors.white54,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SocialPill extends StatelessWidget {
  final String label;
  final IconData icon;

  const _SocialPill({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: Colors.white70,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
