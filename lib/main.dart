import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;

import 'services/native_widget_bridge.dart';

import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/brand_motion.dart';
import 'data/settings_repository.dart';
import 'app/font_setup.dart';
import 'app/startup_error.dart';
import 'features/badges/badge_medallion.dart';
import 'services/notification_backend.dart';
import 'services/reminder_scheduler.dart';
import 'features/thermos/wolf_artwork.dart';
import 'features/thermos/celebrations/fx_sprites.dart';
import 'features/thermos/illustrated_artwork.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _Boot());
}

/// Hatayı kaydeder ve yutar; süre dolarsa beklemeyi bırakır. Böylece tek bir
/// ek hazırlık (görsel, bildirim, saat dilimi) uygulamanın açılmasını
/// engelleyemez: eksik kalan parça için kod zaten yedek yola düşer.
Future<T?> _guard<T>(String name, Future<T> Function() step, Duration limit) {
  return Future<T>.sync(step)
      .timeout(limit)
      .then<T?>((v) => v)
      .catchError((Object e, StackTrace s) {
        debugPrint('Startup[$name]: $e');
        return null;
      });
}

/// İlk kare hemen çizilir (yükleme göstergesi); ağır hazırlık sonra yapılır.
/// Hazırlık sırasında beklenmedik bir hata olursa boş ekran yerine hata ekranı.
class _Boot extends StatefulWidget {
  const _Boot();

  @override
  State<_Boot> createState() => _BootState();
}

class _BootState extends State<_Boot> {
  final _widgetBridge =
      !kIsWeb &&
          const [
            TargetPlatform.android,
            TargetPlatform.iOS,
          ].contains(defaultTargetPlatform)
      ? NativeWidgetBridge()
      : null;
  ReminderScheduler? _scheduler;
  bool _error = false;
  bool _welcome = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      setUpBundledFonts();
      _welcome =
          await _guard<bool>(
            'welcome',
            SharedPrefsSettingsRepository.firstLaunch,
            const Duration(seconds: 3),
          ) ??
          false;
      await _guard('badges', BadgeArt.load, const Duration(seconds: 5));
      // Bildirim/saat dilimi kurulumu başarısız olursa ya da takılırsa boş
      // arka uca düşer; uygulama yine açılır.
      final backend = await _guard<NotificationBackend>(
        'notifications',
        LocalNotificationsBackend.create,
        const Duration(seconds: 8),
      );
      if (!mounted) return;
      setState(() {
        _scheduler = ReminderScheduler(
          backend ?? const UnsupportedNotificationBackend(),
        );
      });
    } catch (e, s) {
      debugPrint('Startup: $e\n$s');
      if (mounted) setState(() => _error = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheduler = _scheduler;
    if (_error) {
      return StartupErrorScreen(
        onRetry: () {
          setState(() => _error = false);
          _start();
        },
      );
    }
    return Directionality(
      textDirection: TextDirection.ltr,
      child: HydroLaunch(
        ready: scheduler != null,
        child: scheduler == null
            ? const SizedBox.expand()
            : HydroSenApp(
                showWelcome: _welcome,
                reminderScheduler: scheduler,
                widgetBridge: _widgetBridge,
                prepareTheme: (id) async {
                  const limit = Duration(seconds: 8);
                  await Future.wait([
                    if (id == 'kurt')
                      _guard('wolf', WolfArtwork.load, limit)
                    else
                      _guard(
                        'illustrated',
                        () => IllustratedArtwork.loadTheme(id),
                        limit,
                      ),
                    _guard('fx', () => FxSprites.loadTheme(id), limit),
                  ]);
                },
              ),
      ),
    );
  }
}
