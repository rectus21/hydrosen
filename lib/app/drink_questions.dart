import 'package:flutter/material.dart';

import 'brand_motion.dart';
import 'clock_mascot.dart';

import 'package:flutter/services.dart';

import '../domain/app_settings.dart';
import '../domain/drink_plan.dart';
import '../domain/reminder_planner.dart';

class DrinkQuestions extends StatefulWidget {
  const DrinkQuestions({
    super.key,
    required this.plan,
    required this.onDone,
    required this.glass,
    required this.initialGoal,
  });
  final DrinkPlan plan;
  final VoidCallback onDone;
  final int glass, initialGoal;
  @override
  State<DrinkQuestions> createState() => _QuestionsState();
}

class _QuestionsState extends State<DrinkQuestions> {
  DrinkPlan get p => widget.plan;
  static const ink = Color(0xff113749), teal = Color(0xff006e67);
  bool get tr => Localizations.localeOf(context).languageCode == 'tr';
  String t(String a, String b) => tr ? a : b;
  String? error;
  final scroll = ScrollController();
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void go(int page) {
    FocusScope.of(context).unfocus();
    if (page > p.page && p.page == 0) {
      final age = int.tryParse(p.age) ?? 0,
          weight = int.tryParse(p.weight) ?? 0;
      if (p.age.isNotEmpty && (age < 1 || age > 120) ||
          p.weight.isNotEmpty && (weight < 1 || weight > 600)) {
        setState(
          () => error = t(
            'Yaşı ve kiloyu kontrol et veya boş bırak.',
            'Check age and weight or leave them blank.',
          ),
        );
        return;
      }
    }
    if (page == 4) {
      widget.onDone();
      return;
    }
    scroll.jumpTo(0);
    setState(() {
      error = null;
      p.page = page;
    });
  }

