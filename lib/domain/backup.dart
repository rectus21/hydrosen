import 'dart:convert';

import '../features/thermos/thermos_theme.dart';
import '../l10n/l10n.dart';
import 'app_language.dart';
import 'app_settings.dart';
import 'occasion.dart';
import 'bottle_name.dart';
import 'badges.dart';
import 'reminder_planner.dart';
import 'saved_container.dart';
import 'streak.dart';
import 'water_entry.dart';

/// Yedek hatasının türü; metni [BackupException.messageFor] ile yerelleşir.
enum BackupError { notBackup, corrupt, tooBig, newer, restoreFailed }

/// Yedek dosyası geçersizse fırlatılır; [messageFor] kullanıcıya gösterilebilir
/// (sade, seçili dilde). Hiçbir veri değişmeden önce fırlatılır.
class BackupException implements Exception {
  const BackupException(this.error);

  final BackupError error;

  /// Kullanıcıya gösterilecek metin.
  String messageFor(AppLocalizations l) => switch (error) {
    BackupError.notBackup => l.backupErrNotBackup,
    BackupError.corrupt => l.backupErrCorrupt,
    BackupError.tooBig => l.backupErrTooBig,
    BackupError.newer => l.backupErrNewer,
    BackupError.restoreFailed => l.backupErrRestoreFailed,
  };

  /// Türkçe metin (günlük kaydı ve eski çağıranlar için).
  String get message => messageFor(trL10n);

  @override
  String toString() => 'BackupException: $message';
}

/// Hatırlatıcı ayarları (yedek ve geri yükleme için).
class ReminderSettings {
  const ReminderSettings({
    this.enabled = false,
    this.startMinute = ReminderPlanner.defaultStartMinute,
    this.endMinute = ReminderPlanner.defaultEndMinute,
    this.intervalMinute = 60,
    this.stopAtGoal = true,
    this.adaptive = false,
    this.dailyCap = ReminderPlanner.defaultDailyCap,
    this.enabledAt,
  });

  final bool enabled;
  final int startMinute;
  final int endMinute;
  final int intervalMinute;
  final bool stopAtGoal;
  final bool adaptive;
  final int dailyCap;

  /// Hatırlatıcının açıldığı an (eski yedeklerde yok). Çalışma zamanı bilgisi
  /// olduğundan eşitlik karşılaştırmasına katılmaz.
  final DateTime? enabledAt;

  Map<String, Object> toJson() => {
    'enabled': enabled,
    'startMinute': startMinute,
    'endMinute': endMinute,
    'intervalMinute': intervalMinute,
    'stopAtGoal': stopAtGoal,
    if (adaptive) 'adaptive': true,
    'dailyCap': dailyCap,
    if (enabledAt != null) 'enabledAt': enabledAt!.toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      other is ReminderSettings &&
      other.enabled == enabled &&
      other.startMinute == startMinute &&
      other.endMinute == endMinute &&
      other.intervalMinute == intervalMinute &&
      other.stopAtGoal == stopAtGoal &&
      other.adaptive == adaptive &&
      other.dailyCap == dailyCap;

  @override
  int get hashCode => Object.hash(
    enabled,
    startMinute,
    endMinute,
    intervalMinute,
    stopAtGoal,
    adaptive,
    dailyCap,
  );
}

/// Yedeklenen her şey. [reminder] ve [streak] boş olabilir (eski/yarım yedek).
class BackupData {
  const BackupData({
    required this.entries,
    this.settings,
    this.reminder,
    this.streak,
    this.languageMissing = false,
  });

  final List<WaterEntry> entries;

  /// Tercihler + kaplar + matara adları (yoksa mevcut ayarlar korunur).
  final AppSettings? settings;
  final ReminderSettings? reminder;

  /// Seri verisi ve rozetler.
  final StreakData? streak;

