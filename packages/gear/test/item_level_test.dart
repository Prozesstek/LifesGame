import 'package:gear/gear.dart';
import 'package:test/test.dart';

GearCopy _stueck(String uid, String itemId, {int level = 1, double wurf = 1}) {
  final b = GearCatalog.byId(itemId)!.bonus.scaledAt(level);
  return GearCopy(
    uid: uid,
    itemId: itemId,
    level: level,
    bonus: GearBonus(
      attack: (b.attack * wurf).round(),
      maxHp: (b.maxHp * wurf).round(),
      defense: (b.defense * wurf).round(),
      maxEnergy: b.maxEnergy,
    ),
    paid: 0,
  );
}

GearItem _ruestung(GearRarity r) =>
    GearCatalog.forSlotAndRarity(GearSlot.ruestung, r).first;

void main() {
  group('Das Itemlevel', () {
    test('ist die Etage, aber nie höher als der Charakter', () {
      expect(ItemLevel.forStage(5, heroLevel: 12), 5);
      expect(ItemLevel.forStage(30, heroLevel: 12), 12);
      expect(ItemLevel.forStage(0, heroLevel: 12), 1);
    });

    test('hebt die Kampfwerte, aber weder Mana noch Abklingzeit', () {
      final ring = GearCatalog.all.firstWhere(
        (i) => i.bonus.cooldownReduction > 0 && i.bonus.maxHp > 0,
      );
      final eins = ring.bonus.scaledAt(1);
      final elf = ring.bonus.scaledAt(11);
      expect(eins, ring.bonus.scaled);
      expect(elf.maxHp, (eins.maxHp * 1.3).round());
      expect(elf.abilityPower, (eins.abilityPower * 1.3).round());
      expect(elf.maxEnergy, eins.maxEnergy);
      expect(elf.manaRegen, eins.manaRegen);
      expect(elf.cooldownReduction, eins.cooldownReduction);
    });

    test('Beute und Laden tragen es, begrenzt vom Charakter', () {
      final fund = GearLoot.cascade(stage: 20, run: 7, nth: 1, heroLevel: 14);
      expect(fund.level, 14);
      for (final a in DailyShop.offersFor(
        20355,
        highestRung: 9,
        heroLevel: 30,
      )) {
        expect(a.level, 9);
        expect(a.paid, a.item!.price, reason: 'der Preis steigt nicht mit');
      }
    });

    test('derselbe Fund ist auf höherem Level stärker, nicht anders', () {
      for (var n = 1; n <= 40; n++) {
        final flach = GearLoot.cascade(stage: 25, run: 7, nth: n);
        final hoch = GearLoot.cascade(
          stage: 25,
          run: 7,
          nth: n,
          heroLevel: 25,
        );
        expect(hoch.itemId, flach.itemId);
        expect(hoch.bonus.total, greaterThanOrEqualTo(flach.bonus.total));
        expect(hoch.quality, inInclusiveRange(0.8, 1.25));
      }
    });
  });

  group('Der Spielstand', () {
    test('behält das Level, auch durch das Inventar', () {
      final id = _ruestung(GearRarity.common).id;
      final l = const Loadout.empty().addFree(_stueck('beute-1', id, level: 9));
      expect(l.copyByUid('beute-1')!.level, 9);
      final geladen = Loadout.fromJson(l.toJson());
      expect(geladen.copyByUid('beute-1')!.level, 9);
      expect(
        geladen.copyByUid('beute-1')!.bonus,
        l.copyByUid('beute-1')!.bonus,
      );
    });

    test('ein altes Stück ohne Level hat Level 1', () {
      final alt = _stueck('x', _ruestung(GearRarity.common).id).toJson();
      expect(alt.containsKey('l'), isFalse);
      expect(GearCopy.fromJson(alt)!.level, 1);
      expect(GearCopy.fromJson(<String, Object?>{...alt, 'l': -4})!.level, 1);
    });
  });

  group('Der Vergleich', () {
    Loadout traegt(GearCopy c) => const Loadout.empty().addFree(c).equip(c.uid);

    final gewoehnlich = _ruestung(GearRarity.common).id;
    final ungewoehnlich = _ruestung(GearRarity.uncommon).id;

    test('auf gleichem Level zählt die Seltenheit', () {
      final l = traegt(_stueck('a', gewoehnlich, level: 12));
      expect(
        l.vergleiche(_stueck('b', ungewoehnlich, level: 12)),
        GearVergleich.besser,
      );
    });

    test('mehr als zehn Level schlagen eine Seltenheit', () {
      final l = traegt(_stueck('a', ungewoehnlich, level: 3));
      expect(
        l.vergleiche(_stueck('b', gewoehnlich, level: 13)),
        GearVergleich.schlechter,
      );
      expect(
        l.vergleiche(_stueck('c', gewoehnlich, level: 14)),
        GearVergleich.besser,
      );
    });

    test('bei gleicher Seltenheit zählen die Werte, nicht das Level', () {
      final l = traegt(_stueck('a', gewoehnlich, level: 10, wurf: 1.15));
      expect(
        l.vergleiche(_stueck('b', gewoehnlich, level: 11, wurf: 0.85)),
        GearVergleich.schlechter,
      );
    });
  });

  group('In Form', () {
    test('findet Selteneres, ohne eine Sperre zu öffnen', () {
      for (final stufe in <int>[1, 9, 10, 19, 20, 45, 80]) {
        final ohne = GearRolls.chancesFor(stufe);
        final mit = GearRolls.chancesFor(stufe, inForm: true);
        expect(mit.values.fold<double>(0, (a, b) => a + b), closeTo(1, 1e-9));
        expect(mit.keys, ohne.keys);
        expect(
          mit[GearRarity.common]!,
          lessThan(ohne[GearRarity.common]!),
          reason: 'Etage $stufe',
        );
      }
    });

    test('die Anzeige sagt, was gewürfelt wird', () {
      for (final boss in <bool>[false, true]) {
        const laeufe = 6000;
        final zahl = <GearRarity, int>{};
        for (var run = 0; run < laeufe; run++) {
          final r = GearLoot.cascade(
            stage: 12,
            run: run,
            nth: 1,
            boss: boss,
            inForm: true,
          ).item!.rarity;
          zahl[r] = (zahl[r] ?? 0) + 1;
        }
        final soll = GearRolls.chancesFor(12, boss: boss, inForm: true);
        for (final e in soll.entries) {
          expect((zahl[e.key] ?? 0) / laeufe, closeTo(e.value, 0.025));
        }
      }
    });
  });

  test('auch unter Etage 20 wird es seltener', () {
    double legendaer(int s) =>
        GearRolls.chancesFor(s)[GearRarity.legendary] ?? 0;
    expect(legendaer(30), greaterThan(legendaer(20)));
    expect(legendaer(40), greaterThan(legendaer(30)));
    expect(legendaer(60), greaterThan(legendaer(40)));
  });

  group('Das Stück des Tagesdungeons', () {
    test('je Tag eins, wiederholbar, auf der eigenen Tiefe', () {
      final a = GearLoot.daily(dayIndex: 20355, highestRung: 9, heroLevel: 20);
      final b = GearLoot.daily(dayIndex: 20355, highestRung: 9, heroLevel: 20);
      expect(a.uid, b.uid);
      expect(a.itemId, b.itemId);
      expect(a.level, 9);
      expect(
        GearLoot.daily(dayIndex: 20356, highestRung: 9, heroLevel: 20).uid,
        isNot(a.uid),
      );
      final l = const Loadout.empty().addFree(a);
      expect(l.addFree(b).ownedCopies, hasLength(1));
    });

    test('vor der ersten Etage gibt es keins über Selten', () {
      for (var t = 0; t < 300; t++) {
        final c = GearLoot.daily(
          dayIndex: t,
          highestRung: 0,
          heroLevel: 1,
          inForm: true,
        );
        expect(c.item!.rarity.index, lessThanOrEqualTo(GearRarity.rare.index));
      }
    });
  });
}
