part of 'records_section.dart';

/// Snapshot of the selected week and the same elapsed weekdays one week earlier.
class WeekReport {
  WeekReport(DateTime start, Map<DateTime, int> totals, this.goal, DateTime now)
    : days = List.generate(7, (i) => DateUtils.addDaysToDate(start, i)) {
    summary = PeriodSummary(days, totals, goal, now);
    values = [
      for (int i = 0; i < 7; i++)
        i < summary.elapsed ? totals[days[i]] ?? 0 : 0,
    ];
    previous = PeriodSummary(
      [
        for (final d in days.take(summary.elapsed))
          DateUtils.addDaysToDate(d, -7),
      ],
      totals,
      goal,
      now,
    );
  }
  final List<DateTime> days;
  final int goal;
  late final List<int> values;
  late final PeriodSummary summary, previous;
  int? get change => previous.total > 0 && summary.total > 0
      ? summary.total - previous.total
      : null;
  int? get best =>
      summary.total == 0 ? null : values.indexOf(values.reduce(math.max));
}

class WeeklyReview extends StatefulWidget {
  const WeeklyReview({super.key, required this.report, required this.onClose});
  final WeekReport report;
  final VoidCallback onClose;
  @override
  State<WeeklyReview> createState() => _WeeklyReviewState();
}

