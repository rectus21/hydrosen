import 'dart:typed_data' show Endian;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/features/settings/settings_controller.dart';
import 'package:hydrosen/services/pour_sound.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Dolum sesi varsayılan olarak açık, kapatıldığında saklanır', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = SharedPrefsSettingsRepository();
    final settings = SettingsController(repository: repo);
    addTearDown(settings.dispose);
    await settings.load();
    expect(settings.waterSound, isTrue);
    await settings.setWaterSound(false);
    await settings.setGlassMl(300);
    expect((await repo.load()).waterSound, isFalse);
  });

  test('Every theme has a distinct audible local goal cue', () async {
    final names = <String>{};
    for (final theme in ThermosTheme.all) {
      final cue = PourSound.cue(200, theme.id);
      expect(PourSound.cue(400, theme.id), cue);
      expect(names.add(cue), isTrue);
      expect(cue, 'goal_${theme.id}.wav');
      final bytes = await rootBundle.load('assets/audio/$cue');
      expect(bytes.getUint32(0), 0x52494646);
      expect(bytes.getUint32(24, Endian.little), 44100);
      expect(bytes.getUint16(22, Endian.little), 1);
      expect(bytes.getUint16(34, Endian.little), 16);
      final samples = bytes.getUint32(40, Endian.little) ~/ 2;
      expect(samples / 44100, inInclusiveRange(1.0, 2.6));
      var active = 0;
      for (int i = 0; i < samples; i++) {
        final v = bytes.getInt16(44 + 2 * i, Endian.little).abs();
        if (v > 7250) fail('Peak too loud in $cue');
        if (v > 200) active++;
      }
      expect(active, greaterThan(2205), reason: cue);
    }
    expect(names, hasLength(ThermosTheme.all.length));
    expect(PourSound.cue(200, 'unknown'), 'sip.wav');
    expect(PourSound.cue(200, null), 'sip.wav');
    expect(PourSound.cue(400, null), 'pour.wav');
  });

  test('Kısa ve uzun dolum için yerel WAV dosyaları yüklenir', () async {
    expect(PourSound.asset(349), 'sip.wav');
    expect(PourSound.asset(350), 'pour.wav');
    final durations = <double>[];
    for (final amount in [200, 400]) {
      final bytes = await rootBundle.load(
        'assets/audio/${PourSound.asset(amount)}',
      );
      expect(bytes.getUint32(0), 0x52494646);
      expect(bytes.getUint32(8), 0x57415645);
      expect(bytes.getUint32(24, Endian.little), 44100);
      // Mono PCM16. Keep both sounds audible, brief and free of loud peaks.
      expect(bytes.getUint16(22, Endian.little), 1);
      expect(bytes.getUint16(34, Endian.little), 16);
      expect(bytes.getUint32(36), 0x64617461);
      final samples = bytes.getUint32(40, Endian.little) ~/ 2;
      durations.add(samples / 44100);
      var peak = 0;
      for (var i = 0; i < samples; i++) {
        final value = bytes.getInt16(44 + i * 2, Endian.little).abs();
        if (value > peak) peak = value;
      }
      expect(peak / 32768, inInclusiveRange(.05, .22));
    }
    expect(durations.first, lessThan(durations.last));
    expect(durations.first, greaterThan(1));
    expect(durations.last, lessThanOrEqualTo(1.8));
  });
}
