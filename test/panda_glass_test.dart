import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/thermos/thermos_painter.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';

Future<List<int>> frame(
  ThermosShape shape, {
  double tilt = 0,
  double? age,
  bool motion = true,
}) async {
  final rec = PictureRecorder();
  final canvas = Canvas(rec)
    ..scale(2)
    ..translate(-146, -182);
  ThermosPainter(
    shape: shape,
    theme: ThermosTheme.panda,
    level: .6,
    goalMl: 2000,
    time: 1,
    slosh: 0,
    tilt: tilt,
    pourAge: age,
    idleWave: motion,
  ).paint(canvas, designRect.size);
  final pic = rec.endRecording();
  final img = await pic.toImage(296, 594);
  final bytes = await img.toByteData();
  img.dispose();
  pic.dispose();
  return bytes!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final shape in ThermosShape.values) {
    test(
      'Jade band reflects tilt and glass reacts to a pour on ${shape.name}',
      () async {
        final still = await frame(shape);
        final tilted = await frame(shape, tilt: .2);
        final sip = await frame(shape, age: .9);
        int diff(List<int> b, int top, int bottom) {
          int count = 0;
          for (int i = top * 296 * 4; i < bottom * 296 * 4; i += 4) {
            if ((still[i] - b[i]).abs() > 15) count++;
          }
          return count;
        }

        expect(diff(tilted, 544, 582), greaterThan(100));
        expect(diff(sip, 160, 360), greaterThan(300));
        final reduced = await frame(shape, motion: false);
        final reducedTilt = await frame(shape, motion: false, tilt: .2);
        // The gold rim stays still when motion is disabled.
        const start = 562 * 296 * 4;
        const end = 582 * 296 * 4;
        expect(reduced.sublist(start, end), reducedTilt.sublist(start, end));
      },
    );
  }
}
