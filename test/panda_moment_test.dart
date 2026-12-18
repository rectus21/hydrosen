import 'package:flutter/material.dart';
import 'package:hydrosen/app/scene_light.dart';
import 'package:hydrosen/features/thermos/celebration_overlay.dart';
import 'package:hydrosen/features/thermos/celebration_painter.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/thermos/celebrations/panda_moment.dart';

void main() {
  test('Panda bambuyu ısırırken veya kelebek konunca gözlerini kapatır', () {
    expect(PandaMoment.blink(.37, night: false), isTrue);
    expect(PandaMoment.blink(.54, night: false), isFalse);
    expect(PandaMoment.blink(.66, night: false), isTrue);
    expect(PandaMoment.blink(.37, night: true), isFalse);
    expect(PandaMoment.blink(.54, night: true), isTrue);
    expect(PandaMoment.blink(.66, night: true), isFalse);
  });

  testWidgets('Panda sahne saatine göre kutlama ve devam hareketini seçer', (
    tester,
  ) async {
    Future<void> show(double hour, int trigger) => tester.pumpWidget(
      MaterialApp(
        home: SceneLight(
          hour: hour,
          child: CelebrationOverlay(
            trigger: trigger,
            theme: ThermosTheme.byId('panda'),
            shape: ThermosShape.chubby,
            looping: true,
            animated: true,
            bannerText: 'Tebrikler!',
          ),
        ),
      ),
    );
    CelebrationPainter painter() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((widget) => widget.painter)
        .whereType<CelebrationPainter>()
        .single;
    await show(13, 0);
    await show(13, 1);
    await tester.pump(const Duration(milliseconds: 1800));
    expect(painter().night, isFalse);
    expect(painter().looping, isFalse);
    await show(19, 1);
    expect(painter().night, isFalse);
    await show(23, 1);
    expect(painter().night, isTrue);
    await tester.pump(const Duration(seconds: 2));
    expect(painter().looping, isTrue);
    expect(painter().night, isTrue);
    await show(13, 1);
    expect(painter().night, isFalse);
    await show(23, 2);
    await tester.pump(const Duration(milliseconds: 1900));
    expect(painter().night, isTrue);
    expect(painter().looping, isFalse);
    expect(tester.takeException(), isNull);
  });

  test('Panda inişte yüzey dalgasını başlatır ve durulur', () {
    expect(PandaMoment.lift(0), 0);
    expect(PandaMoment.lift(.205), closeTo(16, .001));
    expect(PandaMoment.lift(PandaMoment.landing), 0);
    expect(PandaMoment.lift(.385), closeTo(7, .001));
    expect(PandaMoment.ripple(.2, 0), 0);
    expect(PandaMoment.ripple(PandaMoment.landing, 0), 0);
    expect(PandaMoment.ripple(.35, 0), greaterThan(5));
    expect(PandaMoment.ripple(.35, 1), lessThan(-5));
    expect(PandaMoment.ripple(1, 0), 0);
    expect(PandaMoment.lift(1), 0);
  });
}
