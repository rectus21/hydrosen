import '../../domain/accessory.dart';
import '../../app/scene_light.dart';
import '../../l10n/l10n.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sensors_plus/sensors_plus.dart' show AccelerometerEvent;

import 'character_reaction.dart';
import 'character_idle.dart';
import 'character_stroke.dart';

import 'package:flutter/gestures.dart' show DragStartBehavior;

import 'hydration_mood.dart';
import 'device_tilt.dart';
import 'celebration_painter.dart';
import 'celebrations/celebration_registry.dart';
import 'celebrations/panda_moment.dart';
import 'illustrated_artwork.dart';
import 'slosh_model.dart';
import 'thermos_painter.dart';
import 'thermos_theme.dart';
import 'wolf_artwork.dart';

/// Animasyonlu termos: su seviyesi yumuşakça yükselir, yüzey hafifçe dalgalanır.
/// Telefonun eğimi dengeyi belirler, su olaylarla çalkalanır ([SloshModel]):
/// - su eklenince (miktar büyüdükçe daha güçlü), silinince (daha hafif),
/// - termosa dokununca sallanır; yatay sürükleyince su o yöne eğilir,
///   bırakınca sönümlenerek durulur,
/// - hedef kutlaması başlayınca ([celebrations] artınca).
/// Cihazda "animasyonları azalt" açıksa su yine hareket eder (yoksa web'de
/// tarayıcı/işletim sistemi bu tercihi bildirdiğinde hiçbir tepki görünmezdi)
/// ama çok daha hafif ([_reducedGain]); sürekli yüzey titreşimi kapanır ve
/// seviye anında güncellenir.
class ThermosView extends StatefulWidget {
  const ThermosView({
    super.key,
    required this.progress,
    required this.goalMl,
    this.totalMl,
    this.motion = phoneMotion,
    this.celebrations = 0,
    this.shape = ThermosShape.chubby,
    this.theme = ThermosTheme.classic,
    this.accessory,
    this.happy = false,
    this.celebrationT,
    this.celebrationLoop,
    this.animatedCelebrations = false,
  });

  /// Döngü evresinde birikimli tur (tam kısım tur, kesir evre); yoksa null.
  /// CelebrationOverlay.loopProgress ile paylaşılır; kapak pozunu sürer.
  final ValueListenable<double?>? celebrationLoop;

  /// "Hareketli kutlamalar": açıksa sistem "azalt" dese de kapak pozu uygulanır.
  final bool animatedCelebrations;

  final double progress;
  final Stream<AccelerometerEvent>? Function() motion;
  final int goalMl;

  /// Bugünün toplamı (ml). Değişimi çalkalanmanın gücünü belirler; verilmezse
  /// [progress] değişiminden tahmin edilir. Yalnız hedef değişirse çalkalanmaz.
  final int? totalMl;

  /// Kutlama sayacı; her artışında su bir kez coşkuyla çalkalanır.
  final int celebrations;
  final ThermosShape shape;
  final ThermosTheme theme;
  final Accessory? accessory;

  /// Hedefe ulaşıldı: kapaktaki karakter mutlu ifadeye geçer.
  final bool happy;

  /// Kutlama ilerlemesi (0..1; kutlama yoksa null). İmza animasyonunun
  /// kapak hareketini sürer; CelebrationOverlay.progress ile paylaşılır.
  final ValueListenable<double?>? celebrationT;

  @override
  State<ThermosView> createState() => _ThermosViewState();
}

