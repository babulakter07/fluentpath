import 'package:material_ui/material_ui.dart';

/// Type scale adjustments on top of Material 3.
///
/// No custom font is set: the platform fonts (Roboto and Noto Sans Bengali on
/// Android) work offline and cover both Latin and Bangla. Line heights are a
/// little generous because Bangla vowel signs extend above and below the line.
abstract final class AppTypography {
  static TextTheme apply(TextTheme base) {
    return base.copyWith(
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        height: 1.35,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        height: 1.5,
      ),
      bodyLarge: base.bodyLarge?.copyWith(height: 1.6),
      bodyMedium: base.bodyMedium?.copyWith(height: 1.6),
    );
  }
}
