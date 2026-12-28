import 'item_level.dart';

/// Die sechs Ausrüstungsplätze aus dem Konzept, Abschnitt 3.1.
///
/// Ein Platz trägt genau ein Stück. Das ist die eigentliche Entscheidung
/// beim Ausrüsten: nicht *ob*, sondern *was davon*.
enum GearSlot {
  waffe('Waffe'),
  ruestung('Rüstung'),
  helm('Helm'),
  schuhe('Schuhe'),
  ring('Ring'),
  talisman('Talisman'),

  /// Seit dem 30.11.2026 (AktivesBrett): ein Platz für Hosen. Bisher führt
  /// er nur die Vampirhose; offene Hosen kommen später.
  hose('Hose');

  const GearSlot(this.label);

  final String label;
}

/// Was ein Ausrüstungsstück auf die vier Charakterwerte gibt.
///
/// Bewusst dieselben vier Werte wie `package:habits` — aber als eigener
/// Typ, ohne Import. Die beiden Packages wissen nichts voneinander; die App
/// legt die Summen zusammen. Sonst hinge die Preisliste an der Stat-Kurve
/// und umgekehrt.
class GearBonus {
  const GearBonus({
    this.attack = 0,
    this.maxHp = 0,
    this.defense = 0,
    this.maxEnergy = 0,
    this.abilityPower = 0,
    this.cooldownReduction = 0,
    this.manaRegen = 0,
  });

  final int attack;
  final int maxHp;
  final int defense;

  /// Seit der Skalierung (08.11.2026) **Mana**: ein Punkt sind so viel
  /// Mana wie früher ein Punkt Energie. Der Name bleibt, weil er im
  /// Spielstand steht.
  final int maxEnergy;

  /// **Fähigkeitsstärke** — der magische Teil jeder Fähigkeit
  /// (`docs/vorlagen/skalierung.md`). Massstab wie [attack].
  final int abilityPower;

  /// **Abklingzeit**, in Prozent: 10 heisst 10 % kürzer.
  final int cooldownReduction;

  /// **Manaregeneration**: ein Punkt ist ein Mana je Sekunde mehr.
  final int manaRegen;

  GearBonus operator +(GearBonus other) {
    return GearBonus(
      attack: attack + other.attack,
      maxHp: maxHp + other.maxHp,
      defense: defense + other.defense,
      maxEnergy: maxEnergy + other.maxEnergy,
      abilityPower: abilityPower + other.abilityPower,
      cooldownReduction: cooldownReduction + other.cooldownReduction,
      manaRegen: manaRegen + other.manaRegen,
    );
  }

  bool get isEmpty =>
      attack == 0 &&
      maxHp == 0 &&
      defense == 0 &&
      maxEnergy == 0 &&
      abilityPower == 0 &&
      cooldownReduction == 0 &&
      manaRegen == 0;

  /// Ob [other] dieselben Werte trägt (nicht dieselben Zahlen) — beim
  /// Laden: Hat sich ein Katalogstück geändert, passt ein altes Exemplar
  /// nicht mehr dazu (`GearCopy.fromJson`).
  bool sameFields(GearBonus other) =>
      (attack != 0) == (other.attack != 0) &&
      (maxHp != 0) == (other.maxHp != 0) &&
      (defense != 0) == (other.defense != 0) &&
      (maxEnergy != 0) == (other.maxEnergy != 0) &&
      (abilityPower != 0) == (other.abilityPower != 0) &&
      (cooldownReduction != 0) == (other.cooldownReduction != 0) &&
      (manaRegen != 0) == (other.manaRegen != 0);

  /// Wie viel grösser die Zahlen eines Exemplars sind als die des
  /// Katalogs (ADR-0048). **Dieselbe Zahl wie `ActionBalance.powerScale`**
  /// — dieses Package kennt die Grube nicht, also steht sie hier ein
  /// zweites Mal, und `test/gear_scale_seam_test.dart` in der App hält
  /// beide zusammen.
  static const int combatScale = 10;

