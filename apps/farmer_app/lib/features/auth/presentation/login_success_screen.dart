import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/media_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/cinematic_background.dart';
import '../../../core/widgets/cinematic_button.dart';
import '../../../core/widgets/glass_card.dart';

class LoginSuccessScreen extends StatefulWidget {
  final String? farmerPhone;

  const LoginSuccessScreen({
    super.key,
    this.farmerPhone,
  });

  @override
  State<LoginSuccessScreen> createState() => _LoginSuccessScreenState();
}

class _LoginSuccessScreenState extends State<LoginSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onContinue() {
    context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: CinematicBackground(
        imagePath: MediaAssets.loginBackground,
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),

                // Animated Checkmark
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF10B981), Color(0xFF059669)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF10B981).withValues(alpha: 0.4),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 52,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // Welcome Card
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: GlassCard(
                    borderRadius: 24,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 28,
                    ),
                    backgroundColor: Colors.white.withValues(alpha: 0.94),
                    child: Column(
                      children: [
                        Text(
                          'Welcome! 👋',
                          style: AppTextStyles.heading1.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 26,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "You're all set to manage your farm workforce with KRISHIMENT.",
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 28),
                        CinematicButton(
                          label: 'Continue to Dashboard',
                          icon: Icons.arrow_forward_rounded,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF134E35), Color(0xFF1F7A56)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          onPressed: _onContinue,
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // Bottom quote
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Text(
                    '"Good farmers build greater tomorrows."',
                    style: AppTextStyles.quoteStyle.copyWith(
                      color: const Color(0xFFFDE68A),
                      fontSize: 14,
                    ),
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
