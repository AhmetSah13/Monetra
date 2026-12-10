import 'package:material_ui/material_ui.dart';

abstract final class Brand {
  static const navy = Color(0xFF0B1B33);
  static const emerald = Color(0xFF34D399);
  static const emeraldDeep = Color(0xFF047857);
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: Brand.emeraldDeep,
        brightness: brightness,
      ).copyWith(
        primary: dark ? Brand.emerald : Brand.emeraldDeep,
        onPrimary: dark ? Brand.navy : Colors.white,
        secondaryContainer: dark
            ? const Color(0xFF123B3A)
            : const Color(0xFFD5F2E6),
        onSecondaryContainer: dark ? const Color(0xFFA7F3D0) : Brand.navy,
        surface: dark ? const Color(0xFF081222) : const Color(0xFFF3F6FA),
        surfaceContainerLow: dark ? const Color(0xFF101D33) : Colors.white,
        surfaceContainer: dark ? const Color(0xFF101D33) : Colors.white,
        surfaceContainerHigh: dark ? const Color(0xFF16263F) : Colors.white,
        surfaceContainerHighest: dark
            ? const Color(0xFF1D2F4B)
            : const Color(0xFFE6ECF3),
        onSurface: dark ? const Color(0xFFE8EEF7) : Brand.navy,
        onSurfaceVariant: dark
            ? const Color(0xFFA3B2C8)
            : const Color(0xFF52627A),
        outlineVariant: dark
            ? const Color(0xFF24364F)
            : const Color(0xFFDDE4ED),
        error: dark ? const Color(0xFFFB8A8A) : const Color(0xFFC0343C),
      );
  final radius = BorderRadius.circular(16);
  final base = ThemeData(colorScheme: scheme, brightness: brightness);
  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: base.textTheme.headlineSmall?.copyWith(
        fontSize: 24,
        color: scheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLow,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: .5),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide.none,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: dark ? scheme.surfaceContainerHigh : scheme.surface,
      showDragHandle: true,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      indicatorColor: scheme.secondaryContainer,
      height: 72,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

extension ThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  Color get incomeColor => colors.primary;
  Color get expenseColor => colors.error;
}
