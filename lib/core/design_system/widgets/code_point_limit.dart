import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Limits text by Unicode code points, the unit the database and validators
/// count. `TextField.maxLength` counts visible characters, and one Bangla
/// character is often several code points.
class CodePointLimitFormatter extends TextInputFormatter {
  CodePointLimitFormatter(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.runes.length <= max) return newValue;
    // Typing into a full field changes nothing. A long paste is cut.
    if (oldValue.text.runes.length == max) return oldValue;
    final text = String.fromCharCodes(newValue.text.runes.take(max));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// A "used / allowed" counter in the same unit.
InputCounterWidgetBuilder codePointCounter(
  TextEditingController controller,
  int max,
) =>
    (context, {required currentLength, required isFocused, maxLength}) => Text(
      '${controller.text.runes.length}/$max',
      style: Theme.of(context).textTheme.bodySmall,
    );
