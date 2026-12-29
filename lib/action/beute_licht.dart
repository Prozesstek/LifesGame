import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gear/gear.dart';

import '../gear/widgets/rarity_badge.dart';

/// Das Licht um einen Fund am Boden der Grube — **nur Darstellung**.
///
/// Je seltener, desto mehr: Gewöhnliches liegt nur im Schatten,
/// Ungewöhnliches in einem Schimmer, ab Selten steht ein Strahl darüber,
/// Episches bekommt einen hohen, Legendäres eine Säule über den halben
/// Bildschirm und Strahlen am Boden.
///
/// Alles flach am Boden ist eine **Ellipse** ([flach]): So liest das Auge
/// den Boden als Fläche, auf der etwas steht.
class BeuteLicht {
  const BeuteLicht._({
    required this.schein,
    required this.strahlHoehe,
    required this.strahlBreite,
    required this.funken,
  });

  /// Wie hell der Fleck am Boden ist, 0 bis 1.
  final double schein;

  /// Wie hoch der Strahl steigt, in Punkten; 0 heißt keiner.
  final double strahlHoehe;
  final double strahlBreite;

  /// Wie viele Funken aufsteigen.
  final int funken;

  static const BeuteLicht _legendaer = BeuteLicht._(
    schein: 0.75,
    strahlHoehe: 420,
    strahlBreite: 13,
    funken: 12,
  );

  static BeuteLicht of(GearRarity rarity) => switch (rarity) {
    GearRarity.common => const BeuteLicht._(
      schein: 0.18,
      strahlHoehe: 0,
      strahlBreite: 0,
      funken: 0,
    ),
    GearRarity.uncommon => const BeuteLicht._(
      schein: 0.38,
      strahlHoehe: 0,
      strahlBreite: 0,
      funken: 2,
    ),
    GearRarity.rare => const BeuteLicht._(
      schein: 0.5,
      strahlHoehe: 80,
      strahlBreite: 7,
      funken: 4,
    ),
    GearRarity.epic => const BeuteLicht._(
      schein: 0.62,
      strahlHoehe: 190,
      strahlBreite: 10,
      funken: 7,
    ),
    GearRarity.legendary => _legendaer,
  };

  /// Wie stark der Boden verkürzt ist, von schräg oben gesehen.
  static const double flach = 0.45;

  /// Wie weit der Schein am Boden reicht.
  static const double scheinRadius = 34;

  /// So lange läuft der Ring beim Aufkommen nach außen.
  static const double ringDauer = 0.4;

  /// So lange braucht das Licht nach dem Aufkommen, bis es voll steht.
  static const double aufgehen = 0.25;

  /// Zeichnet Schein, Strahl, Funken und den Ring des Aufpralls um den
  /// Punkt [boden]. [seitAufprall] ist die Zeit seit dem Aufkommen, vorher
  /// negativ — dann leuchtet noch nichts.
  static void zeichne(
    Canvas canvas,
    Offset boden,
    GearRarity rarity, {
    required double seitAufprall,
    required double zeit,
    required int nth,
  }) {
    if (seitAufprall < 0) return;
    final licht = of(rarity);
    final farbe = RarityBadge.colorOnDarkOf(rarity);
    final an = (seitAufprall / aufgehen).clamp(0.0, 1.0);
    final atem = 0.88 + 0.12 * math.sin(zeit * 3 + nth);
    licht._amBoden(canvas, boden, farbe, an * atem);
    if (identical(licht, _legendaer)) {
      _strahlenkranz(canvas, boden, farbe, an * atem, zeit);
    }
    if (licht.strahlHoehe > 0) licht._strahl(canvas, boden, farbe, an, atem);
    licht._funken(canvas, boden, farbe, an, zeit, nth);
    _ring(canvas, boden, farbe, seitAufprall);
  }

  void _amBoden(Canvas canvas, Offset boden, Color farbe, double kraft) {
    const kreis = Rect.fromLTRB(
      -scheinRadius,
      -scheinRadius,
      scheinRadius,
      scheinRadius,
    );
    canvas
      ..save()
      ..translate(boden.dx, boden.dy)
      ..scale(1, flach)
      ..drawCircle(
        Offset.zero,
        scheinRadius,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = RadialGradient(
            colors: <Color>[
              farbe.withValues(alpha: schein * kraft),
              farbe.withValues(alpha: schein * kraft * 0.45),
              farbe.withValues(alpha: 0),
            ],
            stops: const <double>[0, 0.45, 1],
          ).createShader(kreis),
      )
      ..restore();
  }

