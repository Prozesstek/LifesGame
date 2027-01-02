import 'dart:math' as math;

/// Die acht Bodenplatten der Grube (Frederik, 29.12.2026), geschnitten mit
/// `tool/bodenplatten.py`.
enum Bodenplatte {
  glatt('Platte_Glatt.webp'),
  risse('Platte_Risse.webp'),
  moos('Platte_Moos.webp', rand: 'Platte_Moos_Rand.webp'),
  rune('Platte_Rune.webp'),
  pfuetze('Platte_Pfuetze.webp'),
  gras('Platte_Gras.webp', rand: 'Platte_Gras_Rand.webp'),
  geroell('Platte_Geroell.webp'),
  gitter('Platte_Gitter.webp');

  const Bodenplatte(this.datei, {this.rand});

  final String datei;

  /// Was über die Nachbarn hinauswächst, damit die Kante nicht gerade ist:
  /// ringsum [Bodenbelag.ueberhang] Bildpunkte größer. Null heißt nichts.
  final String? rand;

  static Iterable<String> get dateien => <String>[
    for (final platte in values) ...<String>[platte.datei, ?platte.rand],
  ];
}

/// Wie es an einer Stelle der Grube aussieht, Boden und Mauer zusammen.
enum Gegend { stein, bewachsen, zerfallen }

/// Welche Platte wo liegt — **nur Darstellung**, reine Rechnung.
///
/// Gestreut wird in **Gegenden** von [gegend] × [gegend] Platten: Die
/// meisten sind schlichter Stein, manche bewachsen, manche zerfallen. Lägen
/// alle acht gleich verteilt, wäre der Boden ein Flickenteppich, und Gegner
/// und Ankündigungen gingen darin unter.
abstract final class Bodenbelag {
  /// Über so viele Felder geht eine Platte.
  static const int felder = 2;

  static const int gegend = 4;

  /// Kantenlänge einer Platte in Bildpunkten.
  static const int bildKante = 110;

  /// Wie weit der Auslauf über die Platte ragt, in Bildpunkten.
  static const int ueberhang = 30;

  static const Map<Bodenplatte, int> _stein = <Bodenplatte, int>{
    Bodenplatte.glatt: 82,
    Bodenplatte.risse: 9,
    Bodenplatte.moos: 5,
    Bodenplatte.rune: 2,
    Bodenplatte.pfuetze: 1,
    Bodenplatte.gitter: 1,
  };

  static const Map<Bodenplatte, int> _bewachsen = <Bodenplatte, int>{
    Bodenplatte.glatt: 40,
    Bodenplatte.moos: 36,
    Bodenplatte.gras: 15,
    Bodenplatte.risse: 5,
    Bodenplatte.pfuetze: 4,
  };

  static const Map<Bodenplatte, int> _zerfallen = <Bodenplatte, int>{
    Bodenplatte.glatt: 45,
    Bodenplatte.risse: 33,
    Bodenplatte.geroell: 15,
    Bodenplatte.moos: 4,
    Bodenplatte.gitter: 3,
  };

  /// Die Platte an der Stelle ([x], [y]), gezählt in Platten. Aus dem Ort
  /// gewürfelt, nicht aus der Zeit: Sonst flackerte der Boden.
  static ({Bodenplatte platte, bool gespiegelt}) an(int x, int y) {
    final wurf = math.Random(x * 7919 + y * 104729 + 17);
    final gewichte = _gegendAn((x / gegend).floor(), (y / gegend).floor());
    var rest = wurf.nextInt(100);
    var platte = Bodenplatte.glatt;
    for (final MapEntry(:key, :value) in gewichte.entries) {
      if (rest < value) {
        platte = key;
        break;
      }
      rest -= value;
    }
    return (platte: platte, gespiegelt: wurf.nextBool());
  }

  static Map<Bodenplatte, int> _gegendAn(int gx, int gy) =>
      switch (_gegend(gx, gy)) {
        Gegend.stein => _stein,
        Gegend.bewachsen => _bewachsen,
        Gegend.zerfallen => _zerfallen,
      };

  static Gegend _gegend(int gx, int gy) {
    final wurf = math.Random(gx * 6151 + gy * 49157 + 5).nextInt(100);
    if (wurf < 60) return Gegend.stein;
    return wurf < 82 ? Gegend.bewachsen : Gegend.zerfallen;
  }

  /// In welcher Gegend das **Feld** ([x], [y]) liegt — für die Mauern.
  static Gegend gegendAnFeld(int x, int y) =>
      _gegend((x / (felder * gegend)).floor(), (y / (felder * gegend)).floor());
}
