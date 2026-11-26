import 'package:fluentpath/app/bootstrap.dart';
import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/profile/presentation/goal_fields.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Runs on a real device or emulator with the real database and preferences:
///   flutter test integration_test
///
/// It creates a profile if none exists. Run it on a test installation, not one
/// holding progress you care about.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('launch, onboard if needed, and open every tab', (tester) async {
    await bootstrap();
    await tester.pumpAndSettle(const Duration(seconds: 1));

    if (find.byType(NavigationBar).evaluate().isEmpty) {
      final l10n = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );
      Future<void> press(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Future<void> next() =>
          press(find.widgetWithText(AppButton, l10n.actionContinue));

      await next(); // welcome
      await next(); // language
      await press(
        find.descendant(
          of: find.byType(GoalPicker),
          matching: find.byType(CheckboxListTile).first,
        ),
      );
      await next(); // goals
      await next(); // daily time
      await tester.enterText(find.byType(TextFormField), 'Tester');
      await tester.pumpAndSettle();
      await next(); // name
      await press(find.widgetWithText(AppButton, l10n.placementSkip));
      await press(find.widgetWithText(AppButton, l10n.startLearning));
    }

    final destinations = find.byType(NavigationDestination);
    expect(destinations, findsNWidgets(5));
    for (var index = 0; index < 5; index++) {
      await tester.tap(destinations.at(index));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
