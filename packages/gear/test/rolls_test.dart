import 'package:gear/gear.dart';
import 'package:test/test.dart';

/// Würfel, Tagesladen, Beute und Schlüssel (ADR-0048).
void main() {
  group('Die Tabelle', () {
    test('die Chancen der Anzeige summieren sich zu eins', () {
      for (var stufe = 0; stufe <= 30; stufe++) {
        for (final boss in <bool>[false, true]) {
          final summe = GearRolls.chancesFor(
            stufe,
            boss: boss,
          ).values.fold<double>(0, (a, b) => a + b);
          expect(summe, closeTo(1, 1e-9), reason: 'Stufe ');
        }
      }
    });

    test('der Boss wirft eine Stufe seltener, soweit es sie gibt', () {
      final gegner = GearRolls.chancesFor(1);
      final boss = GearRolls.chancesFor(1, boss: true);
      expect(gegner[GearRarity.common], closeTo(0.7, 1e-9));
      expect(boss.containsKey(GearRarity.common), isFalse);
      expect(boss[GearRarity.uncommon], closeTo(0.7, 1e-9));
      // Selten ist auf Stufe 1 das Höchste: 25 + 5.
      expect(boss[GearRarity.rare], closeTo(0.3, 1e-9));
      expect(boss.containsKey(GearRarity.epic), isFalse);
    });

    test('Episch erst ab seiner Stufe, Legendär erst ab seiner', () {
      for (var stufe = 0; stufe <= 30; stufe++) {
        final w = GearRolls.weightsFor(stufe);
        for (final rarity in w.keys) {
          expect(
            GearGates.isOpen(rarity, highestRung: stufe),
            isTrue,
            reason: 'Stufe $stufe würfelt $rarity',
          );
        }
      }
      expect(GearRolls.weightsFor(9).containsKey(GearRarity.epic), isFalse);
      expect(GearRolls.weightsFor(10).containsKey(GearRarity.epic), isTrue);
      expect(
        GearRolls.weightsFor(19).containsKey(GearRarity.legendary),
        isFalse,
      );
      expect(
        GearRolls.weightsFor(20).containsKey(GearRarity.legendary),
        isTrue,
      );
    });

    test('tiefer heisst seltener', () {
      int gewoehnlich(int s) => GearRolls.weightsFor(s)[GearRarity.common]!;
      int summe(int s) =>
          GearRolls.weightsFor(s).values.fold<int>(0, (a, b) => a + b);
      final flach = gewoehnlich(1) / summe(1);
      expect(flach, greaterThan(gewoehnlich(15) / summe(15)));
      expect(
        gewoehnlich(15) / summe(15),
        greaterThan(gewoehnlich(25) / summe(25)),
      );
    });
  });

  group('Ein Wurf', () {
    test('jeder Wert liegt zwischen 85 und 115 % des Katalogwerts', () {
      for (final item in GearCatalog.all) {
        final soll = item.bonus.scaled;
        for (var seed = 1; seed < 40; seed++) {
          final wurf = GearRolls.rollBonus(item, GearDice(seed));
          for (final (ist, katalog) in <(int, int)>[
            (wurf.attack, soll.attack),
            (wurf.maxHp, soll.maxHp),
            (wurf.defense, soll.defense),
            (wurf.maxEnergy, soll.maxEnergy),
          ]) {
            if (katalog == 0) {
              expect(ist, 0, reason: item.id);
              continue;
            }
            expect(ist, greaterThanOrEqualTo((katalog * 0.85).floor()));
            expect(ist, lessThanOrEqualTo((katalog * 1.15).ceil()));
          }
        }
      }
    });

    test('die Würfe streuen wirklich', () {
      final klinge = GearCatalog.byId('gear-uebungsklinge')!;
      final angriffe = <int>{
        for (var seed = 1; seed < 60; seed++)
          GearRolls.rollBonus(klinge, GearDice(seed)).attack,
      };
      expect(angriffe.length, greaterThan(3));
    });
  });

  group('Der Tagesladen', () {
    test('neun Angebote auf gewürfelten Plätzen', () {
      final heute = DailyShop.offersFor(20355, highestRung: 0);
      expect(heute, hasLength(DailyShop.anzahl));
      expect(heute, hasLength(9));
      expect(heute.map((c) => c.uid).toSet(), hasLength(heute.length));
    });

    test('nicht mehr eins je Platz: mal doppelt, mal keins', () {
      var mitDoppeltem = 0;
      for (var tag = 20000; tag < 20100; tag++) {
        final heute = DailyShop.offersFor(tag, highestRung: 30);
        final plaetze = heute.map((c) => c.item!.slot).toSet();
        if (plaetze.length < heute.length) mitDoppeltem++;
      }
      expect(mitDoppeltem, greaterThan(50));
    });

    test('die Vampirhose liegt nie vor Etage zehn im Laden', () {
      for (var tag = 20000; tag < 20300; tag++) {
        final heute = DailyShop.offersFor(tag, highestRung: 9);
        expect(heute.map((c) => c.itemId), isNot(contains('gear-vampirhose')));
      }
    });

    test('die Extras sind fast nie ein Stück, das schon daliegt', () {
      var doppelt = 0;
      for (var tag = 20000; tag < 20200; tag++) {
        final heute = DailyShop.offersFor(tag, highestRung: 30);
        if (heute.map((c) => c.itemId).toSet().length < heute.length) {
          doppelt++;
        }
      }
      expect(doppelt, lessThan(10));
    });

    test('das Angebot des Mentors ersetzt genau eines', () {
      for (var tag = 20000; tag < 20200; tag++) {
        final heute = DailyShop.mitMentorAngebot(
          DailyShop.offersFor(tag, highestRung: 30),
          tag,
        );
        expect(heute.map((c) => c.uid).toSet(), hasLength(heute.length));
      }
    });

    test('derselbe Tag gibt denselben Laden, ein anderer einen anderen', () {
      String laden(int tag) => DailyShop.offersFor(tag, highestRung: 0)
          .map((c) => '${c.itemId}:${c.bonus.total}')
          .join(',');
      expect(laden(20355), laden(20355));
      final andere = <String>{for (var t = 20356; t < 20366; t++) laden(t)};
      expect(andere.contains(laden(20355)), isFalse);
    });

    test('der Preis ist der des Katalogs, egal wie gewürfelt', () {
      for (final angebot in DailyShop.offersFor(20355, highestRung: 30)) {
        expect(angebot.paid, angebot.item!.price);
      }
    });

    test('ohne Stufe 10 nie Episches, über viele Tage', () {
      for (var tag = 20000; tag < 20400; tag++) {
        for (final a in DailyShop.offersFor(tag, highestRung: 9)) {
          expect(a.item!.rarity.index, lessThan(GearRarity.epic.index));
        }
      }
    });

    test('tief genug, und Episches taucht auf', () {
      final seltenheiten = <GearRarity>{
        for (var tag = 20000; tag < 20100; tag++)
          for (final a in DailyShop.offersFor(tag, highestRung: 25))
            a.item!.rarity,
      };
      expect(seltenheiten, contains(GearRarity.epic));
      expect(seltenheiten, contains(GearRarity.legendary));
    });

    test('die Uid nennt Tag und Nummer', () {
      final erstes = DailyShop.offersFor(20355, highestRung: 0).first;
      expect(erstes.uid, 'laden-20355-0');
    });
  });

  group('Die Beute', () {
    test('wiederholbar und eindeutig', () {
      final a = GearLoot.drop(stage: 5, dayIndex: 20355, nth: 1);
      final b = GearLoot.drop(stage: 5, dayIndex: 20355, nth: 1);
      final c = GearLoot.drop(stage: 5, dayIndex: 20355, nth: 2);
      expect(a.uid, b.uid);
      expect(a.itemId, b.itemId);
      expect(a.bonus, b.bonus);
      expect(c.uid, isNot(a.uid));
    });

    test('kostet nichts', () {
      expect(GearLoot.drop(stage: 1, dayIndex: 1, nth: 1).paid, 0);
    });

    test('flach gibt nie Episches, tief manchmal Legendäres', () {
      for (var n = 0; n < 300; n++) {
        final flach = GearLoot.drop(stage: 9, dayIndex: 20355, nth: n);
        expect(flach.item!.rarity.index, lessThan(GearRarity.epic.index));
      }
      final tief = <GearRarity>{
        for (var n = 0; n < 300; n++)
          GearLoot.drop(stage: 25, dayIndex: 20355, nth: n).item!.rarity,
      };
      expect(tief, contains(GearRarity.legendary));
    });

    test('jeder Platz kann fallen', () {
      final plaetze = <GearSlot>{
        for (var n = 0; n < 100; n++)
          GearLoot.drop(stage: 3, dayIndex: 20355, nth: n).item!.slot,
      };
      // Seit der Wächterhose (10.12.2026) auch die Hose.
      expect(plaetze, GearSlot.values.toSet());
    });
  });

  group('Der Würfel', () {
    // Läuft auch im Browser: `dart test -p chrome test/rolls_test.dart`.
    test('rechnet überall dasselbe', () {
      final wuerfel = GearDice(123456789012);
      expect(wuerfel.next(), closeTo(0.0759585113972039, 1e-15));
      expect(wuerfel.next(), closeTo(0.593324424785864, 1e-15));
    });

    test('Funde eines Laufs hängen nicht zusammen', () {
      // Bis zum 21.10. ergaben Startwerte im gleichen Abstand erste Würfe
      // im gleichen Abstand: Auf Ebene 22 brachte jeder zwölfte Lauf drei
      // Legendäre, kaum einer eins. Erwartet bei 5 % und sechs Funden:
      // ein Legendäres in 23 % der Läufe, zwei oder mehr in gut 3 %.
      const laeufe = 3000;
      var genauEins = 0;
      var mehrere = 0;
      for (var l = 0; l < laeufe; l++) {
        final run = l * 7919 + 13;
        var legendaer = 0;
        for (var n = 1; n <= 6; n++) {
          final copy = GearLoot.cascade(stage: 22, run: run, nth: n);
          if (copy.item!.rarity == GearRarity.legendary) legendaer++;
        }
        if (legendaer == 1) genauEins++;
        if (legendaer >= 2) mehrere++;
      }
      expect(genauEins / laeufe, inInclusiveRange(0.18, 0.28));
      expect(mehrere / laeufe, inInclusiveRange(0.01, 0.06));
    });

    test('die sechs Angebote eines Tages hängen nicht zusammen', () {
      // Unabhängig gewürfelt hat ein Tag in rund 10 % der Fälle nur zwei
      // Seltenheiten oder weniger; vorher waren es 22 %.
      const tage = 2000;
      var arm = 0;
      for (var tag = 20000; tag < 20000 + tage; tag++) {
        final seltenheiten = DailyShop.offersFor(tag, highestRung: 22)
            .map((c) => c.item!.rarity)
            .toSet();
        if (seltenheiten.length <= 2) arm++;
      }
      expect(arm / tage, lessThan(0.15));
    });
  });

  group('Die Kaskade (ADR-0083)', () {
    test('eine gewünschte Seltenheit ersetzt nur die dritte Stufe', () {
      // Der Entwicklermodus legt Funde einer bestimmten Seltenheit.
      // **Ausser auf dem Platz der Hosen**: Er führt nur Gewöhnliches und
      // Episches (10.12.2026), also weicht etwa Legendäres dort auf
      // andere Plätze aus — jedes für sich.
      var anderswo = 0;
      for (var nth = 1; nth <= 20; nth++) {
        final gewuerfelt = GearLoot.cascade(stage: 3, run: 77, nth: nth);
        final legendaer = GearLoot.cascade(
          stage: 3,
          run: 77,
          nth: nth,
          rarity: GearRarity.legendary,
        );
        expect(legendaer.item!.rarity, GearRarity.legendary);
        if (legendaer.item!.slot != gewuerfelt.item!.slot) anderswo++;
        expect(legendaer.uid, gewuerfelt.uid);
      }
      expect(anderswo, lessThan(8), reason: 'Platz');
    });

    test('wiederholbar, und eindeutig je Lauf und Fund', () {
      final a = GearLoot.cascade(stage: 5, run: 123456, nth: 1);
      final b = GearLoot.cascade(stage: 5, run: 123456, nth: 1);
      expect(a.uid, b.uid);
      expect(a.itemId, b.itemId);
      expect(a.bonus, b.bonus);
      expect(GearLoot.cascade(stage: 5, run: 123456, nth: 2).uid, isNot(a.uid));
      // Dieselbe Ebene am selben Tag noch einmal: ein anderer Lauf, also
      // eine andere Uid — sonst wäre das zweite Stück schon „besessen".
      expect(GearLoot.cascade(stage: 5, run: 654321, nth: 1).uid, isNot(a.uid));
    });

    test('kostet nichts, und auch der größte Lauf rechnet sicher', () {
      final groesster = GearLoot.cascade(
        stage: 100,
        run: (1 << 30) - 1,
        nth: 40,
        boss: true,
      );
      expect(groesster.paid, 0);
      expect(groesster.item, isNotNull);
    });

    test('jeder Platz kann fallen', () {
      final plaetze = <GearSlot>{
        for (var n = 0; n < 100; n++)
          GearLoot.cascade(stage: 3, run: 77, nth: n).item!.slot,
      };
      // Seit der Wächterhose (10.12.2026) auch die Hose.
      expect(plaetze, GearSlot.values.toSet());
    });

    test('der Wächter wirft eine Stufe seltener', () {
      var mehr = 0;
      for (var n = 0; n < 200; n++) {
        final fuss = GearLoot.cascade(stage: 12, run: 9, nth: n);
        final boss = GearLoot.cascade(stage: 12, run: 9, nth: n, boss: true);
        expect(
          boss.item!.rarity.index,
          greaterThanOrEqualTo(fuss.item!.rarity.index),
        );
        if (boss.item!.rarity.index > fuss.item!.rarity.index) mehr++;
      }
      expect(mehr, greaterThan(150));
    });

    test('auch der Wächter hält die Sperren der Ebene', () {
      for (var n = 0; n < 300; n++) {
        final flach = GearLoot.cascade(stage: 9, run: 5, nth: n, boss: true);
        expect(flach.item!.rarity.index, lessThan(GearRarity.epic.index));
        final mitte = GearLoot.cascade(stage: 15, run: 5, nth: n, boss: true);
        expect(mitte.item!.rarity, isNot(GearRarity.legendary));
      }
    });
  });

  group('Die Schlüssel', () {
    test('verdient minus verbraucht, höchstens zehn', () {
      expect(GearKeys.available(earned: 0, consumed: 0), 0);
      expect(GearKeys.available(earned: 4, consumed: 1), 3);
      expect(GearKeys.available(earned: 40, consumed: 0), GearKeys.cap);
    });

    test('einsetzen nimmt einen, und der Überhang verfällt', () {
      final nachher = GearKeys.consume(earned: 40, consumed: 0);
      expect(GearKeys.available(earned: 40, consumed: nachher), 9);
      // Neue Schlüssel kommen danach wieder dazu.
      expect(GearKeys.available(earned: 43, consumed: nachher), 10);
    });

    test('ohne Schlüssel ändert Einsetzen nichts', () {
      expect(GearKeys.consume(earned: 3, consumed: 3), 3);
    });
  });

  group('das Angebot des Mentors (07.11.2026)', () {
    test('liegt nichts zum billigsten Preis da, kommt es dazu', () {
      // Ein Tag, an dem der gewürfelte Laden nichts für 70 Gold hat, aber
      // ein Angebot auf dem Platz des Geschenks.
      final platz = DailyShop.mentorAngebot(0).item!.slot;
      final tag = List<int>.generate(400, (i) => i).firstWhere((t) {
        final angebote = DailyShop.offersFor(t, highestRung: 0);
        return angebote.every((o) => o.paid > GearCatalog.cheapestPrice) &&
            angebote.any((o) => o.item?.slot == platz);
      });
      final vorher = DailyShop.offersFor(tag, highestRung: 0);
      final nachher = DailyShop.mitMentorAngebot(vorher, tag);

      expect(nachher, hasLength(vorher.length));
      final geschenk = nachher.where((o) => o.uid.endsWith('-mentor'));
      expect(geschenk, hasLength(1));
      expect(geschenk.single.paid, GearCatalog.cheapestPrice);
      // Es ersetzt das Angebot seines Platzes, kein anderes.
      expect(
        nachher.map((o) => o.item?.slot).toSet(),
        vorher.map((o) => o.item?.slot).toSet(),
      );
    });

    test('liegt schon etwas Billiges da, bleibt der Laden, wie er ist', () {
      final tag = List<int>.generate(400, (i) => i).firstWhere(
        (t) => DailyShop.offersFor(t, highestRung: 0).any(
          (o) => o.paid <= GearCatalog.cheapestPrice,
        ),
      );
      final vorher = DailyShop.offersFor(tag, highestRung: 0);
      expect(DailyShop.mitMentorAngebot(vorher, tag), same(vorher));
    });

    test('ein Kauf zählt, Beute nicht', () {
      final angebot = DailyShop.mentorAngebot(3);
      final gekauft = const Loadout.empty().buy(
        angebot,
        availableGold: angebot.paid,
        highestRung: 0,
      );
      expect(gekauft.boughtCount, 1);
      expect(const Loadout.empty().boughtCount, 0);
    });
  });
}
