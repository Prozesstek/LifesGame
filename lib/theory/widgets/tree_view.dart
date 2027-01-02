import 'package:flutter/material.dart';
import 'package:habits/habits.dart';
import 'package:theory/theory.dart';

import '../../home/erster_start.dart';
import '../../mentor/zeigefinger.dart';
import '../../skills/gebiet_farbe.dart';
import '../../ui/druck.dart';
import '../../ui/holz.dart';
import '../../ui/laden_holz.dart';
import '../../ui/palette.dart';
import 'buch_knoten.dart';
import 'messing_schild.dart';
import 'node_action_panel.dart';
import 'node_icon.dart';
import 'node_state.dart';
import 'regal_layout.dart';
import 'regal_licht.dart';
import 'regal_wurzeln.dart';
import 'theorie_buch.dart';
import 'tree_overview.dart';

/// Ein Gebiet der Theorie als Bücherregal (ADR-0112).
///
/// Unten auf dem Pult das Buch, an dem man gerade steht, darüber genau
/// **eine** Ebene seiner Kinder (ADR-0026), jedes ein Buch auf dem Brett.
/// Wurzeln führen vom Pult hinauf.
///
/// **Kein `InteractiveViewer`.** Solange das Bild frei verschiebbar war,
/// war ein Wisch nach links zweideutig: Bild bewegen oder Gebiet
/// wechseln? Die Geste gehört dem Gebietswechsel — senkrecht wird
/// gescrollt, waagerecht wird gewechselt.
///
/// Der Bildschirm hält Weg und Wahl nicht selbst: [path] und [selectedId]
/// kommen von außen, damit die Zurück-Geste des Geräts den Weg kennt und
/// ein Gebietswechsel ihn nicht vergisst.
class TreeView extends StatelessWidget {
  const TreeView({
    required this.graph,
    required this.progress,
    required this.availablePoints,
    required this.path,
    required this.selectedId,
    required this.onSelect,
    required this.onEnter,
    required this.onLeave,
    required this.onAction,
    required this.vorschlaege,
    required this.onRead,
    this.skill,
    this.onPrevArea,
    this.onNextArea,
    super.key,
  });

  final TheoryGraph graph;
  final TheoryProgress progress;
  final int availablePoints;

  /// Der Weg von der Wurzel bis zum Buch auf dem Pult. Nie leer.
  final List<String> path;

  /// Das gewählte Buch — eins im Regal oder das auf dem Pult. Seine
  /// Leiste steht unten.
  final String? selectedId;

  /// Ein Buch wählen, oder mit null die Wahl aufheben.
  final ValueChanged<String?> onSelect;

  /// Ein Thema aufs Pult holen — seine Kinder stehen dann im Regal.
  final ValueChanged<TheoryNode> onEnter;

  /// Eine Ebene zurück.
  final VoidCallback onLeave;

  final void Function(TheoryNode node, NodeAction action) onAction;

  /// Was als Nächstes dran sein könnte (ADR-0091). Der erste hängt als
  /// Schild im Bogen, die übrigen hinter der Zahl daneben.
  final List<TheoryVorschlag> vorschlaege;
  final ValueChanged<TheoryStep> onRead;

  /// Der Skill des Gebiets (ADR-0085), am Fuß des Pults.
  final Widget? skill;

  /// Ins Gebiet links bzw. rechts wechseln. Null heisst: dort ist keins.
  ///
  /// **Neben dem Wischen, nicht statt dessen.** Eine Geste, die niemand
  /// vermutet, existiert nicht.
  final VoidCallback? onPrevArea;
  final VoidCallback? onNextArea;

  String get _focusId => path.last;
  String? get _parentId => path.length > 1 ? path[path.length - 2] : null;

  /// Die Farbe des Gebiets dieser Seite: Der Weg beginnt an seiner
  /// Wurzel. Ein Knoten mit zwei Eltern steht hier in der Farbe des
  /// Gebiets, in dem man ihn sieht.
  Color _farbe({required bool dunkel}) =>
      GebietFarbe.vonWurzel(path.first, dunkel: dunkel);

  NodeState _zustand(TheoryNode node) =>
      nodeStateFor(node, graph, progress, availablePoints);

