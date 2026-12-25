import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import 'blink_patch_offsets.dart';
import 'thermos_theme.dart';

/// Raster artwork for illustrated themes.
class IllustratedArtwork {
  const IllustratedArtwork(this.normal, this.happy, this.scene);
  final ui.Image normal, happy;
  final ui.Image? scene;
  static final byId = <String, IllustratedArtwork>{};

  /// Sahnenin üst bandının (uygulama çubuğunun arkası) ortalama parlaklığı
  /// 0..1; başlık/ikon rengini seçmek için. Sahnesiz temalarda yoktur.
  static final topLuma = <String, double>{};

  /// Sahnenin alt bandının (günlük kontrol alanının arkası) ortalama
  /// parlaklığı 0..1; toplam metni rengini seçmek için.
  static final bottomLuma = <String, double>{};

  /// Sahnenin orta bandı (şişenin sağındaki ölçek yazıları); 0..1.
  static final midLuma = <String, double>{};

  static Future<double> _sampleTopLuma(ui.Image scene) =>
      _sampleBandLuma(scene, 0, 0.08);

  static Future<double> _sampleBandLuma(
    ui.Image scene,
    double fromFrac,
    double toFrac,
  ) async {
    const w = 16, h = 3;
    final rec = ui.PictureRecorder();
    ui.Canvas(rec).drawImageRect(
      scene,
      ui.Rect.fromLTRB(
        0,
        scene.height * fromFrac,
        scene.width.toDouble(),
        scene.height * toFrac,
      ),
      ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      ui.Paint()..filterQuality = ui.FilterQuality.medium,
    );
    final small = await rec.endRecording().toImage(w, h);
    final data = await small.toByteData();
    small.dispose();
    if (data == null) return 0.5;
    var sum = 0.0;
    for (var i = 0; i < w * h; i++) {
      sum +=
          0.2126 * data.getUint8(i * 4) +
          0.7152 * data.getUint8(i * 4 + 1) +
          0.0722 * data.getUint8(i * 4 + 2);
    }
    return sum / (w * h * 255);
  }

  // Bu iki PNG'nin dış kenarlarında yarı saydam çerçeve var.
  // Kaynak ve hedefi aynı oranda kırp; başın ölçeği ve boynu sabit kalsın.
  static const _cleanFrames = {
    'kopek': ui.Rect.fromLTRB(5, 24, 507, 505),
    'astronot': ui.Rect.fromLTRB(6, 64, 506, 430),
  };

  static ui.Rect _mapFrame(ui.Rect frame, ui.Rect bounds) => ui.Rect.fromLTRB(
    bounds.left + frame.left * bounds.width / 512,
    bounds.top + frame.top * bounds.height / 512,
    bounds.left + frame.right * bounds.width / 512,
    bounds.top + frame.bottom * bounds.height / 512,
  );

  /// Some generated caps have much wider transparent margins than the others.
  /// Crop those margins while keeping the collar at the same bottle position.
  static ui.Rect capSourceRect(
    String id,
    ui.Image image, {
    required bool happy,
  }) {
    if (id == 'zurafa') {
      // All three frames share the same chin line. Keep the horns and
      // the whole muzzle, with the metal collar immediately underneath.
      return ui.Rect.fromLTWH(
        0,
        0,
        image.width.toDouble(),
        image.height * giraffeChin / 768,
      );
    }
    final full = ui.Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    final frame = _cleanFrames[id];
    return frame == null ? full : _mapFrame(frame, full);
  }

  /// Bazı kapak çizimleri ekrana sığması ya da termosa oranı için kare
  /// hedefin içinde küçültülür/büyütülür (tutamak: boyun çizgisi, yani
  /// görünür alt sınırın orta noktası; kapak boyunda sabit kalır).
  static const capScaleOf = <String, double>{'klasik': 0.78};

  static const giraffeChin = 428.0;
  static const _giraffeWidth = 1.05;

