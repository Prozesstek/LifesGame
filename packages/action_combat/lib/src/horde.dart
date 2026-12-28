import 'dart:math' as math;

import 'balance.dart';
import 'stage.dart';

/// **Die Horde** (ADR-0107): Je tiefer die Etage, desto voller ein Raum.
///
/// Dazu kommen nur Nahkämpfer, keine Schützen: Eine Horde läuft auf den
/// Helden zu, und zwanzig Geschosse zugleich liessen sich nicht mehr
/// umlaufen. Wo sie stehen, sagt `Aufstellung`.
///
/// **Ein eigener Würfel**, wie bei Wächter und Besetzung: Die Horde
/// verschiebt weder Räume noch Arten.
abstract final class Horde {
  static const int _salt = 0x40bde;

  static math.Random diceFor(int seed) => math.Random(seed ^ _salt);

  /// Das Zeichen für Fussvolk der Horde: Die Besetzung (`PitCast`) lässt
  /// es stehen, es bleibt Fussvolk. Hordenweise Schleime zerfielen in
  /// doppelt so viele, hordenweise Grimlocks wären blind.
  static const String fussvolk = 'E';

  /// Wer in [raum] auf [stage] dazukommt, als Zeichen. Jeder Neue ist,
  /// was ein zufälliger Nahkämpfer des Raums ist: Fussvolk oder Rudel.
  static List<String> dazuFor(
    math.Random wuerfel,
    List<String> raum,
    PitStage stage,
  ) {
    final alle = raum.join().replaceAll(RegExp('[.#]'), '');
    final nah = <String>[
      for (final z in alle.split(''))
        if ('ekf'.contains(z)) z,
    ];
    final mehr = alle.length * (stage.hordeFactor - 1);
    // Der Bruchteil wird gewürfelt, sonst käme auf den ersten Etagen nie
    // jemand dazu.
    final anzahl =
        mehr.floor() + (wuerfel.nextDouble() < mehr - mehr.floor() ? 1 : 0);
    if (nah.isEmpty) return const <String>[];
    return <String>[
      for (var i = 0; i < anzahl; i++)
        switch (nah[wuerfel.nextInt(nah.length)]) {
          'e' => fussvolk,
          final rudel => rudel,
        },
    ];
  }

  /// Faktor auf das Leben eines Gegners aus einer Horde, die um
  /// [factor] grösser ist als der Raum es vorsah.
  static double hpFor(double factor) =>
      math.pow(factor, -ActionBalance.hordeHpExponent).toDouble();

  /// Dasselbe für seinen Angriff.
  static double attackFor(double factor) =>
      math.pow(factor, -ActionBalance.hordeAttackExponent).toDouble();
}
