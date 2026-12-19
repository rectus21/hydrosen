import 'badges.dart';

enum Accessory {
  bow(Badges.firstEntryId, 'Mercan papyon', 'Coral bow'),
  star(Badges.firstGoalId, 'Altın yıldız', 'Golden star'),
  leaf('s3', 'İkiz yaprak', 'Twin leaves'),
  heart('s7', 'Kanatlı kalp', 'Winged heart'),
  gem('s15', 'Buz kristali', 'Ice crystal');

  const Accessory(this.badgeId, this.tr, this.en);
  final String badgeId, tr, en;
  bool unlocked(Map<String, DateTime> badges) => badges.containsKey(badgeId);
  static Accessory? fromId(Object? id) {
    for (final item in values) {
      if (item.name == id) return item;
    }
    return null;
  }
}
