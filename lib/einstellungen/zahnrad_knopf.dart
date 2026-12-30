import 'package:flutter/material.dart';

import '../ui/druck.dart';
import '../ui/palette.dart';

/// **Das Zahnrad zu den Einstellungen** — ein kleiner goldener Kreis,
/// derselbe auf der Startseite und im Kampf.
class ZahnradKnopf extends StatelessWidget {
  const ZahnradKnopf({required this.onTap, super.key});

  final VoidCallback onTap;

  static const double seite = 34;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Einstellungen',
      child: Druck(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Container(
              width: seite,
              height: seite,
              decoration: BoxDecoration(
                color: Palette.background.withValues(alpha: 0.75),
                shape: BoxShape.circle,
                border: Border.all(color: Palette.metallKante),
              ),
              child: const Icon(
                Icons.settings,
                size: 19,
                color: Palette.textOnDark,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
