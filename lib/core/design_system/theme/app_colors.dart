import 'package:material_ui/material_ui.dart';

/// Brand palette. Widgets should read colors from `Theme.of(context)`;
/// these constants only feed the [ColorScheme]s.
abstract final class AppColors {
  static const Color brandBlue = Color(0xFF1B5BC7);
  static const Color brandTeal = Color(0xFF0B6E66);

  static const Color lightSurface = Color(0xFFF8F9FB);

  static const Color darkPrimary = Color(0xFFADC6FF);
  static const Color darkOnPrimary = Color(0xFF002E6A);
  static const Color darkSecondary = Color(0xFF7DD5CA);
  static const Color darkOnSecondary = Color(0xFF003732);
  static const Color darkSurface = Color(0xFF111418);

  static final ColorScheme light = ColorScheme.fromSeed(seedColor: brandBlue)
      .copyWith(
        primary: brandBlue,
        onPrimary: Colors.white,
        secondary: brandTeal,
        onSecondary: Colors.white,
        surface: lightSurface,
      );

  static final ColorScheme dark =
      ColorScheme.fromSeed(
        seedColor: brandBlue,
        brightness: Brightness.dark,
      ).copyWith(
        primary: darkPrimary,
        onPrimary: darkOnPrimary,
        secondary: darkSecondary,
        onSecondary: darkOnSecondary,
        surface: darkSurface,
      );
}
