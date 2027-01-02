import 'package:flutter/material.dart';

import '../../ui/palette.dart';
import 'node_icon.dart';
import 'node_state.dart';
import 'regal_layout.dart';

/// **Wie ein Knoten im Regal aussieht** (ADR-0112) — eine Stelle für
/// Regal und Legende. Je Zustand ein Bild:
///
/// | Zustand | Buch |
/// |---|---|
/// | gelesen | geschlossen in der Farbe des Gebiets, mit Siegel |
/// | offen | aufgeschlagen |
/// | für einen Punkt zu haben | goldene Kette |
/// | zu teuer, unerreichbar | graue Kette |
/// | angekündigt ([TheorieBuch.staubig]) | grau, ohne Zeichen |
///
/// Das Leder liegt in einem eigenen Bild und wird hier gefärbt.
class TheorieBuch extends StatelessWidget {
  const TheorieBuch({
    required NodeState this.state,
    required this.iconId,
    required this.einband,
    required this.licht,
    this.gewaehlt = false,
    this.fertig = false,
    super.key,
  });

  /// Ein Buch, dessen Inhalt noch nicht geschrieben ist. Keine Kette:
  /// Sie verspräche, dass man es öffnen kann.
  const TheorieBuch.staubig({super.key})
    : state = null,
      iconId = '',
      einband = Palette.einbandGesperrt,
      licht = Palette.einbandGesperrt,
      gewaehlt = false,
      fertig = false;

  final NodeState? state;
  final String iconId;

  /// Die Farbe des Leders.
  final Color einband;

  /// Die Farbe des Scheins um ein offenes oder gelesenes Buch.
  final Color licht;

  /// Trägt einen goldenen Rand.
  final bool gewaehlt;

  /// Auch alles darunter gelesen: Das Siegel ist gold.
  final bool fertig;

  static const String _pfad = 'assets/Theorie/';

  bool get _offen => state == NodeState.open;
  bool get _zu =>
      state == NodeState.tooExpensive || state == NodeState.unreachable;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: RegalLayout.buchBild.aspectRatio,
      child: LayoutBuilder(
        builder: (context, platz) {
          final m = platz.maxWidth / RegalLayout.buchBild.width;
          final form = _offen ? 'Buch_offen' : 'Buch_zu';
          final buch = Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: <Widget>[
              if (_schein case final Color schein)
                Transform.scale(
                  scale: 1.35,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: <Color>[
                          schein.withValues(alpha: _offen ? 0.5 : 0.34),
                          schein.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              if (gewaehlt && !_offen) const _Bild('${_pfad}Buch_zu_Rand.webp'),
              if (gewaehlt && _offen)
                const _Bild('${_pfad}Buch_offen_Rand.webp'),
              _Bild('$_pfad$form.webp'),
              _Bild('$_pfad${form}_Leder.webp', farbe: _leder),
              if (state != null) _zeichen(m),
              if (_offen) _zeilen(m),
              if (_zu) const _Bild('${_pfad}Kette.webp'),
              if (state == NodeState.affordable)
                const _Bild('${_pfad}Kette_gold.webp'),
              if (state == NodeState.passed)
                Positioned(
                  left: 290 * m,
                  top: 166 * m,
                  width: 66 * m,
                  height: 66 * m,
                  child: _Siegel(gold: fertig),
                ),
            ],
          );
          if (state != null) return buch;
          return ColorFiltered(colorFilter: _staub, child: buch);
        },
      ),
    );
  }

  /// Entsättigt und dunkler, die Auflage mit.
  static const ColorFilter _staub = ColorFilter.matrix(<double>[
    0.34, 0.2, 0.05, 0, 14, //
    0.13, 0.4, 0.05, 0, 12, //
    0.13, 0.2, 0.25, 0, 10, //
    0, 0, 0, 1, 0, //
  ]);

  Color? get _schein => switch (state) {
    NodeState.passed || NodeState.open => licht,
    NodeState.affordable => Palette.goldOnDark,
    _ => null,
  };

  Color get _leder => switch (state) {
    NodeState.passed || NodeState.open => einband,
    NodeState.affordable => Color.lerp(einband, Colors.black, 0.25)!,
    _ => Palette.einbandGesperrt,
  };

  /// Das Zeichen: auf dem Deckel geprägt, im offenen Buch gedruckt. Mit
  /// Kette sitzt es höher, sonst läge das Schloss darauf.
  Widget _zeichen(double m) {
    final (Offset mitte, double seite, Color farbe) = switch (state!) {
      NodeState.passed => (const Offset(210, 97), 116, Palette.papier),
      NodeState.open => (const Offset(134, 104), 80, Palette.zeichenImBuch),
      NodeState.affordable => (
        const Offset(210, 80),
        96,
        Palette.papier.withValues(alpha: 0.85),
      ),
      _ => (const Offset(210, 80), 96, Palette.zeichenGesperrt),
    };
    return Positioned(
      left: (mitte.dx - seite / 2) * m,
      top: (mitte.dy - seite / 2) * m,
      width: seite * m,
      height: seite * m,
      child: NodeZeichen(iconId: iconId, farbe: farbe, schatten: !_offen),
    );
  }

  /// Angedeuteter Text auf der rechten Seite.
  Widget _zeilen(double m) {
    return Positioned(
      left: 216 * m,
      top: 68 * m,
      width: 88 * m,
      height: 96 * m,
      child: const CustomPaint(painter: _ZeilenMaler()),
    );
  }
}