  /// Ham kapak dikdörtgeni. Tombul termosun çizicisi bu dikdörtgeni daha
  /// sonra [chubbyCapScale] ile küçültür. Her iki şeklin de görsel bileziği
  /// cam gövdenin omzunda biter; böylece kapak ne gövdenin içine gömülür ne
  /// de boynun üstünde yüzer.
  static ui.Rect capDestinationRect(
    ThermosShape shape, {
    String? id,
    bool happy = false,
    ui.Image? image,
  }) {
    final base = shape == ThermosShape.chubby
        ? const ui.Rect.fromLTWH(230, -23, 220, 220)
        : const ui.Rect.fromLTWH(260, 18, 160, 160);
    if (id == null || image == null) {
      return base;
    }
    if (id == 'zurafa') {
      final width = base.width * _giraffeWidth;
      final height = width * giraffeChin / 512;
      return ui.Rect.fromLTWH(
        base.center.dx - width / 2,
        base.bottom - height,
        width,
        height,
      );
    }
    if (wildThemeIds.contains(id)) {
      final height = shape == ThermosShape.chubby ? 211.0 : 158.0;
      return ui.Rect.fromCenter(
        center: ui.Offset(340, base.bottom - 4 - height / 2),
        width: height * 1.14,
        height: height,
      );
    }
    final scale = capScaleOf[id] ?? 1.0;
    ui.Rect fit(ui.Rect r) {
      if (scale == 1.0) return r;
      // Boyun çizgisi: base.bottom (görünür alt sınır hep orada).
      final ax = base.center.dx, ay = base.bottom;
      return ui.Rect.fromLTRB(
        ax + (r.left - ax) * scale,
        ay + (r.top - ay) * scale,
        ax + (r.right - ax) * scale,
        ay + (r.bottom - ay) * scale,
      );
    }

    // Yeni başlarda çene 488. satırda. Özgün çizimlerde her ifadenin
    // kendi çene çizgisini aynı boyun noktasına hizala.
    const opaqueBottom = <String, (double, double)>{
      'astronot': (421, 421),
      'klasik': (401, 401),
      'kopek': (503, 501),
      'tilki': (506, 508),
      'kedi': (492, 492),
      'pofuduk': (492, 492),
    };
    final bottoms = opaqueBottom[id] ?? (488.0, 488.0);
    final bottom = happy ? bottoms.$2 : bottoms.$1;
    final transparentBottom = image.height - image.height * (bottom / 512);
    final dy = base.height * transparentBottom / image.height;
    final full = base.shift(ui.Offset(0, dy));
    final frame = _cleanFrames[id];
    return fit(frame == null ? full : _mapFrame(frame, full));
  }

  static final _pending = <String, Future<void>>{};

  /// Yalnızca seçilen temayı çöz. Hızlı seçimlerde aynı resmi iki kez yükleme.
  static Future<void> loadTheme(String id) {
    if (byId.containsKey(id)) return Future.value();
    return _pending.putIfAbsent(
      id,
      () => _load(id).whenComplete(() {
        _pending.remove(id);
      }),
    );
  }

  /// Toplu görsel kontrolleri için tüm temaları hazırla.
  static Future<void> load() async {
    for (final id in [
      'boga',
      'bulut',
      'kaplan',
      'panda',
      'baykus',
      'tilki',
      'civciv',
      'tavsan',
      'penguen',
      'ejderha',
      'sincap',
      'aslan',
      'altinkral',
      'bengal',
      'korates',
      'kutupkurdu',
      'kuzeykartali',
      'demirboga',
      'ayi',
      'kirpi',
      'astronot',
      'kardanadam',
      'kopek',
      'klasik',
      'cilek',
      'tekboynuz',
      'kamp',
      'susamuru',
      'fok',
      'balina',
      'okyanus',
      'ahtapot',
      'kaktus',
      'koala',
      'fil',
      'rakun',
      'geyik',
      'inek',
      'koyun',
      'maymun',
      'robot',
      'korsan',
      'gece',
      'sihirbaz',
      'maviejderha',
      'karpuz',
      'limon',
      'avokado',
      'dondurma',
      'yesilelma',
      'futbol',
      'basketbol',
      'voleybol',
      'karaejderha',
      'yarisarabasi',
      'kedi',
      'pofuduk',
      'deve',
      'zurafa',
    ]) {
      await loadTheme(id);
    }
  }

  static Future<void> _load(String id) async {
    final images = <ui.Image>[];
    try {
      Future<ui.Image> decode(String path) async {
        final bytes = await rootBundle.load(path);
        final codec = await ui.instantiateImageCodec(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        );
        try {
          return (await codec.getNextFrame()).image;
        } finally {
          codec.dispose();
        }
      }

      final normal = await decode('assets/caps/${id}_normal.png');
      images.add(normal);
      ui.Image happy;
      try {
        happy = await decode('assets/caps/${id}_happy.png');
        images.add(happy);
      } catch (_) {
        // The signature celebration remains animated even when a separate
        // expression is not available yet.
        happy = normal;
      }
      ui.Image? scene;
      try {
        scene = await decode('assets/scenes/$id.png');
        images.add(scene);
        try {
          topLuma[id] = await _sampleTopLuma(scene);
          bottomLuma[id] = await _sampleBandLuma(scene, 0.72, 0.94);
          midLuma[id] = await _sampleBandLuma(scene, 0.30, 0.70);
        } catch (_) {
          // Parlaklık örneği alınamazsa tema varsayılan renkte kalır.
        }
      } catch (_) {
        // New illustrated caps inherit the theme's existing vector scene.
      }
      byId[id] = IllustratedArtwork(normal, happy, scene);
    } catch (_) {
      for (final image in images) {
        image.dispose();
      }
    }
  }
}

