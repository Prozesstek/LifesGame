import 'vec2.dart';

/// Welches Haustier mit in die Grube geht (23.12.2026).
///
/// Bisher nur der Drache: Er läuft dem Helden nach, hat eigenes Leben und
/// speit von selbst Feuer. Die Zahlen stehen in `ActionBalance` unter
/// „Der Drache als Haustier“.
enum PitPet { drache }

/// Was der Drache gerade tut.
enum PetPhase { ruht, laeuft, speit, liegt }

/// Das Haustier, wie der Renderer es sieht.
class PetView {
  const PetView({
    required this.position,
    required this.facingLeft,
    required this.phase,
    required this.phaseTime,
    required this.hp,
    required this.maxHp,
  });

  final double hp;
  final double maxHp;

  /// Wo es steht, in Punkten der Welt.
  final Vec2 position;

  /// Das Bild schaut nach links; sonst wird es gespiegelt.
  final bool facingLeft;
  final PetPhase phase;

  /// Wie lange die Phase schon läuft — für das Bild des Angriffs.
  final double phaseTime;

  double get hpRatio => maxHp <= 0 ? 0 : (hp / maxHp).clamp(0.0, 1.0);
}
