import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/speech_practice/data/speaking_providers.dart';
import 'package:fluentpath/features/speech_practice/data/voice_recorder.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Record yourself, play it back, delete it. Separate from speech recognition
/// because Android gives the microphone to only one of them at a time.
class RecordingPanel extends ConsumerStatefulWidget {
  const RecordingPanel({
    required this.enabled,
    required this.onRecordingChanged,
    super.key,
  });

  /// True while the microphone is being used to record.
  final ValueChanged<bool> onRecordingChanged;

  /// False while speech recognition is using the microphone.
  final bool enabled;

  @override
  ConsumerState<RecordingPanel> createState() => _RecordingPanelState();
}

class _RecordingPanelState extends ConsumerState<RecordingPanel>
    with AutomaticKeepAliveClientMixin {
  late final VoiceRecorder _recorder;
  bool _recording = false;
  bool _recorded = false;
  bool _busy = false;

  /// Scrolling the panel out of view must not throw the recording away.
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // Read here because ref cannot be used while disposing.
    _recorder = ref.read(voiceRecorderProvider);
  }

  @override
  void dispose() {
    _recorder.discard();
    super.dispose();
  }

  Future<void> _toggle() async {
    final messenger = ScaffoldMessenger.of(context);
    final unavailable = AppLocalizations.of(context).recordingUnavailable;
    setState(() => _busy = true);
    if (_recording) {
      final saved = await _recorder.stop();
      if (!mounted) return;
      widget.onRecordingChanged(false);
      setState(() {
        _recording = false;
        _recorded = saved;
      });
    } else {
      // Reported before starting, so recognition cannot begin meanwhile.
      widget.onRecordingChanged(true);
      final started = await _recorder.start();
      if (!mounted) {
        // The screen closed while starting: release the microphone.
        await _recorder.discard();
        return;
      }
      if (!started) widget.onRecordingChanged(false);
      if (!started) {
        messenger.showSnackBar(SnackBar(content: Text(unavailable)));
      }
      setState(() {
        _recording = started;
        _recorded = false;
      });
    }
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        AppButton(
          label: _recording ? l10n.stopRecording : l10n.recordYourself,
          icon: _recording ? Icons.stop : Icons.fiber_manual_record,
          variant: AppButtonVariant.secondary,
          onPressed: _busy || !widget.enabled ? null : _toggle,
        ),
        if (_recorded) ...[
          AppButton(
            label: l10n.playRecording,
            icon: Icons.play_arrow,
            variant: AppButtonVariant.text,
            onPressed: _recorder.play,
          ),
          AppButton(
            label: l10n.deleteRecording,
            icon: Icons.delete_outline,
            variant: AppButtonVariant.text,
            onPressed: () async {
              await _recorder.discard();
              if (mounted) setState(() => _recorded = false);
            },
          ),
        ],
      ],
    );
  }
}
