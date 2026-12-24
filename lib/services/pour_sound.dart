import 'dart:async';

import '../features/thermos/thermos_theme.dart';

import 'pour_audio_native.dart'
    if (dart.library.js_interop) 'pour_audio_web.dart';

/// Playback must never hold up a water entry or queue stale sounds.
class PourSound {
  final _audio = PourAudio();
  bool _busy = false;
  bool _closed = false;

  static String asset(int ml) => ml >= 350 ? 'pour.wav' : 'sip.wav';

  static final _goals = {
    for (final theme in ThermosTheme.all) theme.id: 'goal_${theme.id}.wav',
  };

  static String cue(int ml, String? goalTheme) =>
      _goals[goalTheme] ?? asset(ml);

  Future<void> play(int ml, {required bool enabled, String? goalTheme}) async {
    if (!enabled || ml <= 0 || _busy || _closed) return;
    _busy = true;
    try {
      await _audio.play(cue(ml, goalTheme));
    } catch (_) {
      // Audio unavailable (e.g. autoplay blocked). The visual still runs.
    } finally {
      _busy = false;
    }
  }

  void dispose() {
    _closed = true;
    unawaited(_audio.dispose().catchError((Object _) {}));
  }
}
