import 'dart:ui' as ui;

import 'package:hydrosen/features/thermos/illustrated_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/thermos/character_idle.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:hydrosen/features/thermos/thermos_view.dart';

import 'thermos_slosh_test.dart' show painterOf;

void main() {
  testWidgets(
    'Ear flick preserves the face with both normal and blinking eyes',
    (tester) async {
      await tester.runAsync(() async {
        for (final id in ['tilki', 'kopek', 'tavsan']) {
          await IllustratedArtwork.loadTheme(id);
          final normal = IllustratedArtwork.byId[id]!.normal;
          final blink = await BlinkArtwork.acquire(id);
          try {
            for (final image in [normal, blink!]) {
              final src = IllustratedArtwork.capSourceRect(
                id,
                image,
                happy: false,
              );
              const dst = Rect.fromLTWH(8, 8, 128, 128);
              Future<List<int>> draw(double? phase) async {
                final recorder = ui.PictureRecorder();
                final canvas = Canvas(recorder);
                if (phase == null) {
                  canvas.drawImageRect(
                    image,
                    src,
                    dst,
                    Paint()..filterQuality = FilterQuality.medium,
                  );
                } else {
                  IdleMoment(
                    IdleAction.listen,
                    phase,
                    1,
                  ).drawListening(canvas, id, image, src, dst);
                }
                final pic = recorder.endRecording();
                final frame = await pic.toImage(144, 144);
                final bytes = await frame.toByteData(
                  format: ui.ImageByteFormat.rawRgba,
                );
                frame.dispose();
                pic.dispose();
                return bytes!.buffer.asUint8List();
              }

              final original = await draw(null);
              for (final phase in [.22, .40, .54, .78]) {
                final moved = await draw(phase);
                int opaque = 0, changed = 0;
                for (int i = 3; i < moved.length; i += 4) {
                  final x = (i ~/ 4) % 144, y = i ~/ (144 * 4);
                  if (x >= 48 &&
                      x < 96 &&
                      y >= 65 &&
                      y < 100 &&
                      moved[i] > 220) {
                    opaque++;
                  }
                  if ((moved[i] - original[i]).abs() > 64) changed++;
                }
                expect(opaque, greaterThan(1580), reason: '$id face at $phase');
                // The ears pass through rest between flicks. Check both peaks.
                if (phase == .22 || phase == .40) {
                  expect(changed, greaterThan(5), reason: '$id ears at $phase');
                }
              }
            }
          } finally {
            BlinkArtwork.release(id);
          }
        }
      });
    },
  );

  test(
    'All themes return to the resting position and pause between gestures',
    () {
      final actions = <IdleAction>{};
      for (final theme in ThermosTheme.all) {
        final seq = IdleSequence();
        expect(seq.sample(theme.id, 3), isNull);
        final first = seq.sample(theme.id, 3.2)!;
        actions.add(first.action);
        expect(first.pose(0).isIdentity, isTrue);
        expect(IdleMoment(first.action, 1, 1).pose(0).isIdentity, isTrue);
        expect(seq.sample(theme.id, 7), isNull);
        expect(seq.sample(theme.id, 15.9), isNull);
        for (int tick = 160; tick <= 230; tick++) {
          final second = seq.sample(theme.id, tick / 10);
          if (second != null) {
            actions.add(second.action);
            expect(second.action, IdleAction.peek);
            break;
          }
        }
      }
      expect(actions, containsAll(IdleAction.values));
    },
  );
  Widget buildBottle(
    String id, {
    bool reduced = false,
    int ml = 500,
    ValueNotifier<double?>? goal,
  }) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: Center(
        child: ThermosView(
          progress: ml / 2000,
          totalMl: ml,
          goalMl: 2000,
          happy: ml >= 2000,
          theme: ThermosTheme.byId(id),
          motion: () => null,
          celebrationT: goal,
        ),
      ),
    ),
  );
  Future<void> advance(WidgetTester t, int count) async {
    for (int i = 0; i < count; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets(
    'Idle is interrupted by touch, a sip, theme changes and the goal',
    (t) async {
      final goal = ValueNotifier<double?>(null);
      await t.pumpWidget(buildBottle('panda', goal: goal));
      await advance(t, 47);
      expect(painterOf(t).moment?.action, IdleAction.yawn);
      expect(painterOf(t).blink, isTrue);
      await t.tap(find.byType(ThermosView));
      await advance(t, 1);
      expect(painterOf(t).moment, isNull);
      expect(painterOf(t).reaction.tap, isNotNull);
      await advance(t, 36);
      expect(painterOf(t).moment, isNotNull);
      await t.pumpWidget(buildBottle('kedi', goal: goal));
      expect(painterOf(t).moment, isNull);
      await advance(t, 40);
      expect(painterOf(t).moment?.action, IdleAction.groom);
      await t.pumpWidget(buildBottle('kedi', ml: 700, goal: goal));
      expect(painterOf(t).reaction.sip, isNotNull);
      await advance(t, 40);
      expect(painterOf(t).moment, isNull);
      await advance(t, 46);
      expect(painterOf(t).moment, isNotNull);
      goal.value = .35;
      await t.pump();
      expect(painterOf(t).moment, isNull);
      goal.value = null;
      await t.pumpWidget(buildBottle('kopek', ml: 2000, goal: goal));
      await advance(t, 46);
      expect(painterOf(t).moment, isNull);
      await t.pumpWidget(const SizedBox());
      goal.dispose();
    },
  );
  testWidgets('Reduced motion stays still and resumes from rest', (t) async {
    await t.pumpWidget(buildBottle('kopek', reduced: true));
    await advance(t, 45);
    expect(painterOf(t).moment, isNull);
    await t.pumpWidget(buildBottle('kopek'));
    await advance(t, 42);
    expect(painterOf(t).moment?.action, IdleAction.listen);
    await t.pumpWidget(buildBottle('kopek', reduced: true));
    expect(painterOf(t).moment, isNull);
    await t.pumpWidget(const SizedBox());
  });
}
