import 'dart:math' as math;

import 'package:action_combat/action_combat.dart';
import 'package:flutter/material.dart';
import 'package:gear/gear.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../einstellungen/einstellungen.dart';
import '../progression/level_provider.dart';
import '../progression/show_level_up.dart';

import '../achievements/show_achievement_unlock.dart';
import '../audio/sound_effects.dart';
import '../character/abilities_controller.dart';
import '../character/abilities_screen.dart';
import '../combat/daily_pit_controller.dart';
import '../combat/ladder_controller.dart';
import '../combat/widgets/loot_dialog.dart';
import '../combat/widgets/lauf_balken.dart';
import '../combat/widgets/lauf_ende.dart';
import '../combat/widgets/lauf_ergebnis.dart';
import '../dev/dev_controller.dart';
import '../dev/grube_werkbank.dart';
import '../gear/equipment_screen.dart';
import '../gear/gear_controller.dart';
import '../gear/set_effects.dart';
import '../gear/shop_screen.dart';
import '../habits/habits_screen.dart';
import '../home/erster_start_provider.dart';
import '../theory/skill_tree_screen.dart';
import '../ui/on_dark.dart';
import '../ui/palette.dart';
import '../ui/schild_leiste.dart';
import 'action_game.dart';
import 'grube_haustier.dart';
import 'hero_power.dart';
import 'lauf_ende_klang.dart';
import 'lauf_verlassen.dart';
import 'lauf_zahnrad.dart';
import 'lauf_zeichen.dart';
import 'pit_beute.dart';
import 'pit_run_view.dart';
import 'staerker_werden.dart';
import 'staerker_werden_provider.dart';

// Über den Prefix des Nachladens erreichbar (`grube.grubeVorladen`).
export 'grube_vorladen.dart';

/// Ein Lauf durch eine Stufe der Grube — der Kampf des Spiels (ADR-0039).
///
/// **Die Karte ist jedes Mal neu.** Der Startwert wird beim Betreten
/// gewürfelt; wer nach einer Niederlage „Nochmal" drückt, bekommt eine
/// andere Grube derselben Stufe.
///
/// **Die Werte frieren beim Betreten ein**, wie das Moveset im alten
/// Kampf: Wer mitten im Lauf die Ausrüstung wechselte, änderte sonst den
/// Helden unter dem eigenen Daumen.
class PitScreen extends ConsumerStatefulWidget {
  const PitScreen({super.key, required this.stage});

  final PitStage stage;

  /// Woran Tests die Knöpfe der Rückfrage finden.
  static const Key abbrechenKey = ValueKey<String>('grube-abbrechen');
  static const Key bleibenKey = ValueKey<String>('grube-bleiben');

  @override
  ConsumerState<PitScreen> createState() => _PitScreenState();
}

class _PitScreenState extends ConsumerState<PitScreen> {
  final math.Random _wuerfel = math.Random();

  late ActionGame _game;

  /// Die Etage dieses Laufs — „Nächste Etage“ zählt sie weiter, ohne den
  /// Bildschirm zu wechseln.
  late PitStage _stage = widget.stage;

  /// Was in diesem Lauf an Beute fällt (ADR-0083) — je Lauf neu.
  late PitBeute _funde;
  bool _ergebnisGezeigt = false;
  bool _abgebrochen = false;

  @override
  void initState() {
    super.initState();
    _game = _neuerLauf();
  }

  @override
  void dispose() {
    _game.disposeTakte();
    super.dispose();
  }

