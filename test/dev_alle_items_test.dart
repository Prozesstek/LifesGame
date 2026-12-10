import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gear/gear.dart';
import 'package:lifes_game/dev/debug_grants.dart';
import 'package:lifes_game/dev/dev_controller.dart';
import 'package:lifes_game/gear/gear_controller.dart';
import 'package:lifes_game/home/erster_start.dart';
import 'package:lifes_game/home/erster_start_provider.dart';

/// „Alle Items freischalten“ im Entwicklermodus: jedes Stück des
/// Katalogs, auch wenn ein Geschenk vorher verkauft wurde.
void main() {
  /// Was `DevActions.grantAllItems` tut — dort hängt es an einem
  /// `WidgetRef`.
  void schenkeAlle(ProviderContainer container) {
    for (final item in GearCatalog.all) {
      container.read(loadoutProvider.notifier).grant(item.id);
    }
  }

  test('schenkt jedes Stück des Katalogs', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    schenkeAlle(container);

    final loadout = container.read(loadoutProvider);
    for (final item in GearCatalog.all) {
      expect(loadout.ownsItem(item.id), isTrue, reason: item.id);
    }
  });

  test('ein verkauftes Geschenk kommt wieder', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final gear = container.read(loadoutProvider.notifier);
    final item = GearCatalog.all.first;
    final id = item.id;

    gear
      ..grant(id)
      ..unequip(item.slot);
    gear.sell(container.read(loadoutProvider).ownedCopies.single.uid);
    expect(container.read(loadoutProvider).ownsItem(id), isFalse);

    schenkeAlle(container);

    expect(container.read(loadoutProvider).ownsItem(id), isTrue);
    expect(
      container.read(loadoutProvider).ownedCopies.length,
      GearCatalog.all.length,
    );
  });

  test('Tutorial überspringen öffnet jeden Kreis', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(ersterStartProvider), isNot(ErsterStart.allesOffen));

    container.read(devGrantsProvider.notifier).skipTutorial();

    expect(container.read(ersterStartProvider), ErsterStart.allesOffen);
  });

  test('der Sprung übersteht Speichern und Laden', () {
    const grants = DebugGrants(tutorialUebersprungen: true);
    final zurueck = DebugGrants.fromJson(grants.toJson());
    expect(zurueck.tutorialUebersprungen, isTrue);
    expect(const DebugGrants.none().isEmpty, isTrue);
    expect(grants.isEmpty, isFalse);
  });
}
