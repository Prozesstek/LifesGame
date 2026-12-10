import 'package:abilities/abilities.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../save/save_providers.dart';
import 'debug_grants.dart';
import 'save_slot.dart';

/// Ob dies die **Entwicklerfassung** ist — ein Release-Build mit
/// Entwicklermodus, gebaut mit `--dart-define=ENTWICKLERFASSUNG=true`
/// (ADR-0038). Im Web liegt sie unter `/LifesGame/dev/`, damit sich
/// Prototypen auch am Handy ausprobieren lassen.
///
/// Sie hat einen **eigenen Speicher** (`main.dart`): Was dort passiert,
/// erreicht den echten Stand der normalen Fassung nie.
const bool isDevBuild = bool.fromEnvironment('ENTWICKLERFASSUNG');

/// Ob der Entwicklermodus überhaupt existiert.
///
/// **Im normalen Release-Build ist er nicht vorhanden**, nicht bloß
/// versteckt: Jede Stelle, die ihn anbietet, fragt diesen Wert ab, und der
/// Baumschnitt von Dart entfernt den Rest. Damit kann er den
/// 30-Tage-Nachweis aus `ziele.md` nicht beeinflussen, auch nicht
/// versehentlich. Die Ausnahme ist [isDevBuild] — eine eigene Fassung mit
/// eigenem Speicher.
const bool devModeAvailable = kDebugMode || isDevBuild;

/// Welcher Spielstand geladen ist. Wird in `main.dart` überschrieben.
final activeSlotProvider = Provider<SaveSlot>((ref) => SaveSlot.real);

/// Hält die Dev-Zuschläge — und **nur** die.
///
/// **Diese Datei importiert bewusst weder `level_provider` noch die
/// übrigen Controller.** Die abgeleiteten Werte rechnen die Zuschläge ein,
/// hängen also von hier ab; würde hier zurückgegriffen, entstünde ein
/// Importkreis und — schlimmer — der `CircularDependencyError` aus
/// `gotchas.md`. Alles, was mehrere Bereiche zugleich anfasst oder eine
/// abgeleitete Zahl braucht, steht in `dev_actions.dart`.
class DevController extends Notifier<DebugGrants> {
  @override
  DebugGrants build() => ref.watch(savedGameProvider).grants;

  void addXp(int amount) => state = state.plus(xp: amount);

  void addGold(int amount) => state = state.plus(gold: amount);

  void addTheoryPoints(int amount) => state = state.plus(theoryPoints: amount);

  void addAbilityPoints(int amount) =>
      state = state.plus(abilityPoints: amount);

  /// Kampfwerte im Kampfmassstab — Angriff, Leben, Abwehr, Mana.
  void addStats({
    int attack = 0,
    int maxHp = 0,
    int defense = 0,
    int mana = 0,
  }) {
    state = state.plus(
      attack: attack,
      maxHp: maxHp,
      defense: defense,
      mana: mana,
    );
  }

  /// Schaltet eine Fähigkeit frei, ohne ihre Bedingung zu erfüllen.
  ///
  /// Bewusst nur freischalten, nicht anlegen: Welche Fähigkeit auf welchem
  /// Platz liegt, bleibt eine Entscheidung des Spielers.
  void grantAbility(String moveId) {
    state = state.withUnlockedAbilities(<String>[moveId]);
  }

  void grantAllAbilities() {
    state = state.withUnlockedAbilities(<String>[
      for (final ability in AbilityCatalog.choosable) ability.moveId,
      for (final ability in AbilityCatalog.ultimates) ability.moveId,
    ]);
  }

  /// Setzt nur die Zuschläge zurück, nicht den Spielstand.
  /// Springt über den ersten Start hinweg (`ErsterStart.allesOffen`).
  void skipTutorial() => state = state.copyWith(tutorialUebersprungen: true);

  void resetGrants() => state = const DebugGrants.none();
}

final devGrantsProvider = NotifierProvider<DevController, DebugGrants>(
  DevController.new,
);

final grantedXpProvider = Provider<int>((ref) {
  return ref.watch(devGrantsProvider).bonusXp;
});

final grantedGoldProvider = Provider<int>((ref) {
  return ref.watch(devGrantsProvider).bonusGold;
});

final grantedTheoryPointsProvider = Provider<int>((ref) {
  return ref.watch(devGrantsProvider).bonusTheoryPoints;
});

final grantedAbilityPointsProvider = Provider<int>((ref) {
  return ref.watch(devGrantsProvider).bonusAbilityPoints;
});

/// Geschenkte Kampfwerte: Angriff, Leben, Abwehr, Mana.
final grantedStatsProvider =
    Provider<({int attack, int maxHp, int defense, int mana})>((ref) {
      final g = ref.watch(devGrantsProvider);
      return (
        attack: g.bonusAttack,
        maxHp: g.bonusMaxHp,
        defense: g.bonusDefense,
        mana: g.bonusMana,
      );
    });

/// Fähigkeiten, die per Dev-Modus offen sind — als Move-Ids.
final grantedAbilityIdsProvider = Provider<Set<String>>((ref) {
  return ref.watch(devGrantsProvider).unlockedAbilityIds;
});
