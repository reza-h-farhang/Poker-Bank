import 'package:material_ui/material_ui.dart';

/// Premium, minimal ledger themes. Colors stay restrained and high-contrast.
abstract final class AppTheme {
  static const Color accent = Color(0xFF2F6BFF);
  static const Color winner = Color(0xFF22C55E);
  static const Color loser = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  static const Color darkBackground = Color(0xFF070B14);
  static const Color darkSurface = Color(0xFF0E1524);
  static const Color darkCard = Color(0xFF151D2E);
  static const Color darkCardAlt = Color(0xFF1A2438);
  static const Color darkMuted = Color(0xFF8B95A8);

  static const Color lightBackground = Color(0xFFF4F6FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightMuted = Color(0xFF5B6578);

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: accent,
      onPrimary: Colors.white,
      secondary: accent,
      onSecondary: Colors.white,
      error: loser,
      onError: Colors.white,
      surface: lightBackground,
      onSurface: Color(0xFF121826),
      onSurfaceVariant: lightMuted,
      outline: Color(0xFFD5DCE8),
      outlineVariant: Color(0xFFE4E9F2),
      surfaceContainerLowest: lightCard,
      surfaceContainerLow: Color(0xFFF8F9FC),
      surfaceContainer: Color(0xFFEEF2F8),
      surfaceContainerHigh: Color(0xFFE7ECF5),
      surfaceContainerHighest: Color(0xFFDDE4F0),
    );
    return _base(scheme, background: lightBackground, card: lightCard);
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: accent,
      onPrimary: Colors.white,
      secondary: accent,
      onSecondary: Colors.white,
      error: loser,
      onError: Colors.white,
      surface: darkBackground,
      onSurface: Color(0xFFF4F7FC),
      onSurfaceVariant: darkMuted,
      outline: Color(0xFF2A3650),
      outlineVariant: Color(0xFF243049),
      surfaceContainerLowest: darkCard,
      surfaceContainerLow: darkSurface,
      surfaceContainer: darkCard,
      surfaceContainerHigh: darkCardAlt,
      surfaceContainerHighest: Color(0xFF22304A),
    );
    return _base(scheme, background: darkBackground, card: darkCard);
  }

  static ThemeData _base(
    ColorScheme scheme, {
    required Color background,
    required Color card,
  }) {
    final radius = BorderRadius.circular(16);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      dividerColor: scheme.outlineVariant,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.brightness == Brightness.dark
            ? darkSurface
            : lightSurface,
        indicatorColor: accent.withValues(alpha: 0.18),
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? accent : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? accent : scheme.onSurfaceVariant,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.brightness == Brightness.dark
            ? darkCardAlt
            : const Color(0xFFF0F3F8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: accent, width: 1.4),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: accent,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicatorColor: accent,
        dividerColor: Colors.transparent,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 15,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
    );
  }
}
