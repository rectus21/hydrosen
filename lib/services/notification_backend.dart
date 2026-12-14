import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../features/reminder/reminder_notifier.dart' show ReminderPermission;
import '../l10n/l10n.dart';

/// Sistem bildirimi eklentisini saran ince katman. Zamanlama mantığı bu
/// katmanın DIŞINDADIR ([ReminderScheduler]); testlerde sahtesi kullanılır.
abstract class NotificationBackend {
  /// Bu platformda gerçek bildirim var mı (yalnız Android ve iOS).
  bool get supported;

  Future<ReminderPermission> permission();
  Future<ReminderPermission> requestPermission();

  /// Bekleyen bütün bildirimleri siler.
  Future<void> cancelAll();

  /// [at] anında bir kez gösterilecek bildirimi kurar.
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    String? channelName,
    String? channelDescription,
  });
}

/// Web, masaüstü ve testler için boş arka uç.
class UnsupportedNotificationBackend implements NotificationBackend {
  const UnsupportedNotificationBackend();

  @override
  bool get supported => false;

  @override
  Future<ReminderPermission> permission() async =>
      ReminderPermission.unsupported;

  @override
  Future<ReminderPermission> requestPermission() async =>
      ReminderPermission.unsupported;

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    String? channelName,
    String? channelDescription,
  }) async {}
}

/// flutter_local_notifications ile Android/iOS bildirimi.
class LocalNotificationsBackend implements NotificationBackend {
  LocalNotificationsBackend._();

  /// Yalnız Android/iOS'ta kullanılabilir; diğerlerinde boş arka uç döner.
  /// Başlatma hatası uygulamayı durdurmaz (boş arka uca düşer).
  static Future<NotificationBackend> create() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return const UnsupportedNotificationBackend();
    }
    try {
      final b = LocalNotificationsBackend._();
      await b._init();
      return b;
    } catch (e) {
      debugPrint('LocalNotificationsBackend: $e');
      return const UnsupportedNotificationBackend();
    }
  }

  /// Android bildirim kanalı (kullanıcı ayarlarda bu adı görür).
  static const channelId = 'su_hatirlatici';

  /// Dil bilinmiyorsa (bağlamsız) kullanılan Türkçe ad ve açıklama.
  static String get defaultChannelName => trL10n.notificationChannelName;
  static String get defaultChannelDescription =>
      trL10n.notificationChannelDescription;

  /// Android küçük simge (res/drawable/ic_stat_drop.xml) ve büyük simge
  /// (res/drawable-nodpi/notif_large.png = uygulama simgesi).
  static const _smallIcon = 'ic_stat_drop';
  static const _largeIcon = 'notif_large';

  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> _init() async {
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (e) {
      // Saat dilimi okunamazsa UTC kalır; bildirimler yine kurulur ama
      // kayabilir. Bu hata hatırlatmaları engellemesin.
      debugPrint('Timezone: $e');
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_smallIcon),
        iOS: DarwinInitializationSettings(
          // İzin, hatırlatıcı açılırken istenir; açılışta sorma.
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  @override
  bool get supported => true;

  @override
  Future<ReminderPermission> permission() async {
    final bool? ok;
    if (defaultTargetPlatform == TargetPlatform.android) {
      ok = await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.areNotificationsEnabled();
    } else {
      final o = await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.checkPermissions();
      ok = o?.isEnabled;
    }
    return ok == true ? ReminderPermission.granted : ReminderPermission.denied;
  }

  @override
  Future<ReminderPermission> requestPermission() async {
    final bool? ok;
    if (defaultTargetPlatform == TargetPlatform.android) {
      ok = await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } else {
      ok = await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: false, sound: true);
    }
    return ok == true ? ReminderPermission.granted : ReminderPermission.denied;
  }

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    String? channelName,
    String? channelDescription,
  }) {
    return _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName ?? defaultChannelName,
          channelDescription: channelDescription ?? defaultChannelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: _smallIcon,
          largeIcon: const DrawableResourceAndroidBitmap(_largeIcon),
          styleInformation: const BigTextStyleInformation(''),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBanner: true,
          presentSound: true,
          presentBadge: false,
        ),
      ),
      // Tam zamanlı alarm izni gerektirmez; Doze'da da çalışır, birkaç dakika
      // kayabilir.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}
