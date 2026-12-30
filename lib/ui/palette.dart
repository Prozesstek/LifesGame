import 'package:flutter/material.dart';

/// Die Farben der App an einem Ort.
///
/// Steht ein Farbwert direkt im Widget-Code, gehört er hierher.
///
/// **Zwei Farben sind gemessen und nicht gewählt:** [surface] und [text]
/// stehen so in `assets/UI/ButtonBG.png`. Der gezeichnete Knopf gibt
/// damit den Ton für die ganze App vor, statt als Fremdkörper darauf zu
/// liegen — er war der Anlass für diese Palette.
///
/// **Es gibt zwei Untergründe, und jede Bedeutung hat für beide einen
/// Wert.** Die Bildschirme legen Pergamentflächen auf dunkles Leder; die
/// Kampfarena dagegen ist selbst dunkel, weil zwei helle Figuren darauf
/// stehen. Eine Farbe für beides gibt es nicht — was auf Pergament
/// lesbar ist, verschwindet auf Leder und umgekehrt.
///
/// | Untergrund | Fläche | Schrift | Bedeutungen |
/// |---|---|---|---|
/// | Pergament | [surface] | [text], [textDim], [muted] | [accent], [enemy], [success], [gold] |
/// | Leder / Arena | [background] | [textOnDark], [textOnDarkDim] | die `…OnDark`-Werte |
abstract final class Palette {
  // Die acht Farben der Farbwelt (Frederik, 29.12.2026).
  static const Color nacht = Color(0xFF101522);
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

  /// Dunkles Leder. Es ist nur zwischen den Flächen zu sehen — und in der
  /// Kampfarena, wo es die ganze Fläche trägt.
  static const Color background = Color(0xFF101522);

  /// Eine Spur heller als [background], für abgesetzte dunkle Flächen
  /// (Kampf-HUD, Rahmen im Browser).
  static const Color backgroundRaised = Color(0xFF182033);

  // ---------------------------------------------------------------
  // Die Flächen: Pergament
  // ---------------------------------------------------------------

  /// Pergament. **Abgelesen aus `ButtonBG.png`** — jede Karte, jedes
  /// Blatt und jede Kachel steht darauf.
  static const Color surface = Color(0xFF202C40);

  /// Ein Ton tiefer: Ränder, Trennlinien, nicht gewählte Reiter.
  static const Color surfaceRaised = Color(0xFF2E3F58);

  /// Noch ein Ton tiefer: der leere Teil eines Balkens, eine Mulde.
  ///
  /// Ein Fortschrittsbalken braucht drei Werte — Fläche, Mulde, Füllung —
  /// und auf hellem Grund reichen zwei nicht mehr aus.
  static const Color surfaceSunken = Color(0xFF141B2B);

  // ---------------------------------------------------------------
  // Das Buch im Wissensbaum (23.10.2026)
  // ---------------------------------------------------------------
  //
  // **Heller als das Pergament**, damit die Seite sich als Buch von der
  // App abhebt: altes, cremefarbenes Papier in einem Ledereinband. Die
  // Schrift darauf ist dieselbe wie auf Pergament.

  /// Das Buchpapier.
  static const Color papier = Color(0xFFF3E6C6);

  /// Fasern, Flecken und Kanten im Papier, der Stapel der Seiten.
  static const Color papierFaser = Color(0xFFC9AE7E);

  /// Der Ledereinband — hell im Licht, dunkel am Rand.
  static const Color einband = Color(0xFF6B3A1C);
  static const Color einbandDunkel = Color(0xFF3B1D0B);

  // ---------------------------------------------------------------
  // Schrift auf Pergament
  // ---------------------------------------------------------------

  /// Tinte. **Abgelesen aus `ButtonBG.png`** (dort der Rand).
  static const Color text = Color(0xFFECE8DD);

  /// Nebensätze, Einheiten, Herkunftsangaben.
  static const Color textDim = Color(0xFFB3BED0);

  /// Was gerade nicht gilt: gesperrt, leer, nicht gekauft.
  static const Color muted = Color(0xFF74839B);

  // ---------------------------------------------------------------
  // Schrift auf Leder
  // ---------------------------------------------------------------

  /// Warmes Off-White. Steht direkt auf [background] — die Namen unter
  /// den Bereichskreisen, die Zahlen im Kampf.
  ///
  /// **Kein reines Weiß.** Auf einem warmen Braun wirkt reines Weiß
  /// blaustichig; die App hatte es an dreiundvierzig Stellen und sah
  /// dadurch kühler aus, als sie gemeint war.
  static const Color textOnDark = Color(0xFFECE8DD);

  /// Das Gegenstück zu [textDim] auf dunklem Grund.
  static const Color textOnDarkDim = Color(0xFFA3B0C4);

  // ---------------------------------------------------------------
  // Bedeutungen auf Pergament
  // ---------------------------------------------------------------

  /// Was offen, gewählt oder der Weg nach vorn ist. Gebranntes Leder.
  static const Color accent = Color(0xFF35B9D5);

  /// Der Gegner, ein Verlust, eine Warnung.
  static const Color enemy = Color(0xFFE8806C);

  /// Geschafft, getragen, bestanden.
  static const Color success = Color(0xFF8CC29A);

  /// Gold als Zahl. Nicht die Farbe der gezeichneten Münze — die bringt
  /// ihre eigene mit.
  static const Color gold = Color(0xFFD5B77A);

  /// Erfahrung, die eine Gewohnheit bringt: grün und kräftiger als
  /// [success]. **Nur für große, fette Zahlen** — für kleine Schrift reicht
  /// der Kontrast nicht.
  static const Color ertragXp = Color(0xFFD5B77A);

