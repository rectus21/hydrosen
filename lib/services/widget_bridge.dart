import '../domain/widget_snapshot.dart';
import '../features/home/water_controller.dart';
import '../features/settings/settings_controller.dart';

import 'package:flutter/widgets.dart';

import '../domain/app_language.dart';
import '../l10n/l10n.dart';

abstract class WidgetBridge {
  Future<void> update(WidgetSnapshot snapshot);
}

/// Şimdilik hiçbir şey yapmayan köprü.
class NoopWidgetBridge implements WidgetBridge {
  const NoopWidgetBridge();

  @override
  Future<void> update(WidgetSnapshot snapshot) async {}
}

/// Su ve ayar denetleyicilerini dinler; görüntü DEĞİŞTİĞİNDE (ve ilk yüklemede)
/// köprüye gönderir. Aynı görüntü ikinci kez gönderilmez.
class WidgetSnapshotPublisher {
  WidgetSnapshotPublisher({
    this.localized = false,
    required this.water,
    required this.settings,
    required this.bridge,
  }) {
    water.addListener(_check);
    settings.addListener(_check);
    _check();
  }

  final bool localized;
  final WaterController water;
  final SettingsController settings;
  final WidgetBridge bridge;

  WidgetSnapshot? _last;

  /// Son gönderilen görüntü (yoksa null).
  WidgetSnapshot? get last => _last;

  /// Şu anki durumdan görüntü; veriler yüklenmediyse null.
  WidgetSnapshot? get current {
    // Kayıtlar okunamadıysa 0 gösterme; widget son değerlerinde kalsın.
    if (!water.loaded || water.recordsUnread || !settings.loaded) return null;
    final day = water.now;
    return WidgetSnapshot(
      glassMl: settings.glassMl,
      dayKey: day.year * 10000 + day.month * 100 + day.day,
      todayMl: water.totalMl,
      goalMl: water.goalMl,
      streakDay: water.streak.current,
      themeId: settings.theme.id,
      characterName: localized
          ? settings.bottleNameL(
              l10nFor(
                settings.language.locale ??
                    resolveAppLocale(
                      WidgetsBinding.instance.platformDispatcher.locales,
                    ),
              ),
            )
          : settings.bottleName,
    );
  }

  void refresh() => _check();

  void _check() {
    final next = current;
    if (next == null || next == _last) return;
    _last = next;
    bridge.update(next).catchError((Object e) {
      // Köprü hatası uygulamayı etkilemesin.
      debugPrint('WidgetBridge: $e');
    });
  }

  void dispose() {
    water.removeListener(_check);
    settings.removeListener(_check);
  }
}
