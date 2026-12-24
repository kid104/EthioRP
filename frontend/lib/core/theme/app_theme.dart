import 'package:material_ui/material_ui.dart';

/// Centralized color palette for EthioRP.
/// Change these constants to experiment with new themes across all modules.
class AppTheme {
  AppTheme._();

  // ---------------------------------------------------------------------------
  // BRAND & PRIMARY ACCENTS
  // ---------------------------------------------------------------------------
  /// Main brand action color (buttons, active tabs, selected borders, links)
  static const Color primaryBlue = Color(0xFF1D4ED8);

  /// Soft brand tint (active filter pills, tag chips, hover highlights)
  static const Color primaryBlueLight = Color(0xFFEFF6FF);

  /// Secondary bright blue accent (links, icons, chart highlights)
  static const Color accentBlue = Color(0xFF2563EB);

  // ---------------------------------------------------------------------------
  // BACKGROUNDS & SURFACES
  // ---------------------------------------------------------------------------
  /// Main page scaffold background behind cards and tables
  static const Color bgTint = Color(0xFFF4F7FE);

  /// Elevated card, table, dialog, and sidebar background
  static const Color surface = Colors.white;

  /// Subtle neutral fill (table headers, chips, inactive input backgrounds)
  static const Color surfaceMuted = Color(0xFFF3F4F6);

  /// Fully transparent color for unselected tiles and overlays
  static const Color transparent = Colors.transparent;

  /// Semi-transparent backdrop behind drawers and modals
  static const Color modalScrim = Color(0x2E000000);

  // ---------------------------------------------------------------------------
  // TEXT & ICON COLORS
  // ---------------------------------------------------------------------------
  /// Primary headings, titles, and body text
  static const Color textDark = Color(0xFF0F172A);

  /// Secondary labels, subtitles, table headers, and muted icons
  static const Color textMuted = Color(0xFF64748B);

  /// Faint helper text, placeholders, and disabled icons
  static const Color textSubtle = Color(0xFF94A3B8);

  /// Text and icons rendered on top of dark/primary colored buttons & bars
  static const Color textOnPrimary = Colors.white;

  // ---------------------------------------------------------------------------
  // BORDERS & DIVIDERS
  // ---------------------------------------------------------------------------
  /// Standard card, panel, and input outline border
  static const Color borderLight = Color(0xFFE2E8F0);

  /// Stronger border for focused/emphasized dividers and outlines
  static const Color borderStrong = Color(0xFFCBD5E1);

  // ---------------------------------------------------------------------------
  // STATUS & FEEDBACK COLORS
  // ---------------------------------------------------------------------------
  /// Destructive actions, delete icons, logout button, and error states
  static const Color danger = Color(0xFFDC2626);

  /// Warning badges, pending indicators, and caution icons
  static const Color warning = Color(0xFFD97706);

  /// Success badges, active/verified indicators, and positive actions
  static const Color success = Color(0xFF16A34A);

  // ---------------------------------------------------------------------------
  // THEME DATA
  // ---------------------------------------------------------------------------
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: bgTint,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBlue,
        primary: primaryBlue,
        surface: surface,
        error: danger,
      ),
      fontFamily: 'Roboto',
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        width: 420,
        backgroundColor: textDark,
        contentTextStyle: const TextStyle(
          color: textOnPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        elevation: 6,
      ),
    );
  }
}
