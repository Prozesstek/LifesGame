import 'package:flutter/material.dart';
import 'package:gear/gear.dart';

import '../../ui/druck.dart';
import '../../ui/palette.dart';
import '../weapon_ability_line.dart';

/// Ein Punkt im Blatt eines Stücks, der sich auf- und zuklappen lässt:
/// Bezeichnung, **Name unterstrichen und mit Pfeil**, darunter der Kasten
/// mit dem, was er bedeutet. Eine Stelle für Fähigkeit und Set
/// (AktivesBrett, 16.12.2026).
class BlattKlappe extends StatefulWidget {
  const BlattKlappe({
    required this.label,
    required this.name,
    required this.child,
    required this.knopfKey,
    this.anfangsOffen = false,
    super.key,
  });

  final String label;
  final String name;
  final Widget child;

  /// Der Schlüssel der Tippfläche.
  final Key knopfKey;

  /// Ob der Kasten schon offen ist, wenn das Blatt aufgeht.
  final bool anfangsOffen;

  static const Key faehigkeitKey = ValueKey<String>('faehigkeit-klappe');

  @override
  State<BlattKlappe> createState() => _BlattKlappeState();
}

class _BlattKlappeState extends State<BlattKlappe> {
  static const Duration _dauer = Duration(milliseconds: 180);

  late bool _offen;

  @override
  void initState() {
    super.initState();
    _offen = widget.anfangsOffen;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          button: true,
          expanded: _offen,
          child: Druck(
            child: GestureDetector(
              key: widget.knopfKey,
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _offen = !_offen),
              child: Padding(
                // Hoch genug für einen Finger.
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      widget.label,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Palette.textDim,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        widget.name,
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
          child: _offen ? _kasten() : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  Widget _kasten() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Palette.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Palette.accent.withValues(alpha: 0.4)),
      ),
      child: widget.child,
    );
  }
}

/// Das Set eines Stücks: zu, bis jemand auf seinen Namen tippt.
class SetKlappe extends StatelessWidget {
  const SetKlappe({required this.set, required this.getragen, super.key});

  final GearSet set;

  /// Wie viele Teile davon gerade angelegt sind.
  final int getragen;

  static const Key knopfKey = ValueKey<String>('set-klappe');

  @override
  Widget build(BuildContext context) {
    return BlattKlappe(
      label: 'Set',
      name: set.name,
      knopfKey: knopfKey,
      child: Column(
        children: <Widget>[
          _zeile('Getragen', '$getragen von ${set.size}'),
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
