import 'package:flutter/material.dart';

/// Die Farben der App an einem Ort.
///
/// Steht ein Farbwert direkt im Widget-Code, gehört er hierher — außer er
/// malt ein Ding (Feuer, Himmel, Haustier, Buch, Pokal).
///
/// **Acht Farben, jede mit einer Aufgabe** (Frederik, 29.12.2026,
/// ADR-0110): [nacht] ist der Grund, [schiefer] die Fläche, [petrol] das
/// Metall, [magie] heißt „gewählt“ oder „jetzt dran“, [bronze] fasst ein,
/// [edelgold] ist verdient, [mystik] episch, [natur] erledigt. Für Schrift
/// gibt es hellere Verwandte: [mystik] und [natur] selbst sind auf
/// [schiefer] zu dunkel zum Lesen.
///
/// **Beide Untergründe sind dunkel.** Die Karten liegen auf dem Grund, und
/// was auf dem einen lesbar ist, ist es auch auf dem anderen. Die Werte
/// mit und ohne `…OnDark` gibt es noch, weil die Bildschirme beide
/// benutzen; wo sie sich unterscheiden, ist nur die Helligkeit anders.
/// **Hell ist allein das Buch** ([papier]); dort gelten `BuchStil` und
/// `SeitenFarbe`, nie [text].
abstract final class Palette {
  // Die acht Farben der Farbwelt (Frederik, 29.12.2026).
  static const Color nacht = Color(0xFF101522);

  /// Das Violett der Dämmerung, in das jede Fläche unten übergeht.
  static const Color daemmerung = Color(0xFF231C3D);
  static const Color schiefer = Color(0xFF202C40);
  static const Color petrol = Color(0xFF263F52);
  static const Color magie = Color(0xFF35B9D5);
  static const Color bronze = Color(0xFFA77B43);
  static const Color edelgold = Color(0xFFD5B77A);
  static const Color mystik = Color(0xFF7951A6);
  static const Color natur = Color(0xFF6A9B76);

  // ---------------------------------------------------------------
  // Der Grund, auf dem alles liegt
  // ---------------------------------------------------------------

  /// Der Grund hinter allem — und in der Grube die ganze Fläche.
  static const Color background = nacht;

  /// Eine Spur heller als [background], für abgesetzte dunkle Flächen
  /// (Kampf-HUD, Rahmen im Browser).
  static const Color backgroundRaised = Color(0xFF182033);

  // ---------------------------------------------------------------
  // Die Flächen: Stein
  // ---------------------------------------------------------------

  /// Der Stein: jede Karte, jedes Blatt, jede Kachel.
  static const Color surface = schiefer;

  /// Ein Ton heller: Trennlinien, nicht gewählte Reiter, Erledigtes.
  static const Color surfaceRaised = Color(0xFF2E3F58);

  /// Noch ein Ton tiefer: der leere Teil eines Balkens, eine Mulde.
  static const Color surfaceSunken = Color(0xFF141B2B);

  // ---------------------------------------------------------------
  // Das Buch im Wissensbaum (23.10.2026)
  // ---------------------------------------------------------------
  //
  // **Das einzige Helle in der App**: altes, cremefarbenes Papier in einem
  // Ledereinband. Die Schrift darauf ist Tinte (`BuchStil`), nicht [text].

  /// Das Buchpapier.
  static const Color papier = Color(0xFFF3E6C6);

  /// Der Akzent im Buch, wenn eine Seite zu keinem Gebiet gehört: [petrol]
  /// mit etwas mehr Farbe.
  static const Color akzentPapier = Color(0xFF1F6474);

  /// Fasern, Flecken und Kanten im Papier, der Stapel der Seiten.
  static const Color papierFaser = Color(0xFFC9AE7E);

  /// Der Ledereinband — hell im Licht, dunkel am Rand.
  static const Color einband = Color(0xFF6B3A1C);
  static const Color einbandDunkel = Color(0xFF3B1D0B);

  // ---------------------------------------------------------------
  // Schrift auf Stein
  // ---------------------------------------------------------------