  ActionGame _neuerLauf() {
    final seed = _wuerfel.nextInt(1 << 30);
    final werte = ref.read(heroPowerProvider).stats;

    // **Die Plätze kommen aus `activeMovesProvider`** — der einzigen
    // Stelle, an der die Freischaltung einer Fähigkeit gilt. Eine
    // gelernte, aber abgelaufene Fähigkeit fällt dort heraus, nicht hier.
    // Der Waffenzug steht mit darin: Als Fähigkeit kennt die Grube ihn
    // nicht, als Waffe schon — er wird zum Grundangriff.
    final plaetze = ref.read(activeMovesProvider);
    final loadout = ref.read(loadoutProvider);
    final veraenderungen = pitModifiersFor(
      ref.read(activeSetsProvider),
      <GearItem>[for (final c in loadout.getragene) ?c.item],
    );
    final waffe = plaetze.firstWhere(
      (id) => PitWeapons.byMoveId(id) != null,
      orElse: () => '',
    );

    // Level und Form frieren beim Hinabsteigen ein, wie die Werte.
    _funde = PitBeute(
      stage: _stage.number,
      run: seed,
      heroLevel: ref.read(playerLevelProvider).level,
      inForm: ref.read(dailyConditionProvider) == DailyCondition.inForm,
    );
    final welt = ActionWorld(
      level: LevelBuilder.build(stage: _stage, seed: seed),
      // Der Rest des Topfs — je Gegner ein Teil, der Wächter den Rest
      // (ADR-0041).
      rewardPot: ref.read(ladderProvider.notifier).potFor(_stage.number),
      // Werte, Level und Seltenheit — zusammengesetzt an einer Stelle
      // (ADR-0042).
      heroStats: werte,
      stage: _stage,
      abilityIds: plaetze,
      // Die Ultimate, ab Level 15 auf ihrem eigenen Platz (ADR-0073).
      ultimateId: ref.read(activeUltimateProvider),
      weaponMoveId: waffe,
      modifiers: veraenderungen,
      // Gegner werfen Ausrüstung (ADR-0083) — in der Tagesgrube nicht.
      dropsItems: true,
      // Der Drache, wenn er das Haustier ist (23.12.2026).
      pet: ref.read(grubenHaustierProvider),
      seed: seed,
    );

    return ActionGame(
      sim: welt,
      funde: _funde,
      klang: ref.read(soundPlayerProvider),
      // Wo der Balken unten beginnt — dieselbe Erfahrung, aus der die
      // Startseite das Level rechnet.
      startXp: ref.read(effectiveXpProvider),
      // Bis die erste Stufe geschafft ist, erklärt sich die Grube
      // (ADR-0069). Ein neuer Stand je Lauf: Wer verliert und „Nochmal“
      // drückt, sieht die Zeichen wieder.
      zeichen: ref.read(ersterStartProvider).grubeErklaertSich
          ? LaufZeichen()
          : null,
      onRunEnded: () {
        // **Erst nach dem Bild.** Das Ende wird aus der Flame-Schleife
        // gemeldet, also mitten in einem Frame; eine Route von dort aus
        // zu öffnen ist der Fallstrick aus `gotchas.md`.
        WidgetsBinding.instance.addPostFrameCallback((_) => _zeigeErgebnis());
      },
    );
  }

