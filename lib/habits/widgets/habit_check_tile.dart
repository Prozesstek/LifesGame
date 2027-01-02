import 'package:flutter/material.dart';
import 'package:habits/habits.dart';

import '../../skills/gebiet_farbe.dart';
import '../../ui/gold_icon.dart';
import '../../ui/palette.dart';
import '../../ui/schrift.dart';
import '../../theory/widgets/buch_stil.dart';
import '../../ui/druck.dart';
import 'haekchen_kreis.dart';
import 'habit_countdown.dart';
import 'tagebuch.dart';

/// Eine laufende Gewohnheit: abhaken, Streak sehen, ein Tagesziel füllen.
///
/// **Ein Griff.** Die Kachel selbst hakt ganz ab oder nimmt zurück, auch
/// bei einer Menge: Dort steht nur, wie viel es sein soll („5 Gläser“).
///
/// **Ein Zeitziel läuft als Timer** (ADR-0067). Einen eigenen Knopf dafür
/// gibt es nicht: Der Tipp auf die Kachel öffnet ihn, das entscheidet
/// `tapHabit`. Unter dem Namen steht „0 von 2 Minuten“, solange er läuft die
/// Restzeit.
///
/// **Ohne Untertexte seit Issue #35 — mit Zahlen seit Issue #46.** Unter
/// dem Namen stand bis #35 eine Zeile Prosa („+1 Stärke · 3 Tage am
/// Stück · x1,2"), und sie ist zu Recht gegangen: Bei fünf Gewohnheiten
/// waren das zehn Zeilen, die sich täglich kaum ändern. Was dabei
/// verloren ging, war der **Ertrag** — die Kachel zeigte den
/// Multiplikator, aber nirgends, was er in Erfahrung bedeutet. Er steht
/// jetzt als Zahl da, vor dem Tippen: „was bringt mir das" ist die
/// Frage, die ein Tracker jeden Tag beantworten muss.
///
/// Die Zahlen kommen fertig herein und werden hier nicht gerechnet —
/// `HabitTracker.xpForNextCheck` ist die eine Stelle, die weiß, was ein
/// Häkchen wert ist.
///
/// **Nur noch Erfahrung, Gold und die Kette in Tagen** (ADR-0092). Der
/// Skill steht oben in den Kacheln der Gebiete, Bonus und nächste Stufe
/// der Kette sind weg.
///
/// **Halten richtet sie ein** oder entfernt sie: Auslöser, Tage, Kopplung
/// und Belohnung. Der
/// Wecker dafür ist weg, und **eine Kopplung sieht man an der Einrückung**
/// (`_ImStapel`), nicht an einer Zeile „Nach: …“.
class HabitCheckTile extends StatelessWidget {
  const HabitCheckTile({
    required this.habit,
    required this.isChecked,
    required this.streak,
    required this.xpGain,
    required this.goldGain,
    required this.onToggle,
    this.hatTimer = false,
    this.onTimerDone,
    this.cue,
    this.anker,
    this.treat,
    this.days,
    this.cued = false,
    this.onEditCue,
    super.key,
  });

  final Habit habit;
  final bool isChecked;

  /// Länge der Kette, die heute zählt.
  final int streak;

  /// Erfahrung für das nächste Häkchen — oder die, die das heutige schon
  /// gebracht hat.
  final int xpGain;

  /// Gold, ebenso.
  final int goldGain;

  final VoidCallback onToggle;

  /// Ob ein Tipp den Timer öffnet — dann steht sein Stand auf der Kachel.
  final bool hatTimer;

  /// Der laufende Timer ist bei null angekommen.
  final VoidCallback? onTimerDone;

  /// Wann die Gewohnheit drankommt — „nach dem Zähneputzen" (ADR-0052).
  ///
  /// Steht **unten** auf der Kachel, nicht unter dem Namen: Die Mitte
  /// ist, wo man zum Abhaken hintippt, und eine eigene Tippfläche dort
  /// machte aus einem Häkchen einen Dialog. Auf einer erledigten Kachel
  /// fällt er weg — dort hat er seine Arbeit getan.
  final String? cue;

