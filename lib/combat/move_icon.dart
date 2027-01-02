import '../ui/pixel_art.dart';

/// Welches Bild zu einem Zug gehört — und wie groß seine Kachel wird.
///
/// **Reine Darstellung.** Was ein Zug tut, steht in `package:combat`; hier
/// steht nur, wie er aussieht — dieselbe Trennung wie bei
/// `MoveAnimation` und `moveHelpFor`.
///
/// **Jeder Zug hat eins** — alle neunzehn Fähigkeiten und alle acht
/// Waffenzüge. Seit dem 21.09. stammen sie aus dem Raven-Fantasy-Paket
/// (64 × 64, Frederiks Download); welche Nummer dahintersteht, hält
/// `assets/RAVEN.md` fest.
///
/// **Ein Bild kommt in zwei Schritten dazu:**
///
/// 1. Datei nach `assets/Faehigkeiten/` legen, auf 64 × 64 gezeichnet und
///    als [PixelArt.assetSize] Pixel abgelegt.
/// 2. Eine Zeile in [_dateien] ergänzen.
///
/// `test/move_icon_test.dart` prüft danach von selbst mit, dass die Id in
/// `package:combat` existiert und die Datei wirklich geladen werden kann.
///
/// **Hier steht ein Pfad und kein Dateiname**, wie bei `GearIcons`. Bis
/// zum 10.09. musste die Datei heißen wie die Move-Id — aber gezeichnet
/// wird „Funkenstoß", nicht `funkenstoss`, und die ersten vier Zeichnungen
/// kamen als „Untitled" an. Die Zuordnung steht deshalb in dieser Tabelle
/// und nicht im Dateinamen.
abstract final class MoveIcons {
  /// Move-Id → Pfad der Zeichnung.
  static const Map<String, String> _dateien = <String, String>{
    // Common
    'funkenstoss': 'assets/Faehigkeiten/Funkenstoss.webp',
    'steinhaut': 'assets/Faehigkeiten/Steinhaut.webp',
    'wurzelgriff': 'assets/Faehigkeiten/Wurzelgriff.webp',
    'aurastrom': 'assets/Faehigkeiten/Aurastrom.webp',

    // Uncommon
    'bluetentau': 'assets/Faehigkeiten/Bluetentau.webp',
    'klingenwirbel': 'assets/Faehigkeiten/Klingenwirbel.webp',
    'frostnebel': 'assets/Faehigkeiten/Frostnebel.webp',
    'prisma_barriere': 'assets/Faehigkeiten/PrismaBarriere.webp',

    // Rare bis Legendär
    'donnerkeil': 'assets/Faehigkeiten/Donnerkeil.webp',
    'sandsturm': 'assets/Faehigkeiten/Sandsturm.webp',
    'seelenraub': 'assets/Faehigkeiten/Seelenraub.webp',
    'giftmoor': 'assets/Faehigkeiten/Giftmoor.webp',
    'zeitdehnung': 'assets/Faehigkeiten/Zeitdehnung.webp',
    'vulkanbruch': 'assets/Faehigkeiten/Vulkanbruch.webp',
    'sternenfall': 'assets/Faehigkeiten/Sternenfall.webp',

    // Aus Errungenschaften (ADR-0033)
    'heavy_attack': 'assets/Faehigkeiten/Kraftschlag.webp',
    'poison_strike': 'assets/Faehigkeiten/Zehrung.webp',
    'mend': 'assets/Faehigkeiten/Sammeln.webp',
    'breath': 'assets/Faehigkeiten/Atemzug.webp',

    // Frederiks zehn und zwei Ultimates (ADR-0073)
    'glutspur': 'assets/Faehigkeiten/Feuerdash.webp',
    'fanghaken': 'assets/Faehigkeiten/Fanghaken.webp',
    'glueckstrank': 'assets/Faehigkeiten/Glueckstrank.webp',
    'wiederkehr': 'assets/Faehigkeiten/Wiederkehr.webp',
    'schnappfalle': 'assets/Faehigkeiten/Schnappfalle.webp',
    'falke': 'assets/Faehigkeiten/Falke.webp',
    'steinschlag': 'assets/Faehigkeiten/Steinschlag.webp',
    'rankenpeitsche': 'assets/Faehigkeiten/Rankenpeitsche.webp',
    'rueckenwind': 'assets/Faehigkeiten/Rueckenwind.webp',
    'eisball': 'assets/Faehigkeiten/Eisball.webp',
    'wassergrube': 'assets/Faehigkeiten/Wassergrube.webp',
    'fleischfressende_pflanze':
        'assets/Faehigkeiten/FleischfressendePflanze.webp',

    // AktivesBretts zehn und zwei Ultimates (ADR-0074) — gezeichnet von
    // `tool/faehigkeit_icons.py`, nicht aus dem Raven-Paket.
    'zinseszins': 'assets/Faehigkeiten/Zinseszins.webp',
    'schattenschritt': 'assets/Faehigkeiten/Schattenschritt.webp',
    'kampfrausch': 'assets/Faehigkeiten/Kampfrausch.webp',
    'kriegsschrei': 'assets/Faehigkeiten/Schreckstarre.webp',
    'spiegelbild': 'assets/Faehigkeiten/Spiegelbild.webp',
    'parade': 'assets/Faehigkeiten/Parade.webp',
    'ruhepuls': 'assets/Faehigkeiten/Ruhepuls.webp',
    'kettenblitz': 'assets/Faehigkeiten/Kettenblitz.webp',
    'rammbock': 'assets/Faehigkeiten/Rammbock.webp',
    'zweiter_atem': 'assets/Faehigkeiten/ZweiterAtem.webp',
    'bestform': 'assets/Faehigkeiten/Bestform.webp',
    'rueckspulen': 'assets/Faehigkeiten/Rueckspulen.webp',

    // Waffenzüge
    'basic_attack': 'assets/Faehigkeiten/Bogenschuss.webp',
    'sword_strike': 'assets/Faehigkeiten/Hieb.webp',
    'mace_bash': 'assets/Faehigkeiten/Wuchtstoss.webp',
    'dagger_double': 'assets/Faehigkeiten/Doppelstich.webp',
    'staff_gather': 'assets/Faehigkeiten/Sammelschlag.webp',
    // Die Stäbe der Skalierung (08.11.2026).
    'staff_spark': 'assets/Faehigkeiten/Funkenwurf.webp',
    'staff_star': 'assets/Faehigkeiten/Sternsplitter.webp',
    'staff_rune': 'assets/Faehigkeiten/Runenblitz.webp',
    'staff_comet': 'assets/Faehigkeiten/Kometenschauer.webp',
    'greatsword_cleave': 'assets/Faehigkeiten/Spalter.webp',
    'longbow_volley': 'assets/Faehigkeiten/Doppelschuss.webp',
    'sunblade_flare': 'assets/Faehigkeiten/Sonnenhieb.webp',
    // Seit ADR-0077, gezeichnet mit `tool/item_icons.py`.
    'spear_thrust': 'assets/Faehigkeiten/Speerstich.webp',
    'sickle_reap': 'assets/Faehigkeiten/Sichelhieb.webp',
  };

