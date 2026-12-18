import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

import '../domain/widget_snapshot.dart';
import '../features/widget/widget_art.dart';
import 'widget_bridge.dart';

class NativeWidgetBridge implements WidgetBridge {
  NativeWidgetBridge({
    this.channel = const MethodChannel('com.rectus.hydrosen/widget'),
  });
  final MethodChannel channel;
  Future<void> Function()? _add;
  bool _checking = false;
  bool _again = false;
  int _revision = 0;

  void attach(Future<void> Function() add) {
    _add = add;
    channel.setMethodCallHandler((call) async {
      if (call.method == 'pending') await checkPending();
    });
    checkPending();
  }

  // Both resume and a native callback can report the same tap. The platform
  // takes it once, after the water repository has finished loading.
  Future<void> checkPending() async {
    if (_add == null) return;
    if (_checking) {
      _again = true;
      return;
    }
    _checking = true;
    try {
      do {
        _again = false;
        if (await channel.invokeMethod<bool>('take') == true) {
          await _add?.call();
        }
      } while (_again && _add != null);
    } catch (e) {
      debugPrint('Widget action: $e');
    } finally {
      _checking = false;
    }
  }

  void detach() {
    _revision++;
    _add = null;
    channel.setMethodCallHandler(null);
  }

  @override
  Future<void> update(WidgetSnapshot snapshot) async {
    final revision = ++_revision;
    final complete = snapshot.ringFraction >= 1;
    final cap = await WidgetArt.loadCap(snapshot.themeId);
    try {
      final happy = complete
          ? await WidgetArt.loadCap(snapshot.themeId, happy: true)
          : null;
      try {
        final current = WidgetArt(snapshot, snapshot.glassMl, happy ?? cap);
        final reset = WidgetArt(
          WidgetSnapshot(
            todayMl: 0,
            goalMl: snapshot.goalMl,
            streakDay: 0,
            themeId: snapshot.themeId,
            characterName: snapshot.characterName,
          ),
          snapshot.glassMl,
          cap,
        );
        final payload = <String, Object>{
          'day': snapshot.dayKey,
          'amount': snapshot.amountText,
          'add': '+ ${snapshot.glassMl} ml',
          'emptyAmount': '0 / ${snapshot.goalMl} ml',
        };
        for (final wide in [true, false]) {
          if (revision != _revision) return;
          final key = wide ? 'wide' : 'small';
          payload[key] = await current.render(wide: wide);
          payload['empty$key'] = await reset.render(wide: wide);
        }
        if (revision == _revision) {
          await channel.invokeMethod<void>('publish', payload);
        }
      } finally {
        happy?.dispose();
      }
    } finally {
      cap.dispose();
    }
  }
}