  /// Der Name der Gewohnheit, an der sie hängt (ADR-0065) — **nur für den
  /// Vorleser**: Im Bild sagt es die Einrückung, und die sieht er nicht.
  final String? anker;

  /// Was es danach gibt — „Kaffee" (ADR-0066). Steht unter dem Auslöser,
  /// solange die Kachel offen ist: Die Vorfreude gehört **vor** das
  /// Häkchen.
  final String? treat;

  /// Die Wochentage als „Mo Mi Fr" (ADR-0064) — null, wenn jeder Tag
  /// fällig ist. Steht vor dem Auslöser in derselben Zeile.
  final String? days;

  /// Ob sie **jetzt dran** ist, weil ihr Anker abgehakt wurde
  /// (ADR-0065). Dann trägt der Kreis links die Akzentfarbe.
  final bool cued;

  /// Öffnet die Frage nach dem Auslöser: beim Halten der Kachel und beim
  /// Tipp auf ihre Zeile.
  final VoidCallback? onEditCue;

  HabitGoal? get _goal => habit.goal;

  bool get _hatZeile => cue != null || treat != null;

  /// Woran ein Test die Zeile mit den Tagen findet.
  static Key tageKey(String habitId) => ValueKey<String>('tage-$habitId');

  @override
  Widget build(BuildContext context) {
    final goal = _goal;
    final hatZeitziel = goal?.kind == HabitGoalKind.zeit && hatTimer;
    final timer = hatZeitziel && !isChecked;
    final zeigtMenge = goal != null && !isChecked && !hatZeitziel;

    final gebietFarbe = switch (habit.area) {
      final SkillArea gebiet => GebietFarbe.papier(gebiet),
      null => null,
    };

    // **Ein Eintrag im Tagebuch** (01.01.2027): Tinte auf der Seite, ohne
    // eigene Fläche. Bis dahin eine Metalltafel.
    return Druck(
      child: Semantics(
        container: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onToggle,
            onLongPress: onEditCue,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 12, 4, 12),
              child: Row(
                children: <Widget>[
                  _CheckMark(
                    isChecked: isChecked,
                    cued: cued,
                    farbe: gebietFarbe,
                    label: habit.name,
                    anker: anker,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          habit.name,
                          style: TextStyle(
                            fontFamily: BuchStil.fliessSchrift,
                            fontFamilyFallback: BuchStil.serifen,
                            fontVariations: BuchStil.gewicht(620),
                            fontSize: 16.5,
                            height: 1.2,
                            color: isChecked
                                ? BuchStil.tinteBlass
                                : BuchStil.tinte,
                            decoration: isChecked
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            decorationColor: BuchStil.tinteBlass,
                          ),
                        ),
                        if (timer) ...<Widget>[
                          const SizedBox(height: 4),
                          HabitCountdown(
                            key: timerKey(habit.id),
                            habit: habit,
                            onDone: onTimerDone,
                            builder: (context, uhr) => _ZielStand(
                              text: uhr.isRunning ? uhr.label : uhr.stand,
                              semanticLabel: uhr.isRunning
                                  ? uhr.semanticLabel
                                  : uhr.stand,
                              laeuft: uhr.isRunning,
                            ),
                          ),
                        ],
                        if (zeigtMenge) ...<Widget>[
                          const SizedBox(height: 4),
                          _ZielStand(
                            text: goal.label,
                            semanticLabel: goal.label,
                          ),
                        ],
                        // **Die Tage stehen immer da** (19.11.2026):
                        // „Täglich“ oder „Mo Mi Fr“, auch erledigt.
                        if (days case final tage?) ...<Widget>[
                          const SizedBox(height: 3),
                          _TageZeile(
                            key: tageKey(habit.id),
                            text: tage,
                            blass: isChecked,
                          ),
                        ],
                        if (!isChecked &&
                            onEditCue != null &&
                            _hatZeile) ...<Widget>[
                          const SizedBox(height: 4),
                          _CueLine(
                            cue: cue,
                            days: null,
                            treat: treat,
                            onTap: onEditCue!,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (streak > 0) ...<Widget>[
                    const SizedBox(width: 8),
                    // Erledigt rückt die Kette hoch: Darunter liegt der
                    // Stempel.
                    Padding(
                      padding: EdgeInsets.only(bottom: isChecked ? 40 : 0),
                      child: _StreakMarke(streak: streak),
                    ),
                  ],
                  const SizedBox(width: 10),
                  Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      RewardLine(
                        xp: xpGain,
                        gold: goldGain,
                        alreadyEarned: isChecked,
                      ),
                      if (isChecked)
                        const Positioned(
                          left: -TagebuchStempel.breite * 0.75,
                          bottom: -8,
                          child: TagebuchStempel(),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Der Stand des Timers von [habitId] auf der Kachel.
  static Key timerKey(String habitId) {
    return ValueKey<String>('timer-oeffnen-$habitId');
  }
}

/// Die Zeile mit Tagen, Auslöser und Belohnung — nur, wenn es davon etwas
/// gibt.
///
/// Eine eigene Tippfläche in der Kachel: Wer sie antippt, will den Satz
/// ändern, nicht abhaken. Ihr eigener [Druck] gewinnt als innerster, die
/// Kachel darum bleibt stehen.
/// Die Tage einer Gewohnheit, mit einem kleinen Kalender davor.
class _TageZeile extends StatelessWidget {
  const _TageZeile({required this.text, required this.blass, super.key});

  final String text;
  final bool blass;

  @override
  Widget build(BuildContext context) {
    final farbe = BuchStil.tinteBlass;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.calendar_month_rounded, size: 13, color: farbe),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: farbe,
            ),
          ),
        ),
      ],
    );
  }
}

class _CueLine extends StatelessWidget {
  const _CueLine({
    required this.cue,
    required this.days,
    required this.treat,
    required this.onTap,
  });

