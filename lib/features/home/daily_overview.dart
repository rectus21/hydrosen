import 'package:flutter/material.dart';

import '../../domain/water_entry.dart';
import '../../l10n/l10n.dart';
import '../badges/streak_line.dart';
import 'water_controller.dart';

/// Four local six-hour windows. Compare only days with records, through
/// the same minute of the day, so missing days aren't treated as zeroes.
class DailyOverview {
  DailyOverview(Iterable<WaterEntry> entries, DateTime now) {
    final today = DateTime.utc(now.year, now.month, now.day);
    final samples = <int, int>{};
    for (final entry in entries) {
      final d = entry.time;
      final age = today.difference(DateTime.utc(d.year, d.month, d.day)).inDays;
      if (age < 0 || age > 7) continue;
      if (age == 0) {
        final i = d.hour ~/ 6;
        buckets[i] += entry.countedMl;
        total += entry.countedMl;
        if (last == null ||
            d.isAfter(last!.time) ||
            (d == last!.time && entry.id > last!.id)) {
          last = entry;
        }
      } else {
        samples.putIfAbsent(age, () => 0);
        if (d.hour * 60 + d.minute <= now.hour * 60 + now.minute) {
          samples[age] = samples[age]! + entry.countedMl;
        }
      }
    }
    sampleDays = samples.length;
    if (sampleDays >= 3) {
      average = (samples.values.reduce((a, b) => a + b) / sampleDays).round();
    }
  }
  final buckets = List<int>.filled(4, 0);
  int total = 0;
  int sampleDays = 0;
  int? average;
  WaterEntry? last;
}

class DailyOverviewSheet extends StatelessWidget {
  const DailyOverviewSheet({
    super.key,
    required this.water,
    required this.glassMl,
  });
  final WaterController water;
  final int glassMl;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: water,
    builder: (context, _) {
      final l = context.l10n;
      String tr(String a, String b) => l.localeName.startsWith('tr') ? a : b;
      final info = DailyOverview(water.reminderHistory, water.now);
      final total = info.total, goal = water.goalMl, remaining = goal - total;
      final last = info.last;
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      final peak = info.buckets.reduce((a, b) => a > b ? a : b);
      final full = glassMl > 0 && remaining > 0 ? remaining ~/ glassMl : 0;
      final extra = remaining - full * glassMl;
      final measure = [
        if (full > 0) '$full × ${l.mlValue(glassMl)}',
        if (extra > 0) l.mlValue(extra),
      ].join(' + ');
      final duration = MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 540);
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(l.today, style: theme.textTheme.headlineSmall),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [Color(0xff082b42), Color(0xff085755)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: DefaultTextStyle(
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: Colors.white,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.amountOfGoal(total, goal),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          l.goalPercentText(
                            goal <= 0 ? 0 : (100 * total / goal).round(),
                          ),
                        ),
                        const SizedBox(height: 14),
                        ExcludeSemantics(
                          child: TweenAnimationBuilder<double>(
                            duration: duration,
                            curve: Curves.easeOutCubic,
                            tween: Tween(
                              begin: 0.0,
                              end: goal <= 0
                                  ? 0.0
                                  : (total / goal).clamp(0.0, 1.0),
                            ),
                            builder: (context, v, _) => LinearProgressIndicator(
                              value: v,
                              minHeight: 9,
                              borderRadius: BorderRadius.circular(9),
                              color: const Color(0xff83f4d6),
                              backgroundColor: Colors.white24,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          remaining <= 0
                              ? tr(
                                  'Günlük hedef tamamlandı',
                                  'Daily goal reached',
                                )
                              : tr(
                                  'Kalan ${l.mlValue(remaining)}',
                                  '${l.mlValue(remaining)} left',
                                ),
                          style: const TextStyle(
                            color: Color(0xffa2ffdf),
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                        if (full > 0 && (full > 1 || extra > 0)) Text(measure),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (last == null)
                Text(
                  tr(
                    'İlk kaydınla günün dağılımı burada görünecek.',
                    'Your daily breakdown starts with your first drink.',
                  ),
                )
              else ...[
                Text(
                  tr('Hedefe sayılan miktar', 'Counted towards your goal'),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                for (int i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Semantics(
                      excludeSemantics: true,
                      label:
                          '${i * 6}:00 – ${i * 6 + 6}:00, ${l.mlValue(info.buckets[i])}',
                      child: Row(
                        children: [
                          Text(
                            '${(i * 6).toString().padLeft(2, "0")}–${(i * 6 + 6).toString().padLeft(2, "0")}',
                            style: theme.textTheme.labelLarge,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TweenAnimationBuilder<double>(
                              duration: duration,
                              curve: Curves.easeOutCubic,
                              tween: Tween(
                                begin: 0.0,
                                end: peak == 0 ? 0.0 : info.buckets[i] / peak,
                              ),
                              builder: (context, v, _) =>
                                  LinearProgressIndicator(
                                    value: v,
                                    minHeight: 8,
                                    borderRadius: BorderRadius.circular(8),
                                    color: scheme.primary,
                                    backgroundColor:
                                        scheme.surfaceContainerHighest,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                l.mlValue(info.buckets[i]),
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  '${tr("Son kayıt", "Last entry")} · ${TimeOfDay.fromDateTime(last.time).format(context)} · ${last.drink.labelOf(l)} · ${l.mlValue(last.amountMl)}',
                ),
                if (info.average case final average?)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      tr(
                        'Son 7 günde kayıt tuttuğun ${info.sampleDays} günün bu saate kadarki ortalaması ${l.mlValue(average)}.',
                        'Average by this time across ${info.sampleDays} logged days in the past week is ${l.mlValue(average)}.',
                      ),
                    ),
                  ),
              ],
              const Divider(height: 28),
              StreakLine(
                status: water.streak,
                fg: scheme.onSurface,
                shadows: const [],
              ),
            ],
          ),
        ),
      );
    },
  );
}
