/// **Wie lange etwas dauert — vier Werte** (ADR-0110).
///
/// Neue Bewegungen nehmen einen davon. Was eine eigene Choreografie hat
/// (Truhe, Flamme, Umblättern), behält seine Zeiten.
abstract final class Dauer {
  /// Knopf, Auswahl.
  static const Duration antwort = Duration(milliseconds: 120);

  /// Blatt, Karte, Farbwechsel.
  static const Duration uebergang = Duration(milliseconds: 240);

  /// Aufstieg, Fund.
  static const Duration moment = Duration(milliseconds: 900);

  /// Sieg, neue Fähigkeit.
  static const Duration feier = Duration(milliseconds: 1800);
}