  /// Schrift. Kein reines Weiß — das flimmert auf dunklem Grund.
  static const Color text = textOnDark;

  /// Nebensätze, Einheiten, Herkunftsangaben.
  static const Color textDim = Color(0xFFB3BED0);

  /// Was gerade nicht gilt: gesperrt, leer, nicht gekauft.
  static const Color muted = Color(0xFF74839B);

  // ---------------------------------------------------------------
  // Schrift auf dem Grund
  // ---------------------------------------------------------------

  /// Warmes Off-White. Steht direkt auf [background] — die Namen unter
  /// den Bereichskreisen, die Zahlen im Kampf.
  static const Color textOnDark = Color(0xFFECE8DD);

  /// Das Gegenstück zu [textDim] auf dunklem Grund.
  static const Color textOnDarkDim = Color(0xFFA3B0C4);

  // ---------------------------------------------------------------
  // Bedeutungen auf Stein
  // ---------------------------------------------------------------

  /// Was gewählt ist oder jetzt dran. **Einmal je Gruppe.**
  static const Color accent = magie;

  /// Der Gegner, ein Verlust, eine Warnung.
  static const Color enemy = enemyOnDark;

  /// Geschafft, getragen, bestanden.
  static const Color success = successOnDark;

  /// Gold als Zahl. Nicht die Farbe der gezeichneten Münze — die bringt
  /// ihre eigene mit.
  static const Color gold = edelgold;

  /// Erfahrung, die eine Gewohnheit bringt.
  static const Color ertragXp = erfahrung;

  /// Gold, das eine Gewohnheit bringt.
  static const Color ertragGold = edelgold;

  /// **Der gelbe Punkt des Mentors** (ADR-0095): Hier geht es hin. So
  /// hell, dass er auf jeder Fläche auffällt; er trägt
  /// immer einen dunklen Rand.
  static const Color hinweis = Color(0xFFFFD02E);

  /// Der Schleier, wenn der Mentor auf etwas zeigt — fast schwarz.
  static const Color scheinwerfer = Color(0xFF070A12);

  // ---------------------------------------------------------------
  // Dieselben Bedeutungen auf dem Grund
  // ---------------------------------------------------------------

  static const Color accentOnDark = magie;
  static const Color enemyOnDark = Color(0xFFE8806C);
  static const Color successOnDark = Color(0xFF8CC29A);
  static const Color goldOnDark = edelgold;

  /// Mana in der Grube: Magie.
  static const Color manaOnDark = magie;

  /// Das Leben des Helden. **Rot erkennt jeder sofort**; was am Boden rot
  /// wird, gehört weiter dem Wächter.
  static const Color leben = Color(0xFFD94A45);

  /// Dasselbe, wenn es knapp wird.
  static const Color lebenKnapp = Color(0xFFFF8A6B);

  /// Leben, das gerade verloren ging und noch nachläuft.
  static const Color lebenVerloren = Color(0xFFF3D9D0);

  /// Erfahrung — ein helleres Gold als die Münze, weil beide oft
  /// nebeneinander stehen.
  static const Color erfahrung = Color(0xFFF6ECC9);

  // ---------------------------------------------------------------
  // Die vier Gebiete (26.10.2026) — je eine Farbe, auf beiden Gründen
  // ---------------------------------------------------------------
  //
  // **Kein Rot, kein Grün, kein Gold**: Die heißen schon Gegner,
  // erledigt und Gold. Ein Häkchen aus Gesellschaft sähe in Grün aus wie
  // „erledigt“, eine Seite aus Körper in Rot wie ein Verlust.
  //
  // Die `…Papier`-Töne stehen im Buch: dunkel auf hell.
  //
  // Wer welche trägt, steht in `lib/skills/gebiet_farbe.dart`.

  /// Körper: Glut.
  static const Color gebietKoerper = Color(0xFFE59A62);
  static const Color gebietKoerperOnDark = Color(0xFFE59A62);
  static const Color gebietKoerperPapier = Color(0xFF93360B);

