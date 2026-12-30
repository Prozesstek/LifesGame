import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../ui/flaeche.dart';
import '../../ui/palette.dart';

/// Was oben rechts am Innenrahmen sitzt.
enum FeldZeichen {
  /// Nichts — ein leerer oder gesperrter Platz.
  keins,

  /// Nichts Eigenes: Kante und Schein sagen die Seltenheit.
  stein,

  /// Ein Stern — die Ultimate, die keine Seltenheit hat.
  stern,
}

/// **Die Karte eines Stücks oder einer Fähigkeit** (ADR-0110): fast
/// schwarzer Grund, dahinter Licht in der Farbe der Seltenheit, eine feine
/// Kante derselben Farbe, unter dem Bild der Name.
///
/// **Eine Stelle** für die Plätze, den Platz der Ultimate, das Raster und
/// den Rucksack — sonst sähen sie verschieden aus.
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

  /// Ohne Luft um den Inhalt — im Siegerblatt, wo der Platz knapp ist
  /// (Frederik, 23.12.2026).
  final bool ohneHolz;

  double get _holz => ohneHolz ? 0 : holz;

  /// Das Bild, gebaut für die Kantenlänge, die im Rahmen frei ist.
  final Widget Function(double seite) bild;

  /// Die Farbe von Kante und Schein.
  final Color farbe;

  /// Was unter dem Bild steht: der Name, oder das Level eines gesperrten
  /// Platzes.
  final Widget unten;

  final FeldZeichen zeichen;

  /// Wie weit der Inhalt von der Kante wegbleibt — beim Ziehen mehr.
  final double randBreite;

  /// Der Grund im Rahmen.
  final Color innen;

  /// Was in den Ecken des Rahmens liegt (gelber Punkt, Haken, Schloss) —
  /// als `Positioned` im Quadrat des Rahmens.
  final List<Widget> ecken;

  /// **Eine Ultimate glänzt** (29.11.2026): der einzige kräftige
  /// Rahmen, aus Gold, in jeder Ecke ein goldener Stein.
  final bool golden;

  /// Der Abstand in Ruhe.
  static const double innenRand = 3;

  /// Die Höhe der Zeile mit dem Namen im Rahmen — zwei Zeilen.
  static const double untenHoehe = 28;

  /// Die Luft um den Inhalt, und die Breite des Goldrahmens.
  static const double holz = 8;

  /// **Der Name steht mit im Rahmen** (29.11.2026), unter dem Bild.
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

  /// Ob gerade etwas über dem Platz schwebt — dann ist sein Rand dicker.
  bool get _gehoben => randBreite > innenRand;

  Widget _feld(Size platz, Widget bildFlaeche) {
    final innenRect = (Offset.zero & platz).deflate(_holz);
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned.fill(
          child: CustomPaint(
            painter: golden
                ? _GoldRahmen(breite: holz, mitte: innen)
                : ItemMaler(
                    // Ein leerer Platz bleibt still — bis man etwas über
                    // ihn zieht, dann leuchtet er wie die anderen.
                    zeichen == FeldZeichen.keins && !_gehoben
                        ? Palette.haarlinie
                        : farbe,
                    gluehen: zeichen != FeldZeichen.keins || _gehoben,
                    grund: innen == Palette.surface ? null : innen,
                  ),
          ),
        ),
        Positioned.fromRect(
          rect: innenRect,
          child: Padding(
            padding: EdgeInsets.all(randBreite),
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
        if (zeichen == FeldZeichen.stern)
          Positioned(
            // Auf der Ecke des Innenrahmens, halb über dem Rand.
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
