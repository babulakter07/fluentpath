import 'dart:math' as math;

import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

Widget _host(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: child),
);

void main() {
  group('color contrast meets WCAG AA (4.5:1)', () {
    for (final MapEntry(key: name, value: scheme) in {
      'light': AppColors.light,
      'dark': AppColors.dark,
    }.entries) {
      test(name, () {
        final pairs = {
          'primary': (scheme.primary, scheme.onPrimary),
          'secondary': (scheme.secondary, scheme.onSecondary),
          'surface': (scheme.surface, scheme.onSurface),
          'surface variant text': (scheme.surface, scheme.onSurfaceVariant),
          'primary on surface': (scheme.surface, scheme.primary),
          'error': (scheme.error, scheme.onError),
        };
        for (final MapEntry(key: pair, value: (back, front)) in pairs.entries) {
          expect(
            _contrast(back, front),
            greaterThanOrEqualTo(4.5),
            reason: pair,
          );
        }
      });
    }
  });

  testWidgets('AppButton ignores presses while loading', (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      _host(
        AppButton(label: 'Save', isLoading: true, onPressed: () => presses++),
      ),
    );

    await tester.tap(find.text('Save'));

    expect(presses, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('AppProgressIndicator makes invalid values safe', (tester) async {
    for (final (input, expected) in [
      (-1.0, 0.0),
      (0.5, 0.5),
      (2.0, 1.0),
      (double.nan, 0.0),
    ]) {
      await tester.pumpWidget(
        _host(AppProgressIndicator(value: input, semanticsLabel: 'Lesson')),
      );

      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, expected, reason: '$input');
    }
  });

  testWidgets('AppTextField shows validation errors', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      _host(
        Form(
          key: formKey,
          child: AppTextField(
            label: 'Name',
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Required' : null,
          ),
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();

    expect(find.text('Required'), findsOneWidget);
  });

  testWidgets('confirm dialog is true only for the confirm button', (
    tester,
  ) async {
    final results = <bool>[];
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => AppButton(
            label: 'Open',
            onPressed: () async => results.add(
              await showAppConfirmDialog(
                context,
                title: 'Delete history?',
                message: 'This cannot be undone.',
                confirmLabel: 'Delete',
                cancelLabel: 'Cancel',
                isDestructive: true,
              ),
            ),
          ),
        ),
      ),
    );

    Future<void> openAndTap(Future<void> Function() action) async {
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await action();
      await tester.pumpAndSettle();
    }

    await openAndTap(() => tester.tap(find.text('Delete')));
    await openAndTap(() => tester.tap(find.text('Cancel')));
    await openAndTap(() => tester.tapAt(const Offset(5, 5)));

    expect(results, [true, false, false]);
  });
}
