import 'package:flutter/material.dart';

import 'palette.dart';

/// **Die Karte der Startseite** (01.01.2027, Frederiks Bild, Nummer 5 von
/// acht Rahmen): dunkler Grund, eine schmale Metallschiene mit vier
/// Beschlägen in den Ecken und innen eine feine Linie aus Licht, die um die
/// Beschläge herumläuft.
///
/// **Gemalt, nicht geschnitten**: Die Vorlage ist ein verwaschenes JPG, und
/// der Rahmen ist reine Geometrie. So bleibt er in jeder Größe scharf, und
/// [licht] kann die Farbe wechseln — beim Lagerfeuer, wenn es brennt.
///
/// Der Rahmen liegt **vor** dem Inhalt: Was bis an den Rand reicht, wie der
/// Schein des Feuers, endet so unter der Schiene.
class LinienKarte extends StatelessWidget {
  const LinienKarte({
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.licht = Palette.rahmenLicht,
    super.key,
  });

  final Widget child;

  /// Abstand des Inhalts von der Schiene.
  final EdgeInsetsGeometry padding;

  /// Die Farbe der Linie innen.
  final Color licht;

  /// Wie breit die Schiene samt Kante ist: So weit bleibt der Inhalt
  /// mindestens weg.
  static const double schiene = 6;

  /// Wie weit der Grund hinter der Außenkante der Beschläge beginnt.
  static const double _grund = 2;

  static const double _dichte = 0.92;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: LinienMaler(licht: licht),
      child: Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(_grund),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Palette.backgroundRaised.withValues(alpha: _dichte),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                      blurStyle: BlurStyle.outer,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(schiene),
            // Knöpfe malen ihre Tipp-Welle auf das nächste Material.
            child: Material(
              type: MaterialType.transparency,
              child: Padding(padding: padding, child: child),
            ),
          ),
        ],
      ),
    );
  }
}

/// Malt Schiene, Beschläge und Linie auf einem Raster von einem Punkt.
class LinienMaler extends CustomPainter {
  const LinienMaler({required this.licht});

  final Color licht;

  /// So groß ist ein Beschlag.
  static const double beschlag = 13;

  /// Wo die Schiene beginnt, von außen gezählt.
  static const double _schieneAb = 2;

  /// Wo die Linie läuft, und wie weit sie an den Ecken ausweicht.
  static const double _linie = 9.5;
  static const double _stufe = 16.5;

  // Die Töne sind an der Vorlage gemessen.
  static const Color _kante = Color(0xFF0B0D16);
  static const Color _hell = Color(0xFF6C737D);
  static const Color _mitte = Color(0xFF5B606B);
  static const Color _dunkel = Color(0xFF2D333F);
  static const Color _glanz = Color(0xFF9A9CA6);

  @override
  void paint(Canvas canvas, Size size) {
    final farbe = Paint()..isAntiAlias = false;
    void ring(double ab, double breite, Color ton) {
      canvas.drawRect(
        (Offset.zero & size).deflate(ab + breite / 2),
        farbe
          ..style = PaintingStyle.stroke
          ..strokeWidth = breite
          ..color = ton,
      );
    }

    ring(_schieneAb - 1, 1, _kante);
    ring(_schieneAb, 1, _mitte);
    ring(_schieneAb + 1, 1, _hell);
    ring(_schieneAb + 2, 1, _dunkel);
    ring(_schieneAb + 3, 1, _kante);

    final linie = _linienPfad(size);
    canvas
      ..drawPath(
        linie,
        farbe
          ..strokeWidth = 3
          ..color = licht.withValues(alpha: 0.35),
      )
      ..drawPath(
        linie,
        farbe
          ..strokeWidth = 1
          ..color = licht,
      );

    farbe.style = PaintingStyle.fill;
    for (final x in <double>[0, size.width - beschlag]) {
      for (final y in <double>[0, size.height - beschlag]) {
        _beschlag(canvas, Offset(x, y), farbe);
      }
    }
  }

  /// Ein Rechteck, das an jeder Ecke eine Stufe nach innen macht.
  static Path _linienPfad(Size size) {
    const a = _linie;
    const b = _stufe;
    final w = size.width;
    final h = size.height;
    return Path()..addPolygon(<Offset>[
      const Offset(b, a),
      Offset(w - b, a),
      Offset(w - b, b),
      Offset(w - a, b),
      Offset(w - a, h - b),
      Offset(w - b, h - b),
      Offset(w - b, h - a),
      Offset(b, h - a),
      Offset(b, h - b),
      Offset(a, h - b),
      const Offset(a, b),
      const Offset(b, b),
    ], true);
  }

  static void _beschlag(Canvas canvas, Offset ecke, Paint farbe) {
    void feld(double ab, Color ton) => canvas.drawRect(
      (ecke & const Size.square(beschlag)).deflate(ab),
      farbe..color = ton,
    );

    feld(0, _kante);
    feld(1, _mitte);
    canvas.drawRect(
      Rect.fromLTWH(ecke.dx + 1, ecke.dy + 1, beschlag - 2, 1),
      farbe..color = _glanz,
    );
    feld(3, _kante);
    feld(4, _dunkel);
    feld(5, _hell);
  }

  @override
  bool shouldRepaint(LinienMaler alt) => alt.licht != licht;
}
