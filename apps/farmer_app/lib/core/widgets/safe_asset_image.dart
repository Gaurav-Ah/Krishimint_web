import 'package:flutter/material.dart';
import '../constants/media_assets.dart';
import '../theme/app_colors.dart';

/// Safely loads a local asset image with elegant placeholder and fallback.
class SafeAssetImage extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? fallbackWidget;

  const SafeAssetImage({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackWidget,
  });

  @override
  Widget build(BuildContext context) {
    Widget imageWidget = Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return fallbackWidget ??
            Image.asset(
              MediaAssets.loginBackground,
              width: width,
              height: height,
              fit: fit,
              errorBuilder: (_, _, _) => Container(
                width: width,
                height: height,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: borderRadius,
                ),
                child: const Icon(
                  Icons.agriculture_rounded,
                  color: Colors.white70,
                  size: 28,
                ),
              ),
            );
      },
    );

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }
}
