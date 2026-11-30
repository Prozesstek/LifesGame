import 'package:flutter/material.dart';

import 'palette.dart';

/// **Ein gemaltes Bild hinter einem ganzen Bildschirm**, im Pixelstil:
/// klein abgelegt (je Bildpunkt eine Farbe) und **hart vergrößert**, damit
/// jeder Bildpunkt auf jedem Handy scharf bleibt. Es füllt den Bildschirm
/// und wird mittig beschnitten.
///
/// Eine Stelle für die Ruinen hinter den Fähigkeiten und die Schmiede
/// hinter der Ausrüstung (30.11.2026).
class PixelHintergrund extends StatelessWidget {
  const PixelHintergrund({required this.bild, required this.child, super.key});

  /// Der Pfad des Bildes unter `assets/UI/`.
  final String bild;
  final Widget child;

  /// Die Schmiede bei Nacht: Esse, Amboss, Waffenständer, Kronleuchter
  /// (AktivesBretts KI-Bild, auf 189 × 336 gelegt).
  static const String schmiede = 'assets/UI/Ausruestung_Hintergrund.png';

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
