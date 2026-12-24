import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/app/app.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/data/water_repository.dart';
import 'package:hydrosen/domain/app_settings.dart';
import 'package:hydrosen/domain/water_entry.dart';
import 'package:hydrosen/domain/widget_snapshot.dart';
import 'package:hydrosen/services/native_widget_bridge.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.rectus.hydrosen/widget');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('Both sizes and midnight replacements are real PNGs', () async {
    final payloads = <Map>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'publish') payloads.add(call.arguments as Map);
      return null;
    });
    final bridge = NativeWidgetBridge();
    await bridge.update(
      const WidgetSnapshot(
        todayMl: 2100,
        goalMl: 2000,
        glassMl: 350,
        dayKey: 20261218,
        themeId: 'panda',
        characterName: 'Pamuk',
        streakDay: 1,
      ),
    );
    final data = payloads.single;
    expect(data['day'], 20261218);
    expect(data['amount'], '2100 / 2000 ml');
    expect(data['emptyAmount'], '0 / 2000 ml');
    expect(data['add'], '+ 350 ml');
    for (final key in ['small', 'wide', 'emptysmall', 'emptywide']) {
      final bytes = data[key] as Uint8List;
      expect(bytes.take(4), [137, 80, 78, 71]);
      expect(
        ByteData.sublistView(bytes).getUint32(16),
        key.endsWith('wide') ? 640 : 300,
      );
      expect(ByteData.sublistView(bytes).getUint32(20), 300);
    }
    expect(data['small'], isNot(equals(data['emptysmall'])));
  });
  testWidgets('Cold launch consumes one tap using the configured glass', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final repo = InMemoryWaterRepository();
    var pending = true;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method != 'take') return null;
      final add = pending;
      pending = false;
      return add;
    });
    final bridge = NativeWidgetBridge();
    await tester.pumpWidget(
      HydroSenApp(
        repository: repo,
        widgetBridge: bridge,
        settingsRepository: InMemorySettingsRepository(
          const AppSettings(glassMl: 300),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await Future.wait([bridge.checkPending(), bridge.checkPending()]);
    await tester.pumpAndSettle();
    expect((await repo.load()).single.amountMl, 300);
    pending = true;
    await bridge.checkPending();
    await tester.pumpAndSettle();
    expect((await repo.load()).length, 2);
  });
  testWidgets('A widget tap during a failed load is not lost', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final repo = _UnreadableRepository();
    var pending = true;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method != 'take') return null;
      final add = pending;
      pending = false;
      return add;
    });
    final bridge = NativeWidgetBridge();
    await tester.pumpWidget(
      HydroSenApp(
        repository: repo,
        widgetBridge: bridge,
        settingsRepository: InMemorySettingsRepository(
          const AppSettings(glassMl: 300),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(pending, isFalse);
    // Storage comes back; the next write must also carry the first tap.
    repo.broken = false;
    pending = true;
    await bridge.checkPending();
    await tester.pumpAndSettle();
    expect((await repo.load()).map((e) => e.amountMl), [300, 300]);
  });
}

class _UnreadableRepository extends InMemoryWaterRepository {
  bool broken = true;

  @override
  Future<List<WaterEntry>> load() {
    if (broken) throw StateError('unreadable');
    return super.load();
  }
}
