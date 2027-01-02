import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:habits/habits.dart';
import 'package:progression/progression.dart';

import '../../ui/palette.dart';
import '../gebiet_farbe.dart';
import '../gebiet_zeichen.dart';

/// **Ein Gebiet als Wimpel mit Wachssiegel** (01.01.2027, Frederiks Bild):
/// im Siegel das Zeichen, darunter Name und Stufe. Ein Ring im Siegel zeigt,
/// wie weit es bis zur nächsten ist.
///
/// Das Bild ist grau und wird hier gefärbt: `GebietFarbe` bleibt die eine
/// Stelle, an der ein Gebiet seine Farbe bekommt.
class GebietWimpel extends StatelessWidget {
  const GebietWimpel({required this.area, required this.stufe, super.key});

  final SkillArea area;
  final SkillLevel stufe;

  static const String pfad = 'assets/UI/Wimpel.webp';
  static const Size _bild = Size(264, 408);

  /// Die Mitte des Siegels und sein Ring, in Bildpunkten.
  static const Offset _siegel = Offset(132, 97);
  static const double _ring = 59;

  /// Der Streifen für die Schrift: unter dem Siegel bis zum Einschnitt.
  static const double _schriftAb = 188;
  static const double _schriftBis = 318;

  /// Zeichen und Ring: der helle Ton des Gebiets, noch etwas heller.
  static Color zeichenFarbe(SkillArea area) =>
      Color.lerp(GebietFarbe.pergament(area), Colors.white, 0.45)!;

  @override
  Widget build(BuildContext context) {
    final farbe = Color.lerp(
      GebietFarbe.papier(area),
      GebietFarbe.pergament(area),
      0.3,
    )!;
    final hell = zeichenFarbe(area);
    return Semantics(
      label: '${area.label}, Stufe ${stufe.level}',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: _bild.aspectRatio,
        child: LayoutBuilder(
          builder: (context, platz) {
            final mass = platz.maxWidth / _bild.width;
            return Stack(
              children: <Widget>[
                Positioned.fill(
                  child: Image.asset(
                    pfad,
                    fit: BoxFit.fill,
                    color: farbe,
                    colorBlendMode: BlendMode.modulate,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
                Positioned.fromRect(
                  rect: Rect.fromCircle(
                    center: _siegel * mass,
                    radius: _ring * mass,
                  ),
                  child: CustomPaint(
                    painter: _RingMaler(
                      anteil: stufe.ratio.clamp(0, 1).toDouble(),
                      farbe: hell,
                    ),
                    child: Icon(
                      gebietZeichen(area),
                      size: _ring * mass * 1.3,
                      color: hell,
                    ),
                  ),
                ),
                Positioned(
                  left: 24 * mass,
                  right: 24 * mass,
                  top: _schriftAb * mass,
                  height: (_schriftBis - _schriftAb) * mass,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          area.label,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.05,
                            fontWeight: FontWeight.w600,
                            color: Palette.textOnDark,
                          ),
                        ),
                        Text(
                          '${stufe.level}',
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 18,
                            height: 1.1,
                            fontWeight: FontWeight.w800,
                            color: Palette.textOnDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RingMaler extends CustomPainter {
  const _RingMaler({required this.anteil, required this.farbe});

  final double anteil;
  final Color farbe;

  static const double _strich = 2.2;

  @override
  void paint(Canvas canvas, Size size) {
    final kreis = (Offset.zero & size).deflate(_strich / 2);
    final stift = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strich
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawOval(kreis, stift..color = const Color(0x55000000))
      ..drawArc(
        kreis,
        -math.pi / 2,
        2 * math.pi * anteil,
        false,
        stift..color = farbe,
      );
  }

  @override
  bool shouldRepaint(_RingMaler alt) =>
      alt.anteil != anteil || alt.farbe != farbe;
}
