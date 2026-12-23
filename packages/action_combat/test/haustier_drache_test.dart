import 'package:action_combat/action_combat.dart';
import 'package:test/test.dart';

/// Der Drache als Haustier (23.12.2026): läuft mit, speit von selbst,
/// hat eigenes Leben, steht nach einer Weile wieder auf.
void main() {
  const stark = ActionStats(attack: 10, maxHp: 99999, defense: 0, energy: 8);

  ActionWorld welt(List<String> zeilen, {PitPet? pet = PitPet.drache}) =>
      ActionWorld(
        level: Level.parse('Drache', zeilen),
        heroStats: stark,
        pet: pet,
      );

  void laufe(ActionWorld w, double sekunden, [Vec2 lauf = Vec2.zero]) {
    final n = (sekunden / ActionBalance.stepSeconds).round();
    for (var i = 0; i < n; i++) {
      w.step(lauf);
    }
  }

  test('ohne Haustier gibt es keinen Drachen', () {
    final w = welt(const <String>['#####', '#@.B#', '#####'], pet: null);
    expect(w.pet, isNull);
  });

  test('er läuft dem Helden nach', () {
    final w = welt(const <String>[
      '####################',
      '#@.................#',
      '#.................B#',
      '####################',
    ]);
    laufe(w, 2, const Vec2(1, 0));
    final abstand = w.pet!.position.distanceTo(w.views.first.position);
    expect(abstand, lessThan(ActionBalance.tileSize * 2));
  });

  test('er speit von selbst, und das Feuer trifft', () {
    // Der Gegner steht nah links vom Drachen, der Held hält still.
    final w = welt(const <String>[
      '##########',
      '#e.@.....#',
      '#.......B#',
      '##########',
    ]);
    final gegner = w.views.firstWhere((v) => v.kind == EnemyKind.fussvolk);
    laufe(w, 0.1);
    expect(w.pet!.phase, PetPhase.speit);
    expect(w.pet!.facingLeft, isTrue);
    var gespien = false;
    var getroffen = false;
    for (var i = 0; i < 2.0 / ActionBalance.stepSeconds; i++) {
      w.step(Vec2.zero);
      for (final e in w.drainEvents()) {
        if (e is DragonBreathed && e.byPet) gespien = true;
        if (e is HitLanded && e.targetId == gegner.id) getroffen = true;
      }
    }
    expect(gespien, isTrue);
    expect(getroffen, isTrue);
  });

  test('der Angriff dauert so lang wie sein Bild, dann ruht er', () {
    final w = welt(const <String>[
      '##########',
      '#e.@.....#',
      '#.......B#',
      '##########',
    ]);
    laufe(w, 0.1);
    expect(w.pet!.phase, PetPhase.speit);
    laufe(w, ActionBalance.petAttackSeconds);
    expect(w.pet!.phase, isNot(PetPhase.speit));
  });

  test('wer näher am Drachen steht, schlägt ihn — er fällt und steht auf', () {
    // Der Held schaut nach rechts, der Drache bleibt links hinter ihm —
    // dort, wo der Gegner herankommt.
    final w = ActionWorld(
      level: Level.parse('Drache', const <String>[
        '##############',
        '#e...@.......#',
        '#...........B#',
        '##############',
      ]),
      heroStats:
          const ActionStats(attack: 0, maxHp: 400, defense: 0, energy: 8),
      pet: PitPet.drache,
    );
    var verletzt = false;
    var gefallen = false;
    for (var i = 0; i < 120 / ActionBalance.stepSeconds && !gefallen; i++) {
      w.step(Vec2.zero);
      if (w.drainEvents().any((e) => e is PetHurt)) verletzt = true;
      if (w.pet!.phase == PetPhase.liegt) gefallen = true;
    }
    expect(verletzt, isTrue);
    expect(gefallen, isTrue);
    laufe(w, ActionBalance.petReviveSeconds + 0.1);
    expect(w.pet!.phase, isNot(PetPhase.liegt));
    expect(w.pet!.hpRatio, closeTo(0.5, 0.2));
  });

  test('er fliegt zu Gegnern weiter weg und speit dort', () {
    // Ein blinder Grimlock bleibt stehen, fünf Felder weit — ausser
    // Reichweite des Feuers.
    final w = welt(const <String>[
      '##############',
      '#.......@....#',
      '#..g........B#',
      '##############',
    ]);
    var gespien = false;
    var weitVomHelden = 0.0;
    for (var i = 0; i < 3 / ActionBalance.stepSeconds && !gespien; i++) {
      w.step(Vec2.zero);
      if (w.drainEvents().any((e) => e is DragonBreathed && e.byPet)) {
        gespien = true;
        final held = w.views.firstWhere((v) => v.faction == Faction.held);
        final gegner = w.views.firstWhere((v) => v.kind == EnemyKind.grimlock);
        weitVomHelden = held.position.distanceTo(gegner.position);
      }
    }
    expect(gespien, isTrue);
    // Ohne Hinfliegen hätte er so weit vom Helden nicht getroffen.
    expect(weitVomHelden, greaterThan(ActionBalance.petBreathRange));
  });
}