  @override
  Widget build(BuildContext context) {
    final focus = graph.nodeById(_focusId);
    if (focus == null) return const SizedBox.shrink();

    final parent = _parentId == null ? null : graph.nodeById(_parentId!);
    final gewaehlt = selectedId == null ? null : graph.nodeById(selectedId!);

    return Column(
      children: <Widget>[
        Expanded(
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final layout = RegalLayout.of(
                      graph,
                      _focusId,
                      width: constraints.maxWidth,
                      minHeight: constraints.maxHeight,
                      mitWeiterlesen: vorschlaege.isNotEmpty,
                    );

                    // `reverse` setzt den Anfang ans untere Ende: Dort
                    // steht das Pult.
                    return SingleChildScrollView(
                      reverse: true,
                      child: SizedBox.fromSize(
                        size: layout.size,
                        child: _regal(focus, layout),
                      ),
                    );
                  },
                ),
              ),
              if (gewaehlt != null)
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 6,
                  child: NodeActionPanel(
                    node: gewaehlt,
                    state: _zustand(gewaehlt),
                    availablePoints: availablePoints,
                    onAction: (action) => onAction(gewaehlt, action),
                  ),
                ),
            ],
          ),
        ),
        if (parent != null)
          _ParentStrip(
            node: parent,
            farbe: _farbe(dunkel: false),
            onTap: onLeave,
          ),
      ],
    );
  }

  Widget _regal(TheoryNode focus, RegalLayout layout) {
    final farbe = _farbe(dunkel: true);
    final einband = GebietFarbe.einband(path.first);

    return Stack(
      children: <Widget>[
        Positioned.fromRect(
          rect: layout.regal,
          child: Image.asset(
            'assets/Theorie/Regal.webp',
            fit: BoxFit.fill,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
          ),
        ),
        Positioned.fill(child: RegalLicht(layout: layout)),
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: RegalWurzeln(
                layout: layout,
                openIds: progress.openIdsIn(graph),
                farbe: farbe,
              ),
            ),
          ),
        ),
        for (final MapEntry(key: id, value: platz) in layout.positions.entries)
          if (graph.nodeById(id) case final TheoryNode kind)
            Positioned.fromRect(
              rect: knotenFlaeche(platz),
              child: BuchKnoten(
                node: kind,
                state: _zustand(kind),
                farbe: farbe,
                einband: einband,
                platz: platz,
                gewaehlt: kind.id == selectedId,
                below: progress.progressBelow(
                  kind.id,
                  graph,
                  includeSelf: kind.isRoot,
                ),
                onTap: () => _tippe(kind),
              ),
            )
          else if (graph.placeholderById(id)
              case final TheoryPlaceholder angekuendigt)
            Positioned.fromRect(
              rect: knotenFlaeche(platz),
              child: StaubBuch(placeholder: angekuendigt, platz: platz),
            ),
        if (vorschlaege.isNotEmpty)
          Positioned.fromRect(
            rect: layout.weiterlesen,
            child: _Weiterlesen(
              vorschlaege: vorschlaege,
              farbeOf: _farbeVon,
              onRead: onRead,
            ),
          ),
        Positioned.fromRect(
          rect: layout.pult.expandToInclude(layout.pultSchild),
          child: PultBuch(
            node: focus,
            state: _zustand(focus),
            farbe: farbe,
            einband: einband,
            layout: layout,
            gewaehlt: focus.id == selectedId,
            skill: focus.isRoot ? skill : null,
            // Eine Wurzel zählt ihre eigene Seite mit — sie gehört zum
            // Gebiet, und oben im Balken steht dieselbe Zahl (ADR-0056).
            below: progress.progressBelow(
              focus.id,
              graph,
              includeSelf: focus.isRoot,
            ),
            onTap: () => _waehle(focus),
          ),
        ),
        // Links und rechts vom Pult, vor den Türen: dort steht kein Buch.
        _AreaArrow(
          icon: Icons.chevron_left_rounded,
          onTap: onPrevArea,
          left: 4,
          top: layout.punkt(0, _pfeilHoehe).dy - _AreaArrow.size / 2,
        ),
        _AreaArrow(
          icon: Icons.chevron_right_rounded,
          onTap: onNextArea,
          right: 4,
          top: layout.punkt(0, _pfeilHoehe).dy - _AreaArrow.size / 2,
        ),
      ],
    );
  }

  /// Auf dieser Höhe des Regalbilds sitzen die Pfeile.
  static const double _pfeilHoehe = 1128;

  Color _farbeVon(String nodeId) => switch (gebietVon(
    graph,
    nodeId,
    bevorzugt: SkillArea.tryParse(path.first),
  )) {
    final SkillArea g => GebietFarbe.leder(g),
    null => _farbe(dunkel: true),
  };

  /// Ein zweiter Tipp auf dasselbe Buch legt es wieder hin.
  void _waehle(TheoryNode node) =>
      onSelect(node.id == selectedId ? null : node.id);

  /// Ein Thema kommt aufs Pult, ein Buch ohne Kinder bleibt stehen und
  /// wird nur gewählt: Eine leere Ebene zeigte nichts.
  ///
  /// **Kein Tipp öffnet sofort.** Damit gäbe man beim Erkunden
  /// versehentlich Punkte aus (ADR-0026).
  void _tippe(TheoryNode node) {
    final hatKinder =
        graph.childrenOf(node.id).isNotEmpty ||
        graph.placeholdersOf(node.id).isNotEmpty;
    hatKinder ? onEnter(node) : _waehle(node);
  }
}