  final String? cue;
  final String? treat;
  final String? days;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = cue;
    final tage = days;
    final danach = treat;

    return Druck(
      child: InkWell(
        onTap: onTap,
        onLongPress: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (tage != null || text != null) _wann(text, tage),
              if (danach != null) ...<Widget>[
                if (tage != null || text != null) const SizedBox(height: 2),
                TreatLine(text: danach, aufPapier: true),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Tage und Auslöser als **ein** Text über zwei Zeilen: Neben Kette und
  /// Knöpfen bleiben der Spalte rund 130 Punkte, und zwei Texte
  /// nebeneinander kürzten den Auslöser auf drei Wörter.
  Widget _wann(String? text, String? tage) {
    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          if (tage != null)
            TextSpan(
              text: text == null ? tage : '$tage  ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          if (text != null) TextSpan(text: text),
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 12, color: BuchStil.tinteBlass),
    );
  }
}

/// Die Belohnung danach mit ihrem Zeichen, dem Geschenk (ADR-0066).
///
/// **Eine Stelle** für Kachel und Startseite, damit das Geschenk überall
/// dasselbe ist.
class TreatLine extends StatelessWidget {
  const TreatLine({
    required this.text,
    this.fontSize = 12,
    this.aufPapier = false,
    super.key,
  });

  static const IconData icon = Icons.redeem_rounded;

  final String text;
  final double fontSize;

  /// Auf einer Buchseite: Tinte statt heller Schrift.
  final bool aufPapier;

  @override
  Widget build(BuildContext context) {
    final farbe = aufPapier ? BuchStil.tinteBlass : Palette.textDim;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: fontSize + 2, color: aufPapier ? farbe : Palette.gold),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            semanticsLabel: 'Danach: $text',
            style: TextStyle(fontSize: fontSize, color: farbe),
          ),
        ),
      ],
    );
  }
}

/// Der Kreis links, der beim Abhaken aufspringt.
///
/// Der Sprung steckt im [HaekchenKreis], nicht in der Kachel: Die Kachel
/// bleibt damit zustandslos, und der Sprung läuft auch dann, wenn der
/// Tracker von woanders geändert wird — vom Timer etwa.
class _CheckMark extends StatelessWidget {
  const _CheckMark({
    required this.isChecked,
    required this.cued,
    required this.farbe,
    required this.label,
    required this.anker,
  });

