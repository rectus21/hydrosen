import 'package:flutter/widgets.dart';

/// Kullanıcının seçtiği uygulama dili. [system]: cihaz dilini izler
/// (Türkçe ise Türkçe, değilse İngilizce).
enum AppLanguage {
  system,
  tr,
  en;

  /// Desteklenen diller.
  static const supportedLocales = [Locale('tr'), Locale('en')];

  /// Kalıcı değer (SharedPreferences ve yedek); sürümler arası sabit kalır.
  String get code => name;

  /// Bilinmeyen/eksik değer [system] sayılır.
  static AppLanguage fromCode(Object? code) {
    for (final l in values) {
      if (l.name == code) return l;
    }
    return AppLanguage.system;
  }

  /// Açıkça seçilmiş dil; [system] için null (cihaz dili kullanılır).
  Locale? get locale => switch (this) {
    AppLanguage.system => null,
    AppLanguage.tr => const Locale('tr'),
    AppLanguage.en => const Locale('en'),
  };
}

/// Cihaz dil listesinden uygulama dilini seçer: listede ilk bulunan Türkçe ya
/// da İngilizce kazanır; hiçbiri yoksa (ya da liste boşsa) İngilizce.
Locale resolveAppLocale(Iterable<Locale>? preferred) {
  for (final l in preferred ?? const <Locale>[]) {
    if (l.languageCode == 'tr') return const Locale('tr');
    if (l.languageCode == 'en') return const Locale('en');
  }
  return const Locale('en');
}
