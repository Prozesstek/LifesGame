import 'catalog.dart';
import 'copy.dart';
import 'gates.dart';
import 'item.dart';
import 'item_level.dart';

/// Wie gewürfelt wird: Werte, Seltenheit, der Tagesladen und die Beute
/// des Wächters (ADR-0048). **Alle Stellschrauben dazu stehen hier.**
abstract final class GearRolls {
  /// Die Spanne eines Werts, als Anteil des Katalogwerts. **Immer
  /// dieselbe**, egal wie tief — die perfekte Zahl ist Glück, nicht
  /// Fleiss.
  static const double rollMin = 0.85;
  static const double rollMax = 1.15;

  /// Wie selten die Beute ist, je nach Stufe. Dieselbe Tabelle gilt im
  /// Laden, dort nach der tiefsten geschafften Stufe.
  ///
  /// **Die Sperren aus ADR-0034 stecken darin:** Episch gibt es erst ab
  /// [GearGates.epicRung], Legendär ab [GearGates.legendaryRung].
  /// `rolls_test.dart` hält beides fest.
  ///
  /// Die Zahlen sind ein Anfang, nicht gemessen.
  ///
  /// Unter [GearGates.legendaryRung] geht es weiter (ADR-0109); bis dahin
  /// blieb ab Etage 20 alles gleich, obwohl es hundert gibt.
  static Map<GearRarity, int> weightsFor(int stage) {
    if (stage >= 60) {
      return const <GearRarity, int>{
        GearRarity.common: 8,
        GearRarity.uncommon: 22,
        GearRarity.rare: 31,
        GearRarity.epic: 26,
        GearRarity.legendary: 13,
      };
    }
    if (stage >= 40) {
      return const <GearRarity, int>{
        GearRarity.common: 11,
        GearRarity.uncommon: 27,
        GearRarity.rare: 30,
        GearRarity.epic: 22,
        GearRarity.legendary: 10,
      };
    }
    if (stage >= 30) {
      return const <GearRarity, int>{
        GearRarity.common: 15,
        GearRarity.uncommon: 31,
        GearRarity.rare: 28,
        GearRarity.epic: 19,
        GearRarity.legendary: 7,
      };
    }
    if (stage >= GearGates.legendaryRung) {
      return const <GearRarity, int>{
        GearRarity.common: 20,
        GearRarity.uncommon: 35,
        GearRarity.rare: 25,
        GearRarity.epic: 15,
        GearRarity.legendary: 5,
      };
    }
    if (stage >= GearGates.epicRung) {
      return const <GearRarity, int>{
        GearRarity.common: 40,
        GearRarity.uncommon: 35,
        GearRarity.rare: 18,
        GearRarity.epic: 7,
      };
    }
    return const <GearRarity, int>{
      GearRarity.common: 70,
      GearRarity.uncommon: 25,
      GearRarity.rare: 5,
    };
  }

  /// Würfelt die Werte eines Exemplars: jeden einzeln, zwischen
  /// [rollMin] und [rollMax] des Katalogwerts im Kampfmassstab, auf dem
  /// Itemlevel [level].
  static GearBonus rollBonus(
    GearItem item,
    GearDice dice, {
    int level = ItemLevel.min,
  }) {
    final katalog = item.bonus.scaledAt(level);
    int wurf(int wert) {
      if (wert == 0) return 0;
      final anteil = rollMin + (rollMax - rollMin) * dice.next();
      final ergebnis = (wert * anteil).round();
      // Ein positiver Wert bleibt positiv, auch bei kleinem Katalogwert.
      return wert > 0 && ergebnis < 1 ? 1 : ergebnis;
    }

    return GearBonus(
      attack: wurf(katalog.attack),
      maxHp: wurf(katalog.maxHp),
      defense: wurf(katalog.defense),
      maxEnergy: wurf(katalog.maxEnergy),
      abilityPower: wurf(katalog.abilityPower),
      cooldownReduction: wurf(katalog.cooldownReduction),
      manaRegen: wurf(katalog.manaRegen),
    );
  }

