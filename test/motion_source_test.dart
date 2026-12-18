import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/app/app.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/data/water_repository.dart';
import 'package:hydrosen/domain/water_entry.dart';
import 'package:hydrosen/features/thermos/device_tilt.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'thermos_slosh_test.dart' show painterOf, frames;

void main() {
  testWidgets('Önizlemenin eğimi ana ekranın su yüzeyini değiştirir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final events = StreamController<AccelerometerEvent>.broadcast();
    addTearDown(events.close);
    await tester.pumpWidget(
      MotionSource(
        samples: () => events.stream,
        child: HydroSenApp(
          repository: InMemoryWaterRepository([
            WaterEntry(id: 1, amountMl: 800, time: DateTime.now()),
          ]),
          settingsRepository: InMemorySettingsRepository(),
        ),
      ),
    );
    await tester.pump();
    expect(events.hasListener, isTrue);
    for (final x in [-2.0, 2.0, 0.0]) {
      for (var i = 0; i < 18; i++) {
        events.add(AccelerometerEvent(x, 9.6, 0, DateTime.now()));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await frames(tester, 110);
      expect(painterOf(tester).tilt, closeTo(-x / 10, .02));
    }
    await tester.pumpWidget(const SizedBox());
    expect(events.hasListener, isFalse);
  });
}
