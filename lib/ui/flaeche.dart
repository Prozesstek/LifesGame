import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'palette.dart';

/// **Woraus die Oberfläche besteht** (ADR-0110): Stein trägt Inhalt, Metall
/// drückt man. Tiefe kommt aus Verlauf, Lichtkante und Schatten, nicht aus
/// einem gemalten Rahmen; die Ecken sind angeschnitten.
///
/// **Vier Lichtstufen, je heller, desto wichtiger**: Ruhe (Haarlinie),
/// Auswahl ([Palette.magie], einmal je Gruppe), Wichtig
/// ([Palette.edelgold], die eine Aktion oder etwas Verdientes) und Moment
/// (Gold mit Licht und Partikeln, nur Sieg, Aufstieg und Legendäres).
abstract final class Flaeche {
  /// Wie weit eine Ecke angeschnitten ist.
  static const double ecke = 7;

  static OutlinedBorder form({
    Color kante = Palette.haarlinie,
    double breite = 1,
  }) => BeveledRectangleBorder(
    borderRadius: BorderRadius.circular(ecke),
    side: BorderSide(color: kante, width: breite),
  );

  /// Wie dicht eine Karte ist: Die Welt dahinter bleibt zu ahnen, die
  /// Schrift davor lesbar (`palette_test.dart`).
  static const double kartenDichte = 0.86;

  /// Licht von oben: eine Spur heller, unten in die violette Dämmerung.
  static LinearGradient verlauf(Color farbe, [double dichte = 1]) =>
      LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Color.lerp(farbe, Colors.white, 0.055)!.withValues(alpha: dichte),
          Color.lerp(
            farbe,
            Palette.daemmerung,
            0.45,
          )!.withValues(alpha: dichte),
        ],
      );

  /// Eine Karte. Mit [betont] leuchtet ihre Kante in dieser Farbe.
  ///
  /// [dichte] 1 für alles, was **über** anderem Inhalt liegt — Dialoge,
  /// Blätter, der Mentor.
  static Decoration karte({
    Color farbe = Palette.surface,
    Color? betont,
    double dichte = kartenDichte,
  }) => ShapeDecoration(
    shape: form(
      kante: betont?.withValues(alpha: 0.75) ?? Palette.haarlinie,
      breite: betont == null ? 1 : 1.4,
    ),
    gradient: verlauf(farbe, dichte),
    shadows: <BoxShadow>[
      const BoxShadow(
        color: Color(0x66000000),
        blurRadius: 10,
        offset: Offset(0, 4),
      ),
      // Immer zwei Schatten, sonst springt der Schein beim Wechsel,
      // statt überzugehen.
      BoxShadow(
        color: (betont ?? Palette.nacht).withValues(
          alpha: betont == null ? 0 : 0.28,
        ),
        blurRadius: 14,
      ),
    ],
  );

  /// Der Hauptknopf: eine Metallplatte. Gedrückt liegt sie tiefer — ohne
  /// Schatten, das Licht von unten.
  static Decoration knopf({
    bool gedrueckt = false,
    bool wichtig = false,
    Color? kante,
  }) => ShapeDecoration(
    shape: form(
      kante: wichtig ? Palette.edelgold : kante ?? Palette.metallKante,
      breite: wichtig ? 1.6 : 1,
    ),
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: gedrueckt
          ? const <Color>[Palette.metallDunkel, Palette.petrol]
          : const <Color>[
              Palette.metallHell,
              Palette.metallMitte,
              Palette.metallDunkel,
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
    shape: form(kante: Palette.metallKante),
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: gedrueckt
          ? const <Color>[Palette.surfaceSunken, Palette.surface]
          : const <Color>[Palette.metallHell, Palette.metallDunkel],
    ),
  );

  /// Die Füllung eines Balkens: im oberen Drittel ein Glanz.
  static Decoration fuellung(Color farbe) => BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[
        Color.lerp(farbe, Colors.white, 0.3)!,
        Color.lerp(farbe, Colors.white, 0.3)!,
        farbe,
        farbe,
      ],
      stops: const <double>[0, 0.33, 0.33, 1],
    ),
  );

  /// Unter heller Schrift auf Metall oder über einem Bild.
  static const Color tinte = Color(0xCC060912);

  static const List<Shadow> schriftSchatten = <Shadow>[
    Shadow(color: tinte, offset: Offset(1, 1)),
  ];
}

