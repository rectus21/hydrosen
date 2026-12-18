import 'package:flutter/material.dart';
import 'package:hydrosen/app/clock_mascot.dart';
import 'package:hydrosen/domain/drink_plan.dart';
import 'package:hydrosen/features/home/reminder_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/app/app.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/data/water_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Returning users keep their existing setup', () async {
    for (final key in [
      SharedPrefsWaterRepository.key,
      SharedPrefsSettingsRepository.themeKey,
      'reminder_enabled_v1',
    ]) {
      SharedPreferences.setMockInitialValues({key: 'test'});
      expect(await SharedPrefsSettingsRepository.firstLaunch(), false);
    }
  });
  testWidgets('Choose a character, rename it and enter the app once', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    expect(await SharedPrefsSettingsRepository.firstLaunch(), true);
    tester.view.physicalSize = const Size(360, 700);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    });
    final settings = SharedPrefsSettingsRepository();
    await tester.pumpWidget(
      HydroSenApp(
        showWelcome: true,
        repository: InMemoryWaterRepository(),
        settingsRepository: settings,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('skip-plan')));
    await tester.pumpAndSettle();
    final next = find.byKey(const ValueKey('welcome-next'));
    await tester.tap(find.byKey(const ValueKey('pick-kedi')));
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '   Minnoş  ');
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('bottom-tabs')), findsOneWidget);
    expect(await SharedPrefsSettingsRepository.firstLaunch(), false);
    final data = await settings.load();
    expect(data.theme.id, 'kedi');
    expect(data.bottleNames['kedi'], 'Minnoş');
  });

  testWidgets('Back, validation and optional name in English', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.platformDispatcher.localesTestValue = const [Locale('en')];
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(() {
      tester.platformDispatcher.clearLocalesTestValue();
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    });
    final settings = InMemorySettingsRepository();
    await tester.pumpWidget(
      HydroSenApp(
        showWelcome: true,
        repository: InMemoryWaterRepository(),
        settingsRepository: settings,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('skip-plan')));
    await tester.pumpAndSettle();
    final next = find.byKey(const ValueKey('welcome-next'));
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(next);
    await tap(find.byIcon(Icons.arrow_back_rounded));
    expect(find.text('Choose your buddy'), findsOneWidget);
    await tap(next);
    await tester.enterText(find.byType(TextField), 'x' * 60);
    await tap(next);
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    await tap(next);
    expect(find.byKey(const ValueKey('bottom-tabs')), findsOneWidget);
    expect((await settings.load()).theme.id, 'panda');
    expect((await settings.load()).bottleNames, isEmpty);
  });

  test('Adult beverage estimate is optional and respects manual mode', () {
    final p = DrinkPlan()..group = ReferenceGroup.female;
    expect(p.estimate, isNull);
    p.age = '17';
    expect(p.estimate, isNull);
    p.age = '30';
    expect(p.estimate, 1600);
    p.group = ReferenceGroup.male;
    expect(p.estimate, 2000);
    p.routine = Routine.manual;
    expect(p.estimate, isNull);
  });
  testWidgets('Drink plan transfers goal and interval without opting in', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    });
    final settings = SharedPrefsSettingsRepository();
    await tester.pumpWidget(
      HydroSenApp(
        showWelcome: true,
        repository: InMemoryWaterRepository(),
        settingsRepository: settings,
      ),
    );
    await tester.pumpAndSettle();
    Finder keyed(String id) => find.byKey(ValueKey(id));
    Future<void> tap(String id) async {
      await tester.ensureVisible(keyed(id));
      await tester.pumpAndSettle();
      await tester.tap(keyed(id));
      await tester.pumpAndSettle();
    }

    expect(find.byType(ClockMascot), findsOneWidget);
    await tester.enterText(keyed('age'), '32');
    await tester.enterText(keyed('weight'), '64');
    await tap('female');
    await tap('plan-next');
    await tap('active');
    await tap('plan-next');
    await tap('every-90');
    await tap('plan-next');
    expect(find.text('1600 ml'), findsOneWidget);
    await tap('adjust-1');
    expect(find.text('1700 ml'), findsOneWidget);
    await tap('plan-next');
    await tap('welcome-next');
    await tap('welcome-next');
    expect((await settings.load()).goalMl, 1700);
    final reminder = ReminderController(onDue: () {});
    await reminder.load();
    expect(reminder.intervalMinute, 90);
    expect(reminder.enabled, false);
    reminder.dispose();
  });
}