  /// Welche Seltenheit fällt — gewichtet nach [weightsFor].
  static GearRarity rollRarity(int stage, GearDice dice) {
    final gewichte = weightsFor(stage);
    final gesamt = gewichte.values.fold<int>(0, (s, g) => s + g);
    var rest = dice.next() * gesamt;
    for (final eintrag in gewichte.entries) {
      if (rest < eintrag.value) return eintrag.key;
      rest -= eintrag.value;
    }
    return gewichte.keys.first;
  }

  /// Ein Katalogstück dieser Seltenheit auf diesem Platz.
  ///
  /// Gibt es auf dem Platz keines dieser Seltenheit, kommt eines dieser
  /// Seltenheit von einem anderen Platz, und erst dann geht es eine Stufe
  /// nach unten. Der Platz der Hosen führt nur die gewöhnliche
  /// Wächterhose und zwei epische, Vampir- und Drachenschuppenhose
  /// (10.12.2026) — ein seltener Wurf dort darf keine epische
  /// verschenken, und ein legendärer nicht zu ihnen absinken.
  static GearItem pick(GearSlot slot, GearRarity rarity, GearDice dice) {
    for (var r = rarity.index; r >= 0; r--) {
      final seltenheit = GearRarity.values[r];
      var kandidaten = GearCatalog.forSlotAndRarity(slot, seltenheit);
      if (kandidaten.isEmpty) {
        kandidaten = <GearItem>[
          for (final i in GearCatalog.all)
            if (i.rarity == seltenheit) i,
        ];
      }
      if (kandidaten.isEmpty) continue;
      final index = (dice.next() * kandidaten.length).floor();
      return kandidaten[index.clamp(0, kandidaten.length - 1)];
    }
    return GearCatalog.forSlot(slot).first;
  }

  /// Wie oft jeder Platz fällt — die zweite Stufe der Kaskade
  /// (ADR-0083). Heute alle gleich; wer einen Platz seltener machen
  /// will, dreht hier.
  static const Map<GearSlot, int> slotWeights = <GearSlot, int>{
    GearSlot.waffe: 1,
    GearSlot.ruestung: 1,
    GearSlot.helm: 1,
    GearSlot.schuhe: 1,
    GearSlot.ring: 1,
    GearSlot.talisman: 1,
    GearSlot.hose: 1,
  };

  /// Welcher Platz fällt — gewichtet nach [slotWeights]. Seit dem
  /// 30.11.2026 würfelt auch der Laden so.
  static GearSlot rollSlot(GearDice dice) {
    final gesamt = slotWeights.values.fold<int>(0, (s, g) => s + g);
    var rest = dice.next() * gesamt;
    for (final eintrag in slotWeights.entries) {
      if (rest < eintrag.value) return eintrag.key;
      rest -= eintrag.value;
    }
    return slotWeights.keys.first;
  }

  /// Wie oft ein Fund eine Seltenheit höher ausfällt, wer **in Form**
  /// hinabsteigt (ADR-0109): So lohnt sich Abhaken auch für die Beute.
  static const double formLuck = 0.25;

  /// Wie wahrscheinlich jede Seltenheit auf [stage] ist, als Anteil von 1
  /// — für die Anzeige im Eingang (13.11.2026). Beim [boss] eine Stufe
  /// höher ([oneUp]), wie `GearLoot.cascade` würfelt; dieselbe Stelle,
  /// damit Anzeige und Wurf nie auseinanderlaufen.
  static Map<GearRarity, double> chancesFor(
    int stage, {
    bool boss = false,
    bool inForm = false,
  }) {
    final glueck = inForm ? formLuck : 0.0;
    final gewichte = weightsFor(stage);
    final summe = gewichte.values.fold<int>(0, (a, b) => a + b);
    final ergebnis = <GearRarity, double>{};
    for (final MapEntry(key: rarity, value: gewicht) in gewichte.entries) {
      final ziel = boss ? oneUp(rarity, stage) : rarity;
      final hoeher = oneUp(ziel, stage);
      final anteil = gewicht / summe;
      ergebnis[ziel] = (ergebnis[ziel] ?? 0) + anteil * (1 - glueck);
      ergebnis[hoeher] = (ergebnis[hoeher] ?? 0) + anteil * glueck;
    }
    return <GearRarity, double>{
      for (final r in GearRarity.values)
        if (ergebnis[r] case final anteil?) r: anteil,
    };
  }

