import 'package:flutter/material.dart';

import 'brand_motion.dart';

import '../domain/bottle_name.dart';
import '../domain/drink_plan.dart';
import '../features/home/reminder_controller.dart';
import 'drink_questions.dart';
import '../features/settings/settings_controller.dart';
import '../features/thermos/thermos_theme.dart';
import '../l10n/l10n.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key, required this.settings, required this.onDone});
  final SettingsController settings;
  final VoidCallback onDone;
  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> with SingleTickerProviderStateMixin {
  static const ink = Color(0xff103447);
  static const teal = Color(0xff006e67);
  static const first = ['panda', 'kedi', 'yesilelma', 'tavsan', 'penguen'];
  final choices = [
    ...first.map(ThermosTheme.byId),
    ...ThermosTheme.all.where((t) => !first.contains(t.id)),
  ];
  final name = TextEditingController();
  final strip = ScrollController();
  late final float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  final plan = DrinkPlan();
  bool questions = true;
  int index = 0;
  ThermosTheme get theme => choices[index];
  bool naming = false, saving = false;
  String? error;
  bool get tr => Localizations.localeOf(context).languageCode == 'tr';
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      float.stop();
    } else if (!float.isAnimating) {
      float.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    float.dispose();
    name.dispose();
    strip.dispose();
    super.dispose();
  }

  void select(int i) {
    if (saving || naming) return;
    setState(() {
      index = i % choices.length;
      name.clear();
      error = null;
    });
    if (strip.hasClients) {
      final target = (index * 68 + 34 - strip.position.viewportDimension / 2)
          .clamp(0.0, strip.position.maxScrollExtent)
          .toDouble();
      if (MediaQuery.disableAnimationsOf(context)) {
        strip.jumpTo(target);
      } else {
        strip.animateTo(
          target,
          duration: const Duration(milliseconds: 270),
          curve: Curves.easeOut,
        );
      }
    }
  }

  void back() => setState(() {
    if (!naming) questions = true;
    naming = false;
    error = null;
  });
  Future<void> start() async {
    if (saving) return;
    if (!naming) {
      setState(() => naming = true);
      return;
    }
    final result = BottleName.validate(name.text);
    if (!result.isOk) {
      setState(() => error = result.messageFor(context.l10n));
      return;
    }
    final custom = result.name!;
    final current = widget.settings.settings;
    final names = {...current.bottleNames};
    if (custom.isNotEmpty &&
        custom != theme.name &&
        custom != context.l10n.themeName(theme.id, fallback: theme.name)) {
      names[theme.id] = custom;
    } else {
      names.remove(theme.id);
    }
    FocusScope.of(context).unfocus();
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await widget.settings.restore(
        current.copyWith(
          theme: theme,
          bottleNames: names,
          goalMl: plan.editedMl ?? plan.estimate ?? current.goalMl,
        ),
      );
      if (plan.interval != null) {
        await ReminderController.saveInterval(plan.interval!);
      }
      if (mounted) widget.onDone();
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          error = tr
              ? 'Kaydedilemedi. Tekrar dene.'
              : 'Could not save. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (questions) {
      return DrinkQuestions(
        plan: plan,
        glass: widget.settings.glassMl,
        initialGoal: widget.settings.goalMl,
        onDone: () => setState(() => questions = false),
      );
    }
    final id = theme.id;
    final label = context.l10n.themeName(id, fallback: theme.name);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final duration = Duration(milliseconds: reduce ? 0 : 360);
    final pose = naming ? (id == 'kurt' ? 'howl' : 'happy') : 'normal';
    final scene = const {'sonbahar', 'kurbaga'}.contains(id) ? 'panda' : id;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !saving) back();
      },
      child: Scaffold(
        backgroundColor: const Color(0xffd7f4ef),
        body: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: duration,
              layoutBuilder: (current, previous) => Stack(
                fit: StackFit.expand,
                children: [...previous, ?current],
              ),
              child: Image.asset(
                'assets/scenes/$scene.png',
                key: ValueKey(scene),
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x66ffffff),
                    Color(0x00ffffff),
                    Color(0x55abdfd9),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, bounds) {
                  final hero = (bounds.maxHeight * .39).clamp(140.0, 340.0);
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: bounds.maxHeight),
                      child: Center(
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 480),
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  IconButton.filledTonal(
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: ink,
                                    ),
                                    onPressed: saving ? null : back,
                                    icon: const Icon(Icons.arrow_back_rounded),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: .88,
                                      ),
                                      borderRadius: BorderRadius.circular(28),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.water_drop_rounded,
                                          color: teal,
                                          size: 18,
                                        ),
                                        SizedBox(width: 5),
                                        Text(
                                          'HydroSen',
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w900,
                                            color: ink,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  const SizedBox(width: 48),
                                ],
                              ),
                              GestureDetector(
                                onHorizontalDragEnd: (d) {
                                  final v = d.primaryVelocity ?? 0;
                                  if (v.abs() > 80) {
                                    select(index - v.sign.toInt());
                                  }
                                },
                                child: SizedBox(
                                  height: hero,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Container(
                                        decoration: const BoxDecoration(
                                          gradient: RadialGradient(
                                            colors: [
                                              Color(0xeaffffff),
                                              Color(0x00ffffff),
                                            ],
                                          ),
                                        ),
                                      ),
                                      AnimatedBuilder(
                                        animation: float,
                                        builder: (context, child) =>
                                            Transform.translate(
                                              offset: Offset(
                                                0,
                                                reduce
                                                    ? 0
                                                    : 12 *
                                                              Curves.easeInOut
                                                                  .transform(
                                                                    float.value,
                                                                  ) -
                                                          6,
                                              ),
                                              child: child,
                                            ),
                                        child: AnimatedSwitcher(
                                          duration: duration,
                                          switchInCurve: Curves.easeOutBack,
                                          transitionBuilder: (child, a) =>
                                              ScaleTransition(
                                                scale: Tween(
                                                  begin: .72,
                                                  end: 1.0,
                                                ).animate(a),
                                                child: child,
                                              ),
                                          child: Image.asset(
                                            'assets/caps/${id}_$pose.png',
                                            key: ValueKey('$id-$pose'),
                                            width: hero * .83,
                                            height: hero * .83,
                                            semanticLabel: label,
                                          ),
                                        ),
                                      ),
                                      if (!naming)
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            for (final step in [-1, 1])
                                              IconButton.filled(
                                                style: IconButton.styleFrom(
                                                  backgroundColor: Colors.white
                                                      .withValues(alpha: .88),
                                                  foregroundColor: ink,
                                                ),
                                                onPressed: () =>
                                                    select(index + step),
                                                icon: Icon(
                                                  step < 0
                                                      ? Icons
                                                            .chevron_left_rounded
                                                      : Icons
                                                            .chevron_right_rounded,
                                                ),
                                                tooltip: step < 0
                                                    ? (tr
                                                          ? 'Önceki'
                                                          : 'Previous')
                                                    : (tr ? 'Sonraki' : 'Next'),
                                              ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              PageArrival(
                                page: naming ? 1 : 0,
                                child: Container(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    21,
                                    16,
                                    18,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xfaf9fffe),
                                    borderRadius: BorderRadius.circular(32),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.5,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x23033645),
                                        blurRadius: 30,
                                        offset: Offset(0, 12),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          for (final active in [
                                            !naming,
                                            naming,
                                          ])
                                            AnimatedContainer(
                                              duration: duration,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 3,
                                                  ),
                                              height: 5,
                                              width: active ? 31 : 9,
                                              decoration: BoxDecoration(
                                                color: active
                                                    ? teal
                                                    : const Color(0xffc5dedb),
                                                borderRadius:
                                                    BorderRadius.circular(9),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        naming
                                            ? (tr
                                                  ? 'Adı ne olsun?'
                                                  : 'What’s their name?')
                                            : (tr
                                                  ? 'Su arkadaşını seç'
                                                  : 'Choose your buddy'),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: ink,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 26,
                                          height: 1.2,
                                        ),
                                      ),
                                      const SizedBox(height: 7),
                                      Text(
                                        naming
                                            ? (tr
                                                  ? 'İstersen $label olarak kalsın.'
                                                  : 'You can keep $label, too.')
                                            : (tr
                                                  ? 'Her bardakta seninle sevinsin.'
                                                  : 'Celebrate every glass together.'),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: Color(0xff426575),
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      if (!naming) ...[
                                        SizedBox(
                                          height: 68,
                                          child: ListView.builder(
                                            controller: strip,
                                            scrollDirection: Axis.horizontal,
                                            itemExtent: 68,
                                            itemCount: choices.length,
                                            itemBuilder: (context, i) {
                                              final t = choices[i];
                                              return Semantics(
                                                selected: index == i,
                                                button: true,
                                                label: context.l10n.themeName(
                                                  t.id,
                                                  fallback: t.name,
                                                ),
                                                child: GestureDetector(
                                                  key: ValueKey('pick-${t.id}'),
                                                  onTap: () => select(i),
                                                  child: AnimatedContainer(
                                                    duration: duration,
                                                    margin:
                                                        const EdgeInsets.all(3),
                                                    padding:
                                                        const EdgeInsets.all(3),
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: Color.lerp(
                                                        Colors.white,
                                                        t.water,
                                                        .22,
                                                      ),
                                                      border: Border.all(
                                                        width: 2.5,
                                                        color: i == index
                                                            ? teal
                                                            : Colors
                                                                  .transparent,
                                                      ),
                                                    ),
                                                    child: Image.asset(
                                                      'assets/caps/${t.id}_normal.png',
                                                      excludeFromSemantics:
                                                          true,
                                                      cacheWidth: 144,
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          label,
                                          style: const TextStyle(
                                            color: teal,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ] else
                                        TextField(
                                          controller: name,
                                          enabled: !saving,
                                          textCapitalization:
                                              TextCapitalization.words,
                                          textInputAction: TextInputAction.done,
                                          onSubmitted: (_) => start(),
                                          onChanged: (_) {
                                            if (error != null) {
                                              setState(() => error = null);
                                            }
                                          },
                                          style: const TextStyle(color: ink),
                                          decoration: InputDecoration(
                                            labelStyle: const TextStyle(
                                              color: Color(0xff426575),
                                            ),
                                            floatingLabelStyle: const TextStyle(
                                              color: teal,
                                            ),
                                            hintStyle: const TextStyle(
                                              color: Color(0xff56717a),
                                            ),
                                            labelText: tr
                                                ? 'İsim (isteğe bağlı)'
                                                : 'Name (optional)',
                                            hintText: label,
                                            errorText: error,
                                            errorMaxLines: 3,
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(18),
                                            ),
                                          ),
                                        ),
                                      const SizedBox(height: 18),
                                      SizedBox(
                                        width: double.infinity,
                                        child: FilledButton.icon(
                                          key: const ValueKey('welcome-next'),
                                          onPressed: saving ? null : start,
                                          style: FilledButton.styleFrom(
                                            backgroundColor: teal,
                                            foregroundColor: Colors.white,
                                            minimumSize: const Size(0, 56),
                                            textStyle: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          iconAlignment: IconAlignment.end,
                                          icon: saving
                                              ? const SizedBox.square(
                                                  dimension: 20,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                      ),
                                                )
                                              : const Icon(
                                                  Icons.arrow_forward_rounded,
                                                ),
                                          label: Text(
                                            naming
                                                ? (tr
                                                      ? 'Başlayalım'
                                                      : 'Let’s start')
                                                : (tr
                                                      ? 'Devam et'
                                                      : 'Continue'),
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
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