  /// Geist: Blau, ruhiger als [magie].
  static const Color gebietGeist = Color(0xFF7FA8D9);
  static const Color gebietGeistOnDark = gebietGeist;
  static const Color gebietGeistPapier = Color(0xFF234F8C);

  /// Wissenschaft: Violett.
  static const Color gebietWissenschaft = Color(0xFFB08CD8);
  static const Color gebietWissenschaftOnDark = Color(0xFFB08CD8);
  static const Color gebietWissenschaftPapier = Color(0xFF5E2E94);

  /// Gesellschaft: Rosa, wie das Herz für Leben.
  static const Color gebietGesellschaft = Color(0xFFE093B8);
  static const Color gebietGesellschaftOnDark = Color(0xFFE093B8);
  static const Color gebietGesellschaftPapier = Color(0xFF8E2559);

  // Das Leder der Bücher im Regal der Theorie (ADR-0112): kräftiger als auf
  // Stein, sonst hebt sich der Einband nicht vom Holz ab.
  static const Color einbandKoerper = Color(0xFFD65422);
  static const Color einbandGeist = Color(0xFF4678BE);
  static const Color einbandWissenschaft = Color(0xFF7D4FB8);
  static const Color einbandGesellschaft = Color(0xFFC24B80);
  static const Color einbandGesperrt = Color(0xFF6E645C);

  // Flächen und leise Schrift in einem Raum aus Holz (`HolzRaum`).
  static const Color holzFlaecheHell = Color(0xFF5E3B23);
  static const Color holzFlaeche = Color(0xFF432816);
  static const Color holzTief = Color(0xFF2E1A0E);
  static const Color holzLeise = Color(0xFFD9C3A0);

  // Was im Regal sonst gemalt wird: Wurzeln, Siegel und der Druck im
  // aufgeschlagenen Buch.
  static const Color wurzelRand = Color(0xFF20120C);
  static const Color wurzelTrocken = Color(0xFF4E3726);
  static const Color siegel = Color(0xFF26623A);
  static const Color siegelRand = Color(0xFFC49C54);
  static const Color zeichenGesperrt = Color(0xFF9A9084);
  static const Color zeichenImBuch = Color(0xFF603A1E);

  // ---------------------------------------------------------------
  // Die Raumzeile der Tagesgrube (ADR-0072)
  // ---------------------------------------------------------------
  //
  // Dieselben drei Farben wie 🟩🟨🟥 im geteilten Text. **Flächen, keine
  // Schrift** — kräftiger als [success], [gold] und [enemy], damit man die
  // Reihe auf einen Blick liest.

  static const Color raumSauber = Color(0xFF5E9E36);
  static const Color raumAngekratzt = Color(0xFFE6B422);
  static const Color raumBlutig = Color(0xFFC23B2E);

  /// Der Pokal über dem gefallenen Wächter.
  static const Color raumKrone = edelgold;

  // ---------------------------------------------------------------
  // Metall und Kanten — benutzt von `Flaeche`
  // ---------------------------------------------------------------

  /// Die feine Linie um eine ruhige Fläche.
  static const Color haarlinie = Color(0xFF33455E);

  /// Der Rand einer Rinne (Balken, Eingabefeld).
  static const Color rinnenRand = Color(0xFF3C5068);

  /// Die Kante eines Knopfs.
  static const Color metallKante = Color(0xFF4F6C86);

  /// Die feine Linie im Rahmen der `LinienKarte`.
  static const Color rahmenLicht = Color(0xFF4A8A8C);

  static const Color metallHell = Color(0xFF3A5268);
  static const Color metallMitte = Color(0xFF2A3E53);
  static const Color metallDunkel = Color(0xFF1D2B3D);

  /// Der Grund hinter einem Stück Ausrüstung: fast schwarz, damit helle
  /// und dunkle Stücke gleich gut stehen.
  static const Color itemGrund = Color(0xF2121A29);

  /// Ein Blatt von unten: heller als eine Karte, es liegt darüber.
  static const Color surfaceSheet = Color(0xFF28364D);

