import 'package:flutter/material.dart';
import 'package:gear/gear.dart';

import '../../ui/palette.dart';
import '../copy_text.dart';
import 'werte_tabelle.dart';

/// Die Werte eines Exemplars untereinander (`WerteTabelle`), darunter die
/// Qualität des Wurfs — im Blatt der ersten Beute. Die Tabelle steht dort
/// in der Mitte, ihre Spalten sind trotzdem linksbündig.
class CopyStats extends StatelessWidget {
  const CopyStats({required this.copy, this.worn, super.key});

  final GearCopy copy;

  /// Was auf dem Platz getragen wird. Null: kein Vergleich.
  final GearCopy? worn;

  @override
  Widget build(BuildContext context) {
    final gut = CopyText.isGoodRoll(copy);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        WerteTabelle(zeilen: CopyText.lines(copy, worn: worn), abstand: 1),
        const SizedBox(height: 2),
        Text(
          CopyText.qualitaet(copy),
          style: TextStyle(
            fontSize: 11,
            color: gut ? Palette.accent : Palette.muted,
            fontWeight: gut ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
