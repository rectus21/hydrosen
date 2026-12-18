import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'clock_mascot.dart';

/// Animate only the arriving page. The previous form, scroll controller and
/// live thermos never coexist with another copy of themselves.
class PageArrival extends StatefulWidget {
  const PageArrival({super.key, required this.page, required this.child});
  final int page;
  final Widget child;
  @override
  State<PageArrival> createState() => _PageArrivalState();
}

class _PageArrivalState extends State<PageArrival>
    with SingleTickerProviderStateMixin {
  late final motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 290),
    value: 1,
  );
  double sign = 1;
  @override
  void didUpdateWidget(PageArrival old) {
    super.didUpdateWidget(old);
    if (widget.page != old.page) {
      sign = widget.page > old.page ? 1 : -1;
      motion.forward(from: 0);
    }
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: motion,
      child: widget.child,
      builder: (_, child) {
        final t = still ? 1.0 : Curves.easeOutCubic.transform(motion.value);
        return Transform.translate(
          offset: Offset(sign * 22 * (1 - t), 5 * (1 - t)),
          child: Opacity(opacity: .1 + .9 * t, child: child),
        );
      },
    );
  }
}

class HydroLaunch extends StatefulWidget {
  const HydroLaunch({super.key, required this.child, this.ready = true});
  final Widget child;
  final bool ready;
  @override
  State<HydroLaunch> createState() => _LaunchState();
}

