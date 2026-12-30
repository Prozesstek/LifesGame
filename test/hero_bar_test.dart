import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/action/action_game.dart';
import 'package:lifes_game/ui/palette.dart';

/// Der Balken über dem Helden in der Grube. Gezeichnet wird in Flame und
/// damit ungeprüft; die Regel für die Farbe steht als Funktion da.
void main() {
  test('Leben ist rot (ADR-0110)', () {
    expect(ActionGame.heroBarColor(1), Palette.leben);
    expect(ActionGame.heroBarColor(0.34), Palette.leben);
  });

  test('ab einem Drittel heller — und nie die Farbe des Wächters', () {
    expect(ActionGame.heroBarColor(ActionGame.lowHpShare), Palette.lebenKnapp);
    expect(ActionGame.heroBarColor(0.05), Palette.lebenKnapp);
    for (final anteil in <double>[1, 0.05]) {
      expect(ActionGame.heroBarColor(anteil), isNot(Palette.enemyOnDark));
    }
  });
}
