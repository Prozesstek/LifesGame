import 'package:flutter/material.dart';
import 'package:gear/gear.dart';

import '../../gear/gear_icon.dart';
import '../../gear/widgets/rarity_badge.dart';
import '../../ui/druck.dart';
import '../../ui/halten_und_ziehen.dart';
import '../../ui/palette.dart';
import '../../ui/pixel_art.dart';
import '../../ui/item_glanz.dart';
import 'faehigkeit_feld.dart';

/// Ein Ausrüstungsplatz an der Figur.
///
/// **Wie die Stücke im Rucksack** (AktivesBrett, 30.11.2026): im
/// Rahmen (`FaehigkeitFeld`), Innenrahmen und Stein in der Farbe der
/// Seltenheit, darunter der Name in ihrer Schriftfarbe. Ein leerer Platz
/// zeigt den Umriss dessen, was hineingehört, auf dunklem Grund.
///
/// Leere Plätze werden angezeigt statt versteckt: Was fehlt, ist eine
/// Information.
///
/// **Sie wählt nichts aus.** Ein Tipp auf einen belegten Platz öffnet das
/// Blatt mit den Werten, gewechselt wird per Ziehen aus dem Rucksack
/// darunter (ADR-0057). Die Kachel meldet nur den Tipp; was daraus folgt,
/// entscheidet der Bildschirm.
class EquipmentSlotTile extends StatelessWidget {
  const EquipmentSlotTile({
    required this.slot,
    required this.equipped,
    required this.hasAny,
    required this.onTap,
    this.dragState = SlotDragState.ruhig,
    this.name,
    super.key,
  });

  final GearSlot slot;

  /// Wie der Platz dem Vorleser heißt — „Ring 2“ beim zweiten Ring.
  /// Ohne Angabe der Name des Platzes.
  final String? name;

  /// Was gerade auf dem Platz liegt. Null heißt leer.
  final GearCopy? equipped;

  /// Ob man für diesen Platz überhaupt etwas besitzt. Unterscheidet
  /// „leer“ (etwas da, nichts angelegt) von „nichts gekauft“.
  final bool hasAny;

  final VoidCallback onTap;

  final SlotDragState dragState;

  @override
  Widget build(BuildContext context) {
    final item = equipped?.item;
    final platz = name ?? slot.label;

    Widget bild(double seite) {
      final ersatz = SizedBox.square(
        dimension: seite,
        child: Center(
          child: Icon(
            GearIcons.fallbackFor(slot),
            size: seite * (item == null ? 0.5 : 0.6),
            color: item != null
                ? Palette.accent
                : (hasAny ? Palette.textDim : Palette.muted),
          ),
        ),
      );
      final pfad = item == null ? null : GearIcons.forItemId(item.id);
      if (pfad == null) return ersatz;
      return PixelArt(assetPath: pfad, side: seite, fallback: ersatz);
    }

    final kachel = Semantics(
      button: true,
      label: hasAny || item != null
          ? '$platz: ${item?.name ?? 'leer'}'
          : '$platz: nichts gekauft',
      onTap: onTap,
      excludeSemantics: true,
      child: Druck(
        child: InkWell(
          onTap: onTap,
          child: ItemGlanz(
            seltenheit: item?.rarity,
            streif: false,
            child: FaehigkeitFeld(
              bild: bild,
              farbe: dragState.randFarbe(
                item == null
                    ? Palette.background
                    : RarityBadge.rahmenOf(item.rarity),
              ),
              randBreite: dragState.randBreite(FaehigkeitFeld.innenRand),
              zeichen: item == null ? FeldZeichen.keins : FeldZeichen.stein,
              innen: item == null ? Palette.surfaceSunken : Palette.surface,
              // Ein einzelnes langes Wort wird kleiner statt zu brechen.
              unten: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: (item?.name ?? '').contains(' ') ? 76 : null,
                  child: Text(
                    item?.name ?? '',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.1,
                      fontWeight: FontWeight.bold,
                      color: item == null
                          ? Palette.muted
                          : RarityBadge.colorOf(item.rarity),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Leer, aber etwas da, das passt: Der Platz leuchtet auf.
    return PlatzBeimZiehen(
      zustand: dragState,
      child: PlatzLaedtEin(aktiv: item == null && hasAny, child: kachel),
    );
  }
}