  /// Der Schatten einer Platte.
  static const Color blattSchatten = Color(0x8C000000);

  // ---------------------------------------------------------------
  // Die Flächen der Fähigkeiten — nur auf dem dunklen Boden der Grube
  // ---------------------------------------------------------------
  //
  // Beim Zielen und wo eine Fläche liegen bleibt. **Kein Rot**: Rot ist
  // die Ankündigung des Wächters ([enemy], [enemyOnDark]), und die muss
  // man von allem unterscheiden, was der Held selbst auslöst. Die Lava
  // ist deshalb orange, nicht rot. Welche Fähigkeit welche Farbe trägt,
  // steht in `lib/action/pit_tints.dart`.

  static const Color tintFunke = Color(0xFFF2B35B);
  static const Color tintBlitz = Color(0xFFE8E27A);
  static const Color tintSeele = Color(0xFFB48CE0);
  static const Color tintKlinge = Color(0xFFD9D2C3);
  static const Color tintNatur = Color(0xFF8CC46A);
  static const Color tintEis = Color(0xFF8FD3F0);
  static const Color tintSand = Color(0xFFD9B46A);
  static const Color tintGift = Color(0xFF9BD65A);
  static const Color tintZeit = Color(0xFF9FA8F0);
  static const Color tintLava = Color(0xFFF08A3C);
  static const Color tintStern = Color(0xFFF5E9A8);
  static const Color tintSchutz = Color(0xFFE0B65B);

  /// Der Blutpakt des Vampirsets (ADR-0077) — ein Weinrot, das ins
  /// Violette geht, damit es neben dem Rot des Wächters nicht als
  /// Ankündigung gelesen wird.
  static const Color tintBlut = Color(0xFFC8508F);

  /// Die Irrlichter (ADR-0077): ein blasses Grün, heller als die Natur.
  static const Color tintIrrlicht = Color(0xFFC6F2B4);

  // ---------------------------------------------------------------
  // Die Rahmen des Level-Abzeichens, je zehn Level einer
  // ---------------------------------------------------------------
  //
  // Je ein heller und ein dunkler Ton, der Ring läuft von hell nach
  // dunkel. Welcher Rahmen zu welchem Level gehört, steht in
  // `lib/ui/level_abzeichen.dart`.

  static const Color rahmenStahlHell = Color(0xFF6F8BA6);
  static const Color rahmenStahlDunkel = Color(0xFF2E4459);
  static const Color rahmenBronzeHell = Color(0xFFD9955A);
  static const Color rahmenBronzeDunkel = Color(0xFF7A4520);
  static const Color rahmenSilberHell = Color(0xFFE4E6EA);
  static const Color rahmenSilberDunkel = Color(0xFF7D838C);
  static const Color rahmenGoldHell = Color(0xFFF5D56E);
  static const Color rahmenGoldDunkel = Color(0xFF9A6D12);
  static const Color rahmenEdelHell = Color(0xFFB9A2F0);
  static const Color rahmenEdelDunkel = Color(0xFF4E3391);

  /// Der Grund im Inneren des Abzeichens, auf dem die Zahl steht.
  static const Color abzeichenGrund = Color(0xFF182033);

  // ---------------------------------------------------------------
  // Die Arena
  // ---------------------------------------------------------------

  /// Die leere Hälfte eines Balkens auf dunklem Grund.
  static const Color trackOnDark = Color(0xFF0B101B);

  /// Eine kleine Marke auf dunklem Grund — Statuseffekte, Restrunden.
  static const Color chipOnDark = Color(0xFF2A3850);

  /// Das Zeitfenster, in dem ein Treffer *ordentlich* ist.
  static const Color timingGood = Color(0xFF6B7A3A);

  /// Das Zeitfenster, in dem er *perfekt* ist.
  ///
  /// Oliv → Grün ist eine Steigerung, die man ohne Legende liest. Vorher
  /// standen dort Blau und Grün: zwei Farben ohne Reihenfolge, und beide
  /// aus einer Palette, die es nicht mehr gibt.
  static const Color timingPerfect = Color(0xFF5FA86B);
}
