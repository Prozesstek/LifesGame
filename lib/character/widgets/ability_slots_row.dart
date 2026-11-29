import 'package:abilities/abilities.dart';
import 'package:flutter/material.dart';
import 'package:progression/progression.dart';

import '../../action/pit_text.dart';
import '../../combat/move_icon.dart';
import '../../gear/widgets/rarity_badge.dart';
import 'faehigkeit_feld.dart';
import '../../mentor/scheinwerfer.dart';
import '../../ui/druck.dart';
import '../../ui/halten_und_ziehen.dart';
import '../../ui/palette.dart';
import '../../ui/pixel_art.dart';
import '../../ui/level_abzeichen.dart';

/// **Wie groß eine Fähigkeit steht und wie dick ihr Rahmen ist** — eine
/// Stelle für die Plätze oben, den Platz der Ultimate und das Raster
/// darunter (29.11.2026), damit die Bilder überall gleich groß sind.
abstract final class FaehigkeitRahmen {
  /// Breite durch Höhe einer Kachel.
  static const double seitenverhaeltnis = 0.85;

  /// Wie viele nebeneinander stehen — oben die drei Plätze, unten das
  /// Raster (29.11.2026: drei statt vier, damit die Bilder größer werden).
  static const int spalten = 3;

  /// Der Abstand zwischen zwei Kacheln.
  static const double abstand = 6;

  /// Der Rahmen in der Farbe der Seltenheit, dick genug, um sie zu lesen.
  static const double breite = 3;
}

/// Die vier Fähigkeitsslots nebeneinander.
///
/// **Warum die Slots dastehen, auch wenn sie leer sind.** Hausregel aus
/// ADR-0013, dort schon für den gesperrten vierten Slot formuliert: „Ein
/// Startbildschirm, der nur zeigt, was schon fertig ist, verschweigt,
/// worum es geht." Ein Spieler auf Level 2 soll sehen, dass auf Level 3
/// etwas aufgeht — sonst ist der Aufstieg eine Zahl.
///
/// **Slot 1 gehört der Waffe** (ADR-0013, ADR-0017): Er ist von Level 1 an
/// offen und trägt, was die getragene Waffe mitbringt. Er wird nicht
/// gewählt — antippen zeigt seine Werte, mehr nicht.
///
/// **Sie wählt nichts selbst aus** (ADR-0049). Bis zum 25.09. hing an
/// dieser Reihe ein eigenes Auswahlblatt; seit die Fähigkeiten einen
/// eigenen Bildschirm haben, meldet sie nur den angetippten Platz. Seit
/// Issue #138 wählt der Bildschirm danach die Fähigkeit dafür aus dem
/// Raster ([gewaehlt]).
class AbilitySlotsRow extends StatelessWidget {
  const AbilitySlotsRow({
    required this.level,
    required this.weaponMove,
    required this.chosen,
    required this.onTapSlot,
    this.gezogen,
    this.gewaehlt,
    this.nimmtAn = _nimmtNichts,
    this.onAblegen = _legtNichts,
    this.einladen = false,
    this.licht,
    this.ende,
    super.key,
  });

  /// Was unter den drei Plätzen in der Mitte steht — der Platz der
  /// Ultimate.
  final Widget? ende;

  /// Der Platz (ab 1), der im Licht des Mentors liegt, oder null
  /// (08.11.2026). **Nur dieser eine**, nicht die ganze Reihe — sonst
  /// lagen die gesperrten Plätze mit im Licht.
  final int? licht;

  /// Ob eine freigeschaltete Fähigkeit noch auf keinem Platz liegt. Dann
  /// leuchtet der nächste freie Platz auf — statt des Satzes „unten eine
  /// Fähigkeit halten und hierher ziehen“.
  final bool einladen;

  final int level;

  /// Der Waffenzug in Slot 1. Nie leer: Ohne Waffe greift der Kurzbogen.
  final String weaponMove;

  /// Was auf den freien Slots liegt.
  final ChosenAbilities chosen;

  /// Wird für jeden **offenen** Platz gerufen, [slot] zählt ab 1.
  final void Function(int slot) onTapSlot;