  /// Der Katalogwert im Kampfmassstab — ein Exemplar mit genau 100 %.
  GearBonus get scaled => GearBonus(
        attack: attack * combatScale,
        maxHp: maxHp * combatScale,
        defense: defense * combatScale,
        maxEnergy: maxEnergy * combatScale,
        abilityPower: abilityPower * combatScale,
        cooldownReduction: cooldownReduction * combatScale,
        manaRegen: manaRegen * combatScale,
      );

  /// Der Katalogwert im Kampfmassstab auf einem Itemlevel (ADR-0109) —
  /// die Kampfwerte wachsen, Mana, Nachfluss und Abklingzeit nicht.
  GearBonus scaledAt(int level) {
    final b = scaled;
    final f = ItemLevel.factor(level);
    return GearBonus(
      attack: (b.attack * f).round(),
      maxHp: (b.maxHp * f).round(),
      defense: (b.defense * f).round(),
      abilityPower: (b.abilityPower * f).round(),
      maxEnergy: b.maxEnergy,
      cooldownReduction: b.cooldownReduction,
      manaRegen: b.manaRegen,
    );
  }

  /// Die Summe der vier Werte — nur zum Vergleichen zweier Würfe
  /// desselben Stücks, nicht zweier verschiedener.
  int get total =>
      attack +
      maxHp +
      defense +
      maxEnergy +
      abilityPower +
      cooldownReduction +
      manaRegen;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      if (attack != 0) 'a': attack,
      if (maxHp != 0) 'h': maxHp,
      if (defense != 0) 'd': defense,
      if (maxEnergy != 0) 'e': maxEnergy,
      if (abilityPower != 0) 'f': abilityPower,
      if (cooldownReduction != 0) 'c': cooldownReduction,
      if (manaRegen != 0) 'r': manaRegen,
    };
  }

  factory GearBonus.fromJson(Object? json) {
    if (json is! Map) return const GearBonus();
    int zahl(String key) {
      final wert = json[key];
      return wert is int ? wert : 0;
    }

    return GearBonus(
      attack: zahl('a'),
      maxHp: zahl('h'),
      defense: zahl('d'),
      maxEnergy: zahl('e'),
      abilityPower: zahl('f'),
      cooldownReduction: zahl('c'),
      manaRegen: zahl('r'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GearBonus &&
      other.attack == attack &&
      other.maxHp == maxHp &&
      other.defense == defense &&
      other.maxEnergy == maxEnergy &&
      other.abilityPower == abilityPower &&
      other.cooldownReduction == cooldownReduction &&
      other.manaRegen == manaRegen;

  @override
  int get hashCode => Object.hash(
        attack,
        maxHp,
        defense,
        maxEnergy,
        abilityPower,
        cooldownReduction,
        manaRegen,
      );

  /// Die Wirkung als kurze Liste, wie sie auf einer Kachel steht.
  List<String> get labels {
    return <String>[
      if (attack != 0) '${_signed(attack)} Angriff',
      if (maxHp != 0) '${_signed(maxHp)} Lebenspunkte',
      if (defense != 0) '${_signed(defense)} Verteidigung',
      if (maxEnergy != 0) '${_signed(maxEnergy)} Mana',
      if (abilityPower != 0) '${_signed(abilityPower)} Fähigkeitsstärke',
      if (cooldownReduction != 0) '${_signed(cooldownReduction)} % Abklingzeit',
      if (manaRegen != 0) '${_signed(manaRegen)} Manaregeneration',
    ];
  }

  static String _signed(int value) => value > 0 ? '+$value' : '$value';
}

/// Wie selten ein Ausrüstungsstück ist.
///
/// **Ein eigener Typ, kein Import aus `package:abilities`.** Dieselbe
/// Überlegung wie bei [GearBonus]: Die beiden Packages wissen nichts
/// voneinander, und die Seltenheit einer Fähigkeit ist eine andere Sache
/// als die eines Ausrüstungsstücks — sie hängt dort an der Quelle
/// (Theorieknoten, Streak-Marke), hier am Preis und am Set.
///
/// **Fünf Stufen seit ADR-0034, vorher drei.** Der Grund für drei war:
/// Episch und Legendär sind in `package:abilities` der Lohn für tiefen
/// Fortschritt, und im Laden gab es nichts zu erreichen, nur zu kaufen.
/// Seit der Gegnerreihe (ADR-0032) gibt es dort etwas zu erreichen — die
/// beiden oberen Stufen hängen daran (`GearGates`) und sind damit
/// **verdient**, nicht nur teurer.
enum GearRarity {
  common('Gewöhnlich', 1.0),
  uncommon('Ungewöhnlich', 1.15),
  rare('Selten', 1.35),
  epic('Episch', 1.7),
  legendary('Legendär', 2.2);

  /// Die drei Stufen, die von Anfang an kaufbar sind.
  static const List<GearRarity> open = <GearRarity>[common, uncommon, rare];

  /// Die beiden Stufen, die an der Gegnerreihe hängen.
  static const List<GearRarity> gated = <GearRarity>[epic, legendary];

  bool get isGated => gated.contains(this);

  const GearRarity(this.label, this.powerFactor);

  final String label;

  /// Was die Seltenheit im Kampf **vervielfacht** (ADR-0042): die der
  /// Waffe den Angriff, die der Rüstung das Leben. Ein legendäres Stück
  /// ist damit nicht „+6 Angriff", sondern „doppelt so hart".
  ///
  /// Nur Waffe und Rüstung, nicht jeder Platz: Sechs Faktoren
  /// übereinander wüchsen schneller, als jede Stufe nachkommt.
  final double powerFactor;
}

/// Ein kaufbares Ausrüstungsstück.
class GearItem {
  const GearItem({
    required this.id,
    required this.name,
    required this.slot,
    required this.rarity,
    required this.price,
    required this.bonus,
    required this.why,
    this.setId,
    this.power,
  });

  /// Stabiler Bezeichner für Speicherstände und Tests.
  final String id;

  final String name;
  final GearSlot slot;

  /// Wie selten das Stück ist.
  ///
  /// **Sie ist kein Etikett auf einer Leiter.** Innerhalb einer Stufe gilt
  /// weiter „teurer heißt besser"; zwischen den Stufen gilt das
  /// ausdrücklich **nicht** — ein seltenes Stück kann in reinen Zahlen
  /// schwächer sein und seinen Wert aus einem Set oder einer Fähigkeit
  /// ziehen (ADR-0029).
  final GearRarity rarity;

  /// Preis in Gold. Alle Preise stehen in `prices.dart` — hier landet nur
  /// das Ergebnis.
  final int price;

  final GearBonus bonus;

  /// Ein Satz dazu, was das Stück im Kampf ändert. Dieselbe Rolle wie
  /// `HabitTemplate.why`: Eine Zahl allein erklärt keine Entscheidung.
  final String why;

  /// Zu welchem Set dieses Stück gehört, oder null.
  ///
  /// **Die Zugehörigkeit steht hier und nicht im Set-Katalog.** Zwei
  /// Listen, die dasselbe behaupten, laufen auseinander — genau der
  /// Fallstrick aus `docs/context/gotchas.md`. `GearCatalog.piecesOf`
  /// liest diese Marke und ist damit die einzige Antwort auf „was gehört
  /// zu diesem Set".
  ///
  /// Set-Teile sind **gewöhnliche Stücke mit einer Marke**, keine eigene
  /// Klasse: Sie kosten dasselbe, wirken dasselbe und stehen an derselben
  /// Stelle im Laden. Nur wer zwei oder vier davon trägt, bekommt etwas
  /// obendrauf.
  final String? setId;

  bool get isSetPiece => setId != null;

  /// Die Kraft des Stücks, oder null: was es in der Grube an Fähigkeiten
  /// oder am Helden verändert.
  ///
  /// **Bis ADR-0077 nur bei legendären** (ADR-0039). Seitdem darf jede
  /// Seltenheit eine tragen — der Frostreif, aber auch die gewöhnlichen
  /// Hasenläufer. Die Seltenheit sagt, wie stark sie ist, nicht ob.
  ///
  /// **Hier steht nur die Id**, die Wirkung steht in
  /// `package:action_combat` (`PitGearPowers`). Dieses Package kennt die
  /// Grube nicht, dieselbe Trennung wie bei den Waffenzügen. Dass jede Id
  /// dort ankommt, prüft `test/pit_test.dart` in der App.
  final String? power;
}
