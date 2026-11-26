import 'package:fluentpath/app/bootstrap.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Runs on a real device or emulator with the real database and preferences:
///   flutter test integration_test
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the app launches and every tab opens', (tester) async {
    await bootstrap();
    await tester.pumpAndSettle();

    final destinations = find.byType(NavigationDestination);
    expect(destinations, findsNWidgets(5));

    for (var index = 0; index < 5; index++) {
      await tester.tap(destinations.at(index));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
