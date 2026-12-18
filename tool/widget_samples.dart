import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/widget/widget_art.dart';
import 'package:hydrosen/domain/widget_snapshot.dart';
import 'package:hydrosen/app/font_setup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Render widget samples', () async {
    setUpBundledFonts();
    final dir = Directory('build/web/widgets')..createSync(recursive: true);
    await File("tool/widget_preview.html").copy("${dir.path}/index.html");
    await File("assets/scenes/panda.png").copy("${dir.path}/wall.png");
    for (final id in ['panda', 'kedi', 'yesilelma']) {
      for (final done in [false, true]) {
        final cap = await WidgetArt.loadCap(id, happy: done);
        for (int i = done ? 10 : 0; i <= (done ? 10 : 9); i++) {
          final art = WidgetArt(
            WidgetSnapshot(
              todayMl: i * 200,
              goalMl: 2000,
              streakDay: 6,
              themeId: id,
              characterName: const {
                'panda': 'Panda',
                'kedi': 'Kedi',
                'yesilelma': 'Yeşil Elma',
              }[id]!,
            ),
            200,
            cap,
          );
          for (final wide in [true, false]) {
            final bytes = await art.render(wide: wide);
            await File('${dir.path}/$id-$i-$wide.png').writeAsBytes(bytes);
          }
        }
        cap.dispose();
      }
    }
  });
}
