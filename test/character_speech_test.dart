import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/domain/weather.dart';
import 'package:hydrosen/features/home/character_speech.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:hydrosen/l10n/l10n.dart';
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

  // Su içmeye çağıran sözler.
  final invites = RegExp(
    r'yudum|su molası|water break|\bsip\b|drink|\biç\b|serinle|cool down',
    caseSensitive: false,
  );

  test('No theme invites drinking after the goal or at night', () {
    for (final t in ThermosTheme.all) {
      for (final tr in [true, false]) {
        for (final line in [
          speechLine(t.id, SpeechCue.goal, tr),
          speechLine(t.id, SpeechCue.night, tr, night: true),
          speechLine(t.id, SpeechCue.rain, tr, night: true),
          speechLine(t.id, SpeechCue.snow, tr, night: true),
          speechLine(t.id, SpeechCue.sip, tr, night: true),
        ]) {
          expect(invites.hasMatch(line), isFalse, reason: '${t.id}: $line');
        }
      }
    }
  });

  test('No bubble repeats itself', () {
    List<String> words(String s) => [
      for (final m in RegExp(r'[a-zçğıöşü]+').allMatches(s.toLowerCase()))
        if (m[0]!.length >= 4) m[0]!,
    ];
    final repeats = <String>{};
    for (final t in ThermosTheme.all) {
      for (final c in SpeechCue.values) {
        for (final tr in [true, false]) {
          final night = c == SpeechCue.night;
          final parts = speechLine(t.id, c, tr, night: night).split('\n');
          for (final a in words(parts[0])) {
            if (words(parts[1]).any((b) => b.startsWith(a))) {
              repeats.add('${t.id} ${c.name} ${parts.join(' / ')}');
            }
          }
        }
      }
    }
    expect(repeats, isEmpty);
  });

  test('At night the greeting wins over break and heat', () {
    SpeechCue at(int hour, int minute, {double? temp, int gap = 180}) {
      final now = DateTime(2026, 5, 1, hour, minute);
      return speechCue(
        now: now,
        last: now.subtract(Duration(minutes: gap)),
        total: 500,
        goal: 2000,
        glass: 250,
        temperature: temp,
      );
    }

    expect(at(21, 0), SpeechCue.night);
    expect(at(5, 59), SpeechCue.night);
    expect(at(23, 0, temp: 35, gap: 5), SpeechCue.night);
    expect(at(20, 59), SpeechCue.breakTime);
    expect(at(6, 0), SpeechCue.breakTime);
    expect(at(20, 59, temp: 35, gap: 5), SpeechCue.hot);
  });

  final bubble = find.byKey(const ValueKey('character-speech'));

  Widget speech(
    WidgetTester tester, {
    required SpeechMemory memory,
    required DateTime start,
    DateTime? last,
    String theme = 'panda',
    double width = 150,
    Key? key,
    String? font,
  }) {
    final clock = tester.binding.clock;
    final from = clock.now();
    final intro = ValueNotifier<double?>(null);
    addTearDown(intro.dispose);
    return MaterialApp(
      key: key,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(fontFamily: font),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: width,
            child: CharacterSpeech(
              memory: memory,
              theme: ThermosTheme.byId(theme),
              total: 500,
              goal: 2000,
              glass: 200,
              last: last,
              blocked: false,
              intro: intro,
              now: () => start.add(clock.now().difference(from)),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('Break message due during the cooldown shows when it ends', (
    tester,
  ) async {
    final start = DateTime(2026, 5, 1, 14);
    final memory = SpeechMemory()
      ..character = 'panda'
      ..cue = SpeechCue.hello
      ..shown = start.subtract(const Duration(minutes: 5));
    // Mola 10 dakika sonra, bekleme süresi 25 dakika sonra biter.
    await tester.pumpWidget(
      speech(
        tester,
        memory: memory,
        start: start,
        last: start.subtract(const Duration(minutes: 110)),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(minutes: 10));
    await tester.pump(const Duration(seconds: 1));
    expect(bubble, findsNothing);
    await tester.pump(const Duration(minutes: 15));
    await tester.pump();
    expect(find.textContaining('Su molası'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('A message blocked by a dialog is retried after it closes', (
    tester,
  ) async {
    final start = DateTime(2026, 5, 1, 14);
    await tester.pumpWidget(
      speech(tester, memory: SpeechMemory(), start: start),
    );
    final context = tester.element(find.byType(CharacterSpeech));
    showDialog<void>(context: context, builder: (_) => const Text('pencere'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(bubble, findsNothing);
    Navigator.of(context, rootNavigator: true).pop();
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(bubble, findsOneWidget);
    // Pencere açıkken kapanırsa bekleyen zamanlayıcı kalmaz.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('A pending retry is cancelled on dispose', (tester) async {
    await tester.pumpWidget(
      speech(
        tester,
        memory: SpeechMemory(),
        start: DateTime(2026, 5, 1, 14),
      ),
    );
    showDialog<void>(
      context: tester.element(find.byType(CharacterSpeech)),
      builder: (_) => const Text('pencere'),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Large text stays readable in a narrow bubble', (tester) async {
    final loader = FontLoader('SpeechTest')
      ..addFont(rootBundle.load('google_fonts/Nunito-Bold.ttf'));
    await loader.load();
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    for (final theme in ['klasik', 'panda', 'limon', 'korates', 'bengal']) {
      for (final english in [false, true]) {
        tester.platformDispatcher.localesTestValue = [
          english ? const Locale('en') : const Locale('tr', 'TR'),
        ];
        await tester.pumpWidget(
          speech(
            tester,
            memory: SpeechMemory(),
            start: DateTime(2026, 5, 1, 14),
            theme: theme,
            key: UniqueKey(),
            font: 'SpeechTest',
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        final text = find.descendant(of: bubble, matching: find.byType(Text));
        final shrink =
            tester.getRect(text).width / tester.getSize(text).width;
        final rect = tester.getRect(bubble);
        // 2.0 ayarında yazı en az 1.3 kat büyük görünür.
        expect(2 * shrink, greaterThan(1.3), reason: '$theme $english');
        expect(rect.width, lessThanOrEqualTo(150));
        expect(rect.bottom, lessThan(200));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
    }
  });
}
