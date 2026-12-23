import 'package:action_combat/action_combat.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gear/gear.dart';
import 'package:lifes_game/action/pit_beute.dart';
import 'package:lifes_game/gear/copy_text.dart';
import 'package:lifes_game/gear/equipment_screen.dart';
import 'package:lifes_game/gear/gear_controller.dart';
import 'package:lifes_game/home/erster_start.dart';
import 'package:lifes_game/home/erster_start_provider.dart';
import 'package:lifes_game/progression/level_provider.dart';
import 'package:lifes_game/save/save_data.dart';
import 'package:lifes_game/save/save_providers.dart';
import 'package:progression/progression.dart';

import 'test_view.dart';

/// Das Itemlevel in der App (ADR-0109).
void main() {
  final etage8 = SaveData(ladder: LadderProgress(highestDefeated: 8));

  ProviderContainer mitLevel(int level) {
    final c = ProviderContainer(
      overrides: [
        savedGameProvider.overrideWithValue(etage8),
        ersterStartProvider.overrideWithValue(ErsterStart.allesOffen),
        effectiveXpProvider.overrideWithValue(LevelCurve.totalXpFor(level)),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('der Laden steigt mit Etage und Charakter, der Preis nicht', () {
    final flach = mitLevel(3).read(dailyOffersProvider);
    final hoch = mitLevel(20).read(dailyOffersProvider);
    for (var i = 0; i < hoch.length; i++) {
      expect(flach[i].level, 3, reason: 'der Charakter begrenzt');
      expect(hoch[i].level, 8, reason: 'die Etage begrenzt');
      expect(hoch[i].itemId, flach[i].itemId);
      expect(hoch[i].paid, flach[i].paid);
    }
  });

  test('ein Fund der Grube trägt Level und Form des Laufs', () {
    const fund = ItemDropped(id: 1, nth: 2, at: Vec2(0, 0), boss: false);
    final copy = PitBeute(
      stage: 12,
      run: 5,
      heroLevel: 7,
      inForm: true,
    ).fallen(fund);
    expect(copy.level, 7);
    expect(
      copy.itemId,
      GearLoot.cascade(
        stage: 12,
        run: 5,
        nth: 2,
        heroLevel: 7,
        inForm: true,
      ).itemId,
    );
    expect(CopyText.qualitaet(copy), startsWith('Level 7 · Qualität '));
  });

  testWidgets('die Kachel im Rucksack zeigt das Level', (tester) async {
    usePhoneView(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExemplarKachel(
            copy: GearLoot.cascade(stage: 30, run: 1, nth: 1, heroLevel: 23),
            vergleich: GearVergleich.besser,
            gesperrt: false,
            groesse: const Size(90, 108),
            onTap: () {},
          ),
        ),
      ),
    );
    expect(find.text('23'), findsOneWidget);
  });
}