  /// [rarity] eine Stufe seltener — aber nur, wenn es die auf [stage]
  /// überhaupt gibt (ADR-0034): Der Wächter von Ebene 5 wirft kein
  /// Episches.
  static GearRarity oneUp(GearRarity rarity, int stage) {
    final hoeher = rarity.index + 1;
    if (hoeher >= GearRarity.values.length) return rarity;
    final naechste = GearRarity.values[hoeher];
    return weightsFor(stage).containsKey(naechste) ? naechste : rarity;
  }
}

/// Die neun Angebote des Tages, aus dem Datum gewürfelt — **jedes auf
/// einem gewürfelten Platz** (AktivesBrett, 30.11.2026), gewichtet nach
/// [GearRolls.slotWeights]. Bis dahin gab es eins je Platz und drei
/// gewürfelte dazu; mit dem Platz der Hosen wären es zehn feste gewesen.
///
/// **Nichts davon wird gespeichert.** Wer heute ein Angebot kauft, hat
/// ein Exemplar mit der Uid `laden-<tag>-<n>`; morgen gibt es neue. Die
/// Seltenheit richtet sich nach der tiefsten geschafften Stufe, also sehen
/// zwei Spieler denselben Laden nur, solange sie gleich weit sind.
abstract final class DailyShop {
  /// Wie viele Angebote es am Tag gibt.
  static const int anzahl = 9;

  /// Wie oft ein Angebot neu würfelt, wenn sein Stück schon im Laden
  /// liegt.
  static const int _versuche = 8;

  /// [dayIndex] zählt die Tage seit dem 1.1.1970 — so rechnet auch die
  /// Tagestruhe. [highestRung] ist die tiefste geschaffte Stufe.
  ///
  /// [heroLevel] begrenzt das Itemlevel der Angebote (ADR-0109) — der
  /// Laden wächst mit, zum selben Preis.
  static List<GearCopy> offersFor(
    int dayIndex, {
    required int highestRung,
    int heroLevel = ItemLevel.min,
  }) {
    final level = ItemLevel.forStage(highestRung, heroLevel: heroLevel);
    final angebote = <GearCopy>[];
    for (var n = 0; n < anzahl; n++) {
      angebote.add(_angebot(dayIndex, n, highestRung, level, angebote));
    }
    return List<GearCopy>.unmodifiable(angebote);
  }

  /// Ein Angebot auf einem gewürfelten Platz — möglichst ein Stück, das
  /// heute noch nicht im Laden liegt.
  static GearCopy _angebot(
    int dayIndex,
    int n,
    int highestRung,
    int level,
    List<GearCopy> schon,
  ) {
    final dice = GearDice(dayIndex * 37 + n * 104729 + 9001);
    final belegt = {for (final c in schon) c.itemId};
    late GearItem item;
    for (var i = 0; i < _versuche; i++) {
      final slot = GearRolls.rollSlot(dice);
      final rarity = GearRolls.rollRarity(highestRung, dice);
      item = GearRolls.pick(slot, rarity, dice);
      if (!belegt.contains(item.id)) break;
    }
    return GearCopy(
      uid: 'laden-$dayIndex-$n',
      itemId: item.id,
      level: level,
      bonus: GearRolls.rollBonus(item, dice, level: level),
      paid: item.price,
    );
  }

