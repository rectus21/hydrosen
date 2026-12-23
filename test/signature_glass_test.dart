import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/thermos/thermos_painter.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';

Future<List<int>> renderBody(
  ThermosTheme theme,
  ThermosShape shape, {
  double? age,
  double tilt = 0,
}) async {
  final rec = PictureRecorder();
  final c = Canvas(rec)..translate(-154, -196);
  ThermosPainter(
    shape: shape,
    theme: theme,
    level: .6,
    goalMl: 2000,
    time: 0,
    slosh: 0,
    tilt: tilt,
    pourAge: age,
    idleWave: true,
  ).paint(c, designRect.size);
  final pic = rec.endRecording();
  final img = await pic.toImage(132, 280);
  final bytes = await img.toByteData();
  img.dispose();
  pic.dispose();
  return bytes!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final shape in ThermosShape.values) {
    test(
      'Every ${shape.name} bottle has its own reflective band and animated inlay',
      () async {
        final signatures = <int>{};
        for (final theme in ThermosTheme.all) {
          final a = await renderBody(theme, shape);
          final b = await renderBody(theme, shape, tilt: .22);
          final sip = await renderBody(theme, shape, age: .9);
          final y = shape == ThermosShape.chubby ? 248 : 254;
          final start = 132 * 4 * y;
          final pixels = a.sublist(start, start + 132 * 4 * 21);
          expect(
            signatures.add(Object.hashAll(pixels)),
            isTrue,
            reason: theme.id,
          );
          int changed(List<int> frame, int from, int end) {
            int n = 0;
            for (int i = from; i < end; i += 4) {
              if ((frame[i] - a[i]).abs() > 10) n++;
            }
            return n;
          }

          expect(
            changed(b, start, start + pixels.length),
            greaterThan(40),
            reason: theme.id,
          );
          expect(
            changed(sip, 132 * 4 * 140, 132 * 4 * 203),
            greaterThan(60),
            reason: theme.id,
          );
        }
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );
  }
}
