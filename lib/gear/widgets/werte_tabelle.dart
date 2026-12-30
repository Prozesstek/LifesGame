import 'package:flutter/material.dart';

import '../../ui/palette.dart';
import '../../ui/schrift.dart';
import '../copy_text.dart';

/// Die Werte eines Stücks als Tabelle: Name, Zahl und der Unterschied zum
/// Getragenen, grün besser, rot schlechter.
///
/// **Jede Spalte ist linksbündig** (Frederik, 30.12.2026: „sieht sauberer
/// aus“) — die Pluszeichen stehen untereinander. Eine Stelle für das Blatt
/// eines Stücks, die Tafel im Laden und die erste Beute.
///
/// So breit wie ihr Inhalt (AktivesBrett, 13.11.2026: „sehr weit weg
/// voneinander“); wird es eng, kürzt der Name.
class WerteTabelle extends StatelessWidget {
  const WerteTabelle({
    required this.zeilen,
    this.groesse = 13,
    this.abstand = 3,
    super.key,
  });

  final List<StatLine> zeilen;
  final double groesse;

  /// Luft über und unter jeder Zeile.
  final double abstand;

  @override
  Widget build(BuildContext context) {
    final zahl = TextStyle(
      fontFeatures: Schrift.tabelle,
      fontSize: groesse,
      fontWeight: FontWeight.bold,
      color: Palette.text,
    );
    Widget zelle(String text, TextStyle stil, {double links = 0}) => Padding(
      padding: EdgeInsets.fromLTRB(links, abstand, 0, abstand),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: stil,
      ),
    );

    return Table(
      defaultColumnWidth: const IntrinsicColumnWidth(),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: <TableRow>[
        for (final zeile in zeilen)
          TableRow(
            children: <Widget>[
              zelle(
                zeile.label,
                TextStyle(fontSize: groesse, color: Palette.textDim),
              ),
              zelle(zeile.zahlText, zahl, links: groesse),
              zelle(
                zeile.diffZahl,
                zahl.copyWith(
                  color: switch (zeile.diff) {
                    null || 0 => Palette.muted,
                    > 0 => Palette.success,
                    _ => Palette.enemy,
                  },
                ),
                links: groesse * 0.8,
              ),
            ],
          ),
      ],
    );
  }
}
