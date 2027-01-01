import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:habits/habits.dart';
import 'package:haustier/haustier.dart';

import 'haustier_schmuck.dart';
import 'tier_stufe.dart';

/// **Wie das Haustier aussieht** — Ei oder Tier, je nach Art, Stufe,
/// Laune, Prägung und Zubehör. **Die eine Stelle**, an der es gezeichnet
/// wird: Kommt ein echtes Grafikpaket, wird nur diese Datei getauscht.
///
/// **Ein Bild je Stufe** seit dem 01.01.2027 ([TierStufe]); die Lider, mit
/// denen es blinzelt und schläft, und das Zubehör werden darübergemalt.
///
/// Es lebt in einer Schleife ([lebt]) und springt, sobald [sprung] wächst
/// — die Startseite zählt dafür die Häkchen von heute.
class HaustierBild extends StatefulWidget {
  const HaustierBild({
    required this.art,
    required this.stufe,
    required this.laune,
    this.praegung,
    this.zubehoer = const <ZubehoerPlatz, Zubehoer>{},
    this.groesse = 96,
    this.sprung = 0,
    super.key,
  });

  /// Ob es sich bewegt. **In Tests nicht** (`test/flutter_test_config.dart`):
  /// Eine Schleife ohne Ende ließe `pumpAndSettle` nie zur Ruhe kommen.
  static bool lebt = true;

  final HaustierArt art;
  final HaustierStufe stufe;
  final HaustierLaune laune;

  /// Das stärkste Gebiet — prägt ein ausgewachsenes Tier.
  final SkillArea? praegung;

  final Map<ZubehoerPlatz, Zubehoer> zubehoer;
  final double groesse;

  /// Wächst die Zahl, springt es einmal.
  final int sprung;

  @override
  State<HaustierBild> createState() => _HaustierBildState();
}

