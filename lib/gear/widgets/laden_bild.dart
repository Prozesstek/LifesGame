import 'dart:ui';

/// **Wo im Ladenbild was liegt** (AktivesBrett, 21.11.2026) — eine
/// Stelle für Bild, Tafel und Fächer.
///
/// Das Bild (`assets/UI/Laden.jpg`, 432 × 312) beginnt ganz oben am
/// Bildschirm: zuerst die Dachbalken, in denen das Schild „Laden“ hängt,
/// darunter links die Tafel, rechts der Händler, unten die Kante seines
/// Tresens. Die Tafel ist leer gemalt; was darauf steht, legt die App
/// darüber. Wer das Bild austauscht, misst hier neu.
///
/// **Die Fächer sind nicht im Bild** (AktivesBrett, 21.11.2026: „die Items
/// sind nicht symmetrisch“): Im gemalten Tresen war die rechte Spalte
/// schmaler. Die App legt sechs gleich große Fächer darunter, jedes im
/// Rahmen der App (`LadenFach`, 22.11.2026).
abstract final class LadenBild {
  static const String pfad = 'assets/UI/Laden.jpg';

  static const double breite = 432;
  static const double hoehe = 608;

  /// Wo der Inhalt der Tafel steht — ihr dunkles Inneres, oben so weit
  /// frei, dass das Schild „Laden“ nichts verdeckt.
  static const Rect tafel = Rect.fromLTRB(22, 106, 232, 366);

  /// Ab hier ist das Bild Tresen: das dunkle Innere unter der Platte.
  static const double tresenOben = 417;

  /// Die Pfosten links und rechts am Tresen.
  static const String pfostenLinks = 'assets/UI/Laden_Pfosten_links.png';
  static const String pfostenRechts = 'assets/UI/Laden_Pfosten_rechts.png';
  static const double pfostenBreite = 12;

  /// Das dunkle Innere des Tresens, zwischen den Fächern — aus dem Bild,
  /// durch [nacht] gesehen.
  static const Color tresen = Color(0xFF2B191A);

  /// **Der Laden bei Nacht** (`docs/vorlagen/designphilosophie.md`): Das
  /// Bild ist warm gemalt und fiel neben den blauen Orten aus der Welt.
  /// Der Filter nimmt Rot heraus und gibt Blau dazu; die Lampen bleiben
  /// das Wärmste darin. Die Datei selbst ist unverändert.
  static const ColorFilter nacht = ColorFilter.matrix(<double>[
    0.80, 0.08, 0.02, 0, 0, //
    0.06, 0.74, 0.06, 0, 0, //
    0.08, 0.12, 0.85, 0, 6, //
    0, 0, 0, 1, 0, //
  ]);
}