  /// **Das Angebot des Mentors** (Frederik, 07.11.2026): Im Rundgang am
  /// Ende des Tutorials soll man sich etwas kaufen können, und mit rund
  /// 70 Gold reicht der gewürfelte Laden oft nicht. Liegt heute nichts zum
  /// billigsten Preis des Katalogs da, ersetzt das billigste Stück ein
  /// Angebot seines Platzes, sonst das letzte — mit 100 % und eigener Uid, damit es nach dem
  /// Rundgang nicht als gekauft im gewürfelten Laden steht.
  static List<GearCopy> mitMentorAngebot(
    List<GearCopy> offers,
    int dayIndex,
  ) {
    final billig = GearCatalog.cheapestPrice;
    if (offers.any((o) => o.paid <= billig)) return offers;
    final item = GearCatalog.all.firstWhere((i) => i.price == billig);
    final geschenk = mentorAngebot(dayIndex);
    // Genau ein Angebot wird ersetzt — sonst stünde das Geschenk zweimal
    // mit derselben Uid im Laden.
    final gleich = offers.indexWhere((o) => o.item?.slot == item.slot);
    final platz = gleich >= 0 ? gleich : offers.length - 1;
    return List<GearCopy>.unmodifiable(<GearCopy>[
      for (var i = 0; i < offers.length; i++) i == platz ? geschenk : offers[i],
    ]);
  }

  /// Das billigste Stück des Katalogs als Angebot des Mentors.
  static GearCopy mentorAngebot(int dayIndex) {
    final item = GearCatalog.all.firstWhere(
      (i) => i.price == GearCatalog.cheapestPrice,
    );
    return GearCopy(
      uid: 'laden-$dayIndex-mentor',
      itemId: item.id,
      bonus: item.bonus.scaled,
      paid: item.price,
    );
  }
}

/// Was der Wächter fallen lässt (ADR-0048).
abstract final class GearLoot {
  /// Ein Exemplar als Beute der Stufe [stage].
  ///
  /// [dayIndex] und [nth] (die wievielte Beute insgesamt) machen den Wurf
  /// eindeutig und wiederholbar. Der Platz ist so zufällig wie die
  /// Seltenheit — ein Set-Teil will erjagt sein.
  static GearCopy drop({
    required int stage,
    required int dayIndex,
    required int nth,
  }) {
    final dice = GearDice(dayIndex * 131 + stage * 7727 + nth * 104729 + 3);
    final slot = GearSlot.values[(dice.next() * GearSlot.values.length)
        .floor()
        .clamp(0, GearSlot.values.length - 1)];
    final rarity = GearRolls.rollRarity(stage, dice);
    final item = GearRolls.pick(slot, rarity, dice);
    return GearCopy(
      uid: 'beute-$stage-$dayIndex-$nth',
      itemId: item.id,
      bonus: GearRolls.rollBonus(item, dice),
      paid: 0,
    );
  }

  /// **Die Kaskade** (ADR-0083): was ein Gegner in der Grube fallen
  /// lässt, gewürfelt in Stufen, jede mit eigener Tabelle.
  ///
  /// 1. **Ob** etwas fällt — das entscheidet die Grube
  ///    (`ActionBalance.itemDropChance`), denn dort steht, wer zäh ist.
  /// 2. **Welcher Platz** — [GearRolls.slotWeights].
  /// 3. **Welche Seltenheit** — [GearRolls.weightsFor] nach der Ebene;
  ///    beim Wächter ([boss]) eine Stufe höher, soweit die Ebene sie
  ///    erlaubt ([GearRolls.oneUp]).
  /// 4. **Welches Stück** mit welchen Werten — [GearRolls.pick] und
  ///    [GearRolls.rollBonus].
  ///
  /// [run] ist der Startwert des Laufs, [nth] der wievielte Fund darin;
  /// beide zusammen machen den Wurf wiederholbar und die Uid eindeutig,
  /// auch wenn dieselbe Ebene am selben Tag zweimal gespielt wird.
  ///
  /// [rarity] ersetzt die dritte Stufe — **nur für den Entwicklermodus**,
  /// der einen Fund einer bestimmten Seltenheit beschwört. Gewürfelt wird
  /// trotzdem, damit Platz und Werte dieselben Würfe nehmen.
  ///
  /// [heroLevel] begrenzt das Itemlevel (ADR-0109), [inForm] hebt manchen
  /// Fund um eine Seltenheit ([GearRolls.formLuck]).
  static GearCopy cascade({
    required int stage,
    required int run,
    required int nth,
    int heroLevel = ItemLevel.min,
    bool boss = false,
    bool inForm = false,
    GearRarity? rarity,
  }) {
    final dice = GearDice(run * 31 + stage * 7727 + nth * 104729 + 11);
    final slot = GearRolls.rollSlot(dice);
    var gewuerfelt = GearRolls.rollRarity(stage, dice);
    if (boss) gewuerfelt = GearRolls.oneUp(gewuerfelt, stage);
    // Nur in Form ein Wurf mehr — sonst bleibt jeder Lauf, wie er war.
    if (inForm && dice.next() < GearRolls.formLuck) {
      gewuerfelt = GearRolls.oneUp(gewuerfelt, stage);
    }
    final item = GearRolls.pick(slot, rarity ?? gewuerfelt, dice);
    final level = ItemLevel.forStage(stage, heroLevel: heroLevel);
    return GearCopy(
      uid: 'beute-$stage-r$run-$nth',
      itemId: item.id,
      level: level,
      bonus: GearRolls.rollBonus(item, dice, level: level),
      paid: 0,
    );
  }

