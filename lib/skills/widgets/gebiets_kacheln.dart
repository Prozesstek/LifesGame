import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habits/habits.dart';
import 'package:progression/progression.dart';

import '../../ui/aufstieg.dart';
import '../../ui/beute_flug.dart';
import '../../ui/druck.dart';
import '../../ui/gebiets_tafel.dart';
import '../../ui/palette.dart';
import '../gebiet_farbe.dart';
import '../gebiet_zeichen.dart';
import '../skills_provider.dart';
import 'gebiet_erklaerung.dart';

/// **Die vier Gebiete oben auf dem Gewohnheiten-Bildschirm**, jedes in
/// seiner Farbe: Zeichen, Stufe, Name, Balken (ADR-0092). Ein Tipp sagt,
/// wie viel bis zur nächsten Stufe fehlt.
///
/// **Jede Kachel ist ein eigenes Flugziel**: Die Funken eines Häkchens
/// fliegen in die Kachel seines Gebiets, nicht in einen Balken, der
/// erst dafür einblendet. Wie die Leiste zeigt sie, was **angekommen**
/// ist.
class GebietsKacheln extends ConsumerWidget {
  const GebietsKacheln({super.key});

  /// Die Kachel von [area], zum Finden in Tests.
  static Key keyFor(SkillArea area) {
    return ValueKey<String>('gebiets-kachel-${area.name}');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skills = ref.watch(skillsProvider);
    final zuletzt = ref.watch(zuletztGebietProvider);
    final unterwegs = AufstiegHost.maybeOf(context)?.unterwegs(FlugZiel.gebiet);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final area in SkillArea.values) ...<Widget>[
          if (area != SkillArea.values.first) const SizedBox(width: 6),
          Expanded(
            child: _Kachel(
              key: keyFor(area),
              area: area,
              skill: skills.of(area),
              // Nur die eine, in die gerade geflogen wird.
              unterwegs: area == zuletzt ? unterwegs : null,
              fliegtHierher: area == zuletzt,
            ),
          ),
        ],
      ],
    );
  }
}

class _Kachel extends StatelessWidget {
  const _Kachel({
    required this.area,
    required this.skill,
    required this.unterwegs,
    required this.fliegtHierher,
    super.key,
  });

  final SkillArea area;
  final SkillLevel skill;
  final ValueListenable<int>? unterwegs;
  final bool fliegtHierher;

  static const double _nameHoehe = 15;

  @override
  Widget build(BuildContext context) {
    final farbe = GebietFarbe.leder(area);
    final stand = unterwegs;

    // **Ein Tipp erklärt das Gebiet** (19.11.2026) — vorher stand dort
    // nur, wie viel Erfahrung bis zur nächsten Stufe fehlt.
    return Druck(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => GebietErklaerung.zeige(context, area: area, skill: skill),
        child: FlugZielMarke(
          ziel: FlugZiel.gebiet,
          fuer: area,
          pulst: fliegtHierher,
          staerke: 0.08,
          child: GebietsTafel(
            farbe: farbe,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(9, 9, 9, 10),
              child: stand == null
                  ? _inhalt(skill, farbe)
                  : ValueListenableBuilder<int>(
                      valueListenable: stand,
                      builder: (context, fliegt, _) => _inhalt(
                        // Zwei schnelle Häkchen in zwei Gebieten ziehen
                        // hier die Summe ab; unter null geht es nicht.
                        SkillCurve.levelFor(
                          math.max(0, skill.totalXp - fliegt),
                        ),
                        farbe,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _inhalt(SkillLevel stufe, Color farbe) {
    return Semantics(
      label: '${area.label}, Stufe ${stufe.level}',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(gebietZeichen(area), size: 21, color: farbe),
              const SizedBox(width: 4),
              Text(
                '${stufe.level}',
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 19,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  color: Palette.textOnDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          // Die Namen sind verschieden lang; keiner wird abgeschnitten.
          // Feste Höhe, sonst wäre die Kachel mit dem langen Namen niedriger.
          SizedBox(
            height: _nameHoehe,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                area.label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: farbe,
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          // Kürzer als die Tafel, damit er die Runen in den Ecken nicht
          // berührt.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: KapselBalken(anteil: stufe.ratio, farbe: farbe),
          ),
        ],
      ),
    );
  }
}