class _ThermosViewState extends State<ThermosView>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  /// "Animasyonları azalt" açıkken çalkalanma gücünün çarpanı.
  static const _reducedGain = 0.35;

  static final _noCelebration = ValueNotifier<double?>(null);

  late final Ticker _ticker = createTicker(_tick);
  final _slosh = SloshModel();
  Duration _last = Duration.zero;
  double _time = 0;
  final _sequence = IdleSequence();
  IdleMoment? _moment;

  bool _dragging = false;

  void _interruptIdle({bool afterDrag = false}) {
    _moment = null;
    _sequence.reset(_time, afterDrag: afterDrag);
  }

  void _advanceIdle() {
    if (!_visible ||
        !_active ||
        widget.happy ||
        widget.celebrationT?.value != null ||
        widget.celebrationLoop?.value != null ||
        _dragging ||
        _moodTimer != null ||
        _pourStart != null) {
      _interruptIdle();
      return;
    }
    _moment = _sequence.sample(widget.theme.id, _time);
  }

  double? _tapStart;
  TouchStyle _touch = TouchStyle.tap;
  CharacterStroke? _stroke;
  double? _sipStart;
  Timer? _moodTimer;

  void _clearMood() {
    _moodTimer?.cancel();
    _moodTimer = null;
  }

  void _showSipMood() {
    _clearMood();
    // The sip takes 1.4 s. Keep the expression for another 3 s,
    // even when reduced motion stops the animation ticker.
    final reduced = MediaQuery.disableAnimationsOf(context);
    _moodTimer = Timer(Duration(milliseconds: reduced ? 3000 : 4400), () {
      setState(() {
        _moodTimer = null;
        _sipStart = null;
      });
    });
  }

  SipStyle? _lastSip;
  double _tapSide = 1;

  CharacterReaction _reaction() {
    double? phase(double? start, double duration) {
      if (start == null) return null;
      final t = (_time - start) / duration;
      return t >= 1 ? null : t;
    }

    return CharacterReaction(
      tap: phase(_tapStart, _touch == TouchStyle.pet ? 1.85 : 1.25),
      touch: _touch,
      sipStyle: _lastSip,
      sip: phase(_sipStart, 1.4),
      lean: _slosh.tilt,
      side: _tapSide,
    );
  }

  int _addedMl = 0;
  double? _pourStart;
  double _pourStrength = 0;
  StreamSubscription<AccelerometerEvent>? _motion;
  bool _visible = false;
  bool _landscape = false;
  bool _active = true;
  double _filteredTilt = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    _active = state == null || state == AppLifecycleState.resumed;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    _interruptIdle();
    _syncMotion();
  }

  void _stopMotion() {
    _motion?.cancel();
    _motion = null;
    _filteredTilt = 0;
    _slosh.setGravity(0);
  }

  void _syncMotion() {
    if (!_visible || !_active || _reduceMotion || widget.progress <= 0) {
      _stopMotion();
      return;
    }
    _motion ??= widget.motion()?.listen(
      (sample) {
        final target = surfaceTilt(
          sample.x,
          sample.y,
          landscape: _landscape,
        ).clamp(-SloshModel.maxTilt, SloshModel.maxTilt);
        _filteredTilt += (target - _filteredTilt) * .35;
        _slosh.setGravity(_filteredTilt.abs() < .006 ? 0 : _filteredTilt);
      },
      onError: (Object _) => _stopMotion(),
      cancelOnError: true,
    );
  }

  late double _shown = widget.progress;
  bool _reduceMotion = false;

  /// Çalkalanma yönü her itkide değişir (rastgelelik yok, deterministik).
  double _side = 1;
  double _dragDx = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.of(context).disableAnimations;
    _visible = TickerMode.valuesOf(context).enabled;
    _landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    _syncMotion();
    _syncBlinkArt();
    if (!_visible || _reduceMotion) _interruptIdle();
    if (_reduceMotion) {
      _tapStart = _sipStart = null;
      _pourStart = null;
      _shown = widget.progress;
      // Sürekli titreşim yok: ticker yalnız su hareket ederken çalışır.
      if (_slosh.isAtRest) _ticker.stop();
    } else {
      _wake();
    }
  }

  // Kırpmayı da çizilen karelerle ilerlet. Yavaş cihazlarda iki kare
  // arasında başlayıp biten bir zamanlayıcı hiç görünmeyebilir.
  final _rng = math.Random();
  double _nextBlink = 0;
  bool _doubleBlink = false;

  bool _blinkFrame(CharacterReaction reaction, bool intro) {
    if (_reduceMotion ||
        intro ||
        BlinkArtwork.imageFor(widget.theme.id) == null) {
      return false;
    }
    if (reaction.tap != null) return reaction.eyesClosed;
    if (reaction.sip case final t?) return t < .14;
    final age = _time - _nextBlink;
    return age >= 0 && (age < .24 || (_doubleBlink && age >= .40 && age < .60));
  }

  /// Göz kırpma kapağını tutan tema (yüklü ya da yükleniyor); yoksa null.
  String? _blinkId;

  /// Etkin tema için kapağı ister, önceki temanınkini bırakır; hareketi
  /// azalt açıkken hiç yüklemez.
  void _syncBlinkArt() {
    final want = _reduceMotion ? null : widget.theme.id;
    if (want == _blinkId) return;
    final old = _blinkId;
    _blinkId = want;
    if (old != null) BlinkArtwork.release(old);
    if (want != null) {
      unawaited(BlinkArtwork.acquire(want));
      _nextBlink = _time + .65 + _rng.nextDouble() * .45;
      _doubleBlink = true;
    }
  }

  void _wake() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  @override
  void didUpdateWidget(ThermosView old) {
    super.didUpdateWidget(old);
    if (old.motion != widget.motion) _stopMotion();
    _syncMotion();
    _syncBlinkArt();
    if (_reduceMotion) _shown = widget.progress;
    final now = widget.totalMl, before = old.totalMl;
    final deltaMl = now != null && before != null
        ? now - before
        : ((widget.progress - old.progress) * widget.goalMl).round();
    if (widget.theme != old.theme ||
        widget.shape != old.shape ||
        deltaMl != 0) {
      _stroke = null;
      _interruptIdle();
    }
    if (widget.theme != old.theme ||
        widget.happy != old.happy ||
        widget.goalMl != old.goalMl ||
        deltaMl < 0) {
      _clearMood();
      _tapStart = _sipStart = null;
    }
    if (deltaMl > 0) {
      if (!widget.happy &&
          widget.theme == old.theme &&
          widget.goalMl == old.goalMl) {
        _showSipMood();
      }
      // Eklenen miktar büyüdükçe daha güçlü (250 ml ≈ 1, 1 L ≈ 2).
      final s = math.sqrt(deltaMl / 250).clamp(0.5, 2.2);
      if (!_reduceMotion) {
        final repeatSip = old.happy && widget.celebrationT?.value == null;
        if ((!widget.happy || repeatSip) && widget.theme == old.theme) {
          final choices = SipStyle.values.where((v) => v != _lastSip).toList();
          _lastSip = choices[_rng.nextInt(choices.length)];
          _sipStart = _time;
          _tapStart = null;
        }
        _addedMl = now != null && before != null ? deltaMl : 0;
        _pourStart = _time;
        _pourStrength = s;
      }
      _push(tilt: 0.40 * s, wave: -34 * s);
    } else if (deltaMl < 0) {
      _pourStart = null;
      _push(tilt: 0.35, wave: 22);
    }
    if (widget.celebrations > old.celebrations) {
      _push(tilt: 0.9, wave: -80);
    }
  }

  /// Çalkalanma itkisi; yön sırayla değişir.
  void _push({required double tilt, required double wave}) {
    final g = _reduceMotion ? _reducedGain : 1.0;
    _side = -_side;
    _slosh.impulse(tiltVelocity: _side * tilt * g, waveVelocity: wave * g);
    _wake();
  }

  void _respond(TouchStyle style, double side) {
    if (_reduceMotion || widget.celebrationT?.value != null) return;
    _clearMood();
    _interruptIdle();
    _touch = style;
    _tapStart = _time;
    _tapSide = side;
    _sipStart = null;
  }

  void _onTap() {
    _respond(TouchStyle.tap, -_tapSide);
    _push(tilt: 0.8, wave: 30);
  }

  Offset _designPoint(Offset local) {
    final size = context.size!;
    final scale = math.min(
      size.width / designRect.width,
      size.height / designRect.height,
    );
    return designRect.center + (local - size.center(Offset.zero)) / scale;
  }

  void _onDragStart(DragStartDetails d) {
    _interruptIdle();
    _dragging = true;
    _dragDx = 0;
    _wake();
    final start = _designPoint(d.localPosition);
    final neck = widget.shape == ThermosShape.chubby ? 208.0 : 178.0;
    _stroke =
        !_reduceMotion &&
            widget.celebrationT?.value == null &&
            (start.dx - 340).abs() <= (start.dy <= neck ? 94 : 78) &&
            start.dy >= 12 &&
            start.dy <= 480
        ? CharacterStroke(start, neck, d.sourceTimeStamp ?? Duration.zero)
        : null;
  }

  void _onDragUpdate(DragUpdateDetails d) {
    _dragDx += d.delta.dx;
    final stroke = _stroke;
    if (stroke != null) {
      final touch = stroke.move(
        _designPoint(d.localPosition),
        d.sourceTimeStamp ?? Duration.zero,
      );
      if (touch != null) _respond(touch, _dragDx < 0 ? -1 : 1);
      if (stroke.head) return;
    }
    final width = math.max(1.0, context.size?.width ?? 300);
    final g = _reduceMotion ? _reducedGain : 1.0;
    _slosh.hold(_dragDx / width * 1.2 * g);
  }

  void _onDragEnd(DragEndDetails d) {
    _dragging = false;
    _interruptIdle(afterDrag: true);
    final head = _stroke?.head ?? false;
    _stroke = null;
    if (head) return;
    final width = math.max(1.0, context.size?.width ?? 300);
    final g = _reduceMotion ? _reducedGain : 1.0;
    _slosh.release(
      flingVelocity:
          (d.velocity.pixelsPerSecond.dx / width * 0.8).clamp(-3.0, 3.0) * g,
    );
  }

  void _onDragCancel() {
    _dragging = false;
    _interruptIdle(afterDrag: true);
    _stroke = null;
    _slosh.release();
  }

  void _tick(Duration elapsed) {
    final frameTime = (elapsed - _last).inMicroseconds / 1e6;
    final dt = math.min(0.05, frameTime);
    _last = elapsed;
    setState(() {
      if (_reduceMotion) {
        _shown = widget.progress; // sürekli yüzey titreşimi yok
      } else {
        _time += math.min(.10, frameTime);
        _advanceIdle();
        if (_time >= _nextBlink + .60) {
          _nextBlink = _time + 1.8 + _rng.nextDouble() * 1.7;
          _doubleBlink = _rng.nextInt(5) == 0;
        }
        if (_pourStart != null &&
            _time - _pourStart! >= ThermosPainter.pourDuration) {
          _pourStart = null;
        }
        _shown += (widget.progress - _shown) * math.min(1, dt * 3);
      }
      _slosh.step(dt); // durgunken hiçbir şey yapmaz
    });
    if (_reduceMotion && _slosh.isAtRest) _ticker.stop();
  }

  @override
  void dispose() {
    _clearMood();
    WidgetsBinding.instance.removeObserver(this);
    _stopMotion();
    final held = _blinkId;
    _blinkId = null;
    if (held != null) BlinkArtwork.release(held);
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Ekran okuyucu için tek ifade: "Termos, 1200 / 2000 ml, yüzde 60".
    final total = widget.totalMl ?? (widget.progress * widget.goalMl).round();
    final percent = widget.goalMl <= 0
        ? 0
        : (total * 100 / widget.goalMl).round();
    return Semantics(
      label: context.l10n.thermosSemantics(total, widget.goalMl, percent),
      image: true,
      child: _bottle(context),
    );
  }

  Widget _bottle(BuildContext context) {
    return AspectRatio(
      aspectRatio: designRect.width / designRect.height,
      child: GestureDetector(
        excludeFromSemantics: true,
        dragStartBehavior: DragStartBehavior.down,
        onTap: _onTap,
        onHorizontalDragStart: _onDragStart,
        onHorizontalDragUpdate: _onDragUpdate,
        onHorizontalDragEnd: _onDragEnd,
        onHorizontalDragCancel: _onDragCancel,
        child: ListenableBuilder(
          listenable: Listenable.merge([
            widget.celebrationT ?? _noCelebration,
            widget.celebrationLoop ?? _noCelebration,
          ]),
          builder: (context, _) {
            final ct = (widget.celebrationT ?? _noCelebration).value;
            final lp = (widget.celebrationLoop ?? _noCelebration).value;
            final night = SceneLight.isNight(context);
            final poseOff = _reduceMotion && !widget.animatedCelebrations;
            CelebrationPainter? posePainter;
            if (!poseOff) {
              if (ct != null) {
                posePainter = CelebrationPainter(
                  theme: widget.theme,
                  shape: widget.shape,
                  t: ct,
                  night: night,
                  level: _shown,
                );
              } else if (lp != null) {
                posePainter = CelebrationPainter.looping(
                  theme: widget.theme,
                  shape: widget.shape,
                  loop: lp,
                  loopCount: lp.floor(),
                  night: night,
                  level: _shown,
                );
              }
            }
            // Limon: limonata rengi ve duran/hareketli şemsiye durumu.
            var lemonade = 0.0, sway = 0.0;
            var umbrella = true;
            if (widget.theme.id == 'limon') {
              double sp(double t, double a, double b) =>
                  ((t - a) / (b - a)).clamp(0.0, 1.0);
              if (poseOff) {
                lemonade = (ct != null || lp != null || widget.happy) ? 1 : 0;
              } else if (ct != null) {
                lemonade =
                    sp(ct, 0, 0.3) * (widget.happy ? 1 : 1 - sp(ct, 0.9, 1));
                umbrella = !(ct > 0.35 && ct < 0.84);
              } else if (lp != null || widget.happy) {
                lemonade = 1;
                if (lp != null) sway = 0.07 * math.sin(lp * 2 * math.pi);
              }
            }
            final reaction = _reduceMotion || ct != null
                ? CharacterReaction.still
                : _reaction();
            final mood = ct == null && (widget.happy || _moodTimer != null)
                ? HydrationMood.at(widget.progress)
                : null;
            final moment =
                _reduceMotion ||
                    !_active ||
                    !_visible ||
                    ct != null ||
                    lp != null ||
                    widget.happy ||
                    reaction.tap != null ||
                    reaction.sip != null ||
                    mood != null
                ? null
                : _moment;
            return CustomPaint(
              painter: ThermosPainter(
                moment: moment,
                goalPhase: ct == null ? null : (poseOff ? .5 : ct),
                accessory: widget.accessory,
                night: night,
                mood: mood,
                pandaTime: widget.theme.id == 'panda' && !poseOff ? ct : null,
                reaction: reaction,
                lemonade: lemonade,
                umbrellaOn: umbrella,
                umbrellaSway: sway,
                idleWave: !_reduceMotion,
                blink: widget.theme.id == 'panda' && ct != null && !poseOff
                    ? PandaMoment.blink(ct, night: night) &&
                          BlinkArtwork.imageFor('panda') != null
                    : (moment?.closed ?? false) ||
                          _blinkFrame(reaction, ct != null),
                shape: widget.shape,
                theme: widget.theme,
                level: _shown,
                goalMl: widget.goalMl,
                time: _time,
                pourAge: _pourStart == null ? null : _time - _pourStart!,
                addedMl: _pourStart == null || ct != null ? 0 : _addedMl,
                pourStrength: _pourStrength,
                slosh: _slosh.agitation * 4,
                tilt: _slosh.tilt,
                wave: _slosh.wave,
                happy: widget.happy,
                headLift: poseOff
                    ? 1
                    : WolfArtwork.howlLift(intro: ct, loop: lp),
                labelStyle: Theme.of(context).textTheme.labelSmall,
                decimalSeparator: context.l10n.decimalSeparator,
                sceneLuma: night
                    ? 0.15
                    : IllustratedArtwork.midLuma[widget.theme.id],
                capPose:
                    posePainter != null &&
                        wildThemeIds.contains(widget.theme.id)
                    ? resolveCapPose(posePainter)
                    : moment != null && widget.theme.id != 'kurt'
                    ? moment.pose(reaction.lean)
                    : posePainter == null ||
                          reaction.sip != null ||
                          reaction.tap != null
                    ? reaction.pose(
                        widget.theme.id,
                        mood: mood,
                        time: _reduceMotion ? 0 : _time,
                      )
                    : resolveCapPose(posePainter),
              ),
            );
          },
        ),
      ),
    );
  }
}
