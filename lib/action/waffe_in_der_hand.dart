import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:abilities/abilities.dart';
import 'package:flutter/painting.dart';

import '../gear/gear_icon.dart';

/// Wo in einem Bild der Figur die Faust ist (im Rahmen der Figur) und in
/// welchem Winkel die Klinge aus ihr zeigt — in Grad, 0 waagerecht nach
/// vorn, 45 schräg nach vorn unten wie im Stehen, positiv nach unten.
class Faust {
  const Faust(this.x, this.y, [this.winkel = 45]);

  final double x;
  final double y;
  final double winkel;
}

/// **Die Waffe in der Hand** (14.12.2026): Der Ritter steht ohne Waffe
/// da, und die Grube legt ihm das Ladenbild der getragenen Waffe in die
/// Faust. Damit sieht jede Waffe im Dungeon so aus wie im Laden, ohne
/// dass es je Waffe einen eigenen Streifen braucht.
///
/// Das Ladenbild liegt schräg (Griff unten links, Spitze oben rechts).
/// In der Hand wird es um genau 90° gedreht — die Spitze zeigt nach vorn
/// unten —, dabei geht kein Bildpunkt verloren. Ein schiefer Winkel
/// machte die Klinge zur Linie (Probe vom 14.12.).
///
/// Griff und Knauf liegen **hinter** der Figur, Parierstange und Klinge
/// **davor**: So steckt der Griff in der Faust. Die Grenze ist eine
/// Gerade quer zur Klinge ([grenze]).
abstract final class WaffeInDerHand {
  /// Wo im Ladenbild (256 × 256) der Griff in der Faust sitzt — etwas
  /// zur Parierstange hin, sonst hängt das Schwert unter der Hand.
  static const Offset griff = Offset(68, 192);

  /// Wie gross das Ladenbild im Bild der Figur ist: 256 Punkte werden
  /// 46, also 72 % der gezeichneten 64 (erst 60 %, AktivesBrett: „noch
  /// etwas größer“).
  static const double massstab = 0.18;

  /// Was hinter der Hand liegt: alles mit `x − y` unter diesem Wert —
  /// Griff und Knauf, quer zur Klinge abgeschnitten.
  static const double grenze = -96;

  /// Welche Bilder es braucht: je Waffenzug das Ladenbild seiner Waffe.
  static Map<String, String> get dateien => <String, String>{
    for (final MapEntry(key: itemId, value: zug)
        in AbilityCatalog.weaponMoves.entries)
      zug: ?GearIcons.forItemId(itemId),
  };

  /// Waffen, deren Kopf im Ladenbild nach oben weist und in der Hand
  /// deshalb nach oben zeigte: Sie werden an ihrer Längsachse gespiegelt,
  /// damit die Klinge nach unten hängt (AktivesBrett, 14.12.: die
  /// Blutsichel „zeigt nach oben und sollte eher nach unten zeigen“).
  static const Set<String> gespiegelt = <String>{'sickle_reap'};

  static final Path _hinten = Path()
    ..moveTo(0, -grenze)
    ..lineTo(0, 256)
    ..lineTo(256 + grenze, 256)
    ..close();

  static final Path _vorn = Path()
    ..moveTo(0, 0)
    ..lineTo(256, 0)
    ..lineTo(256, 256)
    ..lineTo(256 + grenze, 256)
    ..lineTo(0, -grenze)
    ..close();

  /// Zeichnet die Hälfte der Waffe, deren Griff bei [hand] liegt — in den
  /// Koordinaten, in denen gerade die Figur gezeichnet wird. [faktor] ist
  /// der Massstab der Figur.
  static void zeichne(
    Canvas canvas,
    ui.Image bild, {
    required Offset hand,
    required double faktor,
    required bool vorn,
    double winkel = 45,
    required Paint paint,
    bool spiegeln = false,
  }) {
    final seite = bild.width.toDouble();
    canvas.save();
    canvas.translate(hand.dx, hand.dy);
    canvas.scale(faktor * massstab * 256 / seite);
    // Im Ladenbild zeigt die Klinge nach rechts oben (−45°); um 90° gedreht
    // zeigt sie nach vorn unten (45°), jeder andere Winkel dreht weiter.
    canvas.rotate(math.pi / 2 + (winkel - 45) * math.pi / 180);
    canvas.translate(-griff.dx * seite / 256, -griff.dy * seite / 256);
    canvas.scale(seite / 256);
    if (spiegeln) {
      // An der Längsachse spiegeln: (x, y) wird (256 − y, 256 − x).
      canvas.transform(
        Float64List.fromList(<double>[
          0, -1, 0, 0, //
          -1, 0, 0, 0,
          0, 0, 1, 0,
          256, 256, 0, 1,
        ]),
      );
    }
    canvas.clipPath(vorn ? _vorn : _hinten);
    canvas.scale(256 / seite);
    canvas.drawImage(bild, Offset.zero, paint);
    canvas.restore();
  }
}