  Widget field(
    String id,
    String label,
    String value,
    ValueChanged<String> update, {
    bool number = true,
  }) => TextFormField(
    key: ValueKey(id),
    initialValue: value,
    keyboardType: number ? TextInputType.number : TextInputType.name,
    inputFormatters: [
      if (number) FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(number ? 3 : 20),
    ],
    onChanged: (v) {
      update(v);
      if (number) p.editedMl = null;
      if (error != null) setState(() => error = null);
    },
    textInputAction: TextInputAction.next,
    style: const TextStyle(color: ink),
    decoration: InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xff426575)),
      floatingLabelStyle: const TextStyle(color: teal),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
  Widget option(
    String id,
    String label,
    bool selected,
    VoidCallback choose, {
    IconData? icon,
  }) => Semantics(
    selected: selected,
    child: OutlinedButton(
      key: ValueKey(id),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        foregroundColor: selected ? Colors.white : ink,
        backgroundColor: selected ? teal : Colors.white,
        side: BorderSide(color: selected ? teal : const Color(0xffc7dfdf)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      onPressed: () => setState(choose),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 21),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ),
          if (icon != null) ...[
            const Spacer(),
            Icon(
              selected ? Icons.check_circle : Icons.circle_outlined,
              size: 18,
            ),
          ],
        ],
      ),
    ),
  );
  Widget note(String s) => Text(
    s,
    textAlign: TextAlign.center,
    style: const TextStyle(
      fontSize: 14,
      color: Color(0xff435f6d),
      height: 1.35,
    ),
  );
  String cadence(int i) =>
      i % 60 == 0 ? '${i ~/ 60} ${t("saat", "h")}' : '$i ${t("dk", "min")}';
  List<Widget> responses() {
    switch (p.page) {
      case 0:
        return [
          note(
            t(
              'Sorular isteğe bağlı. Yanıtların yalnızca bu kurulumda kullanılır.',
              'All questions are optional. Answers are used only during setup.',
            ),
          ),
          const SizedBox(height: 18),
          field(
            'user-name',
            t('Sana nasıl hitap edelim?', 'What should we call you?'),
            p.nickname,
            (v) => p.nickname = v,
            number: false,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: field('age', t('Yaş', 'Age'), p.age, (v) => p.age = v),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: field(
                  'weight',
                  t('Kilo (kg)', 'Weight (kg)'),
                  p.weight,
                  (v) => p.weight = v,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          note(t('Cinsiyet', 'Gender')),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final g in ReferenceGroup.values)
                option(
                  g.name,
                  [
                    t('Kadın', 'Woman'),
                    t('Erkek', 'Man'),
                    t('Diğer', 'Other'),
                  ][g.index],
                  g == p.group,
                  () {
                    p.group = p.group == g ? null : g;
                    p.editedMl = null;
                  },
                ),
            ],
          ),
          if (error != null)
            Text(error!, style: const TextStyle(color: Colors.red)),
        ];
      case 1:
        return [
          note(
            t(
              'Gününü en iyi anlatan seçeneği işaretle.',
              'Pick the option that best describes your day.',
            ),
          ),
          const SizedBox(height: 14),
          for (final r in Routine.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: option(
                r.name,
                [
                  t('Sakin, genelde oturarak', 'Mostly seated'),
                  t('Yoğun, suyu unutuyorum', 'Busy, I forget to drink'),
                  t('Hareketli, spor yapıyorum', 'Active, I exercise'),
                  t('Kendi hedefimi gireceğim', 'I have my own target'),
                ][r.index],
                p.routine == r,
                () {
                  p.routine = p.routine == r ? null : r;
                  p.editedMl = null;
                },
                icon: [
                  Icons.chair_outlined,
                  Icons.work_outline,
                  Icons.directions_run,
                  Icons.tune,
                ][r.index],
              ),
            ),
          note(
            t(
              'Sıvı kısıtlaman varsa, hamileysen veya emziriyorsan kendi hedefini seç.',
              'If pregnant, breastfeeding or on a fluid restriction, choose your own target.',
            ),
          ),
        ];
      case 2:
        return [
          note(
            t(
              'Ne sıklıkla su içmek istersin?',
              'How often would you like to drink water?',
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 9,
            runSpacing: 10,
            children: [
              for (final i in ReminderPlanner.intervals)
                option(
                  'every-$i',
                  cadence(i),
                  p.interval == i,
                  () => p.interval = p.interval == i ? null : i,
                ),
            ],
          ),
          const SizedBox(height: 16),
          note(
            t(
              'Seçimin hatırlatma aralığı olur. Bildirimleri daha sonra Hatırlatıcı bölümünden açabilirsin.',
              'This sets your reminder interval. Turn notifications on later under Reminders.',
            ),
          ),
        ];
      default:
        final goal = p.editedMl ?? p.estimate ?? widget.initialGoal;
        final kg = int.tryParse(p.weight);
        final glasses = (goal / widget.glass).toStringAsFixed(
          goal % widget.glass == 0 ? 0 : 1,
        );
        return [
          note(
            p.estimate == null
                ? t(
                    'Hedefini kendin belirle. Başlangıç değeri uygulama ayarındandır.',
                    'Choose your own goal. The starting value is the app default.',
                  )
                : t(
                    'Yetişkinler için tahmini içecek hedefi',
                    'Estimated adult beverage goal',
                  ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final sign in [-1, 1]) ...[
                if (sign == 1) const SizedBox(width: 6),
                IconButton.filledTonal(
                  key: ValueKey('adjust-$sign'),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xffdaf3ed),
                    foregroundColor: teal,
                  ),
                  tooltip: sign < 0 ? '-100 ml' : '+100 ml',
                  onPressed:
                      goal + sign * 100 ==
                          AppSettings.normalizeGoal(goal + sign * 100)
                      ? () => setState(() => p.editedMl = goal + sign * 100)
                      : null,
                  icon: Icon(sign < 0 ? Icons.remove : Icons.add),
                ),
                if (sign == -1)
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: FittedBox(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: goal.toDouble()),
                          duration: Duration(
                            milliseconds:
                                MediaQuery.disableAnimationsOf(context)
                                ? 0
                                : 550,
                          ),
                          curve: Curves.easeOut,
                          builder: (_, value, _) => Text(
                            '${value.round()} ml',
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              color: teal,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          note(
            [
              t(
                '${widget.glass} ml’lik ${glasses.replaceAll(".", ",")} bardak',
                '$glasses × ${widget.glass} ml',
              ),
              if (p.interval != null)
                t(
                  '${cadence(p.interval!)} arayla',
                  'Every ${cadence(p.interval!)}',
                ),
            ].join('  ·  '),
          ),
          if (kg != null && kg > 0 && p.estimate != null)
            note(
              t(
                '$kg kg için yaklaşık ${(goal / kg).round()} ml/kg',
                'About ${(goal / kg).round()} ml/kg at $kg kg',
              ),
            ),
          const SizedBox(height: 14),
          if (p.estimate != null)
            note(
              t(
                'EFSA’nın günlük toplam su referansı ${p.group == ReferenceGroup.female ? "2" : "2,5"} L. Yaklaşık %20’sini yiyeceklerden varsaydık. Diğer içecekler de sayılır.',
                'EFSA total water reference is ${p.group == ReferenceGroup.female ? "2" : "2.5"} L/day. We assume about 20% from food. Other drinks count too.',
              ),
            ),
          const SizedBox(height: 8),
          note(switch (p.routine) {
            Routine.active => t(
              'Sıcak hava ve terleme ihtiyacını değiştirebilir.',
              'Heat and sweating may change your needs.',
            ),
            Routine.busy => t(
              'Yoğun günlerde bardağını göz önünde tut.',
              'Keep your glass in sight on busy days.',
            ),
            Routine.calm => t(
              'Kısa molalarda su içmeyi deneyebilirsin.',
              'Try taking water breaks during your day.',
            ),
            _ => t(
              'Özel bir sıvı hedefin varsa onu kullan.',
              'Follow any personal fluid target you have been given.',
            ),
          }),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = p.page;
    final title = [
      t('Seni tanıyalım', 'Let’s meet'),
      t('Günün nasıl geçiyor?', 'What’s your day like?'),
      t('Su içme ritmin', 'Your drinking rhythm'),
      t('Günlük hedefin', 'Your daily goal'),
    ][step];
    return PopScope(
      canPop: step == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && step > 0) go(step - 1);
      },
      child: Scaffold(
        backgroundColor: const Color(0xffd2eee4),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/scenes/klasik.png',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, b) => SingleChildScrollView(
                  controller: scroll,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: b.maxHeight),
                    child: Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 460),
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                if (step > 0)
                                  IconButton.filled(
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: ink,
                                    ),
                                    onPressed: () => go(step - 1),
                                    icon: const Icon(Icons.arrow_back_rounded),
                                  )
                                else
                                  const Icon(
                                    Icons.water_drop_rounded,
                                    color: teal,
                                  ),
                                const SizedBox(width: 8),
                                const Text(
                                  'HydroSen',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: ink,
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  key: const ValueKey('skip-plan'),
                                  style: TextButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: teal,
                                  ),
                                  onPressed: () {
                                    p.interval = null;
                                    p.editedMl = widget.initialGoal;
                                    widget.onDone();
                                  },
                                  child: Text(t('Atla', 'Skip')),
                                ),
                              ],
                            ),
                            TweenAnimationBuilder<double>(
                              key: ValueKey(step),
                              duration: Duration(
                                milliseconds:
                                    MediaQuery.disableAnimationsOf(context)
                                    ? 0
                                    : 740,
                              ),
                              tween: Tween(begin: 0, end: 1),
                              builder: (_, ring, _) => ClockMascot(
                                side: (b.maxHeight * .23).clamp(82, 196),
                                ring: ring,
                              ),
                            ),
                            PageArrival(
                              page: step,
                              child: Container(
                                padding: const EdgeInsets.fromLTRB(
                                  18,
                                  20,
                                  18,
                                  16,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xfaf9fffe),
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x23033645),
                                      blurRadius: 24,
                                      offset: Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        for (int i = 0; i < 4; i++)
                                          Container(
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 3,
                                            ),
                                            height: 5,
                                            width: i == step ? 34 : 14,
                                            decoration: BoxDecoration(
                                              color: i <= step
                                                  ? teal
                                                  : const Color(0xffc5dedb),
                                              borderRadius:
                                                  BorderRadius.circular(9),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    if (step == 1 &&
                                        p.nickname.trim().isNotEmpty)
                                      note(
                                        t(
                                          'Merhaba, ${p.nickname.trim()}!',
                                          'Hi, ${p.nickname.trim()}!',
                                        ),
                                      ),
                                    Text(
                                      title,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: ink,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 25,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    ...responses(),
                                    const SizedBox(height: 16),
                                    SizedBox(
                                      width: double.infinity,
                                      child: FilledButton.icon(
                                        key: const ValueKey('plan-next'),
                                        onPressed: () => go(step + 1),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: teal,
                                          foregroundColor: Colors.white,
                                          minimumSize: const Size(0, 54),
                                        ),
                                        iconAlignment: IconAlignment.end,
                                        icon: const Icon(
                                          Icons.arrow_forward_rounded,
                                        ),
                                        label: Text(
                                          step == 3
                                              ? t(
                                                  'Karakterimi seç',
                                                  'Choose my buddy',
                                                )
                                              : t('Devam et', 'Continue'),
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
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
      ),
    );
  }
}
