import 'package:flutter/material.dart';

/// Smart Bank — Premium Color System
/// Inspired by Revolut, N26, PayPal, Apple Wallet
class AppColors {
  AppColors._();

  // ─── Brand ───────────────────────────────────────
  static const Color accent = Color(0xFF00BFA6);
  static const Color accentLight = Color(0xFF2DD4BF);
  static const Color accentDark = Color(0xFF0D9488);
  static const Color secondary = Color(0xFF0EA5E9);

  // ─── Gradients ───────────────────────────────────
  static const List<Color> accentGradient = [
    Color(0xFF00BFA6),
    Color(0xFF0EA5E9),
  ];
  static const List<Color> cardGradient = [
    Color(0xFF0F766E),
    Color(0xFF0E7490),
  ];
  static const List<Color> darkCardGradient = [
    Color(0xFF14B8A6),
    Color(0xFF0284C7),
  ];

  // ─── Light Theme ─────────────────────────────────
  static const Color lightBg = Color(0xFFF8FAFC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF0D1B2A);
  static const Color lightSubtext = Color(0xFF64748B);
  static const Color lightMuted = Color(0xFF94A3B8);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightGlass = Color(0x40FFFFFF);
  static const Color lightInputBg = Color(0xFFF1F5F9);

  // ─── Dark Theme ──────────────────────────────────
  static const Color darkBg = Color(0xFF0B1120);
  static const Color darkCard = Color(0xFF162032);
  static const Color darkCardElevated = Color(0xFF1E293B);
  static const Color darkText = Color(0xFFF1F5F9);
  static const Color darkSubtext = Color(0xFF94A3B8);
  static const Color darkMuted = Color(0xFF475569);
  static const Color darkBorder = Color(0xFF1E293B);
  static const Color darkGlass = Color(0x14FFFFFF);
  static const Color darkInputBg = Color(0xFF1E293B);

  // ─── Semantic ────────────────────────────────────
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFF34D399);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerLight = Color(0xFFF87171);
  static const Color info = Color(0xFF3B82F6);

  // ─── Helpers ─────────────────────────────────────
  static Color glass(bool isDark) => isDark ? darkGlass : lightGlass;
  static Color card(bool isDark) => isDark ? darkCard : lightCard;
  static Color bg(bool isDark) => isDark ? darkBg : lightBg;
  static Color text(bool isDark) => isDark ? darkText : lightText;
  static Color subtext(bool isDark) => isDark ? darkSubtext : lightSubtext;
  static Color muted(bool isDark) => isDark ? darkMuted : lightMuted;
  static Color border(bool isDark) => isDark ? darkBorder : lightBorder;
  static Color inputBg(bool isDark) => isDark ? darkInputBg : lightInputBg;
  static List<Color> gradient(bool isDark) =>
      isDark ? darkCardGradient : cardGradient;
}

/// Spacing constants (4px base grid)
class Spacing {
  Spacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 40;
  static const double massive = 48;
}

/// Border radius constants
class Radii {
  Radii._();
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double pill = 100;
}
