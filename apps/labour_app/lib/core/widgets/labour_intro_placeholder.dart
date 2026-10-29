import 'package:flutter/material.dart';

/// A rich gradient placeholder widget used during the Labour Intro flow
/// until real visual assets (images/animations) are provided.
///
/// Handles identifiers: labour_intro_01 through labour_intro_06.
class LabourIntroPlaceholder extends StatelessWidget {
  final String assetIdentifier;
  final String? title;
  final String? subtitle;
  final IconData? icon;
  final double height;
  final double width;
  final BorderRadius? borderRadius;

  const LabourIntroPlaceholder({
    super.key,
    required this.assetIdentifier,
    this.title,
    this.subtitle,
    this.icon,
    this.height = 240,
    this.width = double.infinity,
    this.borderRadius,
  });

  IconData _getDefaultIcon() {
    switch (assetIdentifier) {
      case 'labour_intro_01':
        return Icons.agriculture_rounded;
      case 'labour_intro_02':
        return Icons.work_outline_rounded;
      case 'labour_intro_03':
        return Icons.handshake_outlined;
      case 'labour_intro_04':
        return Icons.account_balance_wallet_outlined;
      case 'labour_intro_05':
        return Icons.verified_user_outlined;
      case 'labour_intro_06':
        return Icons.rocket_launch_outlined;
      default:
        return Icons.eco_rounded;
    }
  }

  List<Color> _getGradientColors() {
    switch (assetIdentifier) {
      case 'labour_intro_01':
        return const [Color(0xFF1B4332), Color(0xFF2D6A4F), Color(0xFF40916C)];
      case 'labour_intro_02':
        return const [Color(0xFF0F392B), Color(0xFF1E5E45), Color(0xFF52B788)];
      case 'labour_intro_03':
        return const [Color(0xFF143628), Color(0xFF25593E), Color(0xFF74C69D)];
      case 'labour_intro_04':
        return const [Color(0xFF1A382B), Color(0xFF2C6E49), Color(0xFF95D5B2)];
      case 'labour_intro_05':
        return const [Color(0xFF123524), Color(0xFF1F4E38), Color(0xFF3E8E68)];
      case 'labour_intro_06':
        return const [Color(0xFF0B291B), Color(0xFF1A4731), Color(0xFF2D6A4F)];
      default:
        return const [Color(0xFF1B4332), Color(0xFF2D6A4F), Color(0xFF52B788)];
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveIcon = icon ?? _getDefaultIcon();
    final gradientColors = _getGradientColors();
    final radius = borderRadius ?? BorderRadius.circular(24);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Decorative background circles
            Positioned(
              top: -30,
              right: -30,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              bottom: -40,
              left: -20,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),

            // Main Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.15),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      effectiveIcon,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                  if (title != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      title!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                  if (subtitle != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      subtitle!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.85),
                        height: 1.3,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  // Identifier badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      assetIdentifier,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
