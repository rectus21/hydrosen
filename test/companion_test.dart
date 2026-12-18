import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/thermos/character_reaction.dart';
import 'package:hydrosen/features/thermos/hydration_mood.dart';
import 'package:hydrosen/features/thermos/thermos_painter.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';

void main() {
  for (final theme in ThermosTheme.all) {
    test('${theme.name} ruh halleri ve üç yudum tepkisi', () {
      for (final shape in ThermosShape.values) {
        for (final night in [false, true]) {
          for (final progress in [0.0, .25, .50, .75, 1.0]) {
            final mood = HydrationMood.at(progress);
            for (final style in [null, ...SipStyle.values]) {
              final reaction = CharacterReaction(
                sip: style == null ? null : .45,
                sipStyle: style,
              );
              final pose = reaction.pose(theme.id, mood: mood, time: .6);
              expect(pose.scale, isPositive);
              if (theme.id == 'kurt') expect(pose.isIdentity, isTrue);
              final recorder = PictureRecorder();
              final canvas = Canvas(recorder);
              ThermosPainter(
                shape: shape,
                theme: theme,
                level: progress,
                goalMl: 2000,
                time: .6,
                slosh: 0,
                reaction: reaction,
                capPose: pose,
                mood: mood,
                night: night,
                happy: progress == 1,
              ).paint(canvas, const Size(440, 504));
              expect(canvas.getSaveCount(), 1);
              recorder.endRecording().dispose();
            }
          }
        }
      }
    });
  }
}