  /// Der Pfad zum Bild, oder `null` wenn es für diesen Zug keins gibt.
  static String? forMoveId(String moveId) => _dateien[moveId];

  /// Alle Move-Ids, für die es ein Bild gibt.
  static Iterable<String> get moveIds => _dateien.keys;

  /// Abstand zwischen zwei Kacheln.
  static const double gap = 10;

  /// Obergrenze für die Kantenlänge einer Kachel.
  ///
  /// **Sie bestimmt zugleich, wie viel Platz die Arena bekommt.** Die
  /// Kachel ist quadratisch, ihre Breite ist also auch ihre Höhe — und was
  /// sie nicht braucht, bleibt den beiden Kämpfern. Bei 88 passen alle
  /// vier Züge in **eine** Reihe; die zweite Reihe entfällt, und das sind
  /// rund 190 Pixel, die das Kampffeld zurückbekommt.
  static const double maxTileSide = 88;

  /// Wie breit jede von [count] Kacheln in einer [rowWidth] Pixel breiten
  /// Reihe wird.
  ///
  /// Quadratisch, damit das **ganze** Bild zu sehen ist: Die Vorlagen sind
  /// quadratisch, und eine breitere als hohe Kachel schnitte sie oben und
  /// unten an.
  ///
  /// Alle Züge stehen in einer Reihe. Passt es nicht, werden die Kacheln
  /// schmaler statt umzubrechen — eine zweite Reihe kostet mehr Höhe, als
  /// vier kleinere Kacheln an Lesbarkeit einbringen.
  static double tileSideFor(double rowWidth, int count) {
    if (count <= 0) return 0;

    final proSpalte = (rowWidth - gap * (count - 1)) / count;
    return proSpalte.clamp(40.0, maxTileSide);
  }

  /// Höhe der Namenszeile über einer Bildkachel.
  ///
  /// Sie wird auch bei Kacheln **ohne** Bild freigehalten, damit die
  /// Bildflächen einer Reihe auf gleicher Höhe liegen.
  static const double labelHeight = 17;

  /// Die Auflösung der abgelegten Bilder.
  ///
  /// **Gezeichnet wird auf 64 × 64, abgelegt wird auf 256 × 256** — also
  /// jeder Bildpunkt der Zeichnung als 4 × 4 Block. Beides zusammen ist
  /// die Vorgabe fuer das ganze Projekt (`GearIcons`).
  ///
  /// **Warum 256 und nicht mehr.** Die Kachel ist hoechstens 88 Punkte
  /// breit, auf einem Handy mit dreifacher Pixeldichte also 264 echte
  /// Pixel. Ein 256er Bild wird dorthin um 1,03 vergroessert — praktisch
  /// eins zu eins. Ein groesseres Bild muesste **verkleinert** werden,
  /// und das ist bei Pixelgrafik der schlimmere Fall: Mit
  /// `FilterQuality.none` fallen dabei einzelne Bildpunkte einfach weg.
  static const int artSize = PixelArt.artSize;
  static const int assetSize = PixelArt.assetSize;
}