  final bool isChecked;
  final bool cued;

  /// Die Farbe des Gebiets für den offenen Ring.
  final Color? farbe;
  final String label;
  final String? anker;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: isChecked,
      label: <String>[
        label,
        if (cued) 'jetzt dran',
        if (anker case final name?) 'nach $name',
      ].join(', '),
      child: HaekchenKreis(
        isChecked: isChecked,
        size: 30,
        offenFarbe: cued ? Palette.akzentPapier : farbe ?? BuchStil.tinteBlass,
        fertigFarbe: Palette.akzentPapier,
      ),
    );
  }
}

/// Was ein Häkchen einbringt — oder eingebracht hat: **groß, rechts auf der
/// Kachel, Erfahrung grün über Gold gelb**.
///
/// **Sie steht auf jeder Kachel, nicht nur nach dem Tippen.** Eine
/// Rückmeldung, die erst nach der Tat kommt, kann nicht zur Tat bewegen;
/// die Zahl vorher ist der Grund, die Zahl danach die Bestätigung.
class RewardLine extends StatelessWidget {
  const RewardLine({
    required this.xp,
    required this.gold,
    this.alreadyEarned = false,
    super.key,
  });

  /// So groß, dass die helleren Farben aus [Palette] lesbar bleiben.
  static const double schrift = 15;

  final int xp;
  final int gold;

  /// Ob es schon geholt ist. Dann stehen die Zahlen gedämpft da: Das
  /// Angebot ist eingelöst.
  final bool alreadyEarned;

  @override
  Widget build(BuildContext context) {
    final farbe = alreadyEarned ? BuchStil.tinteBlass : BuchStil.tinte;

    return Semantics(
      label: alreadyEarned
          ? 'Heute geholt: $xp Erfahrung und $gold Gold'
          : 'Bringt $xp Erfahrung und $gold Gold',
      // Ein Kasten aus Tinte, wie in Frederiks Entwurf.
      child: Container(
        padding: const EdgeInsets.fromLTRB(7, 5, 6, 5),
        decoration: BoxDecoration(
          color: BuchStil.kastenGrund.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: BuchStil.kastenRand, width: 1.2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text('+$xp', style: _stil(farbe)),
                const SizedBox(width: 4),
                Icon(Icons.auto_awesome, size: schrift, color: farbe),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text('+$gold', style: _stil(farbe)),
                const SizedBox(width: 4),
                const GoldIcon(size: schrift),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static TextStyle _stil(Color farbe) {
    return TextStyle(
      fontSize: schrift,
      fontWeight: FontWeight.w800,
      color: farbe,
    );
  }
}

/// Die Kette in Tagen, mit ihrer Flamme (ADR-0092).
///
/// Sie ist der Grund, morgen wiederzukommen. Ohne laufende Kette erscheint
/// sie gar nicht — „noch keine Streak" ist eine Null, die niemand lesen
/// muss.
class _StreakMarke extends StatelessWidget {
  const _StreakMarke({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: streak == 1 ? '1 Tag am Stück' : '$streak Tage am Stück',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.local_fire_department,
            size: 16,
            color: BuchStil.tinte,
          ),
          const SizedBox(width: 2),
          Text(
            '$streak',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: BuchStil.tinte,
            ),
          ),
        ],
      ),
    );
  }
}

/// Das Tagesziel unter dem Namen: „5 Gläser“, „0 von 2 Minuten“ oder die
/// Restzeit.
class _ZielStand extends StatelessWidget {
  const _ZielStand({
    required this.text,
    required this.semanticLabel,
    this.laeuft = false,
  });

  final String text;
  final String semanticLabel;

  /// Ob gerade ein Timer läuft — dann steht die Zahl kräftig da.
  final bool laeuft;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      semanticsLabel: semanticLabel,
      style: TextStyle(
        fontSize: 13,
        fontWeight: laeuft ? FontWeight.bold : FontWeight.w600,
        color: laeuft ? Palette.akzentPapier : BuchStil.tinteBlass,
        fontFeatures: Schrift.tabelle,
      ),
    );
  }
}