/// Das Buch auf dem Pult: wo man gerade steht.
class PultBuch extends StatelessWidget {
  const PultBuch({
    required this.node,
    required this.state,
    required this.farbe,
    required this.einband,
    required this.layout,
    required this.gewaehlt,
    required this.below,
    required this.onTap,
    this.skill,
    super.key,
  });

  final TheoryNode node;
  final NodeState state;
  final Color farbe;
  final Color einband;
  final RegalLayout layout;
  final bool gewaehlt;
  final Darunter below;
  final VoidCallback onTap;
  final Widget? skill;

  static const String _pfad = 'assets/Theorie/Pult';

  /// Maße im Bild des Pults (400 × 545).
  static const double _bildBreite = 400;
  static const Offset _deckel = Offset(210, 98);
  static const double _zeichen = 124;

  bool get _offen => state == NodeState.passed || state == NodeState.open;

  @override
  Widget build(BuildContext context) {
    final ganz = layout.pult.expandToInclude(layout.pultSchild);
    final pult = layout.pult.shift(-ganz.topLeft);
    final schild = layout.pultSchild.shift(-ganz.topLeft);
    final m = pult.width / _bildBreite;
    final leder = _offen ? einband : Palette.einbandGesperrt;
    final zeichen = gewaehlt ? _zeichen * 1.08 : _zeichen;

    Widget bild(String name, [Color? f]) => Image.asset(
      '$name.webp',
      fit: BoxFit.fill,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      color: f,
      colorBlendMode: f == null ? null : BlendMode.modulate,
    );

    return Semantics(
      button: true,
      selected: gewaehlt,
      label: '${node.name}, ${knotenZustand(state, below)}',
      child: Druck(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              if (_offen || gewaehlt)
                Positioned.fromRect(
                  rect: Rect.fromCircle(
                    center: pult.topLeft + _deckel * m,
                    radius: pult.width * 0.72,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: <Color>[
                          (gewaehlt ? Palette.goldOnDark : farbe).withValues(
                            alpha: 0.42,
                          ),
                          farbe.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              Positioned.fromRect(rect: pult, child: bild(_pfad)),
              Positioned.fromRect(
                rect: pult,
                child: bild('${_pfad}_Leder', leder),
              ),
              Positioned.fromRect(
                rect: Rect.fromCenter(
                  center: pult.topLeft + _deckel * m,
                  width: zeichen * m,
                  height: zeichen * m,
                ),
                child: NodeZeichen(
                  iconId: node.iconId,
                  farbe: _offen ? Palette.papier : Palette.zeichenGesperrt,
                  schatten: true,
                ),
              ),
              Positioned.fromRect(
                rect: schild,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: KnotenSchild(
                    name: node.regalName,
                    farbe: farbe,
                    below: below,
                    fertig: allesDarunter(state, below),
                    gross: true,
                  ),
                ),
              ),
              if (skill case final Widget s)
                Positioned(
                  left: 0,
                  right: 0,
                  top: schild.bottom + 2,
                  bottom: 2,
                  child: FittedBox(fit: BoxFit.scaleDown, child: s),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// **„Weiterlesen“ im Bogen**: der erste Vorschlag als Schild unter der
/// Laterne. Gibt es mehr (ADR-0091), steht daneben, wie viele — ein Tipp
/// darauf zeigt alle.
class _Weiterlesen extends StatelessWidget {
  const _Weiterlesen({
    required this.vorschlaege,
    required this.farbeOf,
    required this.onRead,
  });

  final List<TheoryVorschlag> vorschlaege;
  final Color Function(String nodeId) farbeOf;
  final ValueChanged<TheoryStep> onRead;

  @override
  Widget build(BuildContext context) {
    final erster = vorschlaege.first;
    final weitere = vorschlaege.length - 1;
    // Auf ihn zeigt der Mentor, solange die erste Seite fehlt (ADR-0079).
    return Zeigefinger(
      schritt: Schritt.ersteSeite,
      child: MessingSchild(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        child: Row(
          children: <Widget>[
            Expanded(child: _kachel(erster, aufSchild: true)),
            if (weitere > 0)
              Semantics(
                button: true,
                label: 'Noch $weitere Vorschläge',
                excludeSemantics: true,
                child: Druck(
                  child: GestureDetector(
                    key: TreeViewKeys.weitere,
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _zeigeAlle(context),
                    child: SizedBox(
                      width: 40,
                      height: double.infinity,
                      child: Center(
                        child: Text(
                          '+$weitere',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Palette.goldOnDark,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _kachel(
    TheoryVorschlag v, {
    bool aufSchild = false,
    VoidCallback? vorher,
  }) => ContinueReadingTile(
    node: v.node,
    grund: v.grund,
    farbe: farbeOf(v.node.id),
    cost: v.step.needsOpening ? v.node.cost : null,
    aufSchild: aufSchild,
    onTap: () {
      vorher?.call();
      onRead(v.step);
    },
  );

  Future<void> _zeigeAlle(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (blatt) => HolzBlatt(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final v in vorschlaege)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _kachel(v, vorher: () => Navigator.of(blatt).pop()),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Woran Tests die Knöpfe ohne Wort finden.
abstract final class TreeViewKeys {
  static const Key weitere = ValueKey<String>('theorie-weitere-vorschlaege');
}

/// Ein Pfeil zum Gebietswechsel, neben dem Startknoten.
///
/// Am Rand der Reihe gibt es kein Gebiet mehr; dann steht der Pfeil
/// blass da, statt zu verschwinden. Ein Knopf, der kommt und geht,
/// laesst die Leiste zappeln -- und man sieht nicht mehr, wo man ist.
class _AreaArrow extends StatelessWidget {
  const _AreaArrow({
    required this.icon,
    required this.onTap,
    required this.top,
    this.left,
    this.right,
  });

  static const double size = 44;

  final IconData icon;
  final VoidCallback? onTap;
  final double top;
  final double? left;
  final double? right;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      child: Opacity(
        opacity: onTap == null ? 0.25 : 1,
        child: Druck(
          enabled: onTap != null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: CustomPaint(
              painter: const KnopfMaler(),
              child: SizedBox(
                width: size,
                height: size,
                child: Icon(icon, size: 26, color: Palette.textOnDark),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Der Elternknoten als flache Fläche unter dem Startknoten.
///
/// **Zurück ist immer sichtbar** (ADR-0026, Punkt 5). Flach und nicht als
/// Blase, weil er kein Ziel ist, sondern ein Weg — sähe er aus wie ein
/// Knoten, wäre unklar, warum ein Druck darauf etwas anderes tut.
class _ParentStrip extends StatelessWidget {
  const _ParentStrip({
    required this.node,
    required this.farbe,
    required this.onTap,
  });

  final TheoryNode node;

  /// Die Farbe des Gebiets, auf Stein — für das Zeichen.
  final Color farbe;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Druck(
      child: Material(
        color: Palette.holzFlaeche,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: Palette.holzLeise,
                ),
                const SizedBox(width: 8),
                Icon(iconForNode(node.iconId), size: 18, color: farbe),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    node.name,
                    semanticsLabel: 'Zurück zu ${node.name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Palette.holzLeise,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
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
