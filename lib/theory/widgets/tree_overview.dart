import 'package:flutter/material.dart';
import 'package:theory/theory.dart';

import '../../skills/gebiet_farbe.dart';
import '../../ui/druck.dart';
import '../../ui/holz.dart';
import '../../ui/palette.dart';
import 'node_icon.dart';
import 'node_state.dart';
import 'theorie_buch.dart';

/// Der Überblick über dem Baum (ADR-0056): vier Gebiete mit ihrem Stand,
/// antippen springt hin. Jede Kachel in der Farbe ihres Gebiets.
///
/// **Ersetzt die vier Punkte.** Die sagten, auf welcher Seite man ist,
/// aber nicht, wie weit man dort ist — dafür musste man jedes Gebiet
/// einzeln ansehen.
class AreaProgressRow extends StatelessWidget {
  const AreaProgressRow({
    required this.areas,
    required this.current,
    required this.onSelect,
    super.key,
  });

  /// Je Gebiet der Knoten und sein Stand, mit sich selbst gezählt.
  final List<(TheoryNode, ({int passed, int total}))> areas;
  final int current;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (var i = 0; i < areas.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 5),
          Expanded(
            child: _AreaTile(
              node: areas[i].$1,
              stand: areas[i].$2,
              selected: i == current,
              onTap: () => onSelect(i),
            ),
          ),
        ],
      ],
    );
  }
}

class _AreaTile extends StatelessWidget {
  const _AreaTile({
    required this.node,
    required this.stand,
    required this.selected,
    required this.onTap,
  });

  final TheoryNode node;
  final ({int passed, int total}) stand;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final anteil = stand.total == 0 ? 0.0 : stand.passed / stand.total;
    final fertig = stand.total > 0 && stand.passed >= stand.total;
    final gebiet = GebietFarbe.vonWurzel(node.id, dunkel: true);
    final farbe = selected ? gebiet : Palette.textOnDarkDim;

