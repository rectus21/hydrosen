import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/app/live_sky.dart';
import 'package:hydrosen/app/theme_scene.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';

Future<List<int>> pixels(String theme, double hour, double phase) async {
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  LiveSky.paint(c, const Size(393, 852), theme, hour, phase);
  final pic = rec.endRecording();
  final img = await pic.toImage(393, 852);
  final bytes = await img.toByteData();
  img.dispose();
  pic.dispose();
  return bytes!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Yapraklar, bulutlar ve yıldızlar hareket eder, döngü kesintisizdir',
    () async {
      for (final (id, hour) in [
        ('panda', 13.0),
        ('klasik', 13.0),
        ('astronot', 23.0),
      ]) {
        final first = await pixels(id, hour, 0);
        final next = await pixels(id, hour, .11);
        final last = await pixels(id, hour, 1);
        int changed = 0, seam = 0;
        for (var i = 3; i < first.length; i += 4) {
          if ((first[i] - next[i]).abs() > 10) changed++;
          if ((first[i] - last[i]).abs() > 10) seam++;
        }
        expect(changed, greaterThan(200), reason: id);
        expect(seam, lessThan(10), reason: id);
      }
    },
  );
  test('Gece göktaşı belirir, su altında gökyüzü çizilmez', () async {
    final stars = await pixels('astronot', 23, .10);
    final none = await pixels('ahtapot', 13, .10);
    expect(none.any((v) => v != 0), isFalse);
    final x = (393 * (.98 - .35 * (.10 - .035) / .135)).floor();
    final y = (852 * (.15 + .10 - .035)).floor();
    expect(stars[4 * (393 * y + x) + 3], greaterThan(200));
  });
  testWidgets('Gece teması hareket eder, hareket azaltılınca durur', (
    tester,
  ) async {
    Widget scene(bool reduce) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: ThemeScene(
          theme: ThermosTheme.byId('gece'),
          child: const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpWidget(scene(false));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpWidget(scene(true));
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 2),
    );
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pumpWidget(const SizedBox());
  });
}