/// Stein: Sprenkel, eine Lichtkante oben und auf großen Flächen drei blasse
/// Runen — gesät aus der Größe, damit nichts flackert.
///
/// Sprenkel liegen auf einem Raster von zwei Punkten, wie die Pixelbilder
/// daneben.
class SteinMaler extends CustomPainter {
  const SteinMaler();

  static const double _raster = 2;

  /// Auf so viele Quadratpunkte kommt ein Sprenkel.
  static const double _jeFlaeche = 420;

  static const Color _hell = Color(0x09FFFFFF);
  static const Color _dunkel = Color(0x1C000000);
  static const Color _licht = Color(0x6695DCEB);

  /// Ab dieser Größe trägt eine Fläche Runen — kleiner stünden sie unter
  /// der Schrift.
  static const Size _mitRunen = Size(240, 90);

  @override
  void paint(Canvas canvas, Size size) {
    final zufall = math.Random((size.width * 31 + size.height * 7).round());
    final hell = Path(), dunkel = Path();
    final anzahl = (size.width * size.height / _jeFlaeche).round();
    double raste(double bis) =>
        (zufall.nextDouble() * bis / _raster).floor() * _raster;
    for (var i = 0; i < anzahl; i++) {
      final x = raste(size.width), y = raste(size.height);
      (zufall.nextBool() ? hell : dunkel).addRect(
        Rect.fromLTWH(x, y, _raster * (1 + zufall.nextInt(3)), _raster),
      );
    }
    canvas
      ..drawPath(hell, Paint()..color = _hell)
      ..drawPath(dunkel, Paint()..color = _dunkel);

    if (size.width > 16) {
      final kante = Rect.fromLTWH(8, 1, size.width - 16, 1);
      canvas.drawRect(
        kante,
        Paint()
          ..shader = LinearGradient(
            colors: <Color>[
              _licht.withValues(alpha: 0),
              _licht,
              _licht.withValues(alpha: 0),
            ],
          ).createShader(kante),
      );
    }
    if (size.height < _mitRunen.height || size.width < _mitRunen.width) return;
    final rune = Paint()
      ..color = Palette.magie.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final erste = zufall.nextInt(runen.length);
    for (var i = 0; i < 3; i++) {
      canvas.drawPath(
        runen[(erste + i) % runen.length].shift(
          Offset(size.width - 58 + i * 16.0, size.height - 20),
        ),
        rune,
      );
    }
  }

  /// Fünf Zeichen, je etwa 8 × 12 Punkte.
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
///
/// **Ohne Weichzeichner**: Der Rucksack zeigt sechzig davon, und ein
/// `MaskFilter` je Kachel ruckelte beim Rollen. Der Schein nach außen sind
/// drei Linien, die blasser werden.
class ItemMaler extends CustomPainter {
  const ItemMaler(this.farbe, {this.gluehen = true, this.grund});

  final Color farbe;

  /// Ob Licht hinter dem Stück liegt — nicht auf einem leeren Platz.
  final bool gluehen;

  /// Der Grund, wenn nicht [Palette.itemGrund].
  final Color? grund;

  /// Wie stark der Schein ist. Eine graue Farbe (Gewöhnlich) leuchtet kaum.
  static double kraft(Color farbe) =>
      HSLColor.fromColor(farbe).saturation < 0.25 ? 0.14 : 0.42;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(2);
    if (rect.isEmpty) return;
    final form = Flaeche.form(
      kante: farbe.withValues(alpha: farbe.a * 0.85),
      breite: 1.3,
    );
    final umriss = form.getOuterPath(rect);
    final licht = gluehen ? kraft(farbe) * farbe.a : 0.0;
    if (licht > 0.2) {
      for (final (breite, deckung) in const <(double, double)>[
        (7, 0.10),
        (5, 0.14),
        (3, 0.20),
      ]) {
        canvas.drawPath(
          umriss,
          Paint()
            ..color = farbe.withValues(alpha: deckung)
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = breite,
        );
      }
    }
    canvas.drawPath(umriss, Paint()..color = grund ?? Palette.itemGrund);
    if (licht > 0) {
      canvas.drawPath(
        umriss,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(0, -0.2),
            radius: 0.75,
            colors: <Color>[
              farbe.withValues(alpha: licht),
              farbe.withValues(alpha: 0),
            ],
          ).createShader(rect),
      );
    }
    form.paint(canvas, rect);
  }

  @override
  bool shouldRepaint(ItemMaler alt) =>
      alt.farbe != farbe || alt.gluehen != gluehen || alt.grund != grund;
}
