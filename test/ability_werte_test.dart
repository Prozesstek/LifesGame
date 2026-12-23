import 'package:action_combat/action_combat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/action/pit_text.dart';
import 'package:lifes_game/character/widgets/ability_werte.dart';

/// Das Blatt einer Fähigkeit (Frederik, 23.12.2026).
void main() {
  const werte = (angriff: 100, faehigkeit: 200);
  final alle = <PitAbility>[...PitAbilities.all, ...PitAbilities.ultimates];

  test('jede Zeile hat ihr eigenes Zeichen', () {
    for (final a in alle) {
      for (final s in pitAbilityStats(a, werte: werte)) {
        if (s.label == 'Art') continue;
        expect(
          WerteZeichen.kennt(s.label),
          isTrue,
          reason: '${a.name}: ${s.label}',
        );
      }
    }
  });

  test('Schaden ist überall eine nackte Zahl', () {
    for (final a in alle) {
      for (final s in pitAbilityStats(a, werte: werte)) {
        expect(s.label, isNot(anyOf('Zielen', 'Schleudert')));
        if (s.label == 'Schaden') {
          expect(int.tryParse(s.value), isNotNull, reason: a.name);
        }
      }
    }
  });
}
