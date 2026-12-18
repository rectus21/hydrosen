import 'dart:async';

import 'pour_audio_native.dart'
    if (dart.library.js_interop) 'pour_audio_web.dart';

/// Playback must never hold up a water entry or queue stale sounds.
class PourSound {
  final _audio = PourAudio();
  bool _busy = false;
  bool _closed = false;

  static String asset(int ml) => ml >= 350 ? 'pour.wav' : 'sip.wav';

  Future<void> play(int ml, {required bool enabled}) async {
    if (!enabled || ml <= 0 || _busy || _closed) return;
    _busy = true;
    try {
      await _audio.play(asset(ml));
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
