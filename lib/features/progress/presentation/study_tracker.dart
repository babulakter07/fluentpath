import 'dart:async';

import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/progress/data/study_providers.dart';
import 'package:fluentpath/features/progress/domain/activity_repository.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Times one screen visit and logs it only if the learner did something.
///
/// Time in the background does not count. Leaving the app saves the work done
/// so far, because Android may close it without disposing the screen.
class StudyTracker {
  StudyTracker(WidgetRef ref, this._activity)
    : _repository = ref.read(activityRepositoryProvider),
      _revision = ref.read(learnerDataRevisionProvider.notifier) {
    _lifecycle = AppLifecycleListener(onHide: _onHide, onShow: _watch.start);
  }

  final String _activity;

  // Captured up front: ref cannot be used while a widget is being disposed.
  final ActivityRepository _repository;
  final LearnerDataRevision _revision;
  late final AppLifecycleListener _lifecycle;

  DateTime _startedAt = DateTime.now();
  final Stopwatch _watch = Stopwatch()..start();
  int? _profileId;

  void didSomething(int profileId) => _profileId = profileId;

  void _onHide() {
    _watch.stop();
    // A visit too short to count yet is kept, so it can continue on return.
    if (StudyTime.countable(_watch.elapsed) > 0) unawaited(finish());
  }

  /// Safe to call more than once; each activity is logged only once.
  Future<void> finish() async {
    final profileId = _profileId;
    if (profileId == null) return;
    _profileId = null;
    final startedAt = _startedAt;
    final elapsed = _watch.elapsed;
    _startedAt = DateTime.now();
    _watch.reset();
    try {
      await _repository.logStudy(
        profileId,
        activity: _activity,
        startedAt: startedAt,
        elapsed: elapsed,
      );
      // Runs after the await, so never while the widget tree is tearing down.
      _revision.bump();
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
    }
  }

  /// Call from the screen's dispose.
  void close() {
    _lifecycle.dispose();
    unawaited(finish());
  }
}