class _WeeklyReviewState extends State<WeeklyReview>
    with SingleTickerProviderStateMixin {
  static const ink = Color(0xff092736),
      mint = Color(0xff84f6da),
      muted = Color(0xffc0dde4);
  late final clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  );
  bool? still;
  int? selected;
  WeekReport get r => widget.report;
  bool get tr => context.l10n.localeName.startsWith('tr');
  String t(String a, String b) => tr ? a : b;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (still == reduced) return;
    still = reduced;
    if (reduced || r.summary.total == 0) {
      clock.value = 1;
    } else {
      clock.forward(from: 0);
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  double progress(double start, double end) => Curves.easeOutCubic.transform(
    ((clock.value - start) / (end - start)).clamp(0, 1),
  );
  String liters(int ml) =>
      (ml / 1000).toStringAsFixed(2).replaceAll('.', tr ? ',' : '.');
  Widget label(
    String text, {
    double size = 15,
    Color color = Colors.white,
    FontWeight weight = FontWeight.w700,
  }) => Text(
    text,
    textAlign: TextAlign.center,
    style: TextStyle(
      color: color,
      fontWeight: weight,
      fontSize: size,
      height: 1.25,
    ),
  );
  String get comparison {
    final delta = r.change;
    if (r.summary.total == 0) {
      return t('Bu hafta kayıt yok.', 'No entries for this week.');
    }
    if (delta == null) {
      return t(
        'Önceki dönemde kayıt yok.',
        'No entries for the previous period.',
      );
    }
    if (delta == 0) {
      return t(
        'Önceki haftanın aynı günleriyle eşit.',
        'Same total as these days last week.',
      );
    }
    final amount = delta.abs();
    return t(
      'Önceki haftanın aynı günlerine göre $amount ml ${delta > 0 ? "fazla" : "az"}',
      '$amount ml ${delta > 0 ? "more" : "less"} than the same days last week',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = r.summary;
    final height = MediaQuery.sizeOf(context).height;
    return Scaffold(
      backgroundColor: ink,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xff136b7a),
                  Color(0xff092837),
                  Color(0xff061e31),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x66ffffff), Colors.white, Colors.transparent],
                stops: [0, .46, 1],
              ).createShader(rect),
              child: Image.asset(
                'assets/scenes/klasik.png',
                width: double.infinity,
                height: height * .55,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                excludeFromSemantics: true,
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 490),
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              IconButton.filled(
                                key: const ValueKey('review-close'),
                                style: IconButton.styleFrom(
                                  backgroundColor: ink,
                                  foregroundColor: Colors.white,
                                ),
                                tooltip: t('Kapat', 'Close'),
                                onPressed: widget.onClose,
                                icon: const Icon(Icons.close_rounded),
                              ),
                              Expanded(
                                child: label(
                                  t('Haftalık özet', 'Weekly recap'),
                                  size: 21,
                                  color: ink,
                                  weight: FontWeight.w900,
                                ),
                              ),
                              if (still == false && s.total > 0)
                                IconButton.filled(
                                  key: const ValueKey('review-replay'),
                                  tooltip: t('Tekrar oynat', 'Replay'),
                                  style: IconButton.styleFrom(
                                    backgroundColor: ink,
                                    foregroundColor: mint,
                                  ),
                                  onPressed: () {
                                    setState(() => selected = null);
                                    clock.forward(from: 0);
                                  },
                                  icon: const Icon(Icons.replay_rounded),
                                )
                              else
                                const SizedBox(width: 48),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: ink.withValues(alpha: .86),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: label(_weekLabel(l, r.days.first), size: 13),
                          ),
                          const SizedBox(height: 8),
                          AnimatedBuilder(
                            animation: clock,
                            builder: (_, _) => Transform.translate(
                              offset: Offset(0, 10 * (1 - progress(0, .28))),
                              child: ClockMascot(
                                side: (height * .138).clamp(78, 128),
                                ring: (clock.value - .62) / .33,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: const Color(0xf2092b3f),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: Colors.white24),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 20,
                                  offset: Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                12,
                                18,
                                12,
                                16,
                              ),
                              child: Column(
                                children: [
                                  label(
                                    t('Toplam tüketim', 'Total intake'),
                                    size: 14,
                                    color: muted,
                                  ),
                                  Semantics(
                                    label: l.mlValue(s.total),
                                    excludeSemantics: true,
                                    child: AnimatedBuilder(
                                      animation: clock,
                                      builder: (_, _) => FittedBox(
                                        child: label(
                                          '${liters((s.total * progress(.03, .78)).round())} L',
                                          size: 44,
                                          weight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  AnimatedBuilder(
                                    animation: clock,
                                    child: label(
                                      comparison,
                                      size: 14,
                                      color: mint,
                                    ),
                                    builder: (_, child) => Opacity(
                                      opacity: progress(.52, .85),
                                      child: child,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: metric(
                                          t('Günlük ortalama', 'Daily average'),
                                          s.average,
                                          ' ml',
                                        ),
                                      ),
                                      Container(
                                        height: 38,
                                        width: 1,
                                        color: Colors.white24,
                                      ),
                                      Expanded(
                                        child: metric(
                                          t(
                                            'Hedefe ulaştığın gün',
                                            'Days at goal',
                                          ),
                                          s.hits,
                                          ' / ${s.elapsed}',
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  const Divider(
                                    color: Colors.white24,
                                    height: 1,
                                  ),
                                  const SizedBox(height: 12),
                                  label(
                                    l.dailyGoalMl(r.goal),
                                    color: muted,
                                    size: 13,
                                  ),
                                  SizedBox(
                                    height: (height * .19).clamp(125, 185),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        for (int i = 0; i < 7; i++)
                                          Expanded(child: day(i)),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (r.best != null)
                                    AnimatedBuilder(
                                      animation: clock,
                                      child: detail(),
                                      builder: (_, child) => Opacity(
                                        opacity: selected != null
                                            ? 1
                                            : progress(.68, .96),
                                        child: child,
                                      ),
                                    )
                                  else
                                    label(
                                      t(
                                        'Kayıt eklediğinde özetin burada belirecek.',
                                        'Add a drink to see your recap.',
                                      ),
                                      color: muted,
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          label(
                            t(
                              'Ayrıntı için bir güne dokun.',
                              'Tap a day for details.',
                            ),
                            color: muted,
                            size: 13,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget metric(String name, int value, String suffix) => Column(
    children: [
      Semantics(
        label: '$value$suffix',
        excludeSemantics: true,
        child: AnimatedBuilder(
          animation: clock,
          builder: (_, _) => label(
            '${(value * progress(.21, .79)).round()}$suffix',
            size: 21,
            weight: FontWeight.w900,
          ),
        ),
      ),
      label(name, color: muted, size: 13),
    ],
  );
  Widget detail() {
    final i = selected ?? r.best!;
    final date = r.days[i];
    final amount = r.values[i];
    final l = context.l10n;
    final caption = selected == null
        ? t('En yüksek kayıt', 'Highest intake')
        : t('Seçilen gün', 'Selected day');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 9),
      decoration: BoxDecoration(
        color: const Color(0xff16465a),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          label(caption, size: 13, color: muted),
          label(
            '${date.day} ${l.monthName(date.month)} · ${amount > 0 ? l.mlValue(amount) : t("Kayıt yok", "No entries")}',
            size: 17,
            color: mint,
          ),
        ],
      ),
    );
  }

  Widget day(int i) {
    final l = context.l10n;
    final future = i >= r.summary.elapsed;
    final amount = r.values[i];
    final peak = math.max(1, math.max(r.goal, r.values.reduce(math.max)));
    final hit = amount >= r.goal && r.goal > 0;
    final active = (selected ?? r.best) == i;
    final date = r.days[i];
    final name = l.weekdayShort(date.weekday);
    final tap = future || r.best == null
        ? null
        : () => setState(() => selected = selected == i ? null : i);
    return Semantics(
      onTap: tap,
      button: tap != null,
      selected: active,
      excludeSemantics: true,
      label:
          '$name ${date.day}, ${future ? t("Henüz gelmedi", "Upcoming") : l.mlValue(amount)}${hit ? t(", hedef tamamlandı", ", goal reached") : ""}',
      child: InkWell(
        key: ValueKey('review-day-$i'),
        borderRadius: BorderRadius.circular(14),
        onTap: tap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(2, 5, 2, 6),
          decoration: BoxDecoration(
            color: active ? Colors.white12 : null,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Expanded(
                child: AnimatedBuilder(
                  animation: clock,
                  builder: (_, _) {
                    final u = progress(.06 + i * .076, .43 + i * .076);
                    return Column(
                      children: [
                        SizedBox(
                          height: 24,
                          child: hit
                              ? Transform.scale(
                                  scale: Curves.easeOutBack.transform(
                                    ((u - .85) / .15).clamp(0, 1),
                                  ),
                                  child: const Icon(
                                    Icons.star_rounded,
                                    color: Color(0xffffd278),
                                    size: 22,
                                  ),
                                )
                              : null,
                        ),
                        Expanded(
                          child: CustomPaint(
                            painter: _LiquidColumn(
                              level: amount / peak * u,
                              goal: r.goal / peak,
                              phase: clock.value * 13 + i,
                              future: future,
                              hit: hit,
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                child: label(
                  name,
                  size: 13,
                  color: future ? Colors.white54 : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiquidColumn extends CustomPainter {
  const _LiquidColumn({
    required this.level,
    required this.goal,
    required this.phase,
    required this.future,
    required this.hit,
  });
  final double level, goal, phase;
  final bool future, hit;
  @override
  void paint(Canvas canvas, Size size) {
    final w = math.min(23.0, size.width * .74);
    final h = size.height;
    if (h <= 0) return;
    final bounds = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: w,
      height: h,
    );
    final pill = RRect.fromRectAndRadius(bounds, Radius.circular(w / 2));
    canvas.drawRRect(
      pill,
      Paint()..color = future ? Colors.white10 : Colors.white24,
    );
    if (level > 0) {
      canvas.save();
      canvas.clipRRect(pill);
      final y = h * (1 - level);
      final path = Path()..moveTo(bounds.left, y);
      for (int i = 0; i <= 16; i++) {
        path.lineTo(
          bounds.left + w * i / 16,
          y + math.sin(phase + i * math.pi / 8) * 1.8,
        );
      }
      path
        ..lineTo(bounds.right, h)
        ..lineTo(bounds.left, h)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: hit
                ? const [Color(0xff92ffe4), Color(0xff14beab)]
                : const [Color(0xff98e5ff), Color(0xff2798ef)],
          ).createShader(bounds),
      );
      canvas.restore();
    }
    if (goal > 0) {
      canvas.drawLine(
        Offset(bounds.left - 2, h * (1 - goal)),
        Offset(bounds.right + 2, h * (1 - goal)),
        Paint()
          ..color = Colors.white60
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(_LiquidColumn old) =>
      old.level != level ||
      old.phase != phase ||
      old.goal != goal ||
      old.hit != hit ||
      old.future != future;
}
