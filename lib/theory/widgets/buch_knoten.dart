import 'package:flutter/material.dart';
import 'package:theory/theory.dart';

import '../../ui/druck.dart';
import '../../ui/palette.dart';
import 'messing_schild.dart';
import 'node_state.dart';
import 'regal_layout.dart';
import 'theorie_buch.dart';

/// Wie viel unter einem Knoten geschafft ist (ADR-0056).
typedef Darunter = ({int passed, int total});

/// Ein Knoten als Buch im Regal (ADR-0112): das Buch in seinem Zustand,
/// darunter das Messingschild mit Namen und Stand.
///
/// Füllt [platz], beides zusammen ist eine Tippfläche.
class BuchKnoten extends StatelessWidget {
  const BuchKnoten({
    required this.node,
    required this.state,
    required this.farbe,
    required this.einband,
    required this.platz,
    required this.gewaehlt,
    required this.onTap,
    this.below,
    super.key,
  });

  final TheoryNode node;
  final NodeState state;

  /// Die Farbe des Gebiets, in dem man den Knoten **sieht** — Schein und
  /// Stand.
  final Color farbe;

  /// Das Leder dazu.
  final Color einband;

  final RegalPlatz platz;
  final bool gewaehlt;
  final VoidCallback onTap;
  final Darunter? below;

  @override
  Widget build(BuildContext context) {
    final zu =
        state == NodeState.unreachable || state == NodeState.tooExpensive;
    return Semantics(
      button: true,
      selected: gewaehlt,
      label: '${node.name}, ${knotenZustand(state, below)}',
      child: Druck(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: _BuchUndSchild(
            platz: platz,
            buch: TheorieBuch(
              state: state,
              iconId: node.iconId,
              einband: einband,
              licht: farbe,
              gewaehlt: gewaehlt,
              fertig: allesDarunter(state, below),
            ),
            schild: KnotenSchild(
              name: node.regalName,
              farbe: farbe,
              below: below,
              blass: zu,
              einzeilig: platz.einzeilig,
              fertig: allesDarunter(state, below),
            ),
          ),
        ),
      ),
    );
  }
}

/// Eine angekündigte Überschrift: ein staubiges Buch ohne Zeichen, mit
/// Sanduhr auf dem Schild (ADR-0050).
///
/// **Nicht antippbar, und deshalb kein [Druck].** Ein Buch, das einsinkt
/// und dann nichts tut, wäre schlimmer als eines, das gar nicht erst so
/// aussieht.
class StaubBuch extends StatelessWidget {
  const StaubBuch({required this.placeholder, required this.platz, super.key});

  final TheoryPlaceholder placeholder;
  final RegalPlatz platz;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${placeholder.title}, Inhalt folgt',
      child: _BuchUndSchild(
        platz: platz,
        buch: const TheorieBuch.staubig(),
        schild: KnotenSchild(
          name: placeholder.title,
          farbe: Palette.textOnDarkDim,
          blass: true,
          folgt: true,
          einzeilig: platz.einzeilig,
        ),
      ),
    );
  }
}

class _BuchUndSchild extends StatelessWidget {
  const _BuchUndSchild({
    required this.platz,
    required this.buch,
    required this.schild,
  });

  final RegalPlatz platz;
  final Widget buch;
  final Widget schild;

  /// Wo beides zusammen auf der Fläche liegt.
  static Rect flaeche(RegalPlatz platz) =>
      platz.buch.expandToInclude(platz.schild);

  @override
  Widget build(BuildContext context) {
    final ecke = flaeche(platz).topLeft;
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned.fromRect(rect: platz.buch.shift(-ecke), child: buch),
        Positioned.fromRect(
          rect: platz.schild.shift(-ecke),
          child: Align(alignment: Alignment.topCenter, child: schild),
        ),
      ],
    );
  }
}

/// Die Fläche, die ein Buch samt Schild einnimmt.
Rect knotenFlaeche(RegalPlatz platz) => _BuchUndSchild.flaeche(platz);

/// Das Schild unter einem Buch. **Wird kleiner, statt überzulaufen**: Der
/// Platz zwischen zwei Brettern wächst nicht mit der Schrift.
class KnotenSchild extends StatelessWidget {
  const KnotenSchild({
    required this.name,
    required this.farbe,
    this.below,
    this.blass = false,
    this.fertig = false,
    this.folgt = false,
    this.gross = false,
    this.einzeilig = false,
    super.key,
  });

  final String name;
  final Color farbe;
  final Darunter? below;
  final bool blass;
  final bool fertig;

  /// Der Inhalt kommt noch: eine Sanduhr statt des Stands.
  final bool folgt;

  /// Auf dem Pult.
  final bool gross;

  /// Alles nebeneinander, für das oberste Brett ([RegalPlatz]).
  final bool einzeilig;

  /// So breit wird der Name, bevor er umbricht.
  static const double _breite = 86;

  @override
  Widget build(BuildContext context) {
    final stand = below;
    final schrift = Text(
      name,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: gross ? 14 : 12,
        height: 1.05,
        fontWeight: FontWeight.w700,
        color: blass ? Palette.textOnDarkDim : Palette.textOnDark,
      ),
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topCenter,
      child: MessingSchild(
        blass: blass,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 36,
            maxWidth: einzeilig
                ? _breite * 2
                : gross
                ? _breite * 1.6
                : _breite,
          ),
          child: Flex(
            direction: einzeilig ? Axis.horizontal : Axis.vertical,
            mainAxisSize: MainAxisSize.min,
            spacing: einzeilig ? 5 : 0,
            children: <Widget>[
              // Nebeneinander muss der Name schrumpfen dürfen; untereinander
              // gibt es keine Höhe, die er sich teilen könnte.
              if (einzeilig) Flexible(child: schrift) else schrift,
              if (folgt)
                const Icon(
                  Icons.hourglass_empty_rounded,
                  size: 12,
                  color: Palette.textOnDarkDim,
                ),
              if (stand != null && stand.total > 0)
                Text(
                  '${stand.passed} / ${stand.total}',
                  style: TextStyle(
                    fontSize: gross ? 12 : 11,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: fertig
                        ? Palette.goldOnDark
                        : blass
                        ? Palette.textOnDarkDim
                        : farbe,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Seite gelesen **und** alles darunter — erst dann gold.
bool allesDarunter(NodeState state, Darunter? below) =>
    below != null &&
    below.total > 0 &&
    state == NodeState.passed &&
    below.passed >= below.total;

/// Der Zustand eines Knotens in Worten, für den Vorleser.
String knotenZustand(NodeState state, Darunter? below) => switch (state) {
  NodeState.passed when allesDarunter(state, below) =>
    'bestanden, alles darunter',
  NodeState.passed when (below?.total ?? 0) > 0 =>
    'bestanden, ${below!.passed} von ${below.total} darunter',
  NodeState.passed => 'bestanden',
  NodeState.open => 'offen',
  NodeState.affordable => 'kann geöffnet werden',
  NodeState.tooExpensive => 'zu teuer',
  NodeState.unreachable => 'nicht erreichbar',
};
