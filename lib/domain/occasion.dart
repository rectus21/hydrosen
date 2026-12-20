enum Occasion {
  auto('Otomatik', 'Automatic'),
  off('Kapalı', 'Off'),
  birthday('Doğum günü', 'Birthday'),
  newYear('Yılbaşı', 'New Year'),
  spring('İlkbahar', 'Spring'),
  summer('Yaz', 'Summer'),
  autumn('Sonbahar', 'Autumn'),
  winter('Kış', 'Winter');

  const Occasion(this.tr, this.en);
  final String tr, en;
  static Occasion decode(Object? raw) =>
      values.firstWhere((v) => v.name == raw, orElse: () => auto);
}

class OccasionSettings {
  const OccasionSettings({this.mode = Occasion.auto, this.birthday = 0});
  final Occasion mode;
  // Month * 100 + day. Zero means no birthday is stored.
  final int birthday;

  static OccasionSettings decode(Object? data) {
    if (data is! Map) return const OccasionSettings();
    final raw = data['birthday'];
    var date = 0;
    if (raw is int && raw >= 101 && raw <= 1231) {
      final d = DateTime.utc(2000, raw ~/ 100, raw % 100);
      if (d.month == raw ~/ 100 && d.day == raw % 100) date = raw;
    }
    return OccasionSettings(
      mode: Occasion.decode(data['mode']),
      birthday: date,
    );
  }

  Map<String, Object> toJson() => {
    'mode': mode.name,
    if (birthday != 0) 'birthday': birthday,
  };

  Occasion? on(DateTime date) {
    if (mode == Occasion.off) return null;
    if (mode != Occasion.auto) return mode;
    final today = date.month * 100 + date.day;
    if (today == birthday ||
        (birthday == 229 &&
            today == 228 &&
            DateTime.utc(date.year, 2, 29).month == 3)) {
      return Occasion.birthday;
    }
    return switch (today) {
      1231 || 101 => Occasion.newYear,
      301 => Occasion.spring,
      601 => Occasion.summer,
      901 => Occasion.autumn,
      1201 => Occasion.winter,
      _ => null,
    };
  }
}
