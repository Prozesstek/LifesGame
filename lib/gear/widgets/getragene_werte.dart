import 'package:flutter/material.dart';
import 'package:gear/gear.dart';
import 'package:habits/habits.dart';

import '../../habits/stat_icon.dart';
import '../../ui/holz.dart';
import '../../ui/palette.dart';
import '../../ui/schrift.dart';
import '../copy_text.dart';

/// **Was die angelegte Ausrüstung zusammen bringt** (AktivesBrett,
/// 30.11.2026): unter der Figur, über dem Set — je Wert Zeichen, Name und
/// Zahl rechtsbündig, zwei Spalten. Die vier Kampfwerte stehen immer da, Mana,
/// Regeneration und Abklingzeit, sobald etwas sie bringt.
///
/// Rechnet nichts: [Loadout.bonus] summiert, [CopyText.summe] beschriftet.
class GetrageneWerte extends StatelessWidget {
  const GetrageneWerte({required this.bonus, super.key});

  final GearBonus bonus;

  static Widget zeichen(GearWert? wert) {
    const groesse = 18.0;
    return switch (wert) {
      GearWert.angriff => const StatIcon(HabitStat.staerke, size: groesse),
      GearWert.staerke => const StatIcon(HabitStat.klarheit, size: groesse),
      GearWert.leben => const StatIcon(HabitStat.ausdauer, size: groesse),
      GearWert.abwehr => const StatIcon(HabitStat.disziplin, size: groesse),
      GearWert.mana => const Icon(
        Icons.water_drop_rounded,
        size: groesse,
        color: Palette.gebietGeist,
      ),
      GearWert.regeneration => const Icon(
        Icons.autorenew_rounded,
        size: groesse,
        color: Palette.gebietGeist,
      ),
      GearWert.abklingzeit || null => const Icon(
        Icons.hourglass_bottom_rounded,
        size: groesse,
        color: Palette.textDim,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final zeilen = CopyText.summe(bonus);
    return HolzKarte(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        children: <Widget>[
          for (var i = 0; i < zeilen.length; i += 2)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
              child: Row(
                children: <Widget>[
                  Expanded(child: _Zelle(zeilen[i])),
                  const SizedBox(width: 12),
                  Expanded(
                    child: i + 1 < zeilen.length
                        ? _Zelle(zeilen[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Zelle extends StatelessWidget {
  const _Zelle(this.zeile);

  final StatLine zeile;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: zeile.valueText,
      excludeSemantics: true,
      child: Row(
        children: <Widget>[
          GetrageneWerte.zeichen(zeile.wert),
          const SizedBox(width: 6),
          // Der Name nimmt den Platz, die Zahl steht rechts am Rand der
          // Spalte — so stehen die Zahlen untereinander (AktivesBrett).
          Expanded(
            child: Text(
              zeile.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Palette.text),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            zeile.zahlText,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontFeatures: Schrift.tabelle,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Palette.text,
            ),
          ),
        ],
      ),
    );
  }
}
