import 'package:material_ui/material_ui.dart';

/// Every colour, radius, text style and button style of the app lives here.
/// Change these values to apply your own brand; screens read them from the
/// theme and need no edits.
class AppColors {
  static const Color primary = Color(0xFF2457C5);
  static const Color accent = Color(0xFFF57C00); // Buy Now, deals
  static const Color success = Color(0xFF1B8A3E); // savings, ratings, COD
  static const Color danger = Color(0xFFC62828);
  static const Color express = Color(0xFF6A3FD1);
  static const Color star = Color(0xFFF2A900);
  static const Color onStrong = Colors.white;

  static const Color lightBackground = Color(0xFFF3F4F7);
  static const Color lightSurface = Colors.white;
  static const Color darkBackground = Color(0xFF111315);
  static const Color darkSurface = Color(0xFF1C1F22);

  /// Soft backgrounds for product placeholders, one per category.
  static const Map<String, Color> categoryTints = <String, Color>{
    'groceries': Color(0xFF3E8E41),
    'electronics': Color(0xFF2457C5),
    'fashion': Color(0xFFC2487A),
    'mobile': Color(0xFF00838F),
    'home': Color(0xFFB26A00),
    'care': Color(0xFF7B4FC9),
  };
}

class AppRadius {
  static const double small = 6;
  static const double medium = 10;
  static const double large = 16;
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

class AppTheme {
  static const String? fontFamily = null; // Set to your font family name.

  static ThemeData get light =>
      _build(Brightness.light, AppColors.lightBackground, AppColors.lightSurface);

  static ThemeData get dark =>
      _build(Brightness.dark, AppColors.darkBackground, AppColors.darkSurface);

  static ThemeData _build(Brightness brightness, Color background, Color surface) {
    final bool isDark = brightness == Brightness.dark;
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
    ).copyWith(
      primary: isDark ? const Color(0xFF9DB8FF) : AppColors.primary,
      surface: surface,
    );

    final RoundedRectangleBorder buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.medium),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 46),
          shape: buttonShape,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 46),
          shape: buttonShape,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        isDense: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.large)),
        ),
      ),
    );
  }
}