  /// **Das Stück für einen Sieg im Tagesdungeon** (ADR-0109), eins je Tag.
  ///
  /// Gewürfelt wird auf der **eigenen** tiefsten Etage [highestRung], nicht
  /// auf der des Tagesdungeons — die ist für alle gleich, das Stück ist
  /// für den eigenen Helden. Die Uid hängt nur am Tag, also gibt es auch
  /// auf Umwegen kein zweites.
  static GearCopy daily({
    required int dayIndex,
    required int highestRung,
    required int heroLevel,
    bool inForm = false,
  }) {
    final stage = highestRung < 1 ? 1 : highestRung;
    final fund = cascade(
      stage: stage,
      run: dayIndex * 53 + 17,
      nth: 1,
      heroLevel: heroLevel,
      inForm: inForm,
    );
    return GearCopy(
      uid: 'beute-tagesdungeon-$dayIndex',
      itemId: fund.itemId,
      bonus: fund.bonus,
      paid: 0,
      level: fund.level,
    );
  }
}

/// Ein kleiner, vorhersagbarer Würfel (Park–Miller) — derselbe wie für
/// die Tagestruhe in `package:habits` und die Stufen des Tages in
/// `package:action_combat`, die dieses Package nicht kennen darf.
///
/// **Nicht `dart:math`:** Dessen Folge zu einem Startwert ist zwischen
/// Plattformen nicht zugesagt. Diese Rechnung bleibt unter 2⁵³ und ergibt
/// im Browser und im Test dasselbe Angebot.
///
/// **Der Startwert wird erst gemischt** ([_mische]). Ohne das ist der
/// Würfel linear: Startwerte im gleichen Abstand — Fund 1, 2, 3 eines
/// Laufs, die sechs Plätze eines Tages — ergeben erste Würfe im gleichen
/// Abstand. Die Funde eines Laufs fielen dadurch gemeinsam: auf Ebene 22
/// in jedem zwölften Lauf drei Legendäre, fast nie eins oder zwei
/// (AktivesBrett, 21.10.; `rolls_test.dart`, „Funde hängen nicht
/// zusammen“).
class GearDice {
  GearDice(int seed) : _zustand = (_mische(seed) * 6007 + 7727) % _m {
    if (_zustand == 0) _zustand = 1;
    for (var i = 0; i < 3; i++) {
      next();
    }
  }

  /// Xorshift über 32 Bit — mit Masken, damit Browser (32 Bit) und VM
  /// (64 Bit) dasselbe rechnen. Höhere Bits des Startwerts werden vorher
  /// hineingefaltet; `%` und `~/` sind unter 2⁵³ auf beiden genau.
  static int _mische(int seed) {
    const voll = 0xFFFFFFFF;
    final betrag = seed.abs();
    var x = (betrag % 0x100000000) ^ (betrag ~/ 0x100000000);
    for (var i = 0; i < 3; i++) {
      x = (x ^ (x << 13)) & voll;
      x = (x ^ (x >> 17)) & voll;
      x = (x ^ (x << 5)) & voll;
    }
    return x;
  }

  static const int _m = 2147483647;
  static const int _a = 48271;
  int _zustand;

  /// Eine Zahl in [0, 1).
  double next() {
    _zustand = (_zustand * _a) % _m;
    return (_zustand - 1) / (_m - 1);
  }
}
