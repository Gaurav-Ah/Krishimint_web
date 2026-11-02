import 'package:flutter/material.dart';
import '../constants/media_assets.dart';
import '../theme/app_colors.dart';

/// Reusable cinematic background with gradient overlay, fallback handling,
/// and smooth scaling/vignette.
class CinematicBackground extends StatelessWidget {
  final String? imagePath;
  final Widget? child;
  final Gradient? overlayGradient;
  final double opacity;
  final double parallaxOffset;
  final bool applyVignette;

  const CinematicBackground({
    super.key,
    this.imagePath,
    this.child,
    this.overlayGradient,
    this.opacity = 1.0,
    this.parallaxOffset = 0.0,
    this.applyVignette = true,
  });

  @override
  Widget build(BuildContext context) {
    final assetToLoad = (imagePath != null && imagePath!.isNotEmpty)
        ? imagePath!
        : MediaAssets.loginBackground;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Background Image with Parallax & Fallback
        Transform.translate(
          offset: Offset(0, parallaxOffset),
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Image.asset(
              assetToLoad,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Fallback to primary login background or ambient gradient
                return Image.asset(
                  MediaAssets.loginBackground,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.darkBackground,
                          Color(0xFF133E2B),
                          Color(0xFF1F5C41),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // Gradient / Dark Cinematic Overlay
        Container(
          decoration: BoxDecoration(
            gradient: overlayGradient ?? AppColors.cinematicDarkOverlay,
          ),
        ),

        // Optional Vignette Edge Shadow
        if (applyVignette)
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.1,
                colors: [
                  Colors.transparent,
                  AppColors.darkBackground.withValues(alpha: 0.6),
                ],
              ),
            ),
          ),

        // Foreground Content
        if (child != null) SafeArea(child: child!),
      ],
    );
  }
}
