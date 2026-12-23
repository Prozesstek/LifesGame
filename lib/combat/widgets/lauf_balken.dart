import 'dart:math' as math;

import 'package:action_combat/action_combat.dart';
import 'package:flutter/material.dart';
import 'package:progression/progression.dart';

import '../../action/action_sprites.dart';
import '../../action/boss_text.dart';
import '../../sammlung/figur_bild.dart';
import '../../ui/holz.dart';
import '../../ui/level_abzeichen.dart';
import '../../ui/palette.dart';
import '../../ui/sprung.dart';

/// Wie weit ein verlorener Lauf kam: was der Boss noch an Leben hatte —
/// oder, wenn er nie dastand, wie viele Gegner gefallen sind.
class LaufWeite {
  const LaufWeite.boss(BossKind this.boss, this.anteil)
    : besiegt = 0,
      gegner = 0;

  const LaufWeite.gegner(this.besiegt, this.gegner)
    : boss = null,
      anteil = gegner == 0 ? 0 : besiegt / gegner;

  /// Aus der Welt gelesen, nicht gerechnet: Stand der Boss am Ende noch,
  /// zählt sein Leben, sonst die Gefallenen.
  factory LaufWeite.aus(ActionWorld welt) {
    final boss = welt.bossView;
    return boss == null
        ? LaufWeite.gegner(welt.kills, welt.totalEnemies)
        : LaufWeite.boss(welt.bossKind, boss.hpRatio);
  }

  /// Der Boss, wenn der Held ihn erreicht hat.
  final BossKind? boss;

  /// Beim Boss das Leben, das ihm blieb, sonst der Anteil der Gefallenen.
  final double anteil;
  final int besiegt;
  final int gegner;

  /// „Noch 18 %“ — aufgerundet, ein lebender Boss hat nie „noch 0 %“.
  String get text => boss == null
      ? '$besiegt / $gegner erledigt'
      : 'Noch ${math.max(1, (anteil * 100).ceil())} %';
}

/// Der Balken zu [LaufWeite]: Beim Boss läuft er von voll herunter bis zu
/// dem, was blieb — so sieht man, was man geschafft hat.
class LaufWeiteBalken extends StatelessWidget {
  const LaufWeiteBalken({required this.weite, required this.ablauf, super.key});

  final LaufWeite weite;

  /// Der Ablauf des Blatts, 0 bis 1.
  final Animation<double> ablauf;

  @override
  Widget build(BuildContext context) {
    final boss = weite.boss;
    final name = boss == null ? null : BossText.nameOf(boss);
    return Semantics(
      label: name == null ? weite.text : '$name: ${weite.text} Leben',
      excludeSemantics: true,
      child: SizedBox(
        height: boss == null ? 40 : 58,
        child: Row(
          children: <Widget>[
            if (boss != null) ...<Widget>[
              FigurBild(figur: GrubeFiguren.forBoss(boss), side: 58),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: AnimatedBuilder(
                animation: ablauf,
                builder: (_, _) {
                  final t = Curves.easeInOutCubic.transform(
                    Sprung.abschnitt(ablauf.value, 0.08, 0.42),
                  );
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              name ?? weite.text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                color: Palette.textDim,
                              ),
                            ),
                          ),
                          if (boss != null)
                            Opacity(
                              opacity: Sprung.abschnitt(
                                ablauf.value,
                                0.36,
                                0.46,
                              ),
                              child: Text(
                                weite.text,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: Palette.enemy,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      HolzBalken(
                        value: boss == null
                            ? weite.anteil * t
                            : 1 - (1 - weite.anteil) * t,
                        color: boss == null
                            ? Palette.accentOnDark
                            : Palette.enemyOnDark,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Der Balken der Erfahrung im Siegerblatt: füllt sich von [vorher] um
/// [dazu]; steigt dabei das Level, springt das Abzeichen auf.
class LevelFortschritt extends StatelessWidget {
  const LevelFortschritt({
    required this.vorher,
    required this.dazu,
    required this.ablauf,
    super.key,
  });

  /// Die Erfahrung vor dem Lauf und was er gebracht hat.
  final int vorher;
  final int dazu;
  final Animation<double> ablauf;

  /// Von wann bis wann er sich füllt, als Anteil des Ablaufs.
  static const double von = 0.25;
  static const double bis = 0.65;

  /// Der Stand, wenn [t] (0 bis 1) der Erfahrung angekommen ist.
  PlayerLevel standBei(double t) =>
      LevelCurve.levelFor(vorher + (dazu * t).round());

  @override
  Widget build(BuildContext context) {
    final ende = standBei(1);
    final start = standBei(0).level;
    return Semantics(
      label:
          'Level ${ende.level}, ${ende.xpIntoLevel} von ${ende.xpForLevel} '
          'Erfahrung',
      excludeSemantics: true,
      child: SizedBox(
        height: 36,
        child: AnimatedBuilder(
          animation: ablauf,
          builder: (_, _) {
            final t = Curves.easeInOut.transform(
              Sprung.abschnitt(ablauf.value, von, bis),
            );
            final stand = standBei(t);
            // Seit dem Aufstieg: Ab hier federt das Abzeichen nach.
            final gestiegen = stand.level > start;
            final seit = gestiegen
                ? Sprung.abschnitt(ablauf.value, bis, 1)
                : 0.0;
            return Row(
              children: <Widget>[
                Transform.scale(
                  scale: gestiegen ? Sprung.stoss(seit, hoehe: 0.6) : 1,
                  child: LevelAbzeichen(level: stand.level, size: 36),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HolzBalken(
                    value: stand.ratio,
                    zoom: 2,
                    color: gestiegen
                        ? Palette.goldOnDark
                        : Palette.accentOnDark,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
