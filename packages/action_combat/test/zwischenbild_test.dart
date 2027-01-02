import 'package:action_combat/action_combat.dart';
import 'package:test/test.dart';

/// Zwischen zwei Schritten zeigt die Welt Zwischenorte — und rechnet
/// trotzdem wie vorher.
void main() {
  const schritt = ActionBalance.stepSeconds;
  final halle = Level.parse('Halle', const <String>[
    '############',
    '#..........#',
    '#.@........#',
    '#..........#',
    '#.........e#',
    '############',
  ]);

  ActionWorld welt() =>
      ActionWorld(level: halle, heroStats: ActionStats.gereift);

  test('auf halbem Weg zum nächsten Schritt steht der Held halb dort', () {
    final world = welt();
    final start = world.heroView.position;
    world.advance(schritt * 1.5, const Vec2(1, 0));
    final ziel = world.heroView.position;

    final gezeigt = world.zwischenbild(() => world.heroView.position);

    expect(ziel.x, greaterThan(start.x));
    expect(gezeigt.x, closeTo((start.x + ziel.x) / 2, 0.01));
    // Danach gilt wieder der wahre Ort.
    expect(world.heroView.position.x, ziel.x);
  });

  test('doppelt so viele Bilder ändern am Lauf nichts', () {
    final sechzig = welt();
    final hundertzwanzig = welt();
    for (var i = 0; i < 120; i++) {
      sechzig.advance(schritt, const Vec2(1, 0));
      sechzig.zwischenbild(() => sechzig.views);
      for (var j = 0; j < 2; j++) {
        hundertzwanzig.advance(schritt / 2, const Vec2(1, 0));
        hundertzwanzig.zwischenbild(() => hundertzwanzig.views);
      }
    }
    expect(
      hundertzwanzig.heroView.position.x,
      closeTo(sechzig.heroView.position.x, 2.1),
    );
  });
}