    return Semantics(
      button: true,
      selected: selected,
      label: '${node.name}, ${stand.passed} von ${stand.total}',
      child: Druck(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.fromLTRB(5, 5, 5, 6),
            decoration: BoxDecoration(
              color: Color.lerp(
                Palette.background,
                gebiet,
                selected ? 0.28 : 0.08,
              )!.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: selected ? gebiet : gebiet.withValues(alpha: 0.35),
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    node.name,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? Palette.textOnDark
                          : Palette.textOnDarkDim,
                    ),
                  ),
                ),
                const SizedBox(height: 1),
                Row(
                  children: <Widget>[
                    Icon(iconForNode(node.iconId), size: 14, color: gebiet),
                    const SizedBox(width: 4),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${stand.passed}/${stand.total}',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: fertig ? Palette.goldOnDark : farbe,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: anteil,
                    minHeight: 4,
                    backgroundColor: Palette.textOnDarkDim.withValues(
                      alpha: 0.25,
                    ),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      fertig ? Palette.goldOnDark : gebiet,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// „Weiterlesen: …“ — die Seite, die offen und noch nicht gelesen ist,
/// einen Tipp entfernt (ADR-0056).
///
/// Der Baum bleibt eine Wahl; wer nicht wählen will, muss es nicht.
///
/// **Mit [cost] ist es ein Vorschlag, der etwas kostet** (ADR-0070): Der
/// Knoten ist noch zu, und der Tipp öffnet ihn. Dann steht der Preis
/// davor, mit dem Zeichen der Punkte.
class ContinueReadingTile extends StatelessWidget {
  const ContinueReadingTile({
    required this.node,
    required this.farbe,
    required this.onTap,
    this.cost,
    this.grund,
    this.gross = false,
    this.mittig = false,
    this.titel,
    this.aufSchild = false,
    super.key,
  });

  /// Was statt des Namens des Knotens dasteht — im Einstieg sagen die
  /// Gebiete, was man davon hat (`EinstiegNamen`).
  final String? titel;

  /// Auf dem Messingschild im Bogen: ohne eigene Fläche.
  final bool aufSchild;

  final TheoryNode node;

  /// Der Name in der Mitte, ohne Pfeil — im Einstieg, wo die ganze Zeile
  /// der Knopf ist (Frederik, 07.11.2026).
  final bool mittig;

  /// Groß für den Einstieg in die Theorie (03.11.2026): eine Zeile je
  /// Seite, mitten auf dem Bildschirm.
  final bool gross;

  /// Warum diese Seite vorgeschlagen wird — es steht als Zeichen vorn
  /// (`VorschlagZeichen`). Ohne Grund das Buch.
  final TheoryVorschlagGrund? grund;

  /// Die Farbe des Gebiets der Seite, auf dem Grund — nicht unbedingt des
  /// Gebiets, das gerade offen ist: Der Vorschlag kann woanders liegen.
  final Color farbe;

  final VoidCallback onTap;

  /// Was der Tipp kostet, oder null, wenn der Knoten schon offen ist.
  final int? cost;

  @override
  Widget build(BuildContext context) {
    final preis = cost;
    final warum = grund;
    final vorn = warum == null ? '' : '${VorschlagZeichen.wortOf(warum)}. ';
    final was = preis == null
        ? 'Weiterlesen: ${node.name}'
        : 'Öffnen und lesen: ${node.name}, kostet $preis '
              '${preis == 1 ? 'Punkt' : 'Punkte'}';

    return Semantics(
      button: true,
      label: vorn + was,
      child: Druck(
        child: Material(
          color: aufSchild ? Colors.transparent : farbe.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: gross
                  ? const EdgeInsets.symmetric(horizontal: 14, vertical: 16)
                  : aufSchild
                  ? const EdgeInsets.symmetric(horizontal: 4, vertical: 4)
                  : const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: mittig
                  ? _Mittig(
                      zeichen: warum == null
                          ? Icons.menu_book_rounded
                          : VorschlagZeichen.of(warum),
                      name: titel ?? node.name,
                      farbe: farbe,
                      preis: preis,
                    )
                  : Row(
                      children: <Widget>[
                        Icon(
                          warum == null
                              ? Icons.menu_book_rounded
                              : VorschlagZeichen.of(warum),
                          size: gross ? 26 : 18,
                          color: farbe,
                        ),
                        SizedBox(width: gross ? 12 : 8),
                        Expanded(
                          // Buch, Name, Pfeil — „Weiterlesen“ sagt das Buch.
                          child: Text(
                            node.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: gross ? 18 : 13,
                              color: Palette.textOnDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (preis != null) ...<Widget>[
                          const SizedBox(width: 8),
                          PunktPreis(cost: preis),
                          const SizedBox(width: 6),
                        ],
                        // Nicht der Pfeil des Gebietswechsels: Dieser führt in
                        // eine Seite, jener zum nächsten Gebiet.
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: gross ? 24 : 18,
                          color: farbe,
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Eine Zeile des Einstiegs: Zeichen links, Preis rechts, der Name genau
/// in der Mitte der Zeile — nicht in der Mitte dessen, was übrig bleibt.
class _Mittig extends StatelessWidget {
  const _Mittig({
    required this.zeichen,
    required this.name,
    required this.farbe,
    required this.preis,
  });

  final IconData zeichen;
  final String name;
  final Color farbe;
  final int? preis;

  /// So viel Platz bleibt links und rechts für Zeichen und Preis.
  static const double seite = 44;

  @override
  Widget build(BuildContext context) {
    final kosten = preis;
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Align(
          alignment: Alignment.centerLeft,
          child: Icon(zeichen, size: 26, color: farbe),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: seite),
          child: Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              color: Palette.textOnDark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (kosten != null)
          Align(
            alignment: Alignment.centerRight,
            child: PunktPreis(cost: kosten),
          ),
      ],
    );
  }
}

/// Welches Zeichen zu welchem Grund eines Vorschlags gehört — **eine
/// Tabelle**. Das Wort steht nur für den Vorleser (ADR-0060).
abstract final class VorschlagZeichen {
  static IconData of(TheoryVorschlagGrund grund) => switch (grund) {
    TheoryVorschlagGrund.offen => Icons.menu_book_rounded,
    TheoryVorschlagGrund.grundlagen => Icons.school_rounded,
    TheoryVorschlagGrund.weiter => Icons.subdirectory_arrow_right_rounded,
    TheoryVorschlagGrund.gewohnheiten => Icons.task_alt_rounded,
    TheoryVorschlagGrund.neuesGebiet => Icons.explore_rounded,
  };

  static String wortOf(TheoryVorschlagGrund grund) => switch (grund) {
    TheoryVorschlagGrund.offen => 'Schon offen',
    TheoryVorschlagGrund.grundlagen => 'Die Grundlagen',
    TheoryVorschlagGrund.weiter => 'Weiter, wo du warst',
    TheoryVorschlagGrund.gewohnheiten => 'Passt zu deinen Gewohnheiten',
    TheoryVorschlagGrund.neuesGebiet => 'Ein neues Gebiet',
  };
}

/// Der Preis eines Knotens: das Zeichen der Punkte und die Zahl — wie im
/// [PointsChip], nur ohne Rahmen. Eine Stelle für „Weiterlesen“ im Baum
/// und für den Knopf nach einer Seite.
class PunktPreis extends StatelessWidget {
  const PunktPreis({required this.cost, this.color, super.key});

  final int cost;

  /// Standard ist das Gold für Leder.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final farbe = color ?? Palette.goldOnDark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.hexagon_rounded, size: 15, color: farbe),
        const SizedBox(width: 3),
        Text(
          '$cost',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: farbe,
          ),
        ),
      ],
    );
  }
}

/// Die Legende: was die Zeichen an den Knoten bedeuten (ADR-0056).
///
/// Zeigt **dieselben** Bücher wie das Regal ([TheorieBuch]) — eine
/// zweite Zeichnung davon liefe irgendwann auseinander —, in der Farbe
/// des Gebiets [rootId], aus dem sie geöffnet wurde.
Future<void> showTreeLegend(BuildContext context, {required String rootId}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (_) => HolzBlatt(child: _Legende(rootId: rootId)),
  );
}

class _Legende extends StatelessWidget {
  const _Legende({required this.rootId});

  final String rootId;

  static const List<(NodeState, bool, String)>
  _eintraege = <(NodeState, bool, String)>[
    (NodeState.passed, false, 'Gelesen und bestanden'),
    (NodeState.passed, true, 'Gelesen — und alles darunter auch'),
    (NodeState.open, false, 'Geöffnet, noch zu lesen'),
    (NodeState.affordable, false, 'Für einen Punkt zu öffnen'),
    (
      NodeState.tooExpensive,
      false,
      'Erreichbar, aber noch kein Punkt frei — kommt mit dem nächsten Level',
    ),
    (NodeState.unreachable, false, 'Erst etwas darunter öffnen'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Was die Bücher bedeuten',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Palette.text,
            ),
          ),
          const SizedBox(height: 12),
          for (final (state, fertig, text) in _eintraege)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 58,
                    child: TheorieBuch(
                      state: state,
                      iconId: 'body',
                      einband: GebietFarbe.einband(rootId),
                      licht: GebietFarbe.vonWurzel(rootId, dunkel: true),
                      fertig: fertig,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      text,
                      style: const TextStyle(fontSize: 13, color: Palette.text),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: <Widget>[
                SizedBox(width: 58, child: TheorieBuch.staubig()),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Inhalt folgt',
                    style: TextStyle(fontSize: 13, color: Palette.text),
                  ),
                ),
              ],
            ),
          ),
          const Text(
            '„2 / 5“ auf dem Schild: So viel ist darunter gelesen.',
            style: TextStyle(fontSize: 12, height: 1.4, color: Palette.textDim),
          ),
        ],
      ),
    );
  }
}
