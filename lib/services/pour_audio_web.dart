import 'dart:js_interop';

import 'package:web/web.dart' as web;

class PourAudio {
  final _clips = <String, web.HTMLAudioElement>{};
  web.HTMLAudioElement? _current;

  Future<void> play(String file) async {
    final clip = _clips.putIfAbsent(
      file,
      () => web.HTMLAudioElement()
        ..src = 'assets/assets/audio/$file'
        ..volume = .64,
    );
    _current?.pause();
    _current = clip;
    clip.currentTime = 0;
    await clip.play().toDart;
  }

  Future<void> dispose() async {
    _current?.pause();
    _clips.clear();
  }
}
