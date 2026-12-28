import 'dart:math' as math;

/// Das **Itemlevel** eines Exemplars (ADR-0109): je tiefer die Etage,
/// desto höhere Werte — wie in Diablo und Path of Exile. **Alle
/// Stellschrauben dazu stehen hier.**
abstract final class ItemLevel {
  /// Das kleinste Level. Auch jedes Exemplar aus der Zeit vor dem
  /// Itemlevel hat es, und seine Werte bleiben damit, wie sie waren.
  static const int min = 1;

  /// Wie viel ein Level auf Angriffsschaden, Fähigkeitsstärke, Leben und
  /// Abwehr legt, als Anteil des Katalogwerts.
  ///
  /// Gemessen mit `dart run tool/pit_sim.dart itemlevel`: 3 % verschieben
  /// die Wand um rund zwei bis vier Etagen.
  static const double perLevel = 0.03;

  /// Wie viele Level eine Seltenheit wert ist, wenn zwei Stücke
  /// verschiedener Seltenheit verglichen werden (`Loadout.vergleiche`):
  /// zehn Level sind 30 %, etwa so viel wie der Schritt zur nächsten
  /// Seltenheit im Katalog.
  static const int levelsPerRarity = 10;

  /// Das Level eines Stücks von [stage] für einen Helden auf [heroLevel].
  ///
  /// **Nie höher als der Charakter** (Frederik, 23.12.2026): Stärker
  /// machen Gewohnheiten und Theorie, die Tiefe schöpft es nur aus.
  static int forStage(int stage, {required int heroLevel}) =>
      math.max(min, math.min(stage, heroLevel));

  /// Womit die Werte malgenommen werden — 1,0 auf Level 1.
  static double factor(int level) =>
      1 + perLevel * (math.max(min, level) - min);
}
