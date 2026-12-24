import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/domain/weather.dart';
import 'package:hydrosen/features/home/character_speech.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Each theme has its own greeting in both languages', () {
    for (final t in ThermosTheme.all) {
      expect(voices.containsKey(t.id), isTrue, reason: t.id);
      for (final c in SpeechCue.values) {
        expect(speechLine(t.id, c, true), isNot(speechLine(t.id, c, false)));
      }
    }
  });
  test('Context prioritizes progress over weather and the time of day', () {
    final now = DateTime(2026, 5, 1, 8);
    SpeechCue check({
      int total = 0,
      int gap = 0,
      double? temp,
      SkyWeather? weather,
    }) => speechCue(
      now: now,
      last: now.subtract(Duration(minutes: gap)),
      total: total,
      goal: 2000,
      glass: 250,
      temperature: temp,
      weather: weather,
    );
    expect(check(), SpeechCue.morning);
    expect(check(temp: 30), SpeechCue.hot);
    expect(check(weather: SkyWeather.rain), SpeechCue.rain);
    expect(check(total: 500, gap: 120), SpeechCue.breakTime);
    expect(check(total: 1750, temp: 32), SpeechCue.close);
    expect(check(total: 2200, gap: 140), SpeechCue.goal);
  });
  test('Preference survives restart and unrelated changes', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = SharedPrefsSettingsRepository();
    final settings = await repo.load();
    expect(settings.characterSpeech, isTrue);
    await repo.save(
      settings.copyWith(characterSpeech: false).copyWith(waterSound: false),
    );
    expect((await repo.load()).characterSpeech, isFalse);
  });
  testWidgets(
    'Waits for celebration and badges, hides, respects cooldown and fits a narrow screen',
    (tester) async {
      final memory = SpeechMemory();
      final intro = ValueNotifier<double?>(.1);
      addTearDown(intro.dispose);
      Widget page(int total, {bool blocked = false}) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 128,
              child: CharacterSpeech(
                memory: memory,
                theme: ThermosTheme.byId('panda'),
                total: total,
                goal: 2000,
                glass: 200,
                last: null,
                blocked: blocked,
                intro: intro,
              ),
            ),
          ),
        ),
      );
      final bubble = find.byKey(const ValueKey('character-speech'));
      const tick = Duration(seconds: 1);
      await tester.pumpWidget(page(1800));
      await tester.pump(tick);
      expect(bubble, findsNothing);
      intro.value = null;
      await tester.pump(tick);
      await tester.pump(tick);
      expect(bubble, findsOneWidget);
      expect(find.textContaining('Hedefe az'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await tester.pump(tick);
      expect(bubble, findsNothing);
      await tester.pumpWidget(page(1850));
      await tester.pump(tick);
      expect(bubble, findsNothing);
      await tester.pumpWidget(page(2000, blocked: true));
      await tester.pump(tick);
      expect(bubble, findsNothing);
      await tester.pumpWidget(page(2000));
      await tester.pump(tick);
      await tester.pump(tick);
      expect(find.textContaining('Başardık!'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
