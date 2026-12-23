import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../ui/gehrung.dart';
import '../../ui/palette.dart';

/// Was oben rechts am Innenrahmen sitzt.
enum FeldZeichen {
  /// Nichts — ein leerer oder gesperrter Platz.
  keins,

  /// Ein kleiner Edelstein in der Farbe der Seltenheit.
  stein,

  /// Ein Stern — die Ultimate, die keine Seltenheit hat.
  stern,
}

/// **Eine Fähigkeit im Holzrahmen** (29.11.2026, AktivesBretts Skizze):
/// der Rahmen der App auf Gehrung, darin Pergament mit dem Bild, direkt am
/// Innenrand ein Rahmen in der Farbe der Seltenheit, oben rechts daran ein
/// kleiner Stein in derselben Farbe. Unter dem Bild der Name.
///
/// **Eine Stelle** für die Plätze, den Platz der Ultimate und das Raster —
/// sonst sähen sie verschieden aus.
class FaehigkeitFeld extends StatelessWidget {
  const FaehigkeitFeld({
    required this.bild,
    required this.farbe,
    required this.unten,
    this.zeichen = FeldZeichen.stein,
    this.randBreite = innenRand,
    this.innen = Palette.surface,
    this.ecken = const <Widget>[],
    this.golden = false,
    this.groesse,
    this.ohneHolz = false,
    super.key,
  });

  /// Eine feste Größe — für Flächen, die vorab messen (ein `AlertDialog`
  /// fragt nach seiner Breite, und ein `LayoutBuilder` kann darauf nicht
  /// antworten). Ohne sie füllt das Feld seinen Platz.
  final Size? groesse;

  /// Nur der Rahmen der Seltenheit, ohne Holz darum — im Siegerblatt
  /// (Frederik, 23.12.2026).
  final bool ohneHolz;

  double get _holz => ohneHolz ? 0 : holz;

  /// Das Bild, gebaut für die Kantenlänge, die im Rahmen frei ist.
  final Widget Function(double seite) bild;

  /// Die Farbe des Innenrahmens und des Steins.
  final Color farbe;

  /// Was unter dem Bild steht: der Name, oder das Level eines gesperrten
  /// Platzes.
  final Widget unten;

  final FeldZeichen zeichen;

  /// Wie dick der farbige Innenrahmen ist — beim Ziehen dicker.
  final double randBreite;

  /// Der Grund im Rahmen.
  final Color innen;

  /// Was in den Ecken des Rahmens liegt (gelber Punkt, Haken, Schloss) —
  /// als `Positioned` im Quadrat des Rahmens.
  final List<Widget> ecken;

  /// **Eine Ultimate glänzt** (29.11.2026): ein Rahmen aus Gold statt
  /// Holz, in jeder Ecke ein goldener Stein.
  final bool golden;

  /// Die Dicke des farbigen Innenrahmens.
  static const double innenRand = 3;

  /// Die Höhe der Zeile mit dem Namen im Rahmen — zwei Zeilen.
  static const double untenHoehe = 28;

  /// Die Breite des Holzes. Etwas schmaler als auf den Karten
  /// (`GehrungsMaler.breite` = 12), sonst bliebe für das Bild zu wenig.
  static const double holz = 10;

  /// **Der Name steht mit im Rahmen** (29.11.2026), unter dem Bild auf dem
  /// Pergament.
  @override
  Widget build(BuildContext context) {
    if (groesse case final Size feste) {
      final innen = (Offset.zero & feste).deflate(_holz);
      final seite = math.min(
        innen.width - 2 * randBreite - 6,
        innen.height - 2 * randBreite - 5 - untenHoehe,
      );
      return SizedBox.fromSize(
        size: feste,
        child: _feld(feste, Center(child: bild(seite.floorToDouble()))),
      );
    }
    return LayoutBuilder(
      builder: (context, platz) => _feld(
        platz.biggest,
        LayoutBuilder(
          builder: (context, frei) => Center(
            child: bild(
              math.min(frei.maxWidth, frei.maxHeight).floorToDouble(),
            ),
          ),
        ),
      ),
    );
  }

  /// **Der Seltenheitsrahmen ist ein Bild** (01.12.2026, AktivesBretts
  /// Vorlage `docs/vorlagen/rahmen/seltenheit_rahmen.png`, geteilt von
  /// `tool/seltenheit_rahmen.py`): das Graue in der Farbe der Seltenheit,
  /// das Farbige darüber, wie es ist. Nur wo ein Stein sitzt — ein leerer
  /// Platz und die Ultimate bleiben gemalt.
  bool get _alsBild => !golden && zeichen == FeldZeichen.stein;

  /// Wie groß ein Bildpunkt der Vorlage ist — **etwas größer als im Holz**
  /// (AktivesBrett, 01.12.2026: „nh ticken größer“), damit Rahmen und Stein
  /// zu sehen sind. Der Rahmen bleibt dabei innen am Holz.
  static const double rahmenPixel = 1.25;