  /// Ayarlar bölümü var ama dil alanı yok (eski yedek): geri yüklemede
  /// mevcut dil korunur.
  final bool languageMissing;
}

/// Geri yüklemeden önce kullanıcıya gösterilen özet.
class BackupSummary {
  const BackupSummary({
    required this.entryCount,
    required this.badgeCount,
    this.firstDay,
    this.lastDay,
  });

  factory BackupSummary.of(BackupData data) {
    DateTime? first, last;
    for (final e in data.entries) {
      final d = dayOf(e.time);
      if (first == null || d.isBefore(first)) first = d;
      if (last == null || d.isAfter(last)) last = d;
    }
    return BackupSummary(
      entryCount: data.entries.length,
      badgeCount: data.streak?.badges.length ?? 0,
      firstDay: first,
      lastDay: last,
    );
  }

  final int entryCount;
  final int badgeCount;
  final DateTime? firstDay;
  final DateTime? lastDay;

  /// Örn. "142 kayıt, 8 rozet, 23 Kas–24 Kas" (kayıt yoksa tarih aralığı yok).
  /// [l] verilmezse Türkçe.
  String textFor(AppLocalizations l) {
    final parts = [
      l.backupSummaryEntries(entryCount),
      l.backupSummaryBadges(badgeCount),
    ];
    final a = firstDay, b = lastDay;
    if (a != null && b != null) {
      parts.add(a == b ? l.dayMonth(a) : '${l.dayMonth(a)}–${l.dayMonth(b)}');
    }
    return parts.join(', ');
  }

  /// Türkçe özet.
  String get text => textFor(trL10n);
}

/// Yedek dosyasının biçimi (sürümlü JSON) ve doğrulaması.
///
/// Biçim (`schemaVersion` 1):
/// ```
/// { "app": "hydrosen", "schemaVersion": 1, "createdAt": "...",
///   "entries": [ {id, ml, t, d?} ... ],        // ZORUNLU
///   "settings": { shape, theme, goalMl, glassMl, animatedCelebrations,
///                 containers: [...], bottleNames: {...},
///                 favoriteThemes: [id, ...] },               // isteğe bağlı
///   "reminder": { enabled, startMinute, ... },               // isteğe bağlı
///   "streak": { ...StreakData... } }                         // isteğe bağlı
/// ```
/// Eksik isteğe bağlı bölüm: `settings`/`reminder` yoksa mevcut değerler
/// korunur, `streak` yoksa seri kayıtlardan yeniden kurulur. Bölüm VAR ama
/// bozuksa tüm dosya reddedilir (kısmi geri yükleme yok). Bilinmeyen alanlar
/// yok sayılır; `schemaVersion` desteklenenden büyükse reddedilir.
abstract final class BackupCodec {
  static const app = 'hydrosen';
  static const schemaVersion = 1;
  static const maxFileChars = 20 * 1024 * 1024;
  static const maxEntries = 200000;
  static const maxEntryMl = 10000;

  static String fileName(DateTime now) => 'hydrosen-yedek-${dayKey(now)}.json';

