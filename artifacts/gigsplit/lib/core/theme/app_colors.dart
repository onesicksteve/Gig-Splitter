import 'package:flutter/material.dart';

/// Aura-inspired GigSplit colour palette.
/// Calm, premium, glassy and readable. All UI elements derive from here.
class AppColors {
  AppColors._();

  // Aura brand accents
  static const Color accent = Color(0xFF8B5CF6);      // Aura violet
  static const Color accentLight = Color(0xFFA78BFA); // soft violet glow
  static const Color accentDark = Color(0xFF6D28D9);  // deep violet

  // Status colours, softened to avoid harsh app-like noise
  static const Color confirmed = Color(0xFF2DD4BF); // teal
  static const Color awaiting = Color(0xFFF59E0B);  // warm amber
  static const Color cancelled = Color(0xFFFB7185); // soft rose
  static const Color paid = Color(0xFF38BDF8);      // clear sky cyan

  // Availability
  static const Color available = Color(0xFF2DD4BF);
  static const Color unavailable = Color(0xFFFB7185);
  static const Color maybe = Color(0xFFF59E0B);

  // Dark Aura surfaces
  static const Color darkBackground = Color(0xFF080B12);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkSurface2 = Color(0xFF162033);
  static const Color darkSurface3 = Color(0xFF1D2940);
  static const Color darkBorder = Color(0xFF26344F);

  // Light Aura surfaces
  static const Color lightBackground = Color(0xFFF6F8FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurface2 = Color(0xFFEFF3FA);
  static const Color lightBorder = Color(0xFFDCE3F0);

  // Text
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextTertiary = Color(0xFF7C8AA5);

  static const Color lightTextPrimary = Color(0xFF101828);
  static const Color lightTextSecondary = Color(0xFF475467);
  static const Color lightTextTertiary = Color(0xFF98A2B3);

  // Glass overlay
  static const Color glassLight = Color(0x22FFFFFF);
  static const Color glassDark = Color(0x12000000);
  static const Color glassBorderLight = Color(0x33FFFFFF);
  static const Color glassBorderDark = Color(0x1FFFFFFF);
}
