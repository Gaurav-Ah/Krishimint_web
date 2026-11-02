import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Brand Colors
  static const Color primary = Color(0xFF1F7A56); // Rich Agritech Emerald
  static const Color primaryDark = Color(0xFF134E35); // Deep Forest Green
  static const Color primaryLight = Color(0xFF2E8B57); // Sea Green / Leaf
  static const Color secondary = Color(0xFFE59819); // Sunrise Harvest Gold
  static const Color teal = Color(0xFF0D9488); // Modern Agritech Teal

  // Background & Surfaces
  static const Color background = Color(0xFFF8FAF8); // Warm off-white
  static const Color surface = Colors.white;
  static const Color cardSurface = Colors.white;
  static const Color darkBackground = Color(0xFF0A1C14); // Cinematic Night Green

  // Text Colors
  static const Color textPrimary = Color(0xFF111827); // Deep Charcoal
  static const Color textSecondary = Color(0xFF4B5563); // Slate
  static const Color textMuted = Color(0xFF9CA3AF);
  static const Color textLight = Colors.white;

  // Status & Accents
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF0284C7);

  // Borders & Dividers
  static const Color border = Color(0xFFE5E7EB);
  static const Color borderSubtle = Color(0xFFF3F4F6);
  static const Color grey = Color(0xFFCBD5E1);

  // Glassmorphism
  static const Color glassWhite = Color(0xCCFFFFFF);
  static const Color glassDark = Color(0x800A1C14);
  static const Color glassBorder = Color(0x33FFFFFF);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF134E35), Color(0xFF1F7A56)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient tealGradient = LinearGradient(
    colors: [Color(0xFF0D9488), Color(0xFF14B8A6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cinematicDarkOverlay = LinearGradient(
    colors: [
      Color(0x990A1C14),
      Color(0xE60A1C14),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient lightCardGradient = LinearGradient(
    colors: [Colors.white, Color(0xFFF9FAF8)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}