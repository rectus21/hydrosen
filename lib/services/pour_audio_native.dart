import 'dart:io';

import 'package:audioplayers/audioplayers.dart';

class PourAudio {
  AudioPlayer? _player;

  Future<void> play(String file) async {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    final player = _player ??= AudioPlayer();
    await player.stop();
    if (_player == null) return;
    await player.play(
      AssetSource('audio/$file'),
      volume: .64,
      ctx: AudioContext(
        android: const AudioContextAndroid(
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.assistanceSonification,
          audioFocus: AndroidAudioFocus.none,
        ),
        iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
      ),
    );
  }

  Future<void> dispose() async {
    final player = _player;
    _player = null;
    await player?.dispose();
  }
}