  /// Wie breit der Rahmen der Vorlage ist — so weit rückt das Bild ein.
  static const double _vorlageRand = 4 * rahmenPixel;

  /// Der Rand der Vorlage um den Rahmen: so viele Bildpunkte Holz.
  static const double _vorlageHolz = 12 * rahmenPixel;

  Widget _vorlage(String pfad, {Color? farbe}) =>
      _Vorlage(pfad: pfad, farbe: farbe, pixel: rahmenPixel);

  Widget _feld(Size platz, Widget bildFlaeche) {
    final innenRect = (Offset.zero & platz).deflate(_holz);
    final alsBild = _alsBild;
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned.fill(
          child: ohneHolz
              ? ColoredBox(color: innen)
              : CustomPaint(
                  painter: golden
                      ? _GoldRahmen(breite: holz, mitte: innen)
                      : GehrungsMaler(
                          pixel: holz / GehrungsMaler.breite,
                          mitte: innen,
                        ),
                ),
        ),
        Positioned.fromRect(
          rect: innenRect,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(
                color: alsBild ? Colors.transparent : farbe,
                width: alsBild ? _vorlageRand : randBreite,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(3, 3, 3, 2),
              child: Column(
                children: <Widget>[
                  Expanded(child: bildFlaeche),
                  SizedBox(
                    height: untenHoehe,
                    child: Center(child: unten),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (alsBild) ...<Widget>[
          Positioned.fromRect(
            rect: innenRect.inflate(_vorlageHolz),
            child: IgnorePointer(
              child: _vorlage(
                'assets/UI/Seltenheit_Rahmen_Grau.png',
                farbe: farbe,
              ),
            ),
          ),
          Positioned.fromRect(
            rect: innenRect.inflate(_vorlageHolz),
            child: IgnorePointer(
              child: _vorlage('assets/UI/Seltenheit_Rahmen_Fest.png'),
            ),
          ),
        ] else if (zeichen != FeldZeichen.keins)
          Positioned(
            // Auf der Ecke des Innenrahmens, halb über dem Holz.
            left: innenRect.right - 8,
            top: innenRect.top - 8,
            child: CustomPaint(
              size: const Size.square(16),
              painter: _Stein(
                farbe: farbe,
                stern: zeichen == FeldZeichen.stern,
              ),
            ),
          ),
        if (golden)
          for (final (l, o) in const <(bool, bool)>[
            (true, true),
            (false, true),
            (true, false),
            (false, false),
          ])
            Positioned(
              left: l ? -3 : null,
              right: l ? null : -3,
              top: o ? -3 : null,
              bottom: o ? null : -3,
              child: const CustomPaint(
                size: Size.square(14),
                painter: _Stein(farbe: Palette.gold, stern: false),
              ),
            ),
        ...ecken,
      ],
    );
  }
}

/// **Ein Rahmen aus Gold** für die Ultimate (29.11.2026, AktivesBretts
/// Beispiel): vier Leisten auf Gehrung, oben und links im Licht, unten und
/// rechts im Schatten, in der Mitte jeder Leiste eine helle Rille, außen und
/// innen eine dunkle Kante.
class _GoldRahmen extends CustomPainter {
  const _GoldRahmen({required this.breite, required this.mitte});

  final double breite;
  final Color mitte;

  static const Color _kante = Color(0xFF5A3A0C);
  static const Color _licht = Color(0xFFFFE27A);
  static const Color _gold = Color(0xFFF2B830);
  static const Color _schatten = Color(0xFFB8801C);
  static const Color _glanz = Color(0xFFFFF4C4);

  @override
  void paint(Canvas canvas, Size size) {
    final aussen = Offset.zero & size;
    final innen = aussen.deflate(breite);
    canvas.drawRect(innen, Paint()..color = mitte);

    // Vier Trapeze: oben, rechts, unten, links.
    Path trapez(Offset a, Offset b, Offset c, Offset d) => Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..lineTo(d.dx, d.dy)
      ..close();
    final leisten = <(Path, Color)>[
      (
        trapez(aussen.topLeft, aussen.topRight, innen.topRight, innen.topLeft),
        _licht,
      ),
      (
        trapez(
          aussen.topRight,
          aussen.bottomRight,
          innen.bottomRight,
          innen.topRight,
        ),
        _schatten,
      ),
      (
        trapez(
          aussen.bottomRight,
          aussen.bottomLeft,
          innen.bottomLeft,
          innen.bottomRight,
        ),
        _schatten,
      ),
      (
        trapez(
          aussen.bottomLeft,
          aussen.topLeft,
          innen.topLeft,
          innen.bottomLeft,
        ),
        _gold,
      ),
    ];
    for (final (pfad, farbe) in leisten) {
      canvas.drawPath(pfad, Paint()..color = farbe);
    }

    // Die helle Rille in der Mitte jeder Leiste.
    final rille = aussen.deflate(breite / 2);
    canvas.drawRect(
      rille,
      Paint()
        ..color = _glanz.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Die Gehrungen als feine Linien.
    final linie = Paint()
      ..color = _kante.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    canvas
      ..drawLine(aussen.topLeft, innen.topLeft, linie)
      ..drawLine(aussen.topRight, innen.topRight, linie)
      ..drawLine(aussen.bottomLeft, innen.bottomLeft, linie)
      ..drawLine(aussen.bottomRight, innen.bottomRight, linie);

    // Dunkle Kante außen und innen.
    final kante = Paint()
      ..color = _kante
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas
      ..drawRect(aussen.deflate(0.75), kante)
      ..drawRect(innen, kante);
  }

  @override
  bool shouldRepaint(_GoldRahmen alt) =>
      alt.breite != breite || alt.mitte != mitte;
}

/// Der kleine Stein oben rechts: eine Raute mit dunklem Rand und Glanz —
/// oder ein vierzackiger Stern für die Ultimate.
class _Stein extends CustomPainter {
  const _Stein({required this.farbe, required this.stern});

  final Color farbe;
  final bool stern;

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.center(Offset.zero);
    final r = size.width / 2;
    final pfad = Path();
    if (stern) {
      for (var i = 0; i < 8; i++) {
        final winkel = -math.pi / 2 + i * math.pi / 4;
        final l = i.isEven ? r : r * 0.42;
        final p = m + Offset(math.cos(winkel) * l, math.sin(winkel) * l);
        i == 0 ? pfad.moveTo(p.dx, p.dy) : pfad.lineTo(p.dx, p.dy);
      }
    } else {
      pfad
        ..moveTo(m.dx, m.dy - r)
        ..lineTo(m.dx + r * 0.8, m.dy)
        ..lineTo(m.dx, m.dy + r)
        ..lineTo(m.dx - r * 0.8, m.dy);
    }
    pfad.close();
    canvas
      ..drawPath(pfad, Paint()..color = farbe)
      ..drawPath(
        pfad,
        Paint()
          ..color = const Color(0xFF2A1A10)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    // Glanz oben links.
    canvas.drawCircle(
      m + Offset(-r * 0.22, -r * 0.3),
      r * 0.18,
      Paint()..color = Colors.white.withValues(alpha: 0.75),
    );
  }

  @override
  bool shouldRepaint(_Stein alt) => alt.farbe != farbe || alt.stern != stern;
}

/// Ein Bild der Vorlage, **in neun Stücken über das Feld gelegt**: Ecken
/// und Stein bleiben in ihrer Größe, nur die Leisten dazwischen werden
/// gedehnt — hart, ohne Glätten. Ein Bildpunkt ist [pixel] Punkte groß.
class _Vorlage extends StatefulWidget {
  const _Vorlage({required this.pfad, required this.pixel, this.farbe});

  final String pfad;
  final double pixel;

  /// Womit das Bild eingefärbt wird (`modulate`); null lässt es, wie es ist.
  final Color? farbe;

  @override
  State<_Vorlage> createState() => _VorlageState();
}

class _VorlageState extends State<_Vorlage> {
  ImageStream? _strom;
  late final ImageStreamListener _hoerer = ImageStreamListener((info, _) {
    if (mounted) setState(() => _bild = info);
  });
  ImageInfo? _bild;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lade();
  }

  @override
  void didUpdateWidget(_Vorlage alt) {
    super.didUpdateWidget(alt);
    if (alt.pfad != widget.pfad) _lade();
  }

  void _lade() {
    final neu = AssetImage(
      widget.pfad,
    ).resolve(createLocalImageConfiguration(context));
    if (neu.key == _strom?.key) return;
    _strom?.removeListener(_hoerer);
    _strom = neu..addListener(_hoerer);
  }

  @override
  void dispose() {
    _strom?.removeListener(_hoerer);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bild = _bild;
    if (bild == null) return const SizedBox.expand();
    return CustomPaint(
      size: Size.infinite,
      painter: _NeunStuecke(
        bild: bild.image,
        pixel: widget.pixel,
        farbe: widget.farbe,
      ),
    );
  }
}

class _NeunStuecke extends CustomPainter {
  const _NeunStuecke({required this.bild, required this.pixel, this.farbe});

  final ui.Image bild;
  final double pixel;
  final Color? farbe;

  /// Wo die Vorlage gedehnt wird — außerhalb liegen Ecken und Stein.
  static const Rect mitte = Rect.fromLTRB(20, 20, 44, 56);

  @override
  void paint(Canvas canvas, Size size) {
    final farbe = this.farbe;
    final paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;
    if (farbe != null) {
      paint.colorFilter = ColorFilter.mode(farbe, BlendMode.modulate);
    }
    canvas
      ..save()
      ..scale(pixel)
      ..drawImageNine(
        bild,
        mitte,
        Rect.fromLTWH(0, 0, size.width / pixel, size.height / pixel),
        paint,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_NeunStuecke alt) =>
      alt.bild != bild || alt.pixel != pixel || alt.farbe != farbe;
}
