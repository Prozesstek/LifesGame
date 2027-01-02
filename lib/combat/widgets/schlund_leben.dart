import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

/// **Die Höhle im Eingang lebt** (10.12.2026, Frederik: „mach 1 und 3“):
/// Die zwei gemalten Feuerschalen flackern und werfen Funken, die roten
/// Augen im Schlund glimmen auf und blinzeln, Nebel zieht über die Knochen.
///
/// Liegt über `Dungeon_Hintergrund.webp` und rechnet dessen Bildpunkte so
/// um wie `BoxFit.cover` — wer das Bild tauscht, misst hier neu
/// ([feuerLinks], [feuerRechts], [augeLinks], [augeRechts]).
///
/// **Nur Bild.** Eigene Ebene, höchstens [bilderJeSekunde] Bilder je
/// Sekunde, nimmt keinen Tipp an.
class SchlundLeben extends StatefulWidget {
  const SchlundLeben({super.key});

  /// Größe des Hintergrunds in Bildpunkten.
  static const Size bild = Size(189, 336);

  // Gemessen im Bild (häufigste Glut, rote Augen).
  static const Offset feuerLinks = Offset(27, 181);
  static const Offset feuerRechts = Offset(161, 181);
  static const Offset augeLinks = Offset(87.5, 140.5);
  static const Offset augeRechts = Offset(100.5, 140.5);

  /// Die Mitte des Mauls — dorthin stürzt man bei „Hinab“.
  static const Offset schlund = Offset(94, 138);

  static const int bilderJeSekunde = 20;

  /// Aus in Tests (`test/flutter_test_config.dart`).
  static bool lebt = true;

  /// Wo ein Bildpunkt [p] auf einer Fläche der Größe [groesse] liegt,
  /// wenn das Bild sie wie `BoxFit.cover` füllt; dazu die Größe eines
  /// Bildpunkts.
  static (Offset, double) aufFlaeche(Offset p, Size groesse) {
    final s = math.max(
      groesse.width / bild.width,
      groesse.height / bild.height,
    );
    final dx = (groesse.width - bild.width * s) / 2;
    final dy = (groesse.height - bild.height * s) / 2;
    return (Offset(dx + p.dx * s, dy + p.dy * s), s);
  }

  /// Wie hell die Augen gerade glimmen, 0 bis 1. Alle [augenTakt]
  /// Sekunden leuchten sie auf, am Ende blinzeln sie.
  static double augen(double zeit) {
    final t = zeit % augenTakt;
    if (t < 4) return 0.35 + 0.1 * math.sin(zeit * 1.3);
    if (t < 4.8) return 0.4 + 0.6 * ((t - 4) / 0.8);
    if (t < 6.2) return 1;
    if (t < 6.35) return 0; // blinzeln
    if (t < 6.6) return 1;
    return 1 - 0.6 * ((t - 6.6) / (augenTakt - 6.6));
  }

  static const double augenTakt = 8;

  /// Flackern einer Feuerschale, 0,7 bis 1 — jede in ihrem Takt.
  static double flackern(int i, double zeit) {
    final a = math.sin(zeit * 11.3 + i * 2.1);
    final b = math.sin(zeit * 17.9 + i * 0.7);
    final c = math.sin(zeit * 3.1 + i);
    return 0.85 + 0.15 * (a * 0.5 + b * 0.3 + c * 0.2);
  }

  @override
  State<SchlundLeben> createState() => _SchlundLebenState();
}

