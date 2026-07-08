import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        context.go('/language');
      }
      
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Hero(
              tag: "logo",
              child: Image.asset(
                "assets/images/logo.png",
                height: 150,
              ),
            ),

            const SizedBox(height: 25),

            Text(
              "KRISHIMENT",
              style: AppTextStyles.displayLarge.copyWith(
              letterSpacing: 2,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "Connecting Farms, Empowering Lives",
              style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 40),

            const CircularProgressIndicator(
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}