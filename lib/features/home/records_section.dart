import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app_look.dart';
import '../../app/clock_mascot.dart';
import '../../app/rolling_number.dart';
import '../../app/frosted_panel.dart';
import '../../domain/app_settings.dart';
import '../../domain/saved_container.dart';
import '../../domain/water_entry.dart';
import '../../l10n/l10n.dart';
import 'drink_widgets.dart';
import 'entry_sheet.dart';
import 'water_controller.dart';

part 'weekly_review.dart';

enum _RecordsPeriod { week, month }

/// Haftalık grafikte geçmiş günlerin çubuk rengi: ana renk, panelin hem en
/// açık hem en koyu yerinde en az [AppLook.graphicContrast] (3:1) kalacak
/// kadar panele doğru soluklaştırılır. Seçili gün tam ana renkte kalır; iki
/// durum yine ayırt edilir.
Color pastBarColor(ColorScheme scheme) {
  final panel = scheme.surface;
  final grounds = [
    AppLook.lightestPanel(panel),
    Color.lerp(panel, Colors.black, 0.06)!,
  ];
  // Biraz pay bırak: 3.2'nin altına inmeden panele en çok yaklaşan ton.
  Color best = scheme.primary;
  for (var i = 1; i <= 20; i++) {
    final c = Color.lerp(scheme.primary, panel, i / 20)!;
    if (grounds.every((g) => AppLook.contrast(c, g) >= 3.2)) {
      best = c;
    } else {
      break;
    }
  }
  return best;
}

class RecordsSection extends StatefulWidget {
  const RecordsSection({
    super.key,
    required this.controller,
    required this.onDelete,
    this.containers = AppSettings.defaultContainers,
  });

  final WaterController controller;
  final void Function(int id) onDelete;
  final List<SavedContainer> containers;

  @override
  State<RecordsSection> createState() => _RecordsSectionState();
}

class _RecordsSectionState extends State<RecordsSection> {
  late DateTime _lastToday;
  late DateTime _weekAnchor;
  late DateTime _monthAnchor;
  late DateTime _selectedDay;
  _RecordsPeriod _period = _RecordsPeriod.week;

  @override
  void initState() {
    super.initState();
    _lastToday = _dateOnly(widget.controller.now);
    _focusToday(_lastToday);
  }

  void _focusToday(DateTime today) {
    _weekAnchor = _startOfWeek(today);
    _monthAnchor = DateTime(today.year, today.month);
    _selectedDay = today;
  }

  @override
  void didUpdateWidget(covariant RecordsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final today = _dateOnly(widget.controller.now);
    if (today != _lastToday &&
        (_selectedDay == _lastToday || _selectedDay.isAfter(today))) {
      _focusToday(today);
    }
    _lastToday = today;
  }

  Map<DateTime, int> get _dailyTotals {
    final totals = <DateTime, int>{};
    for (final entry in widget.controller.reminderHistory) {
      final day = _dateOnly(entry.time);
      totals.update(
        day,
        (value) => value + entry.countedMl,
        ifAbsent: () => entry.countedMl,
      );
    }
    return totals;
  }

  List<WaterEntry> get _selectedEntries =>
      widget.controller.entriesForDay(_selectedDay);

  void _selectPeriod(_RecordsPeriod period) {
    if (_period == period) return;
    final today = _dateOnly(widget.controller.now);
    setState(() {
      _period = period;
      if (period == _RecordsPeriod.week) {
        _weekAnchor = _startOfWeek(_selectedDay);
      } else {
        _monthAnchor = DateTime(_selectedDay.year, _selectedDay.month);
      }

      if (_selectedDay.isAfter(today)) _selectedDay = today;
    });
  }

