import 'package:material_ui/material_ui.dart';

enum AppThemeMode { light, dark }

class AppColors {
  AppColors._();

  /// Set this to `AppThemeMode.light` or `AppThemeMode.dark`
  /// to switch the entire app's color palette.
  static AppThemeMode theme = AppThemeMode.light;

  static bool get isDark => theme == AppThemeMode.dark;

  // ---------------------------------------------------------------------------
  // BRAND & ACCENT COLORS
  // ---------------------------------------------------------------------------
  static const Color primary = Color(0xFF1A56DB);
  static const Color primaryDark = Color(0xFF1E3A8A);
  static const Color primaryLight = Color(0xFF2563EB);
  static const Color whatsapp = Color(0xFF25D366);

  /// Gradient used for the "NeuroERP" / brand highlight text in the hero
  /// Gradient matching the ETHIORP logo
  static const LinearGradient brandGradient = LinearGradient(
    colors: [
      Color(0xFF006B38), // Deep green (E)
      Color(0xFF8AA823), // Olive green (T/H)
      Color(0xFFF5B700), // Gold/Yellow (I)
      Color(0xFFEB6B13), // Orange (O/R)
      Color(0xFFD62828), // Red (P)
    ],
  );

  // ---------------------------------------------------------------------------
  // BACKGROUNDS & SURFACES
  // ---------------------------------------------------------------------------
  /// Main page scaffold background
  static Color get background =>
      isDark ? const Color(0xFF0F172A) : const Color(0xFFF4F7FE);

  /// Sticky top navigation bar & footer background
  static Color get navBar =>
      isDark ? const Color(0xFF1E293B) : const Color(0xFFFFFFFF);

  /// Cards, FAQ tiles, feature boxes, and containers
  static Color get surface =>
      isDark ? const Color(0xFF1E293B) : const Color(0xFFFFFFFF);

  /// Subtle tinted surface (dashboard sidebar, input fields, secondary panels)
  static Color get surfaceSecondary =>
      isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);

  /// TextField fill color
  static Color get inputFill =>
      isDark ? const Color(0xFF334155) : const Color(0xFFF3F4F6);

  /// Icon badge & illustration placeholder background
  static Color get iconBadgeBg =>
      isDark ? const Color(0xFF1E3A5F) : const Color(0xFFEFF6FF);

  /// Active dashboard sidebar pill background
  static Color get activePillBg =>
      isDark ? const Color(0xFF1E3A8A) : const Color(0xFFDBEAFE);

  /// Hero section vertical gradient
  static LinearGradient get heroGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: isDark
        ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
        : [const Color(0xFFFFFFFF), const Color(0xFFF0F4FF)],
  );

  // ---------------------------------------------------------------------------
  // TEXT & ICON COLORS
  // ---------------------------------------------------------------------------
  /// Headings, titles, and primary body text
  static Color get textPrimary =>
      isDark ? const Color(0xFFF8FAFC) : const Color(0xFF111827);

  /// Nav links & secondary labels
  static Color get textSecondary =>
      isDark ? const Color(0xFFCBD5E1) : const Color(0xFF374151);

  /// Subtitles, descriptions, captions, and footer text
  static Color get textMuted =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF6B7280);

  /// TextField hint text
  static Color get textHint =>
      isDark ? const Color(0xFF64748B) : const Color(0xFF9CA3AF);

  /// Text/icons placed on top of `primary` blue buttons or highlighted cards
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnPrimaryMuted = Color(0xB3FFFFFF); // Colors.white70

  // ---------------------------------------------------------------------------
  // BORDERS, DIVIDERS & SHADOWS
  // ---------------------------------------------------------------------------
  /// Standard card, pill, and button outline border
  static Color get border =>
      isDark ? const Color(0xFF334155) : const Color(0xFFE5E7EB);

  /// Slightly stronger border (dashboard frame, architecture center node)
  static Color get borderStrong =>
      isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1);

  /// Curved connector lines in the Trust Diagram
  static Color get connectorLine =>
      isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1);

  /// Soft drop shadow color for navbar and dashboard frame
  static Color get shadow => isDark
      ? Colors.black.withValues(alpha: 0.35)
      : const Color(0xFF1E3A8A).withValues(alpha: 0.08);

  // ---------------------------------------------------------------------------
  // HELPER TO TOGGLE THEME
  // ---------------------------------------------------------------------------
  static void toggleTheme() {
    theme = isDark ? AppThemeMode.light : AppThemeMode.dark;
  }
}
