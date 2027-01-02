import 'package:flutter/material.dart';

import '../../ui/holz_raum.dart';
import '../../ui/laden_holz.dart';
import '../../ui/palette.dart';

/// **Die Bibliothek hinter der Theorie** (03.11.2026, Frederiks Bild):
/// dunkles, warmes Holz, Regale, Kamin und Sessel. Liegt hinter dem Baum
/// und hinter jeder Seite, die gelesen wird.
///
/// Füllt den Bildschirm und wird mittig beschnitten; ein brauner Schleier
/// dunkelt sie ab, damit davor Schrift lesbar bleibt. **Alles darin ist aus
/// Holz** ([HolzRaum]), nichts aus blauem Stein.
class Bibliothek extends StatelessWidget {
  const Bibliothek({
    required this.child,
    this.schleier = 0.45,
    this.regalwand = false,
    super.key,
  });

  final Widget child;

  /// Wie stark das Leder darüberliegt, 0 bis 1.
  final double schleier;

  /// Statt des Raums die dunkle Rückwand des Regals (ADR-0112): Sie
  /// setzt das Regal nach oben fort, hinter Schild und Gebiete.
  final bool regalwand;

  static const String wand = 'assets/Theorie/Wand.webp';
  static const double _wandSchleier = 0.12;

  static const String bild = 'assets/UI/Bibliothek.webp';

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Palette.holzTief,
        image: DecorationImage(
          image: regalwand
              ? const ExactAssetImage(wand, scale: 1.5)
              : const AssetImage(bild),
          fit: regalwand ? null : BoxFit.cover,
          repeat: regalwand ? ImageRepeat.repeat : ImageRepeat.noRepeat,
          // Weich skaliert: Das Bild ist gemalt, nicht auf Pixel gesetzt,
          // und liegt ohnehin unter einem Schleier.
          filterQuality: FilterQuality.medium,
          colorFilter: ColorFilter.mode(
            Palette.holzTief.withValues(
              alpha: regalwand ? _wandSchleier : schleier,
            ),
            BlendMode.srcATop,
          ),
        ),
      ),
      child: HolzRaum(child: LadenHolz.knoepfe(child: child)),
    );
  }
}