  void _movePeriod(int amount) {
    final today = _dateOnly(widget.controller.now);
    setState(() {
      if (_period == _RecordsPeriod.week) {
        _weekAnchor = DateUtils.addDaysToDate(_weekAnchor, amount * 7);
        final proposed = _weekAnchor;
        _selectedDay = proposed.isAfter(today) ? today : proposed;
      } else {
        _monthAnchor = DateTime(_monthAnchor.year, _monthAnchor.month + amount);
        final proposed = DateTime(_monthAnchor.year, _monthAnchor.month, 1);
        _selectedDay = proposed.isAfter(today) ? today : proposed;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final today = _dateOnly(widget.controller.now);
    final totals = _dailyTotals;
    final protectedDays = widget.controller.streak.protectedDays;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(
          padding:
              EdgeInsets.symmetric(
                horizontal: ((MediaQuery.sizeOf(context).width - 344) / 2)
                    .clamp(2.0, 16.0),
              ) +
              const EdgeInsets.only(top: 16, bottom: 24),
          children: [
            Row(
              children: [
                Expanded(child: SceneTitle(context.l10n.recordsTitle)),
                if (_selectedDay != today)
                  TextButton.icon(
                    key: const ValueKey('records-today'),
                    onPressed: () => setState(() => _focusToday(today)),
                    icon: const Icon(Icons.today_rounded),
                    label: Text(context.l10n.today),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SegmentedButton<_RecordsPeriod>(
              key: const ValueKey('records-period-selector'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: _RecordsPeriod.week,
                  icon: const Icon(Icons.view_week_outlined),
                  label: Text(context.l10n.recordsWeekly),
                ),
                ButtonSegment(
                  value: _RecordsPeriod.month,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(context.l10n.recordsMonthly),
                ),
              ],
              selected: {_period},
              onSelectionChanged: (selection) => _selectPeriod(selection.first),
            ),
            const SizedBox(height: 12),
            _PeriodHeader(
              label: _period == _RecordsPeriod.week
                  ? _weekLabel(context.l10n, _weekAnchor)
                  : _monthLabel(context.l10n, _monthAnchor),
              onPrevious: () => _movePeriod(-1),
              onNext: _canMoveForward ? () => _movePeriod(1) : null,
            ),
            const SizedBox(height: 12),
            if (_period == _RecordsPeriod.week)
              _WeeklyChart(
                today: today,
                weekStart: _weekAnchor,
                selectedDay: _selectedDay,
                totals: totals,
                protectedDays: protectedDays,
                goalMl: widget.controller.goalMl,
                onSelect: (day) => setState(() => _selectedDay = day),
              )
            else
              _MonthlyCalendar(
                today: today,
                month: _monthAnchor,
                selectedDay: _selectedDay,
                totals: totals,
                protectedDays: protectedDays,
                goalMl: widget.controller.goalMl,
                onSelect: (day) => setState(() => _selectedDay = day),
              ),
            const SizedBox(height: 12),
            _DayRecords(
              today: today,
              day: _selectedDay,
              entries: _selectedEntries,
              isProtected: protectedDays.contains(_dateOnly(_selectedDay)),
              totalMl: totals[_dateOnly(_selectedDay)] ?? 0,
              goalMl: widget.controller.goalMl,
              onDelete: widget.onDelete,
              onEdit: (entry) => editEntryFlow(
                context,
                widget.controller,
                entry,
                containers: widget.containers,
              ),
              onAdd: () => addEntryFlow(
                context,
                widget.controller,
                _selectedDay,
                containers: widget.containers,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool get _canMoveForward {
    final today = _dateOnly(widget.controller.now);
    if (_period == _RecordsPeriod.week) {
      return _weekAnchor.isBefore(_startOfWeek(today));
    }
    return _monthAnchor.isBefore(DateTime(today.year, today.month));
  }
}

class _PeriodHeader extends StatelessWidget {
  const _PeriodHeader({
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => FrostedPanel(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    child: Row(
      children: [
        IconButton(
          tooltip: context.l10n.previousPeriod,
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: context.l10n.nextPeriod,
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    ),
  );
}

/// Calendar days through today, including days with no entries.
class PeriodSummary {
  PeriodSummary(
    List<DateTime> days,
    Map<DateTime, int> totals,
    int goalMl,
    DateTime today,
  ) {
    for (final day in days) {
      if (day.isAfter(today)) continue;
      elapsed++;
      final amount = totals[day] ?? 0;
      total += amount;
      if (goalMl > 0 && amount >= goalMl) hits++;
    }
  }
  int elapsed = 0, total = 0, hits = 0;
  int get average => elapsed == 0 ? 0 : (total / elapsed).round();
}

class _Fill extends StatelessWidget {
  const _Fill({super.key, required this.fraction, required this.builder});
  final double fraction;
  final Widget Function(double) builder;
  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? builder(fraction)
      : TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: fraction),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => builder(value),
        );
}

class _Insights extends StatelessWidget {
  const _Insights(this.summary);
  final PeriodSummary summary;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = context.l10n;
    final style = theme.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -.5,
    );
    Widget metric(String label, Widget value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelSmall),
          FittedBox(fit: BoxFit.scaleDown, child: value),
        ],
      ),
    );
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            scheme.primary.withValues(alpha: .12),
            scheme.primary.withValues(alpha: .035),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          metric(
            l.periodAverage,
            AnimatedIntText(
              value: summary.average,
              format: (v) => l.mlValue(v),
              style: style,
            ),
          ),
          const SizedBox(width: 6),
          ExcludeSemantics(
            child: SizedBox.square(
              dimension: 35,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  _Fill(
                    fraction: summary.elapsed == 0
                        ? 0
                        : summary.hits / summary.elapsed,
                    builder: (v) => CircularProgressIndicator(
                      value: v,
                      strokeWidth: 4,
                      strokeCap: StrokeCap.round,
                      backgroundColor: scheme.primary.withValues(alpha: .15),
                    ),
                  ),
                  Icon(
                    Icons.water_drop_rounded,
                    color: scheme.primary,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          metric(
            l.periodGoals,
            Text('${summary.hits} / ${summary.elapsed}', style: style),
          ),
        ],
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  final DateTime today;
  const _WeeklyChart({
    required this.today,
    required this.weekStart,
    required this.selectedDay,
    required this.totals,
    required this.protectedDays,
    required this.goalMl,
    required this.onSelect,
  });

  final DateTime weekStart;
  final DateTime selectedDay;
  final Map<DateTime, int> totals;
  final Set<DateTime> protectedDays;
  final int goalMl;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final days = List.generate(
      7,
      (index) => DateUtils.addDaysToDate(weekStart, index),
    );
    final values = [for (final day in days) totals[_dateOnly(day)] ?? 0];

    final summary = PeriodSummary(days, totals, goalMl, today);
    final maxValue = math.max(goalMl, values.fold(0, math.max));
    final scheme = Theme.of(context).colorScheme;

    // Kenar boşluğu dar: günlük çubuklar en az 48 px genişliğinde dokunma
    // hedefi olsun (390 px ekranda 7 x ~50 px). Başlık ve ipucu kendi
    // boşluğunu taşır.
    const edge = EdgeInsets.symmetric(horizontal: 8);
    return FrostedPanel(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: edge,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.weeklyProgress,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.l10n.dailyGoalMl(goalMl),
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                _TotalBadge(label: context.l10n.mlValue(summary.total)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 2),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const ValueKey('weekly-review-open'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  backgroundColor: const Color(0xff0c4459),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(
                  Icons.play_circle_fill_rounded,
                  color: Color(0xff90ffdf),
                ),
                label: Text(
                  context.l10n.localeName.startsWith('tr')
                      ? 'Haftanın özetini izle'
                      : 'Watch weekly recap',
                ),
                onPressed: () {
                  final report = WeekReport(weekStart, totals, goalMl, today);
                  Navigator.of(context).push(
                    PageRouteBuilder<void>(
                      transitionDuration:
                          MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 280),
                      reverseTransitionDuration:
                          MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      pageBuilder: (ctx, _, _) => WeeklyReview(
                        report: report,
                        onClose: () => Navigator.of(ctx).pop(),
                      ),
                      transitionsBuilder: (_, a, _, child) =>
                          FadeTransition(opacity: a, child: child),
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(padding: edge, child: _Insights(summary)),
          SizedBox(
            height: 184,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: _DayBar(
                      day: days[i],
                      amountMl: values[i],
                      heightFactor: maxValue == 0 ? 0 : values[i] / maxValue,
                      selected: DateUtils.isSameDay(days[i], selectedDay),
                      isProtected: protectedDays.contains(_dateOnly(days[i])),
                      onTap: days[i].isAfter(today)
                          ? null
                          : () => onSelect(days[i]),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: edge,
            child: Row(
              children: [
                Icon(
                  Icons.touch_app_outlined,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    context.l10n.tapDayHint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.amountMl,
    required this.heightFactor,
    required this.selected,
    required this.isProtected,
    required this.onTap,
  });

  final DateTime day;
  final int amountMl;
  final double heightFactor;
  final bool selected;

  /// Kaçırma hakkıyla korunan gün.
  final bool isProtected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final barColor = selected ? scheme.primary : pastBarColor(scheme);
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      label:
          '${context.l10n.weekdayShort(day.weekday)} ${day.day}, '
          '${context.l10n.mlValue(amountMl)}'
          '${isProtected ? context.l10n.protectedSuffix : ''}',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Her günde aynı yer ayrılır: çubuk yükseklikleri kıyaslanabilir kalır.
              SizedBox(
                height: 15,
                child: isProtected
                    ? Icon(
                        Icons.shield,
                        key: ValueKey('protected-${day.day}'),
                        size: 14,
                        color: const Color(0xFF3FA7D6),
                      )
                    : null,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  amountMl == 0 ? '–' : _compactAmount(context.l10n, amountMl),
                  maxLines: 1,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => Align(
                    alignment: Alignment.bottomCenter,
                    child: _Fill(
                      key: ValueKey(day),
                      fraction: heightFactor,
                      builder: (v) => Container(
                        width: 25,
                        height: math.max(5, constraints.maxHeight * v),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              barColor,
                              Color.lerp(barColor, scheme.onSurface, .33)!,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: selected
                              ? Border.all(color: scheme.onSurface, width: 2)
                              : null,
                        ),
                        child: selected && constraints.maxHeight * v > 32
                            ? Align(
                                alignment: const Alignment(0, -.85),
                                child: Icon(
                                  Icons.water_drop_rounded,
                                  size: 15,
                                  color: scheme.onPrimary,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 7),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  context.l10n.weekdayShort(day.weekday),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${day.day}',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthlyCalendar extends StatelessWidget {
  final DateTime today;
  const _MonthlyCalendar({
    required this.today,
    required this.month,
    required this.selectedDay,
    required this.totals,
    required this.protectedDays,
    required this.goalMl,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime selectedDay;
  final Map<DateTime, int> totals;
  final Set<DateTime> protectedDays;
  final int goalMl;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final dayCount = DateTime(month.year, month.month + 1, 0).day;
    final leadingEmpty = DateTime(month.year, month.month).weekday - 1;
    final monthDays = List.generate(
      dayCount,
      (index) => DateTime(month.year, month.month, index + 1),
    );
    final summary = PeriodSummary(monthDays, totals, goalMl, today);
    return FrostedPanel(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.monthlyView,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              _TotalBadge(label: context.l10n.mlValue(summary.total)),
            ],
          ),
          Text(
            context.l10n.dailyGoalMl(goalMl),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          _Insights(summary),
          Row(
            children: [
              for (var wd = 1; wd <= 7; wd++)
                Expanded(
                  child: Text(
                    context.l10n.weekdayShort(wd),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 5,
              // Keep the gap inside the tappable area.
              crossAxisSpacing: 0,
              // 12 sp amount label needs a bit more room; big system text
              // grows the cells instead of overflowing.
              childAspectRatio:
                  0.72 /
                  MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.5),
            ),
            itemCount: leadingEmpty + dayCount,
            itemBuilder: (context, index) {
              if (index < leadingEmpty) return const SizedBox.shrink();
              final day = monthDays[index - leadingEmpty];
              final amount = totals[_dateOnly(day)] ?? 0;
              return _MonthDay(
                day: day,
                amountMl: amount,
                goalMl: goalMl,
                selected: DateUtils.isSameDay(day, selectedDay),
                isProtected: protectedDays.contains(_dateOnly(day)),
                onTap: day.isAfter(today) ? null : () => onSelect(day),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MonthDay extends StatelessWidget {
  const _MonthDay({
    required this.day,
    required this.amountMl,
    required this.goalMl,
    required this.selected,
    required this.isProtected,
    required this.onTap,
  });

  final DateTime day;
  final int amountMl;
  final int goalMl;
  final bool selected;
  final bool isProtected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = goalMl <= 0 ? 0.0 : (amountMl / goalMl).clamp(0.0, 1.0);
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      label:
          '${context.l10n.dayMonth(day)}, ${context.l10n.mlValue(amountMl)}'
          '${isProtected ? context.l10n.protectedSuffix : ''}',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 180),
          padding: const EdgeInsets.fromLTRB(3, 5, 3, 4),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer
                : Color.lerp(scheme.surface, scheme.primary, .13 * progress),
            borderRadius: BorderRadius.circular(16),
            boxShadow: selected ? null : clayShadows(context, scale: 0.2),
            border: selected
                ? Border.all(color: scheme.primary, width: 2)
                : null,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (isProtected)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Icon(
                    Icons.shield,
                    key: ValueKey('protected-${day.day}'),
                    size: 11,
                    color: const Color(0xFF3FA7D6),
                  ),
                ),
              Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${day.day}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    height: 5,
                    child: _Fill(
                      key: ValueKey(day),
                      fraction: progress,
                      builder: (value) => LinearProgressIndicator(
                        borderRadius: BorderRadius.circular(3),
                        value: value,
                        backgroundColor: scheme.surfaceContainerHighest,
                        color: progress >= 1 ? Colors.green : scheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      amountMl == 0
                          ? '–'
                          : _compactAmount(context.l10n, amountMl),
                      maxLines: 1,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: AppLook.minTextSize,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayRecords extends StatelessWidget {
  final DateTime today;
  const _DayRecords({
    required this.today,
    required this.day,
    required this.entries,
    required this.isProtected,
    required this.totalMl,
    required this.goalMl,
    required this.onDelete,
    required this.onEdit,
    required this.onAdd,
  });

  final DateTime day;
  final List<WaterEntry> entries;
  final bool isProtected;
  final int totalMl;
  final int goalMl;
  final void Function(int id) onDelete;
  final void Function(WaterEntry entry) onEdit;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final progress = goalMl <= 0 ? 0.0 : (totalMl / goalMl).clamp(0.0, 1.0);
    final scheme = Theme.of(context).colorScheme;
    return FrostedPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _dateLabel(context.l10n, day, today),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.l10n.amountOfGoal(totalMl, goalMl),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Text(
                context.l10n.percentValue((progress * 100).round()),
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: scheme.primary),
              ),
            ],
          ),
          if (isProtected) ...[
            const SizedBox(height: 8),
            Row(
              key: const ValueKey('day-protected'),
              children: [
                const Icon(Icons.shield, size: 16, color: Color(0xFF3FA7D6)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    context.l10n.dayProtectedNote,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              minHeight: 7,
              value: progress,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 10),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: Text(
                  context.l10n.noEntriesForDay,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            )
          else
            for (final entry in entries)
              EntryTile(
                key: ValueKey('record-${entry.id}'),
                entry: entry,
                onEdit: () => onEdit(entry),
                onDelete: () => onDelete(entry.id),
              ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: const ValueKey('records-add'),
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: Text(context.l10n.addEntryButton),
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalBadge extends StatelessWidget {
  const _TotalBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime _startOfWeek(DateTime date) =>
    DateUtils.addDaysToDate(date, 1 - date.weekday);

String _weekLabel(AppLocalizations l, DateTime start) {
  final end = DateUtils.addDaysToDate(start, 6);
  if (start.year != end.year) {
    return l.weekRangeDiffYear(
      start.day,
      l.monthName(start.month),
      start.year,
      end.day,
      l.monthName(end.month),
      end.year,
    );
  }
  if (start.month == end.month) {
    return l.weekRangeSameMonth(
      start.day,
      end.day,
      l.monthName(start.month),
      start.year,
    );
  }
  return l.weekRangeDiffMonth(
    start.day,
    l.monthName(start.month),
    end.day,
    l.monthName(end.month),
    end.year,
  );
}

String _monthLabel(AppLocalizations l, DateTime month) =>
    l.monthYear(l.monthName(month.month), month.year);

String _dateLabel(AppLocalizations l, DateTime date, DateTime today) {
  if (DateUtils.isSameDay(date, today)) return l.today;
  if (DateUtils.isSameDay(date, DateUtils.addDaysToDate(today, -1))) {
    return l.yesterday;
  }
  return l.dateFull(date);
}

String _compactAmount(AppLocalizations l, int amountMl) {
  if (amountMl < 1000) return '$amountMl';
  final liters = amountMl / 1000;
  return l.compactThousands(
    l.decimal(
      double.parse(liters.toStringAsFixed(liters == liters.round() ? 0 : 1)),
    ),
  );
}