  /// Trägt das Ergebnis ein und zeigt das Blatt.
  ///
  /// **Hier und nur hier kommt ein Lauf in der Reihe an** — dieselbe
  /// Stelle, die im Rundenkampf `combat_screen.dart` war. Was er
  /// einbringt, rechnet `LadderController.recordRun`.
  Future<void> _zeigeErgebnis() async {
    if (!mounted || _ergebnisGezeigt) return;
    // Mit `setState`: Der `PopScope` liest den Wert beim Bauen, und nach
    // einem Sieg geht es ohne Rückfrage zurück.
    setState(() => _ergebnisGezeigt = true);

    final welt = _game.sim;
    final gewonnen = welt.isWon;
    final stufe = _stage.number;

    final vorherErrungen = achievementsBefore(ref);
    final vorherLevel = levelBefore(ref);
    final vorherReihe = ref.read(ladderProvider);
    final vorherBest = vorherReihe.bestTimes[stufe];
    ref.read(ladderProvider.notifier).recordKills(welt);
    final ertrag = ref
        .read(ladderProvider.notifier)
        .recordRun(stufe, won: gewonnen, seconds: welt.elapsed);
    final best = ref.read(ladderProvider).bestTimes[stufe];
    final neueBestzeit = gewonnen && best != null && best != vorherBest;
    // **Nur ein Sieg behält, was eingesammelt ist** (ADR-0084, vorher
    // auch eine Niederlage, ADR-0083). Was am Boden liegen blieb, ist
    // ohnehin weg; nach einer Niederlage hat die Grube auch das
    // Eingesammelte schon wieder genommen.
    final funde = gewonnen
        ? _funde.eingesammelt(welt.collectedItems)
        : const <GearCopy>[];
    ref.read(loadoutProvider.notifier).takeRunLoot(funde);

    final sekunden = welt.elapsed.round();
    // Nach einer Niederlage drei Wege, stärker zu werden (ADR-0084) —
    // gelesen nach dem Buchen, aus dem Stand, wie er jetzt ist.
    final tipps = gewonnen
        ? const <StaerkerTipp>[]
        : ref.read(staerkerTippsProvider);
    final start = ref.read(ersterStartProvider);
    // **Nicht im Tutorial**: Nach dem ersten Sieg führt der Mentor weiter.
    final naechste =
        gewonnen && stufe < PitStage.count && start.schritt == null;
    // Nach einer Niederlage steht das Bild — dahinter liegt ein Filter, der
    // sonst jedes Bild neu rechnete.
    if (!gewonnen) _game.pauseEngine();
    final wahl = await zeigeLaufEnde<LaufWahl>(
      context,
      won: gewonnen,
      worn: getrageneIds(ref),
      onEinschlag: () => klingeLaufEnde(ref, won: gewonnen),
      blatt: LaufErgebnis(
        won: gewonnen,
        stage: stufe,
        seconds: sekunden,
        earnedXp: ertrag.xp,
        earnedGold: ertrag.gold,
        newBest: neueBestzeit,
        timedOut: welt.isTimedOut,
        beute: funde,
        tipps: tipps,
        xpVorher: _game.startXp,
        weite: gewonnen ? null : LaufWeite.aus(welt),
        naechsteEtage: naechste,
        // **Die Niederlage zeigt den Weg** (ADR-0069), solange keine Etage
        // geschafft ist.
        zeigtBuch: start.grubeErklaertSich,
      ),
    );

    if (!mounted) return;
    // Der erste Sieg überhaupt: Hier endet der Weg des Mentors.
    if (gewonnen && vorherReihe.highestDefeated == 0) {
      await _ersteBeute(stufe, funde: funde);
    }
    if (!mounted) return;
    await showAchievementUnlocks(context, ref, before: vorherErrungen);
    if (!mounted) return;
    await showLevelUp(context, ref, before: vorherLevel);
    if (!mounted) return;

    // Wer das Blatt mit „Zurück“ des Handys schliesst, gibt nichts zurück
    // und geht zum Eingang.
    switch (wahl ?? const LaufZurueck()) {
      case LaufZumStart():
        Navigator.of(context).popUntil((route) => route.isFirst);
      case LaufZurueck():
        await Navigator.of(context).maybePop();
      case LaufWeiter():
        _nochEinLauf(gewonnen ? PitStage(stufe + 1) : _stage);
      case LaufInBereich(:final weg):
        _gehe(weg);
    }
  }

