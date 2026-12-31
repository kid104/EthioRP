import 'package:material_ui/material_ui.dart';

/// Centralized color palette for EthioRP.
/// Change [isDark] to true (or use [themeMode]) to switch the entire app to dark mode.
class AppTheme {
  AppTheme._();

  // ---------------------------------------------------------------------------
  // THEME TOGGLE
  // ---------------------------------------------------------------------------
  /// Set to `true` for dark mode, `false` for light mode.
  static bool isDark = false;

  /// Reactive notifier if you want to toggle theme at runtime in [EthioRpApp].
  static final ValueNotifier<bool> themeNotifier = ValueNotifier<bool>(isDark);

  static void setDark(bool dark) {
    isDark = dark;
    themeNotifier.value = dark;
  }

  static void toggleTheme() => setDark(!isDark);

  // ---------------------------------------------------------------------------
  // BRAND & PRIMARY ACCENTS
  // ---------------------------------------------------------------------------
  static const Color primaryBlue = Color(0xFF1D4ED8);
  static const Color primaryBlueDark = Color(0xFF1E3A8A);
  static const Color accentBlue = Color(0xFF2563EB);
  static Color get primaryBlueLight =>
      isDark ? const Color(0xFF1E293B) : const Color(0xFFEFF6FF);

  // ---------------------------------------------------------------------------
  // BACKGROUNDS & SURFACES
  // ---------------------------------------------------------------------------
  static Color get bgTint =>
      isDark ? const Color(0xFF0B1120) : const Color(0xFFF4F7FE);

  static Color get surface =>
      isDark ? const Color(0xFF111827) : Colors.white;

  static Color get surfaceMuted =>
      isDark ? const Color(0xFF1E293B) : const Color(0xFFF3F4F6);

  static Color get surfaceAlt =>
      isDark ? const Color(0xFF172033) : const Color(0xFFF8FAFC);

  static const Color transparent = Colors.transparent;
  static const Color modalScrim = Color(0x2E000000);
  static const Color shadowBlack = Colors.black;

  // ---------------------------------------------------------------------------
  // TEXT & ICON COLORS
  // ---------------------------------------------------------------------------
  static Color get textDark =>
      isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);

  static Color get textSecondary =>
      isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);

  static Color get textMuted =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

  static Color get textSubtle =>
      isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8);

  static const Color textOnPrimary = Colors.white;
  static const Color textOnDarkMuted = Colors.white70;

  // ---------------------------------------------------------------------------
  // BORDERS & DIVIDERS
  // ---------------------------------------------------------------------------
  static Color get borderLight =>
      isDark ? const Color(0xFF1F2937) : const Color(0xFFE2E8F0);

  static Color get borderStrong =>
      isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);

  // ---------------------------------------------------------------------------
  // STATUS & FEEDBACK COLORS
  // ---------------------------------------------------------------------------
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerDark = Color(0xFF991B1B);
  static const Color warning = Color(0xFFD97706);
  static const Color warningDark = Color(0xFF92400E);
  static const Color success = Color(0xFF16A34A);
  static const Color successBright = Color(0xFF10B981);
  static const Color infoSky = Color(0xFF0EA5E9);
  static const Color infoSkyLight = Color(0xFF38BDF8);
  static const Color amber = Color(0xFFF59E0B);
  static const Color indigo = Color(0xFF6366F1);
  static const Color purple = Color(0xFF7C3AED);
  static const Color purpleDeep = Color(0xFF9333EA);
  static const Color teal = Color(0xFF0D9488);
  static const Color orange = Color(0xFFEA580C);

  // ---------------------------------------------------------------------------
  // BRAND / LOGO ACCENTS (Ethiopian flag accent palette)
  // ---------------------------------------------------------------------------
  static const Color ethioGreen = Color(0xFF009A44);
  static const Color ethioYellow = Color(0xFFFED100);
  static const Color ethioRed = Color(0xFFD62828);

  // ---------------------------------------------------------------------------
  // THEME DATA
  // ---------------------------------------------------------------------------
  static ThemeData get currentTheme => isDark ? darkTheme : lightTheme;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF4F7FE),
      colorScheme: ColorScheme.fromSeed(
        brightness: Brightness.light,
        seedColor: primaryBlue,
        primary: primaryBlue,
        surface: Colors.white,
        error: danger,
      ),
      fontFamily: 'Roboto',
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        width: 420,
        backgroundColor: const Color(0xFF0F172A),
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

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0B1120),
      colorScheme: ColorScheme.fromSeed(
        brightness: Brightness.dark,
        seedColor: primaryBlue,
        primary: primaryBlue,
        surface: const Color(0xFF111827),
        error: danger,
      ),
      fontFamily: 'Roboto',
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        width: 420,
        backgroundColor: const Color(0xFF1E293B),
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