  /// Gold, das eine Gewohnheit bringt: so gelb, wie es auf Pergament geht.
  /// **Nur für große, fette Zahlen**, wie [ertragXp].
  static const Color ertragGold = Color(0xFFD5B77A);

  /// **Der gelbe Punkt des Mentors** (ADR-0095): Hier geht es hin. So
  /// hell, dass er auf Holz, Leder und Pergament auffällt; er trägt
  /// immer einen dunklen Rand.
  static const Color hinweis = Color(0xFFFFD02E);

  /// Der Schleier, wenn der Mentor auf etwas zeigt — fast schwarz, mit
  /// einem Hauch Leder.
  static const Color scheinwerfer = Color(0xFF070A12);

  // ---------------------------------------------------------------
  // Dieselben Bedeutungen auf Leder
  // ---------------------------------------------------------------

  static const Color accentOnDark = Color(0xFF35B9D5);
  static const Color enemyOnDark = Color(0xFFE8806C);
  static const Color successOnDark = Color(0xFF8CC29A);
  static const Color goldOnDark = Color(0xFFD5B77A);

  /// Mana in der Grube (ADR-0039). Ein gedecktes Blau — seit dem
  /// 26.10.2026 auch das von Geist auf Leder, weil Geist das Mana
  /// steigert (ADR-0088).
  static const Color manaOnDark = Color(0xFF7FA8D9);

  // ---------------------------------------------------------------
  // Die vier Gebiete (26.10.2026) — je eine Farbe, auf beiden Gründen
  // ---------------------------------------------------------------
  //
  // **Kein Rot, kein Grün, kein Gold**: Die heißen schon Gegner,
  // erledigt und Gold. Ein Häkchen aus Gesellschaft sähe in Grün aus wie
  // „erledigt“, eine Seite aus Körper in Rot wie ein Verlust. Geist trägt
  // das Blau des Manas, weil Geist das Mana steigert (ADR-0088).
  //
  // Wer welche trägt, steht in `lib/skills/gebiet_farbe.dart`.

  /// Körper: Glut.
  static const Color gebietKoerper = Color(0xFFE59A62);
  static const Color gebietKoerperOnDark = Color(0xFFE59A62);

  /// Geist: Blau, auf Leder dasselbe wie [manaOnDark].
  static const Color gebietGeist = Color(0xFF7FA8D9);
  static const Color gebietGeistOnDark = manaOnDark;

  /// Wissenschaft: Violett.
  static const Color gebietWissenschaft = Color(0xFFB08CD8);
  static const Color gebietWissenschaftOnDark = Color(0xFFB08CD8);

  /// Gesellschaft: Rosa, wie das Herz für Leben.
  static const Color gebietGesellschaft = Color(0xFFE093B8);
  static const Color gebietGesellschaftOnDark = Color(0xFFE093B8);

  // ---------------------------------------------------------------
  // Die Raumzeile der Tagesgrube (ADR-0072) — nur auf Pergament
  // ---------------------------------------------------------------
  //
  // Dieselben drei Farben wie 🟩🟨🟥 im geteilten Text. **Flächen, keine
  // Schrift**: [success], [gold] und [enemy] sind für Buchstaben auf
  // Pergament gemacht und deshalb dunkel — als Feld gelesen wäre das
  // Gold ein Braun, und aus „grün, gelb, rot“ würde „dunkel, dunkel,
  // dunkel“. Ein Feld trägt dazu einen dunklen Rand, damit das Gelb sich
  // vom Pergament löst.

  static const Color raumSauber = Color(0xFF5E9E36);
  static const Color raumAngekratzt = Color(0xFFE6B422);
  static const Color raumBlutig = Color(0xFFC23B2E);

  /// Der Pokal über dem gefallenen Wächter.
  static const Color raumKrone = Color(0xFFA6740A);

  // ---------------------------------------------------------------
  // Die Anschlagtafel der Tagesaufgaben (`lib/ui/anschlagtafel.dart`)
  // ---------------------------------------------------------------
  //
  // **Dunkler als der Rahmen**, damit die Blätter darauf hell stehen.
  // Schrift steht nur auf den Blättern (Pergament) und auf dem Schild
  // (Planke, mit [textOnDark]) — nie auf den Brettern selbst.

  /// Die Fugen zwischen den Brettern.
  static const Color tafelFuge = Color(0xFF0C111C);

  /// Die Bretter, nebeneinander leicht verschieden.
  static const List<Color> tafelBretter = <Color>[
    Color(0xFF172034),
    Color(0xFF151D2F),
    Color(0xFF192338),
    Color(0xFF141B2C),
  ];

  /// Die Maserung, einen Ton dunkler als das Brett.
  static const Color tafelMaserung = Color(0xFF121929);

  /// Der Lichtstreif an der linken Kante jedes Bretts.
  static const Color tafelKante = Color(0xFF1E2940);

  static const Color nagel = Color(0xFF5B6A80);
  static const Color nagelLicht = Color(0xFF93A3BA);

  /// Die Reißzwecke über einem Blatt. **Messing, nicht Rot**: Rot heißt
  /// in der App Gegner oder Verlust.
  static const Color messing = Color(0xFFA77B43);
  static const Color messingLicht = Color(0xFFD5B77A);
  static const Color messingSchatten = Color(0xFF5E4526);

  /// Der Schatten eines Blatts auf den Brettern.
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

  static const Color rahmenHolzHell = Color(0xFF6F8BA6);
  static const Color rahmenHolzDunkel = Color(0xFF2E4459);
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
  ///
  /// Auf Pergament tut das [surfaceSunken]; hier braucht es das
  /// Gegenstück, weil die Statusleisten im Kampf auf Leder stehen.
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
