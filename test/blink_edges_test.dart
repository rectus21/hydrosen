import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/thermos/blink_patch_offsets.dart';
import 'package:hydrosen/features/thermos/illustrated_artwork.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Blink masks leave patch corners and the bridge of the nose intact',
    () async {
      for (final entry in kBlinkPatchOffsets.entries) {
        final id = entry.key;
        final normal = await _decode(id, 'normal');
        final patch = await _decode(id, 'blink');
        final blink = await BlinkArtwork.acquire(id);
        try {
          expect(blink, isNotNull, reason: id);
          final a = (await normal.toByteData())!.buffer.asUint32List();
          final b = (await blink!.toByteData())!.buffer.asUint32List();
          final w = patch.width, h = patch.height;
          int changes = 0;
          double maxDistance = 0;
          for (int y = 0; y < h; y += 3) {
            for (int x = 0; x < w; x += 3) {
              final i = (entry.value.y + y) * normal.width + entry.value.x + x;
              if (a[i] == b[i]) continue;
              changes++;
              final u = ((x + .5) * 4 / w) % 2 - 1;
              final v = (y + .5) * 2 / h - 1;
              if (u * u + v * v > maxDistance) maxDistance = u * u + v * v;
            }
          }
          expect(maxDistance, lessThan(1.03), reason: id);
          expect(changes, greaterThan(20), reason: id);
        } finally {
          normal.dispose();
          patch.dispose();
          BlinkArtwork.release(id);
        }
      }
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}

Future<Image> _decode(String id, String pose) async {
  final codec = await instantiateImageCodec(
    await File('assets/caps/${id}_$pose.png').readAsBytes(),
  );
  final frame = await codec.getNextFrame();
  codec.dispose();
  return frame.image;
}
