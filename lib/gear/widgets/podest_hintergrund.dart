import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../ui/palette.dart';

/// **Der Saal hinter der Ausrüstung, die Figur auf seinem Podest**
/// (AktivesBrett, 30.11.2026): ein gemaltes Bild im Pixelstil, hart
/// vergrößert wie `PixelHintergrund`, aber nicht mittig beschnitten.
/// Es wird so gelegt, dass die Mitte des Podests unter den Füßen der Figur
/// liegt, und so groß, dass es den Bildschirm trotzdem füllt.
///
/// Die Füße sind die Mitte der Unterkante dessen, was [figurKey] trägt —
/// gemessen nach dem Bild, **so, als wäre nicht gerollt**: Das Bild steht
/// still, rollt man den Rucksack hoch, geht die Figur vom Podest.
class PodestHintergrund extends StatefulWidget {
  const PodestHintergrund({
    required this.figurKey,
    required this.scroll,
    required this.child,
    super.key,
  });

  final GlobalKey figurKey;
  final ScrollController scroll;
  final Widget child;

  /// AktivesBretts KI-Bild, auf ein Raster von 4 Pixeln gelegt.
  static const String bild = 'assets/UI/Ausruestung_Hintergrund.webp';

  /// Wie groß das Bild in Bildpunkten ist.
  static const Size raster = Size(248, 396);

  /// Wo im Bild die Figur steht: die Mitte der Fläche oben auf dem Podest.
  static const Offset podest = Offset(130, 170);

  /// Wo das Bild liegt und wie groß es ist, damit [podest] auf [fuesse]
  /// fällt und nirgends ein Rand frei bleibt — reine Rechnung.
  static Rect lage(Size flaeche, Offset fuesse) {
    final px = podest.dx;
    final py = podest.dy;
    final s = <double>[
      flaeche.width / raster.width,
      flaeche.height / raster.height,
      if (px > 0) fuesse.dx / px,
      (flaeche.width - fuesse.dx) / (raster.width - px),
      if (py > 0) fuesse.dy / py,
      (flaeche.height - fuesse.dy) / (raster.height - py),
    ].reduce(math.max);
    return Rect.fromLTWH(
      fuesse.dx - px * s,
      fuesse.dy - py * s,
      raster.width * s,
      raster.height * s,
    );
  }

  @override
  State<PodestHintergrund> createState() => _PodestHintergrundState();
}

class _PodestHintergrundState extends State<PodestHintergrund> {
  Offset? _fuesse;

  void _miss(Duration _) {
    if (!mounted) return;
    final ich = context.findRenderObject();
    final figur = widget.figurKey.currentContext?.findRenderObject();
    if (ich is! RenderBox || figur is! RenderBox) return;
    if (!ich.hasSize || !figur.hasSize || !figur.attached) return;
    final unten = figur.localToGlobal(
      figur.size.bottomCenter(Offset.zero),
      ancestor: ich,
    );
    final gerollt = widget.scroll.hasClients ? widget.scroll.offset : 0.0;
    final fuesse = unten + Offset(0, gerollt);
    final alt = _fuesse;
    if (alt != null && (alt - fuesse).distance < 0.5) return;
    setState(() => _fuesse = fuesse);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(_miss);
    return LayoutBuilder(
      builder: (context, constraints) {
        final flaeche = constraints.biggest;
        final fuesse = _fuesse;
        final bild = Image.asset(
          PodestHintergrund.bild,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.none,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        );
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            const ColoredBox(color: Palette.background),
            if (fuesse == null)
              Image.asset(
                PodestHintergrund.bild,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.none,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              )
            else
              Positioned.fromRect(
                rect: PodestHintergrund.lage(flaeche, fuesse),
                child: bild,
              ),
            widget.child,
          ],
        );
      },
    );
  }
}