  static String encode(BackupData data, {DateTime? now}) {
    final s = data.settings;
    final map = <String, Object?>{
      'app': app,
      'schemaVersion': schemaVersion,
      'createdAt': (now ?? DateTime.now()).toIso8601String(),
      'entries': [for (final e in data.entries) e.toJson()],
      if (s != null)
        'settings': {
          'shape': s.shape.name,
          'theme': s.theme.id,
          'goalMl': s.goalMl,
          'glassMl': s.glassMl,
          'characterSpeech': s.characterSpeech,
          'waterSound': s.waterSound,
          'animatedCelebrations': s.animatedCelebrations,
          'containers': [for (final c in s.containers) c.toJson()],
          'bottleNames': s.bottleNames,
          if (s.occasions.mode != Occasion.auto || s.occasions.birthday != 0)
            'occasions': s.occasions.toJson(),
          if (s.accessories.isNotEmpty) 'accessories': s.accessories,
          'favoriteThemes': s.favoriteThemes,
          'language': s.language.code,
        },
      if (data.reminder != null) 'reminder': data.reminder!.toJson(),
      if (data.streak != null) 'streak': data.streak!.toJson(),
    };
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  /// Metni çözer ve TAM doğrular; geçersizse [BackupException].
  static BackupData decode(String text) {
    if (text.length > maxFileChars) {
      throw const BackupException(BackupError.tooBig);
    }
    final Object? root;
    try {
      root = jsonDecode(text);
    } on FormatException {
      throw const BackupException(BackupError.notBackup);
    }
    if (root is! Map || root['app'] != app) {
      throw const BackupException(BackupError.notBackup);
    }
    final version = root['schemaVersion'];
    if (version is! int || version < 1) {
      throw const BackupException(BackupError.corrupt);
    }
    if (version > schemaVersion) {
      throw const BackupException(BackupError.newer);
    }
    try {
      return BackupData(
        entries: _entries(root['entries']),
        settings: _settings(root['settings']),
        reminder: _reminder(root['reminder']),
        streak: _streak(root['streak']),
        languageMissing:
            root['settings'] is Map && !(root['settings'] as Map).containsKey('language'),
      );
    } on _Invalid {
      throw const BackupException(BackupError.corrupt);
    } on FormatException {
      throw const BackupException(BackupError.corrupt);
    } on TypeError {
      throw const BackupException(BackupError.corrupt);
    }
  }

  static List<WaterEntry> _entries(Object? raw) {
    if (raw is! List || raw.length > maxEntries) throw const _Invalid();
    final ids = <int>{};
    final out = <WaterEntry>[];
    for (final item in raw) {
      if (item is! Map) throw const _Invalid();
      final e = WaterEntry.fromJson(item.cast<String, Object?>());
      if (e.amountMl > maxEntryMl ||
          e.time.year < 2000 ||
          e.time.year > 2100 ||
          e.id < 0 ||
          !ids.add(e.id)) {
        throw const _Invalid();
      }
      if (item['d'] != null && item['d'] != e.drink.id) {
        throw const _Invalid(); // bilinmeyen içecek
      }
      out.add(e);
    }
    return out;
  }

  /// Yok → null (mevcut ayarlar korunur). Var ama bozuk → [_Invalid].
  static AppSettings? _settings(Object? raw) {
    if (raw == null) return null;
    if (raw is! Map) throw const _Invalid();
    final shapeName = raw['shape'];
    final shape = ThermosShape.values.where((s) => s.name == shapeName);
    if (shape.isEmpty) throw const _Invalid();
    final themeId = raw['theme'];
    if (themeId is! String) throw const _Invalid();
    final goal = raw['goalMl'], glass = raw['glassMl'];
    if (goal is! int ||
        goal < AppSettings.minGoalMl ||
        goal > AppSettings.maxGoalMl ||
        glass is! int ||
        glass < AppSettings.minGlassMl ||
        glass > AppSettings.maxGlassMl) {
      throw const _Invalid();
    }
    final speech = raw['characterSpeech'] ?? true;
    if (speech is! bool) throw const _Invalid();
    final sound = raw['waterSound'] ?? true;
    if (sound is! bool) throw const _Invalid();
    final animated = raw['animatedCelebrations'];
    if (animated is! bool) throw const _Invalid();

    final rawContainers = raw['containers'];
    final containers = <SavedContainer>[];
    if (rawContainers != null) {
      if (rawContainers is! List ||
          rawContainers.isEmpty ||
          rawContainers.length > AppSettings.maxContainers) {
        throw const _Invalid();
      }
      for (final c in rawContainers) {
        if (c is! Map) throw const _Invalid();
        final sc = SavedContainer.fromJson(c.cast<String, Object?>());
        if (sc.name.isEmpty || containers.any((x) => x.id == sc.id)) {
          throw const _Invalid();
        }
        containers.add(sc);
      }
    }
    final rawNames = raw['bottleNames'];
    final names = <String, String>{};
    if (rawNames != null) {
      if (rawNames is! Map) throw const _Invalid();
      rawNames.forEach((k, v) {
        if (k is! String || v is! String) throw const _Invalid();
        final r = BottleName.validate(v);
        final n = r.name;
        if (!r.isOk || n == null || n.isEmpty) throw const _Invalid();
        names[k] = n;
      });
    }
    // Eski yedeklerde alan yok: boş liste. Bilinmeyen tema kimlikleri atılır.
    final rawFavorites = raw['favoriteThemes'];
    if (rawFavorites != null && rawFavorites is! List) throw const _Invalid();
    // Dil: eski yedekte yok (sistem). Bilinmeyen değer sistem sayılır.
    final rawLanguage = raw['language'];
    if (rawLanguage != null && rawLanguage is! String) throw const _Invalid();
    final favorites = AppSettings.sanitizeFavorites(
      (rawFavorites as List?) ?? const [],
    );
    return AppSettings(
      shape: shape.first,
      // Bilinmeyen tema kimliği (daha yeni uygulamadan): Klasik'e döner.
      theme: ThermosTheme.byId(themeId),
      goalMl: goal,
      glassMl: glass,
      characterSpeech: speech,
      waterSound: sound,
      animatedCelebrations: animated,
      containers: containers.isEmpty
          ? AppSettings.defaultContainers
          : containers,
      bottleNames: names,
      occasions: OccasionSettings.decode(raw['occasions']),
      accessories: AppSettings.sanitizeAccessories(raw['accessories']),
      favoriteThemes: favorites,
      language: AppLanguage.fromCode(raw['language']),
    );
  }

  static ReminderSettings? _reminder(Object? raw) {
    if (raw == null) return null;
    if (raw is! Map) throw const _Invalid();
    final enabled = raw['enabled'], stop = raw['stopAtGoal'];
    final start = raw['startMinute'], end = raw['endMinute'];
    final interval = raw['intervalMinute'], cap = raw['dailyCap'];
    if (enabled is! bool ||
        stop is! bool ||
        start is! int ||
        end is! int ||
        interval is! int ||
        cap is! int ||
        ReminderPlanner.validateWindow(start, end) != null ||
        !ReminderPlanner.intervals.contains(interval) ||
        ReminderPlanner.clampCap(cap) != cap) {
      throw const _Invalid();
    }
    final rawAt = raw['enabledAt'];
    DateTime? enabledAt;
    if (rawAt != null) {
      if (rawAt is! String) throw const _Invalid();
      enabledAt = DateTime.tryParse(rawAt);
      if (enabledAt == null) throw const _Invalid();
    }
    return ReminderSettings(
      enabled: enabled,
      startMinute: start,
      endMinute: end,
      intervalMinute: interval,
      stopAtGoal: stop,
      adaptive: raw['adaptive'] == true,
      dailyCap: cap,
      enabledAt: enabled ? enabledAt : null,
    );
  }

  static StreakData? _streak(Object? raw) {
    if (raw == null) return null;
    if (raw is! Map) throw const _Invalid();
    // Rozet tarihleri ve bilinen kimlikler sıkı denetlenir (fromJson yumuşak).
    final badges = raw['badges'];
    if (badges != null) {
      if (badges is! Map) throw const _Invalid();
      for (final e in badges.entries) {
        if (e.key is! String ||
            Badges.byId(e.key as String) == null ||
            parseDayKey(e.value) == null) {
          throw const _Invalid();
        }
      }
    }
    final data = StreakData.fromJson(raw);
    if (data == null) throw const _Invalid();
    return data;
  }
}

class _Invalid implements Exception {
  const _Invalid();
}
