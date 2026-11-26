import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bumped after learner data changes. Providers that read learner data watch it
/// so every screen refreshes.
final learnerDataRevisionProvider = NotifierProvider<LearnerDataRevision, int>(
  LearnerDataRevision.new,
);

class LearnerDataRevision extends Notifier<int> {
  @override
  int build() => 0;

  /// Safe to call after disposal, as a save may outlive the app's widget tree.
  void bump() {
    if (ref.mounted) state++;
  }
}
