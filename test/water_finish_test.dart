import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/thermos/device_tilt.dart';
import 'package:hydrosen/features/thermos/slosh_model.dart';
import 'package:hydrosen/features/thermos/thermos_painter.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:hydrosen/features/thermos/thermos_view.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'thermos_slosh_test.dart' show painterOf, frames, view;

void main() {
  test('Yerçekimi, ekran yönü ve masa üzerindeki sensör gürültüsü', () {
    final right = surfaceTilt(-1.5, 9.6, landscape: false);
    expect(right, closeTo(.155, .01));
    expect(surfaceTilt(1.5, 9.6, landscape: false), -right);
    expect(surfaceTilt(9.6, 1.5, landscape: true), right);
    expect(surfaceTilt(-9.6, -1.5, landscape: true), right);
    expect(surfaceTilt(.07, .25, landscape: false), 0);
    expect(surfaceTilt(double.nan, 9, landscape: false), 0);
  });

  test('Sürükleme yerçekimine üstün gelir, bırakınca yeni dengeye döner', () {
    final m = SloshModel()..setGravity(.18);
    void settle() {
      for (var i = 0; i < 320; i++) {
        m.step(1 / 60);
      }
    }

    settle();
    expect(m.tilt, .18);
    expect(m.isAtRest, isTrue);
    expect(m.agitation, 0);
    m.hold(-.22);
    m.setGravity(.12);
    settle();
    expect(m.tilt, closeTo(-.22, .001));
    m.release();
    settle();
    expect(m.tilt, .12);
    m.setGravity(100);
    settle();
    expect(m.tilt, SloshModel.maxTilt);
    m.setGravity(0);
    settle();
    expect(m.tilt, 0);
  });

  testWidgets('Su ekleme efekti geçici, silme ve hedef değişikliği sessiz', (
    tester,
  ) async {
    await tester.pumpWidget(view());
    expect(painterOf(tester).pourAge, isNull);
    await tester.pumpWidget(view(progress: .5, goalMl: 1000));
    expect(painterOf(tester).pourAge, isNull);
    await tester.pumpWidget(view(progress: .75, goalMl: 1000, totalMl: 750));
    await frames(tester, 12);
    expect(painterOf(tester).pourAge, inInclusiveRange(.1, .3));
    await frames(tester, 100);
    expect(painterOf(tester).pourAge, isNull);
    await tester.pumpWidget(view());
    expect(painterOf(tester).pourAge, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Hareketi azaltma, boş termos, görünürlük ve sensör hatası', (
    tester,
  ) async {
    final samples = StreamController<AccelerometerEvent>.broadcast(sync: true);
    addTearDown(samples.close);
    Stream<AccelerometerEvent> motion() => samples.stream;
    Widget bottle(int ml, {bool reduce = false, bool visible = true}) =>
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(390, 844),
              disableAnimations: reduce,
            ),
            child: TickerMode(
              enabled: visible,
              child: ThermosView(
                progress: ml / 2000,
                totalMl: ml,
                goalMl: 2000,
                motion: motion,
              ),
            ),
          ),
        );
    await tester.pumpWidget(bottle(0));
    expect(samples.hasListener, isFalse);
    await tester.pumpWidget(bottle(500));
    expect(samples.hasListener, isTrue);
    for (int i = 0; i < 14; i++) {
      samples.add(AccelerometerEvent(-2, 9.5, 0, DateTime(2026)));
    }
    await frames(tester, 120);
    expect(painterOf(tester).tilt, closeTo(.207, .012));
    await tester.pumpWidget(bottle(600, reduce: true));
    expect(samples.hasListener, isFalse);
    expect(painterOf(tester).pourAge, isNull);
    await tester.pumpWidget(bottle(600, visible: false));
    expect(samples.hasListener, isFalse);
    await tester.pumpWidget(bottle(600));
    expect(samples.hasListener, isTrue);
    samples.addError(StateError('sensor unavailable'));
    await frames(tester, 2);
    expect(samples.hasListener, isFalse);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  test('İki gövdede boş, çok az, yarım ve dolu su çizimleri', () {
    for (final shape in ThermosShape.values) {
      for (final level in [0.0, .001, .5, 1.0]) {
        for (final age in [0.0, .2, .58, 1.35]) {
          final recorder = ui.PictureRecorder();
          final canvas = Canvas(recorder);
          ThermosPainter(
            shape: shape,
            theme: ThermosTheme.classic,
            level: level,
            goalMl: 2000,
            time: 1,
            slosh: 4,
            tilt: -.3,
            wave: 12,
            pourAge: age,
            pourStrength: 2.2,
            idleWave: true,
          ).paint(canvas, designRect.size);
          expect(canvas.getSaveCount(), 1);
          recorder.endRecording().dispose();
        }
      }
    }
  });
}