class _SchlundLebenState extends State<SchlundLeben>
    with SingleTickerProviderStateMixin {
  // In `initState` angelegt, nicht faul (`gotchas.md`).
  late final Ticker _takt;
  final ValueNotifier<int> _schritt = ValueNotifier<int>(37);

  @override
  void initState() {
    super.initState();
    _takt = createTicker((vergangen) {
      final s = vergangen.inMilliseconds * SchlundLeben.bilderJeSekunde ~/ 1000;
      if (s != _schritt.value) _schritt.value = s;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ruhig = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (SchlundLeben.lebt && !ruhig) {
      if (!_takt.isActive) _takt.start();
    } else if (_takt.isActive) {
      _takt.stop();
    }
  }

  @override
  void dispose() {
    _takt.dispose();
    _schritt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: IgnorePointer(
        child: CustomPaint(size: Size.infinite, painter: _LebenMaler(_schritt)),
      ),
    );
  }
}

class _LebenMaler extends CustomPainter {
  _LebenMaler(this._schritt) : super(repaint: _schritt);

  final ValueNotifier<int> _schritt;

  @override
  void paint(Canvas canvas, Size size) {
    final zeit = _schritt.value / SchlundLeben.bilderJeSekunde;
    _nebel(canvas, size, zeit);
    _feuer(canvas, size, SchlundLeben.feuerLinks, 0, zeit);
    _feuer(canvas, size, SchlundLeben.feuerRechts, 1, zeit);
    _augen(canvas, size, zeit);
  }

  /// Ein Bildpunkt, eingerastet auf das Raster des Bildes.
  static void _punkt(Canvas c, Size size, Offset p, Color f, [double b = 1]) {
    final (o, s) = SchlundLeben.aufFlaeche(
      Offset(p.dx.roundToDouble(), p.dy.roundToDouble()),
      size,
    );
    c.drawRect(Rect.fromLTWH(o.dx, o.dy, s * b, s), Paint()..color = f);
  }

  static void _schein(Canvas c, Size size, Offset p, double r, Color f) {
    final (o, s) = SchlundLeben.aufFlaeche(p, size);
    final radius = r * s;
    c.drawCircle(
      o,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(o, radius, <Color>[
          f,
          f.withValues(alpha: 0),
        ]),
    );
  }

  void _feuer(Canvas c, Size size, Offset mitte, int i, double zeit) {
    final fl = SchlundLeben.flackern(i, zeit);
    // Warmes Licht, das mit dem Feuer atmet — auf Wand und Boden.
    _schein(
      c,
      size,
      mitte,
      34 * fl,
      const Color(0xFFE8782A).withValues(alpha: 0.22 * fl),
    );
    _schein(
      c,
      size,
      mitte + const Offset(0, 26),
      22 * fl,
      const Color(0xFFE8782A).withValues(alpha: 0.12 * fl),
    );
    // Die Flamme: drei Zungen, jede springt in ihrer Höhe.
    for (var z = -1; z <= 1; z++) {
      final hoch = (3 + 3 * SchlundLeben.flackern(i * 3 + z + 5, zeit * 1.4))
          .round();
      for (var y = 0; y < hoch; y++) {
        final farbe = y < hoch - 2
            ? const Color(0xFFFFC857)
            : const Color(0xFFE8782A);
        _punkt(c, size, mitte + Offset(z * 1.0, -2.0 - y), farbe);
      }
    }
    _punkt(c, size, mitte + const Offset(0, -3), const Color(0xFFFFF4D6));
    // Funken steigen auf, schwanken und verlöschen.
    for (var f = 0; f < 4; f++) {
      final t = ((zeit / (1.6 + f * 0.3)) + f * 0.37 + i * 0.5) % 1;
      final x = mitte.dx + math.sin(t * 6 + f * 2 + i) * 3;
      final y = mitte.dy - 6 - t * 26;
      final a = (1 - t) * 0.9;
      _punkt(
        c,
        size,
        Offset(x, y),
        Color.lerp(
          const Color(0xFFFFE08A),
          const Color(0xFFE8782A),
          t,
        )!.withValues(alpha: a),
      );
    }
  }

  void _augen(Canvas c, Size size, double zeit) {
    final h = SchlundLeben.augen(zeit);
    if (h <= 0) {
      // Geschlossen: die gemalten Augen verschwinden im Dunkel.
      for (final auge in <Offset>[
        SchlundLeben.augeLinks,
        SchlundLeben.augeRechts,
      ]) {
        _punkt(
          c,
          size,
          auge - const Offset(1, 0.5),
          const Color(0xFF140B10),
          2,
        );
        _punkt(
          c,
          size,
          auge - const Offset(1, -0.5),
          const Color(0xFF140B10),
          2,
        );
      }
      return;
    }
    for (final auge in <Offset>[
      SchlundLeben.augeLinks,
      SchlundLeben.augeRechts,
    ]) {
      _schein(
        c,
        size,
        auge,
        9,
        const Color(0xFFE0283C).withValues(alpha: 0.35 * h),
      );
      _punkt(
        c,
        size,
        auge - const Offset(1, 0.5),
        const Color(0xFFFF4A4A).withValues(alpha: 0.9 * h),
        2,
      );
    }
  }

  /// Nebel aus der Tiefe: weiche Bänder, die langsam über den Boden ziehen.
  void _nebel(Canvas c, Size size, double zeit) {
    const baender = <(double, double, double, double)>[
      // y im Bild, Breite, Tempo, Deckkraft
      (205, 70, 2.0, 0.10),
      (232, 90, -1.4, 0.09),
      (262, 110, 1.1, 0.12),
      (290, 120, -0.8, 0.11),
      (318, 130, 1.6, 0.13),
    ];
    final (_, s) = SchlundLeben.aufFlaeche(Offset.zero, size);
    for (var i = 0; i < baender.length; i++) {
      final (y, breite, tempo, alpha) = baender[i];
      final spanne = SchlundLeben.bild.width + breite;
      final x =
          ((zeit * tempo * 3 + i * 53) % spanne + spanne) % spanne - breite / 2;
      final (o, _) = SchlundLeben.aufFlaeche(Offset(x, y), size);
      final rect = Rect.fromCenter(
        center: o,
        width: breite * s,
        height: 14 * s,
      );
      c.drawOval(
        rect,
        Paint()
          ..shader = ui.Gradient.radial(o, breite * s / 2, <Color>[
            const Color(0xFFB8B0C8).withValues(alpha: alpha),
            const Color(0xFFB8B0C8).withValues(alpha: 0),
          ]),
      );
    }
  }

  @override
  bool shouldRepaint(_LebenMaler alt) => alt._schritt != _schritt;
}

/// **Der Sprung in den Schlund** (10.12.2026): Nach „Hinab“ fährt das
/// Bild ins Maul, wird dunkel und bebt — erst dann lädt die Grube. Kommt
/// man zurück, öffnet sich das Dunkel wieder.
///
/// Ohne Bewegung (in Tests, oder am Gerät abgeschaltet) geht es sofort.
class SchlundSturz extends StatefulWidget {
  const SchlundSturz({required this.child, super.key});

  final Widget child;

  static const Duration dauer = Duration(milliseconds: 850);
  static const Duration zurueck = Duration(milliseconds: 450);

  /// So weit fährt das Bild hinein.
  static const double tiefe = 3.2;

  static SchlundSturzState? of(BuildContext context) =>
      context.findAncestorStateOfType<SchlundSturzState>();

  @override
  State<SchlundSturz> createState() => SchlundSturzState();
}

class SchlundSturzState extends State<SchlundSturz>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sturz;
  bool _laeuft = false;

  @override
  void initState() {
    super.initState();
    _sturz = AnimationController(vsync: this, duration: SchlundSturz.dauer);
  }

  @override
  void dispose() {
    _sturz.dispose();
    super.dispose();
  }

  /// Stürzt hinein, dann [hinab]; ist es vorbei, öffnet sich das Bild.
  Future<void> stuerze(Future<void> Function() hinab) async {
    if (_laeuft) return;
    final ruhig = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!SchlundLeben.lebt || ruhig) {
      await hinab();
      return;
    }
    _laeuft = true;
    try {
      unawaited(HapticFeedback.mediumImpact());
      await _sturz.animateTo(1, curve: Curves.easeInCubic);
      unawaited(HapticFeedback.heavyImpact());
      await hinab();
    } finally {
      if (mounted) {
        await _sturz.animateBack(0, duration: SchlundSturz.zurueck);
      }
      _laeuft = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final groesse = box.biggest;
        final (ziel, _) = SchlundLeben.aufFlaeche(
          SchlundLeben.schlund,
          groesse,
        );
        final ausrichtung = Alignment(
          (ziel.dx / groesse.width) * 2 - 1,
          (ziel.dy / groesse.height) * 2 - 1,
        );
        return AnimatedBuilder(
          animation: _sturz,
          child: widget.child,
          builder: (context, kind) {
            final t = _sturz.value;
            // Immer derselbe Baum, auch in Ruhe — sonst baute sich der
            // Eingang beim Sprung neu (`gotchas.md`).
            // Beben, das zum Ende stärker wird.
            final beben = t > 0.55 ? (t - 0.55) * 14 : 0.0;
            final ms = DateTime.now().millisecondsSinceEpoch;
            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Transform.translate(
                  offset: Offset(
                    math.sin(ms * 0.09) * beben,
                    math.cos(ms * 0.13) * beben,
                  ),
                  child: Transform.scale(
                    scale: 1 + (SchlundSturz.tiefe - 1) * t,
                    alignment: ausrichtung,
                    filterQuality: FilterQuality.none,
                    // Während des Sturzes nimmt nichts einen Tipp an.
                    child: AbsorbPointer(absorbing: t > 0, child: kind),
                  ),
                ),
                IgnorePointer(
                  child: ColoredBox(
                    color: Colors.black.withValues(
                      alpha: Curves.easeIn.transform(t),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
