import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'palette.dart';

/// Die Flächen der Farbwelt „Nacht“ — **ohne Rahmen**: Tiefe kommt aus
/// Verlauf, Lichtkante und Schatten, die Ecken sind angeschnitten.
abstract final class Flaeche {
  static const double ecke = 7;

  static OutlinedBorder form({
    Color kante = haar,
    double breite = 1,
    double ecke = Flaeche.ecke,
  }) => BeveledRectangleBorder(
    borderRadius: BorderRadius.circular(ecke),
    side: BorderSide(color: kante, width: breite),
  );

  /// Die Haarlinie um eine ruhige Fläche.
  static const Color haar = Color(0xFF33455E);

  static Decoration karte({Color farbe = Palette.surface, Color? betont}) =>
      ShapeDecoration(
        shape: form(
          kante: betont?.withValues(alpha: 0.75) ?? haar,
          breite: betont == null ? 1 : 1.4,
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color.lerp(farbe, Colors.white, 0.055)!,
            Color.lerp(farbe, Palette.nacht, 0.22)!,
          ],
        ),
        shadows: <BoxShadow>[
          const BoxShadow(
            color: Color(0x66000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
          if (betont != null)
            BoxShadow(color: betont.withValues(alpha: 0.28), blurRadius: 14),
        ],
      );

  /// Der große Knopf: Petrol, oben ein Hauch Magie, Bronzekante.
  static Decoration knopf({
    bool gedrueckt = false,
    bool wichtig = false,
    double ecke = Flaeche.ecke,
  }) => ShapeDecoration(
    shape: form(
      kante: wichtig ? Palette.edelgold : const Color(0xFF4F6C86),
      breite: wichtig ? 1.6 : 1,
      ecke: ecke,
    ),
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: gedrueckt
          ? const <Color>[Color(0xFF1B2F40), Color(0xFF223B4E)]
          : const <Color>[
              Color(0xFF3A5268),
              Color(0xFF2A3E53),
              Color(0xFF1D2B3D),
            ],
      stops: gedrueckt ? null : const <double>[0, 0.45, 1],
    ),
    shadows: gedrueckt
        ? null
        : const <BoxShadow>[
            BoxShadow(
              color: Color(0x80000000),
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
  );

  /// Der kleine Knopf für ein Zeichen.
  static Decoration knopfKlein({bool gedrueckt = false}) => ShapeDecoration(
    shape: form(kante: const Color(0xFF47637D)),
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: gedrueckt
          ? const <Color>[Color(0xFF1A2536), Color(0xFF223049)]
          : const <Color>[Color(0xFF34496A), Color(0xFF223049)],
    ),
  );
}

/// Stein: Sprenkel, eine Lichtkante oben und auf großen Flächen drei blasse
/// Runen — gesät aus der Größe, damit nichts flackert.
class SteinMaler extends CustomPainter {
  const SteinMaler();

  @override
  void paint(Canvas canvas, Size size) {
    final z = math.Random((size.width * 31 + size.height * 7).round());
    final hell = Path(), dunkel = Path();
    final n = (size.width * size.height / 420).round();
    for (var i = 0; i < n; i++) {
      final x = (z.nextDouble() * size.width / 2).floor() * 2.0;
      final y = (z.nextDouble() * size.height / 2).floor() * 2.0;
      (z.nextBool() ? hell : dunkel).addRect(
        Rect.fromLTWH(x, y, 2.0 + 2 * z.nextInt(3), 2),
      );
    }
    canvas
      ..drawPath(hell, Paint()..color = const Color(0x09FFFFFF))
      ..drawPath(dunkel, Paint()..color = const Color(0x1C000000))
      ..drawRect(
        Rect.fromLTWH(8, 1, size.width - 16, 1),
        Paint()
          ..shader = const LinearGradient(
            colors: <Color>[
              Color(0x0035B9D5),
              Color(0x6695DCEB),
              Color(0x0035B9D5),
            ],
          ).createShader(Rect.fromLTWH(8, 0, size.width - 16, 2)),
      );
    if (size.height < 90 || size.width < 240) return;
    final rune = Paint()
      ..color = Palette.magie.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (var i = 0; i < 3; i++) {
      canvas.drawPath(
        runen[(z.nextInt(runen.length) + i) % runen.length].shift(
          Offset(size.width - 58 + i * 16.0, size.height - 20),
        ),
        rune,
      );
    }
  }

  static final List<Path> runen = <Path>[
    Path()
      ..moveTo(0, 12)
      ..lineTo(0, 0)
      ..lineTo(7, 4)
      ..lineTo(0, 7),
    Path()
      ..moveTo(0, 0)
      ..lineTo(0, 12)
      ..moveTo(0, 3)
      ..lineTo(7, 9),
    Path()
      ..moveTo(4, 0)
      ..lineTo(8, 6)
      ..lineTo(4, 12)
      ..lineTo(0, 6)
      ..close(),
    Path()
      ..moveTo(4, 12)
      ..lineTo(4, 0)
      ..moveTo(0, 4)
      ..lineTo(4, 0)
      ..lineTo(8, 4),
    Path()
      ..moveTo(0, 12)
      ..lineTo(0, 0)
      ..lineTo(7, 12)
      ..lineTo(7, 0),
  ];

  @override
  bool shouldRepaint(SteinMaler alt) => false;
}

/// Der Grund einer Item-Karte: dunkel, hinter dem Stück ein Schein in der
/// Farbe der Seltenheit, eine feine Kante derselben Farbe.
class ItemMaler extends CustomPainter {
  const ItemMaler(this.farbe, {this.gluehen = true});

  final Color farbe;
  final bool gluehen;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(2);
    final kraft = !gluehen
        ? 0.0
        : HSLColor.fromColor(farbe).saturation < 0.25
        ? 0.14
        : 0.42;
    final form = Flaeche.form(
      kante: farbe.withValues(alpha: 0.85),
      breite: 1.3,
    );
    final umriss = form.getOuterPath(rect);
    if (kraft > 0.2) {
      canvas.drawPath(
        umriss,
        Paint()
          ..color = farbe.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 6),
      );
    }
    canvas
      ..drawPath(umriss, Paint()..color = const Color(0xF2121A29))
      ..drawPath(
        umriss,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(0, -0.2),
            radius: 0.75,
            colors: <Color>[
              farbe.withValues(alpha: kraft),
              farbe.withValues(alpha: 0),
            ],
          ).createShader(rect),
      );
    form.paint(canvas, rect);
  }

  @override
  bool shouldRepaint(ItemMaler alt) =>
      alt.farbe != farbe || alt.gluehen != gluehen;
}
