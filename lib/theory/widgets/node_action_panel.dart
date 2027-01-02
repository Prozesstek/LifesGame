import 'package:flutter/material.dart';
import 'package:theory/theory.dart';

import '../../ui/holz.dart';
import '../../ui/palette.dart';
import 'node_state.dart';
import 'tree_overview.dart';

/// Was mit dem gewählten Buch geschehen soll.
enum NodeAction { read, open }

/// **Die Leiste unten** (ADR-0112): das gewählte Buch mit vollem Titel und
/// einem Satz, daneben der eine Knopf.
///
/// **Antippen und Öffnen sind zwei Dinge, weil ein Knoten zwei Dinge
/// ist:** ein Ort im Baum und eine Seite zum Lesen. Lägen beide auf
/// derselben Geste, gäbe man beim Erkunden versehentlich Punkte aus
/// (ADR-0026). Bis ADR-0112 stand der Knopf über dem Startknoten; dort
/// liegen jetzt Bücher, und unten ist er beim Daumen.
///
/// Bei *zu teuer* und *unerreichbar* steht hier ein Satz statt eines
/// Knopfes. Ein grauer Knopf, der nichts tut, ist die schlechtere Antwort
/// auf „warum geht das nicht".
class NodeActionPanel extends StatelessWidget {
  const NodeActionPanel({
    required this.node,
    required this.state,
    required this.availablePoints,
    required this.onAction,
    super.key,
  });

  final TheoryNode node;
  final NodeState state;
  final int availablePoints;
  final ValueChanged<NodeAction> onAction;

  @override
  Widget build(BuildContext context) {
    return HolzKarte(
      // Deckend: Darunter liegt das Schild des Pults.
      color: Palette.surface.withValues(alpha: 1),
      padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  node.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Palette.text,
                    fontSize: 15,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _hinweis ?? node.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Palette.textDim,
                    fontSize: 12.5,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
          if (_knopf case final Widget knopf) ...<Widget>[
            const SizedBox(width: 10),
            knopf,
          ],
        ],
      ),
    );
  }

  String? get _hinweis => switch (state) {
    NodeState.tooExpensive =>
      'Du brauchst ${node.cost == 1 ? "einen Punkt" : "${node.cost} Punkte"}'
          ' — du hast $availablePoints. Jeder Aufstieg gibt einen.',
    NodeState.unreachable => 'Erst das Buch davor öffnen.',
    _ => null,
  };

  Widget? get _knopf => switch (state) {
    // Nachlesen geht immer, steht aber nicht als Aufforderung da.
    NodeState.passed => TextButton(
      onPressed: () => onAction(NodeAction.read),
      child: const Text('Nachlesen'),
    ),
    NodeState.open => FilledButton(
      onPressed: () => onAction(NodeAction.read),
      child: const Text('Lesen'),
    ),
    NodeState.affordable => FilledButton(
      onPressed: () => onAction(NodeAction.open),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Text('Öffnen'),
          const SizedBox(width: 8),
          PunktPreis(cost: node.cost),
        ],
      ),
    ),
    NodeState.tooExpensive || NodeState.unreachable => null,
  };
}
