import 'package:flutter/material.dart';

import '../../ui/pixel_hintergrund.dart';

/// **Die Ruinen hinter den Fähigkeiten** (29.11.2026, AktivesBretts
/// Bild): ein Steinboden bei Nacht, Fackeln, Banner, Runensteine, oben ein
/// leuchtender Kristall vor Burg und Mond.
///
/// Das Bild liegt auf einem Raster von 248 × 396 Bildpunkten und wird
/// hart vergrößert (`PixelHintergrund`). Am Handy fallen links und rechts
/// Teile der Ränder weg, der Boden bleibt.
class FaehigkeitenHintergrund extends StatelessWidget {
  const FaehigkeitenHintergrund({required this.child, super.key});

  final Widget child;

  static const String bild = 'assets/UI/Faehigkeiten_Hintergrund.webp';

  @override
  Widget build(BuildContext context) {
    return PixelHintergrund(bild: bild, child: child);
  }
}
