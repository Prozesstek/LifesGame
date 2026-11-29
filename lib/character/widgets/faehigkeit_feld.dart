import 'dart:math' as math;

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
/// kleiner Stein in derselben Farbe. Darunter der Name.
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
    super.key,
  });

  /// Das Bild, gebaut für die Kantenlänge, die im Rahmen frei ist.
  final Widget Function(double seite) bild;

  /// Die Farbe des Innenrahmens und des Steins.
  final Color farbe;

  /// Was unter dem Rahmen steht: der Name, oder das Level eines gesperrten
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

  /// Die Dicke des farbigen Innenrahmens.
  static const double innenRand = 3;

  /// Die Höhe der Zeile darunter.
  static const double untenHoehe = 24;

  /// Die Breite des Holzes. Etwas schmaler als auf den Karten
  /// (`GehrungsMaler.breite` = 12), sonst bliebe für das Bild zu wenig.
  static const double holz = 9;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Expanded(
          child: LayoutBuilder(
            builder: (context, platz) {
              final seite = math
                  .min(platz.maxWidth, platz.maxHeight)
                  .floorToDouble();
              return Center(
                child: SizedBox.square(dimension: seite, child: _rahmen(seite)),
              );
            },
          ),
        ),
        const SizedBox(height: 2),
        SizedBox(
          height: untenHoehe,
          // Ein Schatten unter dem Namen, damit er auf dem Bild dahinter
          // lesbar bleibt.
          child: Center(
            child: DefaultTextStyle.merge(
              style: const TextStyle(
                shadows: <Shadow>[
                  Shadow(color: Color(0xE6000000), blurRadius: 3),
                  Shadow(color: Color(0xE6000000), offset: Offset(0, 1)),
                ],
              ),
              child: unten,
            ),
          ),
        ),
      ],
    );
  }

  Widget _rahmen(double seite) {
    final innenRect = (Offset.zero & Size.square(seite)).deflate(holz);
    final bildSeite = (innenRect.shortestSide - 2 * randBreite - 4)
        .floorToDouble()
        .clamp(0.0, double.infinity);
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned.fill(
          child: CustomPaint(
            painter: GehrungsMaler(
              pixel: holz / GehrungsMaler.breite,
              mitte: innen,
            ),
          ),
        ),
        Positioned.fromRect(
          rect: innenRect,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: farbe, width: randBreite),
            ),
            child: Center(child: bild(bildSeite)),
          ),
        ),
        if (zeichen != FeldZeichen.keins)
          Positioned(
            // Auf der Ecke des Innenrahmens, halb über dem Holz.
            left: innenRect.right - 7,
            top: innenRect.top - 7,
            child: CustomPaint(
              size: const Size.square(14),
              painter: _Stein(
                farbe: farbe,
                stern: zeichen == FeldZeichen.stern,
              ),
            ),
          ),
        ...ecken,
      ],
    );
  }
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
