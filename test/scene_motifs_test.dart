import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/thermos/celebration_painter.dart';
import 'package:hydrosen/features/thermos/celebrations/scene_motifs.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';

void main() {
  test('Panda dışındaki her temanın iki farklı sahne efekti var', () {
    final ids = ThermosTheme.all.map((theme) => theme.id).toSet()
      ..remove('panda');
    expect(sceneMotifs.keys.toSet(), ids);
    for (final entry in sceneMotifs.entries) {
      expect(entry.value.$1, isNot(entry.value.$2), reason: entry.key);
    }
  });

  for (final theme in ThermosTheme.all) {
    test('${theme.name} iki biçimde gündüz ve gece çizilir', () {
      for (final shape in ThermosShape.values) {
        for (final t in [0.0, .2, .5, .8, 1.0]) {
          final recorder = PictureRecorder();
          final canvas = Canvas(recorder);
          final day = CelebrationPainter(theme: theme, shape: shape, t: t);
          final night = CelebrationPainter(
            theme: theme,
            shape: shape,
            t: t,
            night: true,
          );
          expect(night.shouldRepaint(day), isTrue);
          for (final painter in [day, night]) {
            painter.paint(canvas, const Size(440, 504));
            expect(canvas.getSaveCount(), 1);
          }
          recorder.endRecording().dispose();
        }
      }
    });
  }
}
