import 'occasion.dart';
import 'accessory.dart';
import '../features/thermos/thermos_theme.dart';
import '../l10n/l10n.dart';
import 'app_language.dart';
import 'bottle_name.dart';
import 'saved_container.dart';

/// Kullanıcının kalıcı tercihleri: termos biçimi, tema ve günlük hedef.
class AppSettings {
  const AppSettings({
    this.shape = ThermosShape.chubby,
    this.theme = ThermosTheme.classic,
    this.goalMl = defaultGoalMl,
    this.glassMl = defaultGlassMl,
    this.animatedCelebrations = true,
    this.waterSound = true,
    this.characterSpeech = true,
    this.containers = defaultContainers,
    this.occasions = const OccasionSettings(),
    this.accessories = const {},
    this.bottleNames = const {},
    this.favoriteThemes = const [],
    this.language = AppLanguage.system,
  });

  /// Varsayılan kayıtlı kaplar.
  static const defaultContainers = [
    SavedContainer(id: 1, name: 'Bardak', ml: 200),
    SavedContainer(id: 2, name: 'Kupa', ml: 300),
    SavedContainer(id: 3, name: 'Matara', ml: 500),
  ];

  /// Varsayılan kapların (kimlik 1-3) yerelleştirilmiş adı; kullanıcı adı
  /// değiştirdiyse ya da kap varsayılan değilse kendi adı.
  static String containerName(AppLocalizations l, SavedContainer c) {
    for (final d in defaultContainers) {
      if (d.id == c.id && d.name == c.name) {
        return switch (c.id) {
          1 => l.containerGlass,
          2 => l.containerMug,
          _ => l.containerBottle,
        };
      }
    }
    return c.name;
  }
  static const maxContainers = 8;

  static const defaultGoalMl = 2000;
  static const minGoalMl = 500;
  static const maxGoalMl = 5000;
  static const goalStepMl = 100;

  static const defaultGlassMl = 200;
  static const minGlassMl = 150;
  static const maxGlassMl = 500;
  static const glassStepMl = 50;

  final ThermosShape shape;
  final ThermosTheme theme;
  final int goalMl;

  /// Bir bardağın hacmi (ml).
  final int glassMl;

  /// Hedefte karakter hareketi: açıkken sistem "animasyonları azalt" dese de
  /// kutlamalar oynar.
  final bool animatedCelebrations;
  final bool waterSound;
  final bool characterSpeech;

  /// Kayıtlı kaplar (en az 1, en çok [maxContainers]).
  final List<SavedContainer> containers;

  /// Tema kimliği -> kullanıcının verdiği matara/karakter adı. Yalnız özel
  /// adlar saklanır; yoksa tema adı kullanılır.
  final Map<String, String> bottleNames;
  final OccasionSettings occasions;
  final Map<String, String> accessories;

  Accessory? accessoryFor(String id, Map<String, DateTime> badges) {
    final item = Accessory.fromId(accessories[id]);
    return item != null && item.unlocked(badges) ? item : null;
  }

  static Map<String, String> sanitizeAccessories(Object? raw) {
    if (raw is! Map) return const {};
    return {
      for (final theme in ThermosTheme.all)
        if (Accessory.fromId(raw[theme.id]) case final item?)
          theme.id: item.name,
    };
  }

  /// Favori tema kimlikleri (kullanıcının eklediği sırayla). Yalnız bilinen
  /// temalar tutulur; bkz. [sanitizeFavorites].
  final List<String> favoriteThemes;

  /// Uygulama dili ([AppLanguage.system]: cihaz dili).
  final AppLanguage language;

  bool isFavorite(ThermosTheme theme) => favoriteThemes.contains(theme.id);

  /// Saklanan favori listesini süzer: bilinmeyen/kaldırılmış tema kimlikleri
  /// (ör. kurbaga, sonbahar), yinelenenler ve metin olmayanlar atılır; sıra
  /// korunur.
  static List<String> sanitizeFavorites(Iterable<Object?> raw) {
    final known = {for (final t in ThermosTheme.all) t.id};
    final out = <String>[];
    for (final id in raw) {
      if (id is String && known.contains(id) && !out.contains(id)) {
        out.add(id);
      }
    }
    return out;
  }

  /// [theme] için kullanıcının verdiği ad; verilmediyse null.
  String? customBottleName(ThermosTheme theme) => bottleNames[theme.id];

  /// Matara/karakter adı: özel ad, yoksa tema adı.
  ///
  /// [defaultName]: yerelleştirilmiş tema adı (verilmezse Türkçe ad).
  String bottleName(ThermosTheme theme, {String? defaultName}) =>
      customBottleName(theme) ?? defaultName ?? theme.name;

  /// Saklanan adları süzer: geçersiz/uygunsuz/boş olanlar atılır.
  static Map<String, String> sanitizeBottleNames(Map<String, Object?> raw) {
    final out = <String, String>{};
    raw.forEach((id, value) {
      if (value is! String) return;
      final r = BottleName.validate(value);
      final name = r.name;
      if (r.isOk && name != null && name.isNotEmpty) out[id] = name;
    });
    return out;
  }

  /// Hedefi adıma yuvarlar ve sınırlara çeker.
  static int normalizeGoal(int ml) {
    final snapped = (ml / goalStepMl).round() * goalStepMl;
    return snapped.clamp(minGoalMl, maxGoalMl);
  }

  /// Bardağı adıma yuvarlar ve sınırlara çeker.
  static int normalizeGlass(int ml) {
    final snapped = (ml / glassStepMl).round() * glassStepMl;
    return snapped.clamp(minGlassMl, maxGlassMl);
  }

  AppSettings copyWith({
    ThermosShape? shape,
    ThermosTheme? theme,
    int? goalMl,
    int? glassMl,
    bool? animatedCelebrations,
    bool? waterSound,
    bool? characterSpeech,
    List<SavedContainer>? containers,
    OccasionSettings? occasions,
    Map<String, String>? accessories,
    Map<String, String>? bottleNames,
    List<String>? favoriteThemes,
    AppLanguage? language,
  }) => AppSettings(
    shape: shape ?? this.shape,
    theme: theme ?? this.theme,
    goalMl: goalMl ?? this.goalMl,
    glassMl: glassMl ?? this.glassMl,
    animatedCelebrations: animatedCelebrations ?? this.animatedCelebrations,
    waterSound: waterSound ?? this.waterSound,
    characterSpeech: characterSpeech ?? this.characterSpeech,
    containers: containers ?? this.containers,
    occasions: occasions ?? this.occasions,
    accessories: accessories ?? this.accessories,
    bottleNames: bottleNames ?? this.bottleNames,
    favoriteThemes: favoriteThemes ?? this.favoriteThemes,
    language: language ?? this.language,
  );
}
