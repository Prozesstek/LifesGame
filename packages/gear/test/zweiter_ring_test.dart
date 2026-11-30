import 'package:gear/gear.dart';
import 'package:test/test.dart';

/// Der zweite Ringplatz (AktivesBrett, 30.11.2026).
void main() {
  GearCopy ring(
    String uid, {
    String id = 'gear-schlichter-ring',
    int plus = 0,
  }) {
    final item = GearCatalog.byId(id)!;
    final b = item.bonus.scaled;
    return GearCopy(
      uid: uid,
      itemId: id,
      bonus: GearBonus(
        attack: b.attack + plus,
        maxHp: b.maxHp,
        defense: b.defense,
        maxEnergy: b.maxEnergy,
        abilityPower: b.abilityPower,
        cooldownReduction: b.cooldownReduction,
        manaRegen: b.manaRegen,
      ),
      paid: 0,
    );
  }

  test('ein zweiter Ring füllt den zweiten Platz', () {
    final l = const Loadout.empty().addFree(ring('a')).addFree(ring('b'));
    expect(l.equippedCopyIn(GearSlot.ring)?.uid, 'a');
    expect(l.zweiterRing?.uid, 'b');
    expect(l.isEquipped('b'), isTrue);
    expect(l.getragene.map((c) => c.uid), containsAll(<String>['a', 'b']));
  });

  test('beide Ringe zählen in die Werte', () {
    final l = const Loadout.empty().addFree(ring('a')).addFree(ring('b'));
    final einer = const Loadout.empty().addFree(ring('a'));
    expect(l.bonus.total, greaterThan(einer.bonus.total));
  });

  test('ein dritter Ring bleibt liegen, anlegen ersetzt den ersten', () {
    var l = const Loadout.empty()
        .addFree(ring('a'))
        .addFree(ring('b'))
        .addFree(ring('c'));
    expect(l.isEquipped('c'), isFalse);
    l = l.equip('c');
    expect(l.equippedCopyIn(GearSlot.ring)?.uid, 'c');
    expect(l.zweiterRing?.uid, 'b');
  });

  test('derselbe Ring auf den anderen Platz tauscht', () {
    var l = const Loadout.empty().addFree(ring('a')).addFree(ring('b'));
    l = l.equipRing('a', zweiter: true);
    expect(l.equippedCopyIn(GearSlot.ring)?.uid, 'b');
    expect(l.zweiterRing?.uid, 'a');
  });

  test('ablegen nimmt den Ring von seinem Platz', () {
    final l = const Loadout.empty().addFree(ring('a')).addFree(ring('b'));
    final ohne = l.ablegen('b');
    expect(ohne.zweiterRing, isNull);
    expect(ohne.equippedCopyIn(GearSlot.ring)?.uid, 'a');
  });

  test('der zweite Ring lässt sich nicht verkaufen', () {
    final l = const Loadout.empty().addFree(ring('a')).addFree(ring('b'));
    expect(l.canSell('b'), isFalse);
    expect(l.sell('b').owns('b'), isTrue);
  });

  test('ein neuer Ring misst sich am schwächeren', () {
    final l = const Loadout.empty()
        .addFree(ring('stark', plus: 5))
        .addFree(ring('schwach'))
        .addFree(ring('mittel', plus: 2));
    expect(l.vergleichsStueck(GearSlot.ring)?.uid, 'schwach');
    expect(l.vergleiche(l.copyByUid('mittel')!), GearVergleich.besser);
  });

  test('übersteht Speichern und Laden', () {
    final l = const Loadout.empty().addFree(ring('a')).addFree(ring('b'));
    final wieder = Loadout.fromJson(l.toJson());
    expect(wieder.zweiterRing?.uid, 'b');
    expect(wieder.equippedCopyIn(GearSlot.ring)?.uid, 'a');
  });
}
