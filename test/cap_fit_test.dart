import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/thermos/illustrated_artwork.dart';
import 'package:hydrosen/features/thermos/thermos_painter.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:hydrosen/features/thermos/wolf_artwork.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Giraffe keeps its horns and chin at one scale across expressions',
    () async {
      final blink = await BlinkArtwork.acquire('zurafa');
      addTearDown(() => BlinkArtwork.release('zurafa'));
      expect(blink, isNotNull);
      for (final shape in ThermosShape.values) {
        final base = IllustratedArtwork.capDestinationRect(shape);
        for (final pose in ['normal', 'happy', 'blink']) {
          final image = pose == 'blink' ? blink! : await decode('zurafa', pose);
          final src = IllustratedArtwork.capSourceRect(
            'zurafa',
            image,
            happy: pose == 'happy',
          );
          final dst = IllustratedArtwork.capDestinationRect(
            shape,
            id: 'zurafa',
            image: image,
            happy: pose == 'happy',
          );
          expect(src.top, 0);
          expect(src.bottom, 428);
          expect(dst.width / dst.height, closeTo(src.width / src.height, .001));
          expect(dst.center.dx, base.center.dx);
          expect(dst.bottom, base.bottom);
          expect(dst.width, greaterThanOrEqualTo(base.width));
          if (pose != 'blink') image.dispose();
        }
      }
    },
  );
  test(
    'Illustrated heads meet both collars at rest and on reaching the goal',
    () async {
      await WolfArtwork.load();
      expect(WolfArtwork.current, isNotNull);
      for (final theme in ThermosTheme.all) {
        final id = theme.id;
        for (final happy in [false, true]) {
          final image = id == 'kurt'
              ? null
              : await decode(id, happy ? 'happy' : 'normal');
          if (image != null) {
            IllustratedArtwork.byId[id] = IllustratedArtwork(
              image,
              image,
              null,
            );
          }
          for (final shape in ThermosShape.values) {
            final bottom = shape == ThermosShape.chubby ? 204 : 182;
            final rec = PictureRecorder();
            final c = Canvas(rec)..translate(-215, 8.0 - bottom + 24);
            ThermosPainter(
              shape: shape,
              theme: theme,
              level: .6,
              goalMl: 2000,
              time: 0,
              slosh: 0,
              happy: happy,
            ).paint(c, designRect.size);
            final pic = rec.endRecording();
            final img = await pic.toImage(10, 24);
            final pixels = (await img.toByteData())!;
            for (int y = 0; y < 24; y++) {
              final row = [
                for (int x = 0; x < 10; x++)
                  pixels.getUint8(4 * (y * 10 + x) + 3),
              ];
              expect(
                row.where((v) => v > 90).length,
                greaterThan(2),
                reason: '$id $shape happy=$happy y=$y',
              );
            }
            img.dispose();
            pic.dispose();
          }
          IllustratedArtwork.byId.remove(id);
          image?.dispose();
        }
      }
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}

Future<Image> decode(String id, String pose) async {
  final f = File('assets/caps/${id}_$pose.png');
  final codec = await instantiateImageCodec(
    await (f.existsSync() ? f : File('assets/caps/${id}_normal.png'))
        .readAsBytes(),
  );
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  return image;
}