  /// Der Strahl: ein breiter blasser Mantel, darin ein schmaler heller
  /// Kern. Vier Lagen übereinander statt Unschärfe — die kostet am Handy.
  void _strahl(
    Canvas canvas,
    Offset boden,
    Color farbe,
    double an,
    double atem,
  ) {
    final hoehe = strahlHoehe * an;
    if (hoehe <= 0) return;
    void lage(double breite, Color ton, double deckung) {
      final rect = Rect.fromLTRB(
        boden.dx - breite / 2,
        boden.dy - hoehe,
        boden.dx + breite / 2,
        boden.dy,
      );
      canvas.drawRect(
        rect,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: <Color>[
              ton.withValues(alpha: deckung * atem),
              ton.withValues(alpha: deckung * atem * 0.7),
              ton.withValues(alpha: 0),
            ],
            stops: const <double>[0, 0.5, 1],
          ).createShader(rect),
      );
    }

    lage(strahlBreite, farbe, 0.14);
    lage(strahlBreite * 0.65, farbe, 0.2);
    lage(strahlBreite * 0.35, farbe, 0.4);
    lage(strahlBreite * 0.14, Color.lerp(farbe, Colors.white, 0.7)!, 0.85);
  }

  /// Strahlen, die sich am Boden langsam um Legendäres drehen.
  static void _strahlenkranz(
    Canvas canvas,
    Offset boden,
    Color farbe,
    double kraft,
    double zeit,
  ) {
    const anzahl = 8;
    const laenge = 46.0;
    const kreis = Rect.fromLTRB(-laenge, -laenge, laenge, laenge);
    final pfad = Path();
    for (var i = 0; i < anzahl; i++) {
      final w = zeit * 0.5 + i * 2 * math.pi / anzahl;
      const halb = 0.13;
      pfad
        ..moveTo(0, 0)
        ..lineTo(math.cos(w - halb) * laenge, math.sin(w - halb) * laenge)
        ..lineTo(math.cos(w + halb) * laenge, math.sin(w + halb) * laenge)
        ..close();
    }
    canvas
      ..save()
      ..translate(boden.dx, boden.dy)
      ..scale(1, flach)
      ..drawPath(
        pfad,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = RadialGradient(
            colors: <Color>[
              farbe.withValues(alpha: 0.6 * kraft),
              farbe.withValues(alpha: 0),
            ],
          ).createShader(kreis),
      )
      ..restore();
  }

  /// Funken, die aufsteigen und verglühen — quadratisch, auf dem Raster
  /// von zwei Punkten wie die Flammen der Fackeln.
  void _funken(
    Canvas canvas,
    Offset boden,
    Color farbe,
    double an,
    double zeit,
    int nth,
  ) {
    for (var i = 0; i < funken; i++) {
      final phase = _streu(nth * 31 + i);
      final t = (zeit * (0.4 + 0.3 * _streu(i * 7 + nth)) + phase) % 1.0;
      final x = (_streu(i * 13 + nth * 5) - 0.5) * 34;
      final wippen = math.sin((t + phase) * 2 * math.pi) * 3;
      final hell = math.sin(t * math.pi) * an;
      canvas.drawRect(
        Rect.fromCenter(
          center: boden.translate(x + wippen, -4 - t * 42),
          width: 2,
          height: 2,
        ),
        Paint()
          ..color = Color.lerp(
            farbe,
            Colors.white,
            0.35,
          )!.withValues(alpha: hell),
      );
    }
  }

  static void _ring(Canvas canvas, Offset boden, Color farbe, double seit) {
    final t = seit / ringDauer;
    if (t >= 1) return;
    final aus = 1 - (1 - t) * (1 - t);
    canvas.drawOval(
      Rect.fromCenter(
        center: boden,
        width: 20 + 56 * aus,
        height: (20 + 56 * aus) * flach,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * (1 - t) + 0.5
        ..color = farbe.withValues(alpha: 0.8 * (1 - t)),
    );
  }

  /// Ein fester Wert zwischen 0 und 1 je Nummer — gestreut, ohne Würfel.
  static double _streu(int n) {
    final s = math.sin(n * 12.9898 + 4.1) * 43758.5453;
    return s - s.floorToDouble();
  }
}
