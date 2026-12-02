import 'package:fluentpath/features/communication/domain/scenario.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final scenariosProvider = FutureProvider<List<Scenario>>(
  (ref) async => parseScenarios(await rootBundle.loadString(scenariosAsset)),
);
