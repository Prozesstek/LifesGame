import 'package:flutter/material.dart';
import 'package:gear/gear.dart';

import '../../ui/druck.dart';
import '../../ui/palette.dart';
import '../weapon_ability_line.dart';

/// Das Set eines Stücks im Blatt: **nur sein Name, unterstrichen und mit
/// Pfeil** — ein Tipp klappt auf, was es bringt (AktivesBrett,
/// 16.12.2026). Bis dahin stand alles immer da und machte das Blatt lang.
class SetKlappe extends StatefulWidget {
  const SetKlappe({required this.set, required this.getragen, super.key});

  final GearSet set;

  /// Wie viele Teile davon gerade angelegt sind.
  final int getragen;

  static const Key knopfKey = ValueKey<String>('set-klappe');

  @override
  State<SetKlappe> createState() => _SetKlappeState();
}

class _SetKlappeState extends State<SetKlappe> {
  static const Duration _dauer = Duration(milliseconds: 180);

  bool _offen = false;

  @override
  Widget build(BuildContext context) {
    final set = widget.set;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          button: true,
          expanded: _offen,
          child: Druck(
            child: GestureDetector(
              key: SetKlappe.knopfKey,
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _offen = !_offen),
              child: Padding(
                // Hoch genug für einen Finger.
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Text(
                      'Set',
                      style: TextStyle(fontSize: 13, color: Palette.textDim),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        set.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Palette.accent,
                          decoration: TextDecoration.underline,
                          decorationColor: Palette.accent,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: _offen ? 0.5 : 0,
                      duration: _dauer,
                      child: const Icon(
                        Icons.keyboard_arrow_down,
                        size: 22,
                        color: Palette.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: _dauer,
          curve: Curves.easeOut,
          alignment: Alignment.topLeft,
          child: _offen ? _inhalt(set) : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  Widget _inhalt(GearSet set) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Palette.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Palette.accent.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: <Widget>[
          _zeile('Getragen', '${widget.getragen} von ${set.size}'),
          _zeile('${GearSet.smallSize} Teile', setPerkText(set, set.twoPiece)),
          _zeile('${set.size} Teile', setPerkText(set, set.fourPiece)),
        ],
      ),
    );
  }

  Widget _zeile(String label, String wert) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 68,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Palette.textDim),
            ),
          ),
          Expanded(
            child: Text(
              wert,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Palette.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
