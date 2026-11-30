import 'package:flutter/material.dart';

import 'palette.dart';

/// **Ein gemaltes Bild hinter einem ganzen Bildschirm**, im Pixelstil:
/// klein abgelegt (je Bildpunkt eine Farbe) und **hart vergrößert**, damit
/// jeder Bildpunkt auf jedem Handy scharf bleibt. Es füllt den Bildschirm
/// und wird mittig beschnitten.
///
/// Für die Ruinen hinter den Fähigkeiten (30.11.2026). Der Saal hinter
/// der Ausrüstung richtet sich nach der Figur: `PodestHintergrund`.
class PixelHintergrund extends StatelessWidget {
  const PixelHintergrund({required this.bild, required this.child, super.key});

  /// Der Pfad des Bildes unter `assets/UI/`.
  final String bild;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Palette.background,
        image: DecorationImage(
          image: AssetImage(bild),
          fit: BoxFit.cover,
          filterQuality: FilterQuality.none,
        ),
      ),
      child: child,
    );
  }
}