  /// Ein Tipp nach einer Niederlage führt in seinen Bereich — an die
  /// Stelle der Grube, wie das Buch: „Zurück“ führt von dort zum Eingang
  /// und nicht in den verlorenen Lauf.
  void _gehe(StaerkerWeg weg) {
    final Widget ziel = switch (weg) {
      StaerkerWeg.faehigkeiten => const AbilitiesScreen(),
      StaerkerWeg.ausruestung => const EquipmentScreen(),
      StaerkerWeg.baum => const SkillTreeScreen(),
      StaerkerWeg.gewohnheiten => const HabitsScreen(),
      StaerkerWeg.laden => const ShopScreen(),
    };
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: (_) => ziel));
  }

  /// **Nur beim allerersten Sieg** springt der beste Fund noch einmal
  /// auf: Dort sagt der Mentor seinen letzten Satz und zeigt auf
  /// „Anlegen“ (ADR-0079). Sonst stehen die Funde im Siegerblatt, zum
  /// Antippen und Verkaufen (ADR-0083).
  Future<void> _ersteBeute(int stufe, {required List<GearCopy> funde}) async {
    final bester = _bester(funde);
    if (bester == null) return;
    await _zeigeFund(
      bester,
      headline: 'Erster Sieg auf Etage $stufe',
      mentor: true,
    );
  }

  /// Das beste Stück eines Laufs — dieselbe Regel wie der Pfeil im
  /// Rucksack (`Loadout.staerker`).
  static GearCopy? _bester(List<GearCopy> funde) {
    GearCopy? bester;
    for (final copy in funde) {
      if (copy.item == null) continue;
      if (bester == null || Loadout.staerker(copy, bester)) bester = copy;
    }
    return bester;
  }

  /// Ein Fund springt auf — mit der Truhe, dem Vergleich zum Getragenen
  /// und „Anlegen“.
  Future<void> _zeigeFund(
    GearCopy beute, {
    required String headline,
    required bool mentor,
  }) async {
    final slot = beute.item?.slot;
    final getragen = slot == null
        ? null
        : ref.read(loadoutProvider).vergleichsStueck(slot);
    final selten = (beute.item?.rarity.index ?? 0) >= GearRarity.rare.index;
    final anlegen = await showLoot(
      context,
      loot: beute,
      headline: headline,
      worn: getragen?.uid == beute.uid ? null : getragen,
      mentor: mentor,
      onReveal: () => ref
          .read(soundPlayerProvider)
          .play(selten ? SoundEffect.errungenschaft : SoundEffect.beute),
    );
    if (anlegen && mounted) {
      ref.read(loadoutProvider.notifier).equip(beute.uid);
    }
  }

  /// „Zurück“ mitten im Lauf — auch die Geste vom Rand: fragen, bevor er
  /// verloren ist. Gebucht wird nur in [_zeigeErgebnis], wer jetzt geht,
  /// verliert also auch, was schon gefallen ist.
  Future<void> _fragtNachAbbrechen() async {
    final abbrechen = await fragtVorDemGehen(
      context,
      anhalten: _game.pauseEngine,
      weiter: _game.resumeEngine,
      titel: 'Lauf abbrechen?',
      satz: 'Was bisher gefallen ist, geht verloren.',
      gehen: 'Abbrechen',
      gehenKey: PitScreen.abbrechenKey,
      bleibenKey: PitScreen.bleibenKey,
    );
    if (!mounted || !abbrechen) return;
    setState(() => _abgebrochen = true);
    Navigator.of(context).pop();
  }

  void _nochEinLauf(PitStage stage) {
    _game.disposeTakte();
    setState(() {
      _stage = stage;
      _game = _neuerLauf();
      _ergebnisGezeigt = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Gehen ohne Frage, sobald der Lauf vorbei ist: Das Ergebnis ist
    // gebucht.
    return PopScope(
      canPop: _ergebnisGezeigt || _abgebrochen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _fragtNachAbbrechen();
      },
      child: _seite(),
    );
  }

  Widget _seite() {
    return Scaffold(
      backgroundColor: Palette.background,
      appBar: SchildLeiste(
        titel: 'Dungeon · Etage ${_stage.number}',
        hintergrund: Palette.backgroundRaised,
        actions: <Widget>[
          // Die Werkbank: Funde und Gegner von Hand — nur im
          // Entwicklermodus und nur auf dem Dev-Stand, damit der echte
          // Stand keine erfundene Beute bekommt (ADR-0021).
          if (devModeAvailable &&
              ref.watch(activeSlotProvider).isDev &&
              !_ergebnisGezeigt)
            IconButton(
              key: GrubeWerkbank.knopfKey,
              tooltip: 'Werkbank',
              icon: const Icon(Icons.science_outlined),
              onPressed: () =>
                  GrubeWerkbank.zeige(context, game: _game, funde: _funde),
            ),
          if (!_ergebnisGezeigt) LaufZahnrad(game: _game),
        ],
      ),
      body: OnDark(
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              // Ein neuer Schlüssel je Lauf: Sonst behielte die Ansicht
              // den alten Fokus und die alten gedrückten Tasten.
              child: PitRunView(
                key: ObjectKey(_game),
                game: _game,
                faehigkeitenLinks: ref.watch(
                  einstellungenProvider.select((e) => e.faehigkeitenLinks),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
