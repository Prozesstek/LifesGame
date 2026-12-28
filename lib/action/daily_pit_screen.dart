import 'package:action_combat/action_combat.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gear/gear.dart';

import '../achievements/show_achievement_unlock.dart';
import '../einstellungen/einstellungen.dart';
import '../audio/sound_effects.dart';
import '../combat/daily_pit_controller.dart';
import '../combat/ladder_controller.dart';
import '../combat/widgets/lauf_ende.dart';
import '../combat/widgets/tagesgrube_ergebnis.dart';
import '../gear/gear_controller.dart';
import '../habits/habits_controller.dart';
import '../home/erster_start_provider.dart';
import '../progression/level_provider.dart';
import '../progression/show_level_up.dart';
import '../ui/on_dark.dart';
import '../ui/palette.dart';
import '../ui/schild_leiste.dart';
import 'action_game.dart';
import 'lauf_ende_klang.dart';
import 'lauf_verlassen.dart';
import 'lauf_zahnrad.dart';
import 'lauf_zeichen.dart';
import 'pit_run_view.dart';

// Über den Prefix des Nachladens erreichbar (`grube.grubeVorladen`).
export 'grube_vorladen.dart';

/// Der eine Lauf des Tages durch die Tagesgrube (ADR-0072).
///
/// **Wer hier ankommt, hat seinen Versuch schon gebraucht.** Der Eingang
/// (`TagesgrubeKarte`) trägt ihn ein, bevor er diese Seite öffnet — sonst
/// reichte Neuladen, um es noch einmal zu versuchen. Diese Seite spielt
/// den Lauf und trägt ein, wie er ausging.
///
/// Was sie von `PitScreen` unterscheidet: Karte, Held und Ausstattung
/// kommen aus `DailyPit` und nicht vom eigenen Charakter, es gibt keinen
/// Topf, unten fällt nichts — nur ein Sieg bringt ein Stück (ADR-0109) —, und es gibt kein „Nochmal“.
class DailyPitScreen extends ConsumerStatefulWidget {
  const DailyPitScreen({super.key, required this.day, required this.condition});

  /// Der Tag, an dem hinabgestiegen wurde, in Tagen seit dem 1.1.1970.
  /// An ihm hängen Karte, Satz und der Eintrag — nicht an der Uhr beim
  /// Ende des Laufs.
  final int day;

  /// Die Verfassung beim Hinabsteigen.
  final DailyCondition condition;

  /// Woran Tests die Knöpfe der Rückfrage finden.
  static const Key bleibenKey = ValueKey<String>('tagesgrube-bleiben');
  static const Key aufgebenKey = ValueKey<String>('tagesgrube-aufgeben');

  @override
  ConsumerState<DailyPitScreen> createState() => _DailyPitScreenState();
}

class _DailyPitScreenState extends ConsumerState<DailyPitScreen> {
  late final ActionGame _game;
  bool _ergebnisGezeigt = false;

  /// Ob der Lauf vorbei ist — erst dann führt „Zurück“ ohne Rückfrage
  /// hinaus.
  bool _vorbei = false;

  @override
  void initState() {
    super.initState();
    _game = ActionGame(
      sim: DailyPit.worldFor(
        widget.day,
        inForm: widget.condition == DailyCondition.inForm,
      ),
      klang: ref.read(soundPlayerProvider),
      // Die Tagesgrube zahlt keine Erfahrung (ADR-0072), also kein Balken.
      startXp: null,
      // Dieselbe Regel wie in der Grube (ADR-0069): Bis die erste Stufe
      // geschafft ist, erklärt sich der Lauf.
      zeichen: ref.read(ersterStartProvider).grubeErklaertSich
          ? LaufZeichen()
          : null,
      onRunEnded: () {
        // **Erst nach dem Bild** — das Ende wird mitten in einem Frame
        // gemeldet (`gotchas.md`).
        WidgetsBinding.instance.addPostFrameCallback((_) => _zeigeErgebnis());
      },
    );
  }

  @override
  void dispose() {
    _game.disposeTakte();
    super.dispose();
  }

  /// Trägt das Ergebnis ein und zeigt das Blatt. **Hier und nur hier
  /// endet ein Versuch.**
  Future<void> _zeigeErgebnis() async {
    if (!mounted || _ergebnisGezeigt) return;
    _ergebnisGezeigt = true;

    final vorherErrungen = achievementsBefore(ref);
    final vorherLevel = levelBefore(ref);
    final lauf = ref
        .read(dailyPitProvider.notifier)
        .finish(widget.day, _game.sim);
    // Die Gegner der Sammlung zählen auch hier (Issue #138).
    ref.read(ladderProvider.notifier).recordKills(_game.sim);
    setState(() => _vorbei = true);
    if (lauf == null) return;

    // **Ein Sieg bringt ein Stück** (ADR-0109), eins je Tag, gewürfelt auf
    // der eigenen tiefsten Etage.
    GearCopy? fund;
    if (lauf.won) {
      fund = GearLoot.daily(
        dayIndex: widget.day,
        highestRung: ref.read(ladderProvider).highestDefeated,
        heroLevel: ref.read(playerLevelProvider).level,
        inForm: widget.condition == DailyCondition.inForm,
      );
      ref.read(loadoutProvider.notifier).takeRunLoot(<GearCopy>[fund]);
    }

    final kette = ref
        .read(habitTrackerProvider)
        .currentDayStreak(ref.read(todayProvider));
    if (!lauf.won) _game.pauseEngine();
    final zumStart = await zeigeLaufEnde<bool>(
      context,
      won: lauf.won,
      worn: getrageneIds(ref),
      onEinschlag: () => klingeLaufEnde(ref, won: lauf.won),
      blatt: TagesgrubeErgebnis(
        number: DailyPit.numberFor(widget.day),
        run: lauf,
        dayStreak: kette,
        fund: fund,
      ),
    );
    if (!mounted) return;
    await showAchievementUnlocks(context, ref, before: vorherErrungen);
    if (!mounted) return;
    await showLevelUp(context, ref, before: vorherLevel);
    if (!mounted) return;
    if (zumStart ?? false) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    await Navigator.of(context).maybePop();
  }

  /// „Zurück“ mitten im Lauf: fragen, bevor der Versuch verloren ist.
  ///
  /// **Der Lauf hält an, solange die Frage steht** — sonst fiele der
  /// Held, während man sie liest.
  Future<void> _fragtNachAufgeben() async {
    final aufgeben = await fragtVorDemGehen(
      context,
      anhalten: _game.pauseEngine,
      weiter: _game.resumeEngine,
      titel: 'Aufgeben?',
      satz:
          'Der Versuch von heute ist gebraucht. Wer jetzt geht, hat ihn '
          'abgebrochen.',
      gehen: 'Aufgeben',
      gehenKey: DailyPitScreen.aufgebenKey,
      bleibenKey: DailyPitScreen.bleibenKey,
    );
    if (!mounted || !aufgeben) return;
    setState(() => _vorbei = true);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _vorbei,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _fragtNachAufgeben();
      },
      child: Scaffold(
        backgroundColor: Palette.background,
        appBar: SchildLeiste(
          titel: 'Tagesdungeon #${DailyPit.numberFor(widget.day)}',
          hintergrund: Palette.backgroundRaised,
          actions: <Widget>[if (!_vorbei) LaufZahnrad(game: _game)],
        ),
        body: OnDark(
          child: PitRunView(
            game: _game,
            faehigkeitenLinks: ref.watch(
              einstellungenProvider.select((e) => e.faehigkeitenLinks),
            ),
          ),
        ),
      ),
    );
  }
}
