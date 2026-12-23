import 'package:hydrosen/features/thermos/illustrated_artwork.dart';

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/thermos/celebration_painter.dart';
import 'package:hydrosen/features/thermos/celebrations/celebration_registry.dart';
import 'package:hydrosen/features/thermos/celebrations/fx_sprites.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final id in [
    'boga',
    'ejderha',
    'maviejderha',
    'karaejderha',
    ...wildThemeIds,
  ]) {
    test('$id loads its textures and draws a changing goal effect', () async {
      await FxSprites.loadTheme(id);
      if (wildThemeIds.contains(id)) {
        await IllustratedArtwork.loadTheme(id);
        expect(IllustratedArtwork.byId[id]?.scene, isNotNull);
      }
      if (const {'boga', 'demirboga', 'karaejderha', 'korates'}.contains(id)) {
        expect(FxSprites.get('plume_mist'), isNotNull);
      }
      if (const {
        'ejderha',
        'maviejderha',
        'karaejderha',
        'korates',
      }.contains(id)) {
        final fire = FxSprites.get('plume_fire')!;
        expect(fire.width % 8, 0);
        expect(fire.height % 4, 0);
      }
      final theme = ThermosTheme.byId(id);
      for (final shape in ThermosShape.values) {
        for (final looping in [false, true]) {
          Future<List<int>> render(double t, {bool still = false}) async {
            final painter = looping
                ? CelebrationPainter.looping(
                    theme: theme,
                    shape: shape,
                    loop: t,
                    reduceMotion: still,
                  )
                : CelebrationPainter(
                    theme: theme,
                    shape: shape,
                    t: t,
                    reduceMotion: still,
                  );
            final rec = PictureRecorder();
            final cv = Canvas(rec)..scale(.25);
            final draw = (looping
                ? signatureLoops
                : signatureCelebrations)[id]!;
            draw(
              cv,
              CelebrationContext(
                painter: painter,
                level: 1,
                pose: resolveCapPose(painter),
              ),
            );
            final pic = rec.endRecording();
            final img = await pic.toImage(170, 130);
            final bytes = await img.toByteData();
            img.dispose();
            pic.dispose();
            return bytes!.buffer.asUint32List();
          }

          final first = await render(.22);
          expect(first.any((v) => v != 0), isTrue);
          expect(await render(.32), isNot(orderedEquals(first)));
          expect(
            await render(.22, still: true),
            orderedEquals(await render(.32, still: true)),
          );
        }
      }
    });
  }
}
