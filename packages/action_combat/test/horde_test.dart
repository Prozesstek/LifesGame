import 'package:action_combat/action_combat.dart';
import 'package:test/test.dart';

Level _bau(int stufe, int seed, {bool horde = true}) =>
    LevelBuilder.build(stage: PitStage(stufe), seed: seed, horde: horde);

/// Gegner je Raum vor dem Wächter, im Schnitt.
double _jeRaum(int stufe) {
  var summe = 0;
  for (var seed = 0; seed < 40; seed++) {
    summe += _bau(stufe, seed).trashCount;
  }
  return summe / 40 / PitStage(stufe).roomCount;
}

void main() {
  group('Die Horde (ADR-0107)', () {
    test('ein Raum wird mit jeder Zehnerstufe voller, bis zur Grenze', () {
      final werte = <double>[
        for (final n in <int>[1, 10, 20, 30]) _jeRaum(n),
      ];

      for (var i = 1; i < werte.length; i++) {
        expect(werte[i], greaterThan(werte[i - 1] + 1), reason: '$werte');
      }
      expect(PitStage(1).hordeFactor, 1);
      expect(PitStage(100).hordeFactor, ActionBalance.hordeMax);
    });

    test('auf Stufe 1 und ohne Horde steht jeder Raum wie im Katalog', () {
      expect(_bau(1, 7).trashCount, _bau(1, 7, horde: false).trashCount);
      expect(_bau(30, 7, horde: false).hordeFactor, 1);
    });

    test('sie stellt nur Fussvolk und Rudel dazu', () {
      const horde = <EnemyKind>{
        EnemyKind.fussvolk,
        EnemyKind.flink,
        EnemyKind.flatterer,
      };
      for (var seed = 0; seed < 30; seed++) {
        int andere(Level level) =>
            level.spawns.where((s) => !horde.contains(s.kind)).length;

        // Die Besetzung würfelt das Fussvolk um; was die Horde bringt,
        // ist nie dabei. Deshalb die klassische Besetzung.
        Level bau({required bool mitHorde}) => LevelBuilder.build(
              stage: PitStage(30),
              seed: seed,
              cast: PitCast.classic,
              horde: mitHorde,
            );
        final ohne = bau(mitHorde: false);
        final mit = bau(mitHorde: true);
        expect(andere(mit), andere(ohne), reason: 'Startwert $seed');
        expect(mit.trashCount, greaterThan(ohne.trashCount));
      }
    });

    test('jede volle Grube trägt, und jeder ist erreichbar', () {
      for (final stufe in <int>[5, 20, 37, 100]) {
        for (var seed = 0; seed < 25; seed++) {
          expect(_bau(stufe, seed).problems, isEmpty, reason: '$stufe/$seed');
        }
      }
    });

    test('der Einzelne fällt schneller und schlägt schwächer', () {
      // Dieselbe Halle, derselbe Gegner — nur die Horde ist doppelt so
      // gross. Gemessen wird, was im Kampf ankommt.
      ({int schlag, int schritte}) kampf(double hordeFactor) {
        final welt = ActionWorld(
          level: Level.parse(
            'Halle',
            const <String>['#####', '#@e.#', '#####'],
            hordeFactor: hordeFactor,
          ),
          heroStats: const ActionStats(
            attack: 80,
            maxHp: 100000,
            defense: 0,
            energy: 20,
          ),
          stage: PitStage(30),
          seed: 1,
        );
        var schlag = 0;
        var schritte = 0;
        while (!welt.isOver && schritte < 60 * 120) {
          welt.step(Vec2.zero);
          schritte++;
          for (final t in welt.drainEvents().whereType<HitLanded>()) {
            if (t.targetFaction == Faction.held && schlag == 0) {
              schlag = t.amount;
            }
          }
        }
        expect(welt.isWon, isTrue);
        return (schlag: schlag, schritte: schritte);
      }

      final allein = kampf(1);
      final horde = kampf(2);

      expect(horde.schritte, lessThan(allein.schritte));
      expect(horde.schlag, lessThan(allein.schlag));
      expect(horde.schlag, greaterThan(0));
    });

    test('ein Lauf bringt etwa so viele Funde wie ohne sie', () {
      double funde({required bool horde}) {
        var summe = 0;
        for (var seed = 0; seed < 40; seed++) {
          final welt = ActionWorld(
            level: _bau(20, seed, horde: horde),
            heroStats: const ActionStats(
              attack: 100000,
              maxHp: 1000000,
              defense: 0,
              energy: 20,
            ),
            stage: PitStage(20),
            dropsItems: true,
            seed: seed,
          );
          PitBot.play(welt);
          summe += welt.itemsDropped;
        }
        return summe / 40;
      }

      expect(funde(horde: true), closeTo(funde(horde: false), 1.5));
    });

    test('die Tagesgrube bleibt ohne Horde', () {
      for (var tag = 21000; tag < 21007; tag++) {
        expect(DailyPit.worldFor(tag, inForm: false).level.hordeFactor, 1);
      }
    });
  });
}
