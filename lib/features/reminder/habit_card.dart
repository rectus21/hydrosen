import 'package:flutter/material.dart';

import '../../domain/drinking_habits.dart';
import '../../l10n/l10n.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({super.key, required this.habits, required this.onChanged});
  final DrinkingHabits? habits;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) {
    final tr = context.l10n.localeName.startsWith('tr');
    String t(String a, String b) => tr ? a : b;
    final h = habits;
    const ink = Color(0xff103951);
    const blue = Color(0xff006d71);
    final periods = [
      t('Sabah', 'Morning'),
      t('Öğleden sonra', 'Afternoon'),
      t('Akşam', 'Evening'),
    ];
    return Material(
      color: const Color(0xffdcf6f3),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SwitchListTile(
            key: const ValueKey('adaptive-reminders'),
            contentPadding: const EdgeInsets.only(left: 14, right: 6),
            activeThumbColor: blue,
            title: Text(
              t('Akıllı aralık', 'Smart timing'),
              style: const TextStyle(color: ink, fontWeight: FontWeight.w800),
            ),
            subtitle: Text(
              h == null
                  ? t(
                      'Son 14 güne göre saatleri ayarla.',
                      'Adapt to your last 14 days.',
                    )
                  : t('Son 14 günlük içme düzenin', 'Your last 14 days'),
              style: const TextStyle(color: blue, fontSize: 13),
            ),
            value: h != null,
            onChanged: onChanged,
          ),
          if (h != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < 3; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 9,
                              horizontal: 2,
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  [
                                    Icons.wb_twilight_rounded,
                                    Icons.wb_sunny_rounded,
                                    Icons.nights_stay_rounded,
                                  ][i],
                                  size: 22,
                                  color: [
                                    const Color(0xffdf7535),
                                    const Color(0xffcc8611),
                                    const Color(0xff6458ab),
                                  ][i],
                                ),
                                const SizedBox(height: 4),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    periods[i],
                                    style: const TextStyle(
                                      color: ink,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${h.minutes[i]} ${tr ? "dk" : "min"}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: blue,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  h.days[i] < DrinkingHabits.requiredDays
                                      ? t('Öğreniyor', 'Learning')
                                      : t(
                                          '${h.days[i]} gün',
                                          '${h.days[i]} days',
                                        ),
                                  style: const TextStyle(
                                    color: Color(0xff496475),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                h.days.any((n) => n < DrinkingHabits.requiredDays)
                    ? t(
                        'Her dönem için 3 ayrı günün kayıtları gerekir. O zamana kadar seçtiğin aralığı kullanırız.',
                        'Each period needs records from 3 days. Until then we use your chosen interval.',
                      )
                    : t(
                        'Alıştığın süreye 10 dk ekleriz. Seçtiğin aralıktan önce bildirim göndermeyiz.',
                        'We add 10 min to your usual gap and never remind you sooner than your chosen interval.',
                      ),
                style: const TextStyle(color: ink, fontSize: 13, height: 1.3),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
