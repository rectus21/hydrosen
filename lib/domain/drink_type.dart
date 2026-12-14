import '../l10n/l10n.dart';

/// İçecek türü ve günlük hedefe sayılma oranı (tahmin).
///
/// Kayıtta ham ml saklanır; toplam, ilerleme ve kutlama [countedMl] ile
/// hesaplanır: `round(ml × oran)`.
enum DrinkType {
  water('su', 100),
  mineral('maden', 100),
  ayran('ayran', 90),
  tea('cay', 80),
  coffee('kahve', 60);

  const DrinkType(this.id, this.percent);

  /// Kalıcı kimlik (JSON); sürümler arası sabit kalır.
  final String id;

  /// Arayüzde görünen ad ([l] verilmezse Türkçe).
  String labelOf([AppLocalizations? l]) {
    final t = l ?? trL10n;
    return switch (this) {
      water => t.drinkWater,
      mineral => t.drinkMineral,
      ayran => t.drinkAyran,
      tea => t.drinkTea,
      coffee => t.drinkCoffee,
    };
  }

  /// Cümle içinde küçük harfle ad ("200 ml çay" / "200 ml tea").
  String lowerLabelOf([AppLocalizations? l]) {
    final t = l ?? trL10n;
    return switch (this) {
      water => t.drinkWaterLower,
      mineral => t.drinkMineralLower,
      ayran => t.drinkAyranLower,
      tea => t.drinkTeaLower,
      coffee => t.drinkCoffeeLower,
    };
  }

  /// Türkçe ad.
  String get label => labelOf();

  /// Türkçe küçük harfli ad.
  String get lowerLabel => lowerLabelOf();

  /// Hedefe sayılma oranı (yüzde).
  final int percent;

  /// Ham [ml] için hedefe sayılan miktar (tam sayıya yuvarlanır, tahmin).
  int countedMl(int ml) => (ml * percent + 50) ~/ 100;

  /// Bilinmeyen/eksik kimlik su sayılır (eski kayıtlar).
  static DrinkType fromId(Object? id) {
    for (final d in values) {
      if (d.id == id) return d;
    }
    return DrinkType.water;
  }
}
