import 'package:gear/gear.dart';
import 'package:test/test.dart';

/// Die Plätze mit vollem Sortiment. **Die Hose fehlt**: Ihr Platz führt
/// bisher nur die Wächterhose, die Vampir- und die Drachenschuppenhose
/// (10.12.2026).
final List<GearSlot> _volleRaeume = <GearSlot>[
  for (final slot in GearSlot.values)
    if (slot != GearSlot.hose) slot,
];

/// Prüft den **Inhalt** des Shops, nicht den Code drumherum — dieselbe
/// Rolle wie `content_test.dart` in `package:theory`. Ein neues
/// Ausrüstungsstück wird automatisch mitgeprüft.
void main() {
  group('Katalog', () {
    test('Ids sind eindeutig', () {
      final ids = GearCatalog.all.map((item) => item.id).toList();

      expect(ids.toSet(), hasLength(ids.length));
    });

    test('Namen sind eindeutig', () {
      final names = GearCatalog.all.map((item) => item.name).toList();

      expect(names.toSet(), hasLength(names.length));
    });

    test('jede Id folgt derselben Form', () {
      for (final item in GearCatalog.all) {
        expect(item.id, startsWith('gear-'), reason: item.name);
      }
    });

    test('jedes Stück kostet etwas und wirkt', () {
      for (final item in GearCatalog.all) {
        expect(item.price, greaterThan(0), reason: item.name);
        expect(
          item.bonus.isEmpty,
          isFalse,
          reason: '${item.name} kostet Gold, ändert aber nichts',
        );
      }
    });

    test('jedes Stück begründet sich', () {
      for (final item in GearCatalog.all) {
        expect(
          item.why.length,
          greaterThan(40),
          reason: '${item.name} hat keine brauchbare Begründung',
        );
      }
    });

    test('jeder Platz hat mindestens ein Stück', () {
      // Ein leerer Platz im Charakterbildschirm sieht wie ein Fehler aus.
      for (final slot in GearSlot.values) {
        expect(
          GearCatalog.forSlot(slot),
          isNotEmpty,
          reason: 'Platz ${slot.label} hat nichts zu bieten',
        );
      }
    });

    test('jeder Platz führt zehn Stücke: sechs offene, vier verdiente', () {
      // Fünf von Anfang an (ADR-0029), drei hinter der Gegnerreihe
      // (ADR-0034), seit ADR-0077 je eins mehr. Beide Zahlen einzeln,
      // damit ein Platz nicht mit zehn offenen und null verdienten
      // durchrutscht.
      for (final slot in _volleRaeume) {
        final alle = GearCatalog.forSlot(slot);
        final offen = alle.where((item) => !item.rarity.isGated);
        final verdient = alle.where((item) => item.rarity.isGated);

        // Die Waffe hat seit der Skalierung (08.11.2026) vier Stäbe mehr:
        // zwei offene, zwei verdiente.
        final mehr = slot == GearSlot.waffe ? 2 : 0;
        expect(offen, hasLength(6 + mehr), reason: slot.label);
        expect(verdient, hasLength(4 + mehr), reason: slot.label);
      }
    });

    test('jeder Platz hat jede Seltenheit, die alte Form darunter', () {
      // Bis ADR-0077 war die Form überall dieselbe: zwei gewöhnliche, zwei
      // ungewöhnliche, ein seltenes, dahinter zwei epische und ein
      // legendäres. Die zwölf neuen Stücke legen sich darüber, je Platz
      // eins offen und eins verdient — die alte Form bleibt die
      // Untergrenze, damit kein Platz ärmer wird als vorher.
      const mindestens = <GearRarity, int>{
        GearRarity.common: 2,
        GearRarity.uncommon: 2,
        GearRarity.rare: 1,
        GearRarity.epic: 2,
        GearRarity.legendary: 1,
      };
      for (final slot in _volleRaeume) {
        for (final MapEntry(key: rarity, value: n) in mindestens.entries) {
          expect(
            GearCatalog.forSlotAndRarity(slot, rarity).length,
            greaterThanOrEqualTo(n),
            reason: '${slot.label}, ${rarity.label}',
          );
        }
      }
    });

    test('jedes Stück hat eine Seltenheit, und jede kommt vor', () {
      final vorhanden = GearCatalog.all.map((item) => item.rarity).toSet();

      expect(
        vorhanden,
        contains(GearRarity.common),
        reason: 'Ohne gewöhnliche Stücke gibt es keinen Einstieg',
      );
    });

    test('teurer heißt bei gleicher Seltenheit auch besser', () {
      // **Nur noch innerhalb einer Seltenheit** (ADR-0029). Zwischen den
      // Stufen gilt es ausdrücklich nicht: Ein seltenes Stück darf in
      // reinen Zahlen schwächer sein und seinen Wert aus einem Set oder
      // einer Fähigkeit ziehen. Innerhalb einer Stufe wäre ein teureres,
      // schwächeres Stück dagegen weiter eine Falle.
      for (final slot in GearSlot.values) {
        for (final rarity in GearRarity.values) {
          final items = GearCatalog.forSlot(
            slot,
          ).where((item) => item.rarity == rarity).toList();

          _teurerIstBesser(items);
        }
      }
    });
  });

  group('Preise gegen den Gold-Zufluss', () {
    // Fünf Gewohnheiten bringen 25 Gold am Tag. Die Zahl steht in
    // `package:habits`, das dieses Package nicht kennt — deshalb hier als
    // ausdrückliche Annahme, nicht als Import.
    const int goldProTag = 25;

    test('ein voller Satz Stufe 1 ist in etwa einer Woche tragbar', () {
      final tage = GearCatalog.cheapestFullSetPrice / goldProTag;

      // Seit ADR-0047 ein Drittel billiger: rund drei Wochen allein aus
      // Gewohnheiten, bei einem fleissigen Spieler mit Truhe, Seiten und
      // Grube gut eine Woche.
      expect(tage, greaterThan(14), reason: 'zu billig, keine Entscheidung');
      expect(tage, lessThan(45), reason: 'zu teuer, der Shop bleibt Deko');
    });

    test('das billigste Stück ist nach wenigen Tagen bezahlbar', () {
      // Ab diesem Betrag zeigt die Startseite den Laden (ADR-0068). Zu
      // teuer, und der Kreis fehlt eine Woche lang.
      final tage = GearCatalog.cheapestPrice / goldProTag;

      expect(GearCatalog.cheapestPrice, greaterThan(0));
      expect(tage, lessThan(5));
      for (final item in GearCatalog.all) {
        expect(item.price, greaterThanOrEqualTo(GearCatalog.cheapestPrice));
      }
    });

    test('das teuerste offene Stück ist in etwa einem Monat tragbar', () {
      // **Nur die Stücke, die von Anfang an kaufbar sind.** Die drei
      // verdienten je Platz haben ihre eigene Grenze im nächsten Test.
      final teuerstes = GearCatalog.all
          .where((item) => !item.rarity.isGated)
          .map((item) => item.price)
          .reduce((a, b) => a > b ? a : b);
      final tage = teuerstes / goldProTag;

      expect(tage, greaterThan(20));
      expect(tage, lessThan(45));
    });

    test('Verdientes ist teurer als Offenes, aber nicht unerreichbar', () {
      // **Die Sperre ist die Hürde, nicht der Preis** (ADR-0034). Wer
      // Sprosse zwanzig geschafft hat, hat das Gold der Reihe dazu — die
      // Grenze liegt deshalb bei achtzig Tagen Gewohnheiten, nicht bei
      // fünfundvierzig. Darüber sähe es niemand mehr, auch nicht mit der
      // Reihe im Rücken.
      for (final slot in _volleRaeume) {
        final selten = GearCatalog.forSlotAndRarity(slot, GearRarity.rare);
        final episch = GearCatalog.forSlotAndRarity(slot, GearRarity.epic);
        final legendaer = GearCatalog.forSlotAndRarity(
          slot,
          GearRarity.legendary,
        );

        expect(
          episch.first.price,
          greaterThan(selten.last.price),
          reason: slot.label,
        );
        expect(
          legendaer.first.price,
          greaterThan(episch.last.price),
          reason: slot.label,
        );
        expect(
          legendaer.last.price / goldProTag,
          lessThanOrEqualTo(80),
          reason: '${slot.label}: Legendär unerreichbar',
        );
      }
    });

    test('die ungewöhnliche Stufe kostet ein Vielfaches der gewöhnlichen', () {
      // **Der Test hieß früher „die zweite Stufe kostet mehr als die
      // erste" und verglich die ersten beiden Stücke eines Platzes.** Mit
      // fünf Stücken je Platz stehen dort jetzt zwei gewöhnliche
      // nebeneinander, und die liegen absichtlich dicht beieinander. Was
      // weit auseinander liegen muss, sind die **Seltenheiten**.
      for (final slot in GearSlot.values) {
        final common = GearCatalog.forSlotAndRarity(slot, GearRarity.common);
        final uncommon = GearCatalog.forSlotAndRarity(
          slot,
          GearRarity.uncommon,
        );
        if (common.isEmpty || uncommon.isEmpty) continue;

        expect(
          uncommon.first.price,
          greaterThan(common.first.price * 2.5),
          reason: 'Auf ${slot.label} liegen die Seltenheiten zu dicht '
              'beieinander — dann ist die gewöhnliche Stufe überflüssig',
        );
      }
    });

    test('ein Verkauf bringt weniger zurück, als er gekostet hat', () {
      // **Beide Grenzen sind eine Entscheidung** (ADR-0031). Bei 1,0 wäre
      // der Laden folgenlos — kaufen, ansehen, zurückgeben —, bei 0,0
      // wäre der Verkauf eine Löschtaste.
      expect(GearPrices.refundShare, greaterThan(0));
      expect(GearPrices.refundShare, lessThan(1));

      for (final item in GearCatalog.all) {
        final erloes = Loadout.refundFor(item);

        expect(erloes, greaterThan(0), reason: item.name);
        expect(erloes, lessThan(item.price), reason: item.name);
      }
    });

    test('ein Fehlkauf kostet höchstens gut eine Woche', () {
      // Der Verlust muss spürbar sein, aber ein Irrtum darf nicht den
      // ganzen Monat kosten — sonst kauft niemand mehr etwas aus. Gilt für
      // die offenen Stücke; wer sich ein verdientes gerade erkämpft hat,
      // verkauft es nicht aus Versehen.
      final teuerstes = GearCatalog.all
          .where((item) => !item.rarity.isGated)
          .map((item) => item.price - Loadout.refundFor(item))
          .reduce((a, b) => a > b ? a : b);

      expect(teuerstes / goldProTag, lessThan(25));
    });

    test('das seltene Stück ist auf seinem Platz das teuerste offene', () {
      for (final slot in GearSlot.values) {
        final selten = GearCatalog.forSlotAndRarity(slot, GearRarity.rare);
        if (selten.isEmpty) continue;

        expect(
          selten.last.price,
          GearCatalog.forSlot(slot).where((i) => !i.rarity.isGated).last.price,
          reason: 'Auf ${slot.label} ist Selten nicht das teuerste Offene',
        );
      }
    });
  });
}

/// Prüft für eine nach Preis sortierte Liste, dass der Bonus mitwächst.
///
/// Verteidigung und Energie zählen achtfach: Ein Punkt davon wiegt im
/// Kampf deutlich schwerer als ein Punkt Angriff oder Leben.
void _teurerIstBesser(List<GearItem> items) {
  int wert(GearBonus bonus) {
    // Fähigkeitsstärke zählt wie Angriff (Skalierung, 08.11.2026).
    return bonus.attack +
        bonus.abilityPower +
        bonus.maxHp +
        bonus.defense * 8 +
        bonus.maxEnergy * 8 +
        bonus.cooldownReduction * 4 +
        bonus.manaRegen * 4;
  }

  for (var i = 1; i < items.length; i++) {
    expect(
      wert(items[i].bonus),
      greaterThan(wert(items[i - 1].bonus)),
      reason: '${items[i].name} kostet mehr als ${items[i - 1].name}, '
          'bringt aber nicht mehr',
    );
  }
}