/// Göz kırpma kapakları (`assets/caps/<id>_blink.png`). Açılışta yüklenmez:
/// 49'u birden bellekte tutmak yerine yalnız ekrandaki temanın görseli, onu
/// kullanan görünüm başladığında çözülür ve görünüm bitince ya da tema
/// değişince bırakılır. Görseli olmayan temalar normal kapakla kalır.
class BlinkArtwork {
  BlinkArtwork._();

  static final _images = <String, ui.Image>{};
  static final _refs = <String, int>{};
  static final _loading = <String, Future<ui.Image?>>{};
  static final _absent = <String>{};

  /// Yüklüyse [id] temasının gözleri kapalı kapağı, yoksa null.
  static ui.Image? imageFor(String id) => _images[id];

  /// [id] için kapağı ister (sayaç artar) ve yüklenince döner; görsel yoksa null.
  /// Her [acquire] bir [release] ile eşlenmelidir.
  static Future<ui.Image?> acquire(String id) {
    if (_absent.contains(id)) return Future.value(null);
    _refs[id] = (_refs[id] ?? 0) + 1;
    final ready = _images[id];
    if (ready != null) return Future.value(ready);
    return _loading[id] ??= _load(id);
  }

  static void release(String id) {
    final left = (_refs[id] ?? 0) - 1;
    if (left > 0) {
      _refs[id] = left;
      return;
    }
    _refs.remove(id);
    _images.remove(id)?.dispose();
  }

  static Future<ui.Image> _decode(String path) async {
    final bytes = await rootBundle.load(path);
    final codec = await ui.instantiateImageCodec(
      bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
    );
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  /// Gözleri ayrı, yumuşak oval maskelerle birleştir. Yama sınırları ve
  /// iki göz arasındaki burun dokusu normal kareden gelsin.
  static void _drawLids(ui.Canvas canvas, ui.Image patch, ui.Offset origin) {
    final w = patch.width.toDouble(), h = patch.height.toDouble();
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.saveLayer(ui.Rect.fromLTWH(0, 0, w, h), ui.Paint());
    canvas.drawImage(
      patch,
      ui.Offset.zero,
      ui.Paint()..filterQuality = ui.FilterQuality.none,
    );
    canvas.scale(w / 4, h / 2);
    for (final x in [1.0, 3.0]) {
      canvas.drawRect(
        ui.Rect.fromLTWH(x - 1, 0, 2, 2),
        ui.Paint()
          ..isAntiAlias = false
          ..blendMode = ui.BlendMode.dstIn
          ..shader = ui.Gradient.radial(
            ui.Offset(x, 1),
            1,
            const [
              ui.Color(0xffffffff),
              ui.Color(0xffffffff),
              ui.Color(0x88ffffff),
              ui.Color(0x00ffffff),
            ],
            const [0, .76, .9, 1],
          ),
      );
    }
    canvas.restore();
    canvas.restore();
  }

  static Future<ui.Image> _compose(String id) async {
    final offset = kBlinkPatchOffsets[id];
    if (offset == null) throw StateError('no blink patch: $id');
    final normal = await _decode('assets/caps/${id}_normal.png');
    ui.Image? patch;
    try {
      patch = await _decode('assets/caps/${id}_blink.png');
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawImage(normal, ui.Offset.zero, ui.Paint());
      _drawLids(
        canvas,
        patch,
        ui.Offset(offset.x.toDouble(), offset.y.toDouble()),
      );
      final picture = recorder.endRecording();
      try {
        return await picture.toImage(normal.width, normal.height);
      } finally {
        picture.dispose();
      }
    } finally {
      normal.dispose();
      patch?.dispose();
    }
  }

  static Future<ui.Image?> _load(String id) async {
    ui.Image? image;
    try {
      image = await _compose(id);
    } catch (_) {
      // Bu temanın göz kırpma görseli yok: normal kapak kalır.
      _absent.add(id);
    } finally {
      _loading.remove(id);
    }
    if (image == null) return null;
    if ((_refs[id] ?? 0) <= 0) {
      // Yüklenirken görünüm kapandı ya da tema değişti.
      image.dispose();
      return null;
    }
    return _images[id] = image;
  }
}
