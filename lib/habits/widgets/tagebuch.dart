import 'package:flutter/material.dart';

import '../../theory/widgets/buch_stil.dart';

/// **Das Tagebuch, in dem die Gewohnheiten stehen** (01.01.2027, ein
/// Versuch nach Frederiks Entwurf, `tool/tagebuch.py`).
///
/// Das Buch bleibt stehen, [child] rollt auf seiner Seite. Es ist etwas
/// breiter als der Bildschirm: Links läuft die vorige Seite hinaus, so
/// bleibt der beschriebenen mehr Platz. In der Höhe wird nur ein glatter
/// Streifen in der Mitte länger oder kürzer, Ecken und Zier bleiben.
class Tagebuch extends StatelessWidget {
  const Tagebuch({required this.oben, required this.child, super.key});

  /// Was über die obere Kante hängt: die vier Wimpel.
  final Widget oben;
  final Widget child;

  static const String pfad = 'assets/UI/Tagebuch.png';

  /// Maße des Bildes, in seinen Bildpunkten.
  static const Size _bild = Size(740, 1286);
  static const Rect _seite = Rect.fromLTRB(84, 48, 672, 1188);
  static const Rect _mitte = Rect.fromLTRB(300, 400, 460, 940);

  /// Wie viel breiter als der Bildschirm das Buch ist, und wie viel davon
  /// links hinausläuft.
  static const double _breiter = 1.08;
  static const double _links = 0.08;

  /// So tief liegt die Oberkante unter den Siegeln.
  static const double _unterSiegel = 16;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, platz) {
        final breite = platz.maxWidth * _breiter;
        final links = -platz.maxWidth * _links;
        final mass = breite / _bild.width;
        final seiteLinks = links + _seite.left * mass;
        final seiteRechts = platz.maxWidth - (links + _seite.right * mass);
        return Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned(
              left: links,
              top: _unterSiegel,
              width: breite,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: const AssetImage(pfad),
                    centerSlice: _mitte,
                    fit: BoxFit.fill,
                    scale: 1 / mass,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              left: seiteLinks,
              right: seiteRechts,
              bottom: (_bild.height - _seite.bottom) * mass,
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: oben,
                  ),
                  Expanded(child: _Auslaufend(child: child)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Lässt [child] oben und unten in die Seite auslaufen, statt es an einer
/// Kante abzuschneiden.
class _Auslaufend extends StatelessWidget {
  const _Auslaufend({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (flaeche) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Color(0x00000000),
          Color(0xFF000000),
          Color(0xFF000000),
          Color(0x00000000),
        ],
        stops: <double>[0, 0.018, 0.965, 1],
      ).createShader(flaeche),
      child: child,
    );
  }
}

/// Zwei feine Tintenstriche zwischen den Einträgen.
class TagebuchStrich extends StatelessWidget {
  const TagebuchStrich({super.key});

  @override
  Widget build(BuildContext context) {
    final strich = Container(
      height: 0.8,
      color: BuchStil.kastenRand.withValues(alpha: 0.75),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[strich, const SizedBox(height: 2), strich],
      ),
    );
  }
}

/// Der Stempel auf einem erledigten Eintrag.
class TagebuchStempel extends StatelessWidget {
  const TagebuchStempel({super.key});

  static const double groesse = 30;

  @override
  Widget build(BuildContext context) {
    final tinte = BuchStil.tinteBlass.withValues(alpha: 0.75);
    return Transform.rotate(
      angle: -0.28,
      child: Container(
        width: groesse,
        height: groesse,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: BuchStil.kastenGrund.withValues(alpha: 0.8),
          border: Border.all(color: tinte, width: 1.6),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: tinte, width: 0.8),
          ),
          child: Icon(Icons.check_rounded, size: 18, color: tinte),
        ),
      ),
    );
  }
}