class _HaustierBildState extends State<HaustierBild>
    with TickerProviderStateMixin {
  late final AnimationController _leben;
  late final AnimationController _sprung;

  ImageStream? _strom;
  ImageInfo? _bild;
  late final ImageStreamListener _hoerer;

  @override
  void initState() {
    super.initState();
    _hoerer = ImageStreamListener(
      (info, _) => setState(() {
        _bild?.dispose();
        _bild = info;
      }),
    );
    _leben = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _sprung = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ruhig = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (HaustierBild.lebt && !ruhig) {
      if (!_leben.isAnimating) _leben.repeat();
    } else {
      _leben.stop();
    }
    _ladeBild();
  }

  /// Holt das Bild zur Stufe. Bis es da ist, bleibt das vorige stehen.
  void _ladeBild() {
    final strom = AssetImage(
      TierStufe.von(widget.art, widget.stufe).pfad,
    ).resolve(createLocalImageConfiguration(context));
    if (strom.key == _strom?.key) return;
    _strom?.removeListener(_hoerer);
    _strom = strom..addListener(_hoerer);
  }

  @override
  void didUpdateWidget(HaustierBild alt) {
    super.didUpdateWidget(alt);
    if (widget.sprung > alt.sprung) _sprung.forward(from: 0);
    _ladeBild();
  }

  @override
  void dispose() {
    _strom?.removeListener(_hoerer);
    _bild?.dispose();
    _leben.dispose();
    _sprung.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          '${widget.art.label}, ${widget.stufe.label}, '
          '${widget.laune.label}',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: widget.groesse,
        // Eigene Ebene: Das Tier atmet ohne Ende, und es steht auf der
        // Startseite — ohne sie malte sie sich in jedem Bild ganz neu.
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: Listenable.merge(<Listenable>[_leben, _sprung]),
            builder: (context, _) => CustomPaint(
              painter: _TierMaler(
                art: widget.art,
                stufe: widget.stufe,
                laune: widget.laune,
                praegung: widget.praegung,
                zubehoer: widget.zubehoer,
                t: _leben.value,
                sprung: _sprung.isAnimating ? _sprung.value : 0,
                bild: _bild?.image,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TierMaler extends CustomPainter {
  _TierMaler({
    required this.art,
    required this.stufe,
    required this.laune,
    required this.praegung,
    required this.zubehoer,
    required this.t,
    required this.sprung,
    required this.bild,
  });

  final HaustierArt art;
  final HaustierStufe stufe;
  final HaustierLaune laune;
  final SkillArea? praegung;
  final Map<ZubehoerPlatz, Zubehoer> zubehoer;

  /// Wo die Schleife steht, 0..1.
  final double t;

  /// Wo ein Sprung steht, 0..1; 0 ohne Sprung.
  final double sprung;

  /// Das Bild des Tiers, sobald es geladen ist.
  final ui.Image? bild;

  static const double _boden = 90;

  static const Stift _s = Stift();

  Paint _fuell(Color c) => _s.fuell(c);

  Paint get _linie => _s.linie;

  bool get _liegt =>
      laune == HaustierLaune.schlaeft || laune == HaustierLaune.ruht;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);

    final welle = math.sin(t * 2 * math.pi);
    final hopser = laune == HaustierLaune.spielt
        ? (math.sin(t * 4 * math.pi).abs() * 7)
        : 0.0;
    final springt = sprung > 0 ? math.sin(sprung * math.pi) * 16 : 0.0;
    final lift = hopser + springt;

    // Schatten am Boden: kleiner, je höher es ist.
    final schatten = 1 - (lift / 30).clamp(0.0, 0.6);
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(50, _boden + 2),
        width: 46 * schatten,
        height: 6 * schatten,
      ),
      _fuell(const Color(0x33000000)),
    );

    final spielzeug = zubehoer[ZubehoerPlatz.spielzeug];
    // Die Tiere sind breit: Ball und Kristall lägen hinter dem Schwanz.
    final davor = spielzeug?.id != 'kissen';
    void maleSpielzeugDazu() {
      if (spielzeug == null) return;
      maleSpielzeug(canvas, _s, spielzeug, t: t, boden: _boden);
    }

    if (!davor) maleSpielzeugDazu();

    _tier(canvas, welle, lift);

    if (davor) maleSpielzeugDazu();
    if (laune == HaustierLaune.schlaeft) _zzz(canvas);
    if (laune == HaustierLaune.spielt || sprung > 0) _funkeln(canvas);
    canvas.restore();
  }

  /// Sein Bild, am Boden verankert: Er atmet, indem er sich eine Spur
  /// streckt, das Ei wackelt.
  void _tier(Canvas c, double welle, double lift) {
    final bild = this.bild;
    if (bild == null) return;
    final d = TierStufe.von(art, stufe);
    final istEi = stufe == HaustierStufe.ei;
    final mass = TierStufe.hoeheVon(stufe) / bild.height;
    final atem = istEi ? 0.0 : welle * (_liegt ? 0.008 : 0.014);

    c.save();
    c.translate(50, _boden + 2 - lift);
    if (istEi) c.rotate(_eiNeigung(welle));
    c.scale(mass * (1 - atem / 2), mass * (1 + atem));
    c.translate(-bild.width / 2, -bild.height.toDouble());

    if (!istEi && zubehoer[ZubehoerPlatz.hals]?.id == 'umhang') {
      final r = d.kopfR;
      final unten = bild.height * 0.94;
      final umhang = Path()
        ..moveTo(d.hals.dx - r * 0.6, d.hals.dy)
        ..lineTo(d.hals.dx - r * 1.9, unten)
        ..lineTo(d.hals.dx + r * 1.9, unten)
        ..lineTo(d.hals.dx + r * 0.6, d.hals.dy)
        ..close();
      c.drawPath(umhang, _fuell(const Color(0xFF6A3D9A)));
      c.drawPath(umhang, _linie..strokeWidth = 1.3 / mass);
    }
    c.drawImage(
      bild,
      Offset.zero,
      Paint()..filterQuality = FilterQuality.medium,
    );
    if (!istEi) {
      _lider(c, d);
      _schmuecke(c, d, mass);
    }
    c.restore();
  }

  /// Zu beim Schlafen und Blinzeln, halb beim Ruhen.
  void _lider(Canvas c, TierStufe d) {
    final zu = laune == HaustierLaune.schlaeft || (t % 1) > 0.94;
    final halb = laune == HaustierLaune.ruht;
    if (!zu && !halb) return;
    for (final auge in d.augen) {
      c.save();
      if (!zu) {
        c.clipRect(
          Rect.fromLTWH(auge.left, auge.top, auge.width, auge.height * 0.5),
        );
      }
      c.drawOval(auge, _fuell(d.lid));
      c.restore();
      final y = zu ? auge.top + auge.height * 0.58 : auge.center.dy;
      final bogen = Path()
        ..moveTo(auge.left + auge.width * 0.1, y)
        ..quadraticBezierTo(
          auge.center.dx,
          y + (zu ? auge.height * 0.28 : 0),
          auge.right - auge.width * 0.1,
          y,
        );
      c.drawPath(bogen, _linie..strokeWidth = 2.2);
    }
  }

  /// Zubehör und Prägung sitzen, wo [TierStufe] Kopf, Hals und Bauch
  /// gemessen hat. Gezeichnet wird in den Einheiten des Malers, damit die
  /// Striche so dick sind wie bei den anderen Tieren.
  void _schmuecke(Canvas c, TierStufe d, double mass) {
    c.save();
    c.scale(1 / mass);
    final kopf = d.kopf * mass;
    final r = d.kopfR * mass;
    final k = r / 16;
    if (zubehoer[ZubehoerPlatz.hals] case final Zubehoer hals
        when hals.id != 'umhang') {
      maleHals(c, _s, hals, k, d.hals * mass);
    }
    if (praegung == SkillArea.wissenschaft) {
      // Die Brille sitzt auf seinen Augen; er schaut schräg, also liegen
      // sie nicht gleich weit von der Mitte.
      final glas = _linie
        ..color = praegungsFarbe(SkillArea.wissenschaft)
        ..strokeWidth = 1.4;
      for (final auge in d.augen) {
        c.drawCircle(
          auge.center * mass,
          auge.longestSide * mass / 2 + 0.8,
          glas,
        );
      }
    } else if (praegung case final SkillArea area) {
      malePraegung(c, _s, area, k, kopf, d.bauch * mass);
    }
    if (zubehoer[ZubehoerPlatz.kopf] case final Zubehoer hut) {
      maleHut(c, _s, hut, k, kopf, r);
    }
    c.restore();
  }

  double _eiNeigung(double welle) =>
      (laune == HaustierLaune.schlaeft ? 0.0 : welle * 0.08) +
      (sprung > 0 ? math.sin(sprung * 6 * math.pi) * 0.15 : 0);

  /// Drei Z, die aufsteigen und verblassen — **als Linien, nicht als
  /// Schrift**: Eine Schrift sähe je nach Gerät anders aus und erschien
  /// in der Vorschau als Kästchen.
  void _zzz(Canvas c) {
    for (var i = 0; i < 3; i++) {
      final phase = (t + i / 3) % 1;
      final p = Offset(66 + phase * 14, 40 - phase * 26);
      final g = 2.5 + phase * 2.5;
      final z = Path()
        ..moveTo(p.dx - g, p.dy - g)
        ..lineTo(p.dx + g, p.dy - g)
        ..lineTo(p.dx - g, p.dy + g)
        ..lineTo(p.dx + g, p.dy + g);
      c.drawPath(
        z,
        _s.linie
          ..color = Color.fromRGBO(91, 110, 180, 1 - phase)
          ..strokeWidth = 1.6,
      );
    }
  }

  void _funkeln(Canvas c) {
    for (var i = 0; i < 4; i++) {
      final winkel = t * 2 * math.pi + i * math.pi / 2;
      final p = Offset(50 + math.cos(winkel) * 38, 46 + math.sin(winkel) * 22);
      _s.stern(c, p, 2.6, const Color(0xFFF2C94C));
    }
  }

  @override
  bool shouldRepaint(_TierMaler alt) {
    return alt.t != t ||
        alt.sprung != sprung ||
        alt.bild != bild ||
        alt.art != art ||
        alt.stufe != stufe ||
        alt.laune != laune ||
        alt.praegung != praegung ||
        alt.zubehoer != zubehoer;
  }
}
