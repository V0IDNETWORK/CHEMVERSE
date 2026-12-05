import 'package:material_ui/material_ui.dart';

class ChemverseTheme {
  static const Color cyan = Color(0xFF38D9E6);
  static const Color violet = Color(0xFF9B8CFF);
  static const Color mint = Color(0xFF76D6A4);
  static const Color amber = Color(0xFFFFC66D);
  static const Color ink = Color(0xFF080E1B);

  static ThemeData dark() {
    const background = Color(0xFF090F1D);
    const surface = Color(0xFF111A2B);
    const surfaceHigh = Color(0xFF17243A);
    const text = Color(0xFFEAF2FF);
    const muted = Color(0xFF91A0B7);
    const outline = Color(0xFF2A3850);
    final scheme = ColorScheme.fromSeed(
      seedColor: cyan,
      brightness: Brightness.dark,
    ).copyWith(
      primary: cyan,
      onPrimary: const Color(0xFF06111E),
      secondary: violet,
      onSecondary: const Color(0xFF100D25),
      tertiary: mint,
      surface: surface,
      surfaceContainerHighest: surfaceHigh,
      onSurface: text,
      outline: outline,
      outlineVariant: const Color(0xFF202D43),
      error: const Color(0xFFFF7C86),
      onError: const Color(0xFF2B090D),
      surfaceTint: Colors.transparent,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      visualDensity: VisualDensity.standard,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF202D43)),
        ),
      ),
      inputDecorationTheme: _inputDecoration(
        fill: const Color(0xFF121D30),
        border: outline,
        focused: cyan,
        hint: muted,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 46),
          side: const BorderSide(color: outline),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: cyan.withValues(alpha: 0.15),
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
              fontSize: 11,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w800
                  : FontWeight.w500,
              color: states.contains(WidgetState.selected) ? cyan : muted,
            )),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: background,
        indicatorColor: Color(0x2638D9E6),
        selectedIconTheme: IconThemeData(color: cyan),
        unselectedIconTheme: IconThemeData(color: muted),
      ),
      tabBarTheme: const TabBarThemeData(
        dividerColor: Colors.transparent,
        labelStyle: TextStyle(fontWeight: FontWeight.w800),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF26334A),
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: surfaceHigh,
        contentTextStyle: const TextStyle(color: text),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -0.8, height: 1.16),
        headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.4, height: 1.2),
        titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, height: 1.25),
        titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.3),
        bodyMedium: TextStyle(fontSize: 14, height: 1.6),
        bodySmall: TextStyle(fontSize: 12, height: 1.5),
      ),
    );
  }

  static ThemeData light() {
    const background = Color(0xFFF3F6FB);
    const surface = Color(0xFFFFFFFF);
    const text = Color(0xFF162234);
    const muted = Color(0xFF66758B);
    const outline = Color(0xFFD9E1EC);
    const primary = Color(0xFF087F91);
    const secondary = Color(0xFF6556BB);
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: primary,
      onPrimary: Colors.white,
      secondary: secondary,
      onSecondary: Colors.white,
      tertiary: const Color(0xFF24885D),
      surface: surface,
      surfaceContainerHighest: const Color(0xFFE8EEF6),
      onSurface: text,
      outline: outline,
      outlineVariant: const Color(0xFFE8EDF4),
      error: const Color(0xFFB32635),
      surfaceTint: Colors.transparent,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      visualDensity: VisualDensity.standard,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: outline),
        ),
      ),
      inputDecorationTheme: _inputDecoration(
        fill: surface,
        border: outline,
        focused: primary,
        hint: muted,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 46),
          side: const BorderSide(color: outline),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primary.withValues(alpha: 0.11),
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
              fontSize: 11,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w800
                  : FontWeight.w500,
              color: states.contains(WidgetState.selected) ? primary : muted,
            )),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: background,
        indicatorColor: Color(0x1A087F91),
        selectedIconTheme: IconThemeData(color: primary),
        unselectedIconTheme: IconThemeData(color: muted),
      ),
      tabBarTheme: const TabBarThemeData(
        dividerColor: Colors.transparent,
        labelStyle: TextStyle(fontWeight: FontWeight.w800),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
      ),
      dividerTheme: const DividerThemeData(color: outline, thickness: 1, space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF202D43),
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -0.8, height: 1.16),
        headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.4, height: 1.2),
        titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, height: 1.25),
        titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.3),
        bodyMedium: TextStyle(fontSize: 14, height: 1.6),
        bodySmall: TextStyle(fontSize: 12, height: 1.5),
      ),
    );
  }

  static InputDecorationTheme _inputDecoration({
    required Color fill,
    required Color border,
    required Color focused,
    required Color hint,
  }) {
    OutlineInputBorder outline(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );

    return InputDecorationTheme(
      filled: true,
      fillColor: fill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      border: outline(border),
      enabledBorder: outline(border),
      focusedBorder: outline(focused, width: 1.6),
      errorBorder: outline(const Color(0xFFCE5965)),
      focusedErrorBorder: outline(const Color(0xFFCE5965), width: 1.6),
      hintStyle: TextStyle(color: hint, fontSize: 13),
      labelStyle: TextStyle(color: hint, fontSize: 13),
    );
  }
}
