import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/thermos/illustrated_artwork.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';

void main() {
  for (final id in ['kopek', 'astronot']) {
    for (final happy in [false, true]) {
      final pose = happy ? 'happy' : 'normal';
      test('$id $pose kare iz bırakmaz ve boyun hizasını korur', () async {
        final bytes = await File('assets/caps/${id}_$pose.png').readAsBytes();
        final codec = await instantiateImageCodec(bytes);
        addTearDown(codec.dispose);
        final image = (await codec.getNextFrame()).image;
        addTearDown(image.dispose);
        final src = IllustratedArtwork.capSourceRect(id, image, happy: happy);
        final pixels = (await image.toByteData(
          format: ImageByteFormat.rawRgba,
        ))!;
        final left = src.left.round(), right = src.right.round() - 1;
        final top = src.top.round(), bottom = src.bottom.round() - 1;
        bool visible(int x, int y) =>
            pixels.getUint8(4 * (image.width * y + x) + 3) > 24;
        // Birkaç tüy kenara değebilir, kesintisiz çizgi olmamalı.
        for (final x in [left, right]) {
          expect(
            [
              for (int y = top; y <= bottom; y++)
                if (visible(x, y)) y,
            ].length,
            lessThan(src.height * .1),
          );
        }
        for (final y in [top, bottom]) {
          expect(
            [
              for (int x = left; x <= right; x++)
                if (visible(x, y)) x,
            ].length,
            lessThan(src.width * .1),
          );
        }
        for (final shape in ThermosShape.values) {
          final base = IllustratedArtwork.capDestinationRect(shape);
          final dst = IllustratedArtwork.capDestinationRect(
            shape,
            id: id,
            happy: happy,
            image: image,
          );
          final chin = id == 'astronot'
              ? 421
              : happy
              ? 501
              : 503;
          expect(dst.width / src.width, closeTo(base.width / 512, 1e-6));
          expect(
            dst.top + (chin - src.top) * dst.height / src.height,
            closeTo(base.bottom, 1e-6),
          );
        }
      });
    }
  }
}