  /// Die Id der Fähigkeit, die gerade gezogen wird, oder null (ADR-0057).
  final String? gezogen;

  /// Der Platz (ab 1), für den gerade gewählt wird, oder null — er steht
  /// da wie ein Platz, über dem eine gezogene Fähigkeit schwebt
  /// (Issue #138).
  final int? gewaehlt;

  /// Ob der Platz [slot] (ab 1) eine gezogene Fähigkeit nimmt. **Die
  /// Regel steht beim Bildschirm**, weil sie dieselbe ist wie für die
  /// Platz-Knöpfe im Blatt: die belegten plus der nächste leere.
  final bool Function(int slot) nimmtAn;

  /// Wird gerufen, wenn [moveId] auf [slot] losgelassen wurde.
  final void Function(int slot, String moveId) onAblegen;

  static bool _nimmtNichts(int _) => false;
  static void _legtNichts(int _, String _) {}

  @override
  Widget build(BuildContext context) {
    final open = AbilitySlots.openAt(level);

    // **Ohne Satz darunter.** Ein gesperrter Platz trägt sein Level als
    // Abzeichen, ein freier leuchtet auf, wenn etwas hineinpasst.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            // **Der Platz der Waffe steht nicht mehr hier** (29.11.2026,
            // AktivesBrett): Ihr Zug kommt mit der Waffe, wählen lässt er
            // sich nicht. Die Zählung bleibt, Platz 2 ist der erste.
            for (var slot = 2; slot <= AbilitySlots.total; slot++) ...<Widget>[
              if (slot > 2) const SizedBox(width: FaehigkeitRahmen.abstand),
              Expanded(
                // Immer eingehüllt, nur an- und abgeschaltet: Sonst baute
                // sich der Platz neu, sobald das Licht wechselt
                // (`gotchas.md`).
                child: ScheinwerferZiel(
                  aktiv: licht == slot,
                  radius: 12,
                  eng: true,
                  child: DragTarget<String>(
                    onWillAcceptWithDetails: (_) => nimmtAn(slot),
                    onAcceptWithDetails: (d) => onAblegen(slot, d.data),
                    builder: (context, kandidaten, _) => PlatzLaedtEin(
                      aktiv:
                          einladen &&
                          slot > 1 &&
                          slot <= open &&
                          _moveIn(slot) == null &&
                          nimmtAn(slot),
                      child: _Slot(
                        slot: slot,
                        isOpen: slot <= open,
                        isWeaponSlot: slot == 1,
                        move: _moveIn(slot),
                        onTap: slot > open ? null : () => onTapSlot(slot),
                        dragState: gewaehlt == slot
                            ? SlotDragState.fuer(
                                zieht: true,
                                passt: true,
                                schwebt: true,
                              )
                            : SlotDragState.fuer(
                                zieht: gezogen != null,
                                passt: nimmtAn(slot),
                                schwebt: kandidaten.isNotEmpty,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        // Die Ultimate darunter, in der Mitte, so breit wie ein Platz.
        if (ende case final ende?) ...<Widget>[
          const SizedBox(height: FaehigkeitRahmen.abstand),
          LayoutBuilder(
            builder: (context, platz) {
              const n = AbilitySlots.total - 1;
              final breite =
                  (platz.maxWidth - FaehigkeitRahmen.abstand * (n - 1)) / n;
              return Center(
                child: SizedBox(width: breite, child: ende),
              );
            },
          ),
        ],
      ],
    );
  }

  /// Die Id auf [slot]. Null heisst leer — bei Slot 1 kommt das nicht
  /// vor.
  String? _moveIn(int slot) {
    if (slot == 1) return weaponMove;
    return chosen.at(slot - 2);
  }
}

/// Das Bild einer Fähigkeit — oder [fallback], solange sie keins hat.
///
/// Immer [side] groß, auch mit Zeichen statt Bild: Sonst wären die
/// Plätze verschieden hoch, je nachdem, was darauf liegt.
class MoveBild extends StatelessWidget {
  const MoveBild({
    required this.moveId,
    required this.side,
    required this.fallback,
    super.key,
  });

  final String moveId;
  final double side;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final pfad = MoveIcons.forMoveId(moveId);
    final ersatz = SizedBox.square(
      dimension: side,
      child: Center(child: fallback),
    );

    if (pfad == null) return ersatz;
    return PixelArt(assetPath: pfad, side: side, fallback: ersatz);
  }
}

class _Slot extends StatelessWidget {
  const _Slot({
    required this.slot,
    required this.isOpen,
    required this.isWeaponSlot,
    required this.move,
    required this.onTap,
    required this.dragState,
  });

  final int slot;
  final SlotDragState dragState;
  final bool isOpen;
  final bool isWeaponSlot;

  /// Die Id auf diesem Platz, oder null.
  final String? move;
  final VoidCallback? onTap;

  /// Der Rahmen in der Farbe der Seltenheit; die Waffe hat keine im
  /// Katalog und trägt den Akzent, ein leerer Platz bleibt dunkel.
  Color get _rahmen {
    final id = move;
    if (id == null) return Palette.background;
    final ability = AbilityCatalog.byMoveId(id);
    if (ability == null) return Palette.accent;
    return RarityBadge.rahmenOfStufe(ability.rarity.index);
  }

  /// Ohne Seltenheit im Katalog — dann trägt der Platz keinen Stein.
  bool get _seltenheitLos {
    final id = move;
    return id == null || AbilityCatalog.byMoveId(id) == null;
  }

  @override
  Widget build(BuildContext context) {
    final belegt = move;
    final zeichen = Icon(
      _icon,
      size: move == null && isOpen ? 26 : 18,
      color: _iconColour,
    );

    return PlatzBeimZiehen(
      zustand: dragState,
      child: Semantics(
        button: onTap != null,
        label: _semantics,
        onTap: onTap,
        excludeSemantics: true,
        child: Druck(
          enabled: onTap != null,
          child: InkWell(
            onTap: onTap,
            // **So groß wie eine Kachel im Raster**, im selben Holzrahmen
            // (29.11.2026): Innenrahmen und Stein sagen die Seltenheit.
            child: AspectRatio(
              aspectRatio: FaehigkeitRahmen.seitenverhaeltnis,
              child: FaehigkeitFeld(
                farbe: dragState.randFarbe(_rahmen),
                randBreite: dragState.randBreite(FaehigkeitFeld.innenRand),
                zeichen: belegt == null || _seltenheitLos
                    ? FeldZeichen.keins
                    : FeldZeichen.stein,
                innen: isOpen ? Palette.surface : Palette.surfaceSunken,
                bild: (seite) => isOpen && belegt != null
                    ? MoveBild(moveId: belegt, side: seite, fallback: zeichen)
                    : SizedBox.square(
                        dimension: seite,
                        child: Center(child: zeichen),
                      ),
                // Belegt: der Name. Gesperrt: das Level als Abzeichen.
                // Leer: nichts, das Plus sagt es.
                unten: !isOpen
                    ? LevelAbzeichen(
                        level: AbilitySlots.levelForSlot(slot) ?? 0,
                        size: 22,
                      )
                    : Text(
                        belegt == null ? '' : _caption,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          height: 1.1,
                          color: Palette.text,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData get _icon {
    if (!isOpen) return Icons.lock_outline;
    if (isWeaponSlot) return Icons.colorize;
    return move == null ? Icons.add_circle_outline : Icons.bolt;
  }

  Color get _iconColour {
    if (!isOpen) return Palette.muted;
    return move == null ? Palette.muted : Palette.accent;
  }

  String get _caption {
    if (!isOpen) return 'ab Level ${AbilitySlots.levelForSlot(slot)}';
    final id = move;
    return id == null ? 'leer' : (pitNameOf(id) ?? id);
  }

  String get _semantics {
    if (!isOpen) {
      return 'Platz $slot gesperrt, ab Level ${AbilitySlots.levelForSlot(slot)}';
    }
    if (isWeaponSlot) {
      return 'Platz $slot, kommt von der Waffe: $_caption';
    }
    return move == null ? 'Platz $slot, leer' : 'Platz $slot, $_caption';
  }
}
