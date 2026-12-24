import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/app/app.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/data/water_repository.dart';
import 'package:hydrosen/features/reminder/reminder_notifier.dart'
    show ReminderPermission;
import 'package:hydrosen/services/notification_backend.dart';
import 'package:hydrosen/services/reminder_scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gerçek eklenti gibi her çağrısı zaman alan sahte arka uç.
class _SlowBackend implements NotificationBackend {
  final pending = <int, DateTime>{};
  bool failNext = false;

  Future<void> _wait([int ms = 1]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  @override
  bool get supported => true;

  @override
  Future<ReminderPermission> permission() async {
    await _wait(10);
    return ReminderPermission.granted;
  }

  @override
  Future<ReminderPermission> requestPermission() => permission();

  @override
  Future<void> cancelAll() async {
    await _wait();
    if (failNext) {
      failNext = false;
      throw StateError('eklenti hatası');
    }
    pending.clear();
  }

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    String? channelName,
    String? channelDescription,
  }) async {
    await _wait();
    pending[id] = at;
  }
}

void main() {
  Future<_SlowBackend> open(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'reminder_enabled_v1': true});
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final backend = _SlowBackend();
    await tester.pumpWidget(
      HydroSenApp(
        repository: InMemoryWaterRepository(),
        settingsRepository: InMemorySettingsRepository(),
        reminderScheduler: ReminderScheduler(backend),
      ),
    );
    return backend;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
  }

  Future<void> go(
    WidgetTester tester,
    AppLifecycleState state, [
    int ms = 2,
  ]) async {
    tester.binding.handleAppLifecycleStateChanged(state);
    await tester.pump(Duration(milliseconds: ms));
  }

  int daysAhead(DateTime at) {
    final n = DateTime.now();
    return DateTime.utc(
      at.year,
      at.month,
      at.day,
    ).difference(DateTime.utc(n.year, n.month, n.day)).inDays;
  }

  void expectBackground(_SlowBackend b) {
    expect({
      for (final at in b.pending.values) daysAhead(at),
    }, containsAll([1, 2, 3, 4, 5, 6]));
  }

  // Öndeyken bugünü uygulama içi banner gösterir; ileri günler kurulu kalır.
  void expectForeground(_SlowBackend b) {
    expect({for (final at in b.pending.values) daysAhead(at)}, {
      1,
      2,
      3,
      4,
      5,
      6,
    });
  }

  testWidgets('açılışta ileri günler kurulu', (tester) async {
    final b = await open(tester);
    await settle(tester);
    expectForeground(b);
  });

  testWidgets('hızlı aç-kapa: arka planda plan kalır', (tester) async {
    final b = await open(tester);
    await settle(tester);
    await go(tester, AppLifecycleState.paused, 100);
    await go(tester, AppLifecycleState.resumed);
    await go(tester, AppLifecycleState.paused);
    await settle(tester);
    expectBackground(b);
  });

  testWidgets('her geçiş dizisi son duruma uyar', (tester) async {
    final b = await open(tester);
    await settle(tester);
    for (final gap in [0, 1, 5, 11, 30]) {
      for (var i = 0; i < 3; i++) {
        await go(tester, AppLifecycleState.paused, gap);
        await go(tester, AppLifecycleState.resumed, gap);
      }
      await settle(tester);
      expectForeground(b);
      await go(tester, AppLifecycleState.paused, gap);
      await settle(tester);
      expectBackground(b);
      await go(tester, AppLifecycleState.resumed, gap);
    }
    await settle(tester);
  });

  testWidgets('eklenti hatası kuyruğu kilitlemez', (tester) async {
    final b = await open(tester);
    await settle(tester);
    b.failNext = true;
    await go(tester, AppLifecycleState.paused, 100);
    await go(tester, AppLifecycleState.resumed, 100);
    await go(tester, AppLifecycleState.paused);
    await settle(tester);
    expectBackground(b);
  });
}
