import 'package:flutter/material.dart';

import 'palette.dart';

/// **Ein Raum aus Holz** (Frederik, 02.01.2027: „das Blau aus der
/// Bibliothek rausmachen … wie im Laden“): In der Theorie sind auch
/// Karten, Blätter und Nebensätze warm statt blau.
///
/// `HolzKarte` fragt hier, woraus sie ist. Die Knöpfe dazu legt
/// `LadenHolz.knoepfe` darunter. **Gilt auch in Dialogen und Blättern**,
/// die von hier aus aufgehen ([InheritedTheme]), nicht aber auf einer
/// neuen Seite — die legt ihren Raum selbst um sich.
class HolzRaum extends InheritedTheme {
  const HolzRaum({required super.child, super.key});

  static bool um(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HolzRaum>() != null;

  /// Nebensätze: im Holz warm, sonst [sonst].
  static Color leise(BuildContext context, [Color sonst = Palette.textDim]) =>
      um(context) ? Palette.holzLeise : sonst;

  /// Eine Karte in diesem Raum: dunkles Brett mit Messingkante.
  static Decoration karte({Color? betont}) => ShapeDecoration(
    shape: BeveledRectangleBorder(
      borderRadius: BorderRadius.circular(7),
      side: BorderSide(
        color: betont ?? Palette.bronze,
        width: betont == null ? 1.2 : 1.6,
      ),
    ),
    gradient: const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Palette.holzFlaecheHell, Palette.holzFlaeche],
    ),
    shadows: <BoxShadow>[
      const BoxShadow(
        color: Color(0x66000000),
        blurRadius: 10,
        offset: Offset(0, 4),
      ),
      BoxShadow(
        color: (betont ?? Palette.holzFlaeche).withValues(
          alpha: betont == null ? 0 : 0.28,
        ),
        blurRadius: 14,
      ),
    ],
  );

  @override
  Widget wrap(BuildContext context, Widget child) => HolzRaum(child: child);

  @override
  bool updateShouldNotify(HolzRaum alt) => false;
}
