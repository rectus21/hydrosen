import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/home/reminder_controller.dart';
import 'package:hydrosen/domain/reminder_schedule.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Su içen bir çocuğun günü (varsayılan ayar: 08:00-22:00, 60 dk, sınır 8).
///
/// Sessizlik, son hatırlatma ya da içmeden sayılır (yeni içen çocuğa hemen
/// hatırlatma gerekmez). Sınır 120 dk: ilk hatırlatmadan sonra kalan süre /
/// kalan hak en çok 780 / 7 = 111 dk'dır; 60 dk'lık aralığın katına yukarı
/// yuvarlanınca 120 dk. Akşam da aynı: 22:00'ye 120 dk'dan uzun sessizlik yok.
const _bound = Duration(minutes: 120);

DateTime _at(int hour, [int minute = 0]) => DateTime(2027, 1, 1, hour, minute);

String _hm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:'
    '${t.minute.toString().padLeft(2, '0')}';

/// [every]. hatırlatmadan 5 dk sonra içilir. [phone] true ise hatırlatmalar
/// sistem bildirimidir: uygulama yalnız içerken açılır ve catchUp ile sayar.
Future<({List<DateTime> fired, List<DateTime> drinks})> _day({
  required int every,
  DateTime? extra,
  bool phone = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  var now = _at(7);
  DateTime? lastDrink;
  DateTime? drinkAt;
  final fired = <DateTime>[];
  final drinks = <DateTime>[];
  late final ReminderController c;
  c = ReminderController(
    onDue: () => fired.add(now),
    now: () => now,
    contextProvider: () => ReminderContext(lastDrink: lastDrink),
  );
  await c.load();
  await c.configure(active: true);

  // Uygulama son açıldığında sisteme kurulan bugünkü bildirimler.
  List<DateTime> notifications() => [
    for (final r in ReminderScheduleBuilder.build(
      planner: c.planner,
      now: now,
      lastDrink: lastDrink,
      state: c.dayState,
    ))
      if (r.at.day == 1) r.at,
  ];

  var pending = notifications();
  for (; now.isBefore(_at(23)); now = now.add(const Duration(minutes: 1))) {
    final before = fired.length;
    if (!phone) {
      c.checkDue();
    } else if (pending.isNotEmpty && !now.isBefore(pending.first)) {
      fired.add(pending.removeAt(0));
    }
    if (fired.length > before && fired.length % every == 0) {
      drinkAt = fired.last.add(const Duration(minutes: 5));
    }
    if (now == drinkAt || now == extra) {
      if (phone) c.catchUp();
      lastDrink = now;
      drinks.add(now);
      pending = notifications();
    }
  }
  c.dispose();
  return (fired: fired, drinks: drinks);
}

void main() {
  for (final (name, every, extra) in [
    ('her hatırlatmadan sonra içer', 1, null),
    ('her ikincide içer', 2, null),
    ('her hatırlatmadan sonra ve öğlen kendiliğinden içer', 1, _at(12, 30)),
    ('her ikincide ve öğlen kendiliğinden içer', 2, _at(12, 30)),
  ]) {
    test('$name: hak akşama yeter', () async {
      final run = await _day(every: every, extra: extra);
      final banners = run.fired;
      final times = banners.map(_hm).toList();
      // ignore: avoid_print
      print('$name: $times');
      expect(banners.first, _at(9));
      expect(banners.last.isBefore(_at(22)), isTrue);
      expect(banners.length, lessThanOrEqualTo(8));
      final events = [...banners, ...run.drinks]..sort();
      for (final next in [...banners.skip(1), _at(22)]) {
        final quiet = next.difference(events.lastWhere((e) => e.isBefore(next)));
        expect(quiet, lessThanOrEqualTo(_bound), reason: '$times');
        if (next != _at(22)) {
          expect(quiet.inMinutes, greaterThanOrEqualTo(60), reason: '$times');
        }
      }
      final phone = await _day(every: every, extra: extra, phone: true);
      expect(phone.fired.map(_hm).toList(), times, reason: 'bildirim = banner');
    });
  }
}
