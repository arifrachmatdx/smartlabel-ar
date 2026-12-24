import 'package:flutter/material.dart';

/// Palet warna aplikasi — mengikuti logo IWU (ungu magenta + gold).
abstract final class AppColors {
  /// Ungu magenta utama dari shield logo IWU.
  static const Color primary = Color(0xFFA01080);
  static const Color primaryDark = Color(0xFF6B0D58);
  static const Color primaryLight = Color(0xFFC41098);

  /// Ungu lebih gelap untuk variasi gradien.
  static const Color secondary = Color(0xFF701070);

  /// Gold/oranye dari border logo IWU.
  static const Color accent = Color(0xFFE08010);
  static const Color accentLight = Color(0xFFFFD54F);
  static const Color accentMuted = Color(0xFFFFE082);

  static const Color background = Color(0xFFFAF6F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF3EBF1);

  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF2A1528);
  static const Color onSurfaceVariant = Color(0xFF6B5568);
  static const Color outline = Color(0xFFE2D5DE);

  static const Color statusFound = Color(0xFF15803D);
  static const Color statusFoundBg = Color(0xFFDCFCE7);
  static const Color statusMissing = Color(0xFF64748B);
  static const Color statusMissingBg = Color(0xFFF1F5F9);
  static const Color statusVerify = Color(0xFFE08010);
  static const Color statusVerifyBg = Color(0xFFFFF4E5);

  /// Latar gelap untuk bar logo & native splash.
  static const Color logoBar = Color(0xFF1A0B1E);
}