class _LaunchState extends State<HydroLaunch>
    with SingleTickerProviderStateMixin {
  late final clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2080),
  );
  bool started = false, done = false, closing = false;
  static final font = (FontLoader(
    'HydroLogo',
  )..addFont(rootBundle.load('google_fonts/Nunito-Bold.ttf'))).load();
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (done) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      clock.stop();
      done = widget.ready;
      return;
    }
    if (started) {
      if (!clock.isAnimating) advance();
      return;
    }
    started = true;
    warm();
  }

  Future<void> warm() async {
    try {
      await Future.wait<dynamic>([
        font,
        precacheImage(ClockMascot.artwork, context),
      ]).timeout(const Duration(milliseconds: 500));
    } catch (_) {
      /* The wordmark can run without the artwork. */
    }
    if (mounted &&
        !done &&
        !MediaQuery.disableAnimationsOf(context) &&
        !closing) {
      advance();
    }
  }

  void advance() {
    if (closing) {
      finish();
      return;
    }
    clock.animateTo(.84).then((_) {
      if (mounted && widget.ready) finish();
    });
  }

  void dismiss() {
    setState(() => done = true);
  }

  void finish() {
    if (!widget.ready || done) return;
    closing = true;
    clock.animateTo(1, duration: const Duration(milliseconds: 340)).then((_) {
      if (mounted) dismiss();
    });
  }

  @override
  void didUpdateWidget(HydroLaunch old) {
    super.didUpdateWidget(old);
    if (widget.ready && !old.ready) {
      if (MediaQuery.disableAnimationsOf(context)) {
        done = true;
      } else if (clock.value >= .84 && !closing) {
        finish();
      }
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(excluding: !done, child: widget.child),
        if (!done)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.ready
                ? () {
                    clock.stop();
                    dismiss();
                  }
                : null,
            child: Semantics(
              label: 'HydroSen',
              image: true,
              child: AnimatedBuilder(
                animation: clock,
                builder: (_, _) {
                  final time = still ? .78 : clock.value;
                  final fade = Curves.easeInOut.transform(
                    ((time - .84) / .16).clamp(0, 1),
                  );
                  return Opacity(
                    opacity: 1 - fade,
                    child: LaunchFrame(time: time),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class LaunchFrame extends StatelessWidget {
  const LaunchFrame({super.key, required this.time});
  final double time;
  @override
  Widget build(BuildContext context) {
    final rise = Curves.easeOutBack.transform(((time - .32) / .26).clamp(0, 1));
    final reveal = Curves.easeOutCubic.transform(
      ((time - .30) / .25).clamp(0, 1),
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff073344), Color(0xff06596a), Color(0xff061e38)],
        ),
      ),
      child: CustomPaint(
        painter: _Pool(time),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 352,
              height: 364,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: 42 + 68 * (1 - rise) + 3 * math.sin(time * 14),
                    child: Opacity(
                      opacity: rise.clamp(0, 1),
                      child: Transform.scale(
                        scale: .52 + .48 * rise,
                        child: ClockMascot(side: 156, ring: (time - .51) / .30),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 225 + 14 * (1 - reveal),
                    child: ClipRect(
                      clipper: _WaveClip(reveal),
                      child: const Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: 'Hydro'),
                            TextSpan(
                              text: 'Sen',
                              style: TextStyle(color: Color(0xff83ffe2)),
                            ),
                          ],
                        ),
                        textDirection: TextDirection.ltr,
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          inherit: false,
                          fontFamily: 'HydroLogo',
                          fontSize: 52,
                          letterSpacing: -2.2,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WaveClip extends CustomClipper<Rect> {
  const _WaveClip(this.fraction);
  final double fraction;
  @override
  Rect getClip(Size s) => Rect.fromCenter(
    center: s.center(Offset.zero),
    width: s.width * fraction,
    height: s.height + 12,
  );
  @override
  bool shouldReclip(_WaveClip old) => fraction != old.fraction;
}

class _Pool extends CustomPainter {
  const _Pool(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final center = s.center(Offset.zero);
    final radius = s.shortestSide * .84;
    final light = Rect.fromCircle(
      center: center.translate(0, -50),
      radius: radius,
    );
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x9901c8bb), Color(0x000ebfbc)],
        ).createShader(light),
    );
    c.save();
    c.translate(center.dx, center.dy);
    c.scale(math.min(1.0, math.min(s.width / 352, s.height / 364)));
    c.translate(0, 21);
    const mint = Color(0xff8fffe4);
    final brush = Paint();
    for (int i = 0; i < 27; i++) {
      final pos = Offset(
        math.sin(i * 41.74) * 207,
        ((i * 132.47 - t * 56 + 900) % 900) - 450,
      );
      final r = 1.1 + 1.0 * math.sin(i + t * 6);
      c.drawCircle(
        pos,
        r,
        brush..color = mint.withValues(alpha: .19 + r * .13),
      );
    }
    final fall = (t / .29).clamp(0.0, 1.0);
    final age = ((t - .29) / .6).clamp(0.0, 1.0);
    for (int i = 0; i < 4; i++) {
      final u = (age - i * .105).clamp(0.0, 1.0);
      final r = 28 + 150 * (1 - (1 - u) * (1 - u));
      c.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 2, height: r * .38),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2 + 1.2 * (1 - u)
          ..color = mint.withValues(alpha: u == 0 ? .16 * fall : .66 * (1 - u)),
      );
    }
    c.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 138, height: 19),
      Paint()
        ..color = mint.withValues(alpha: .36 * fall)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    if (t < .29) {
      c.save();
      c.translate(0, -209 + 188 * fall * fall);
      c.scale(1 - .18 * fall, 1 + .23 * fall);
      final path = Path()
        ..moveTo(0, -38)
        ..cubicTo(-7, -20, -23, -10, -23, 3)
        ..cubicTo(-23, 34, 23, 34, 23, 3)
        ..cubicTo(23, -10, 7, -20, 0, -38)
        ..close();
      c.drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Color(0xff76ffe8),
              Color(0xff13bced),
              Color(0xffacfff8),
            ],
          ).createShader(path.getBounds()),
      );
      c.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Colors.white70,
      );
      c.drawOval(
        const Rect.fromLTWH(-15, -7, 7, 14),
        Paint()..color = Colors.white,
      );
      c.restore();
    } else {
      for (int i = 0; i < 16; i++) {
        final u = age * (1.6 + i % 4 * .2);
        if (u >= 1) continue;
        final x = (i.isEven ? 1 : -1) * (64 + 13 * (i % 8)) * u;
        final y = -(70 + 11 * (i % 5)) * 4 * u * (1 - u);
        c.drawCircle(
          Offset(x, y),
          (2 + i % 4) * (1 - u),
          brush..color = i % 3 == 0 ? Colors.white : mint,
        );
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Pool old) => old.t != t;
}
