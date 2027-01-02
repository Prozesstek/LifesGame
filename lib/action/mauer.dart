import 'dart:math' as math;

import 'package:action_combat/action_combat.dart';

import 'bodenplatten.dart';

/// Die Mauerstücke der Grube (Frederik, 30.12.2026), geschnitten mit
/// `tool/wandstuecke.py`.
enum Mauerstueck {
  glatt('Wand_Glatt.webp'),
  risse('Wand_Risse.webp'),
  moos('Wand_Moos.webp'),
  runen('Wand_Runen.webp'),
  nass('Wand_Nass.webp'),
  bewuchs('Wand_Bewuchs.webp'),
  schutt('Wand_Schutt.webp');

  const Mauerstueck(this.datei);

  final String datei;
}

/// Was von einem Wandfeld zu sehen ist.
enum Mauerteil {
  /// Unter der Mauer liegt Boden: Man sieht ihre Vorderseite.
  front,

  /// Man schaut von oben auf die Mauer.
  krone,
}

/// Welches Mauerstück wo steht — **nur Darstellung**, reine Rechnung.
/// Kollision und Wege fragen weiter `Level.isWallAt`.
abstract final class Mauer {
  /// Die Mauer von oben, und die Fackel daran.
  static const String krone = 'Wand_Krone.webp';
  static const String fackel = 'Wand_Fackel.webp';

  /// So hoch ist die Flamme im Bild der Fackel; darunter der Halter.
  static const double flammenHoehe = 8;

  static Iterable<String> get dateien => <String>[
    for (final stueck in Mauerstueck.values) stueck.datei,
    krone,
    fackel,
  ];

  /// Über so viele Felder geht ein Stück.
  static const int felder = 2;

  /// Maße eines Stücks in Bildpunkten: die Mauer selbst und die Luft
  /// darüber und darunter, in die Gras wächst und Schutt fällt.
  static const int bildBreite = 102;
  static const int bildHoehe = 94;
  static const int luft = 12;

  /// Die Deckschicht oben am Stück, und wo die unteren zwei Reihen
  /// beginnen — daraus wird eine Mauer, die nur ein Feld dick ist.
  static const int deckschicht = 25;
  static const int untereReihen = 60;

  /// Wie hoch eine Mauer steht, die nur ein Feld dick ist.
  static double duenneHoehe(double feld) =>
      (deckschicht + bildHoehe - untereReihen) * feld * felder / bildBreite;

  static const Map<Mauerstueck, int> _stein = <Mauerstueck, int>{
    Mauerstueck.glatt: 74,
    Mauerstueck.risse: 11,
    Mauerstueck.runen: 6,
    Mauerstueck.moos: 6,
    Mauerstueck.nass: 3,
  };

  static const Map<Mauerstueck, int> _bewachsen = <Mauerstueck, int>{
    Mauerstueck.glatt: 26,
    Mauerstueck.moos: 38,
    Mauerstueck.bewuchs: 26,
    Mauerstueck.nass: 6,
    Mauerstueck.risse: 4,
  };

  static const Map<Mauerstueck, int> _zerfallen = <Mauerstueck, int>{
    Mauerstueck.glatt: 36,
    Mauerstueck.risse: 32,
    Mauerstueck.schutt: 20,
    Mauerstueck.nass: 12,
  };

  /// Null, wo keine feste Wand steht. Ein gerufener Fels zählt nicht: Er
  /// ist ein Brocken auf dem Boden, keine Mauer.
  static Mauerteil? teilAn(Level level, int x, int y) {
    if (level.tileAt(x, y) != Tile.wand) return null;
    return level.tileAt(x, y + 1) == Tile.wand
        ? Mauerteil.krone
        : Mauerteil.front;
  }

  /// Ob hinter der Vorderseite noch Mauer liegt. Dann ist Platz für alle
  /// Reihen, sonst ragte sie über den Boden dahinter.
  static bool istDick(Level level, int x, int y) =>
      level.tileAt(x, y - 1) == Tile.wand;

  static String dateiAn(int x, int y) => stueckAn(x, y).datei;

  /// Das Stück am Feld ([x], [y]). **Wer auf bewachsenem Boden steht, steht
  /// an bewachsener Mauer**: Es gilt dieselbe Gegend wie für die Platten.
  static Mauerstueck stueckAn(int x, int y) {
    final gewichte = switch (Bodenbelag.gegendAnFeld(x, y + 1)) {
      Gegend.stein => _stein,
      Gegend.bewachsen => _bewachsen,
      Gegend.zerfallen => _zerfallen,
    };
    final paar = (x / felder).floor();
    var rest = math.Random(paar * 9973 + y * 83492791 + 29).nextInt(100);
    for (final MapEntry(:key, :value) in gewichte.entries) {
      if (rest < value) return key;
      rest -= value;
    }
    return Mauerstueck.glatt;
  }
}