class _Bild extends StatelessWidget {
  const _Bild(this.pfad, {this.farbe});

  final String pfad;
  final Color? farbe;

  @override
  Widget build(BuildContext context) => Image.asset(
    pfad,
    fit: BoxFit.fill,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
    color: farbe,
    colorBlendMode: farbe == null ? null : BlendMode.modulate,
  );
}

/// Das Zeichen eines Knotens, grob gerastert wie das Buch darunter
/// (`tool/theorieregal.py`). Fehlt sein Bild, steht das glatte da.
class NodeZeichen extends StatelessWidget {
  const NodeZeichen({
    required this.iconId,
    required this.farbe,
    this.schatten = false,
    super.key,
  });

  final String iconId;
  final Color farbe;
  final bool schatten;

  static String pfadOf(String iconId) => 'assets/Theorie/Zeichen/$iconId.webp';

  @override
  Widget build(BuildContext context) {
    Widget bild(Color f) => Image.asset(
      pfadOf(iconId),
      fit: BoxFit.contain,
      color: f,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) =>
          FittedBox(child: Icon(iconForNode(iconId), color: f)),
    );
    if (!schatten) return bild(farbe);
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: <Widget>[
        Transform.translate(
          offset: const Offset(1, 1),
          child: bild(Palette.wurzelRand.withValues(alpha: 0.7)),
        ),
        bild(farbe),
      ],
    );
  }
}

/// Das Siegel auf einem gelesenen Buch: grün, und gold, wenn auch alles
/// darunter gelesen ist.
class _Siegel extends StatelessWidget {
  const _Siegel({required this.gold});

  final bool gold;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: gold ? Palette.goldOnDark : Palette.siegel,
        border: Border.all(color: Palette.siegelRand, width: 1.6),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Palette.wurzelRand, spreadRadius: 1),
        ],
      ),
      child: FittedBox(
        child: Icon(
          Icons.check_rounded,
          color: gold ? Palette.wurzelRand : Palette.papier,
        ),
      ),
    );
  }
}

class _ZeilenMaler extends CustomPainter {
  const _ZeilenMaler();

  static const int _anzahl = 7;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Palette.zeichenImBuch.withValues(alpha: 0.4);
    final schritt = size.height / _anzahl;
    for (var i = 0; i < _anzahl; i++) {
      final breite = size.width * (i == 3 || i == _anzahl - 1 ? 0.6 : 1);
      canvas.drawRect(Rect.fromLTWH(0, i * schritt, breite, schritt * 0.24), p);
    }
  }

  @override
  bool shouldRepaint(_ZeilenMaler alt) => false;
}
