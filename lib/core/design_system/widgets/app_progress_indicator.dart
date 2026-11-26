import 'package:fluentpath/core/design_system/theme/app_radius.dart';
import 'package:material_ui/material_ui.dart';

/// Determinate progress bar for lessons, goals and similar.
class AppProgressIndicator extends StatelessWidget {
  const AppProgressIndicator({
    required this.value,
    required this.semanticsLabel,
    super.key,
  });

  /// Fraction complete. Out-of-range and NaN values are made safe.
  final double value;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final safeValue = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    return LinearProgressIndicator(
      value: safeValue,
      minHeight: 8,
      borderRadius: AppRadius.smAll,
      semanticsLabel: semanticsLabel,
      semanticsValue: '${(safeValue * 100).round()}%',
    );
  }
}
