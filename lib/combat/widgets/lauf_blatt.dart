import 'package:flutter/material.dart';

import '../../ui/gehrung.dart';
import '../../ui/holz.dart';
import 'lauf_wort.dart';

/// Die Hülle beider Blätter am Ende eines Laufs: Eisenrahmen, oben das
/// Wort, darunter der Inhalt, unten die Knöpfe.
///
/// **Kein `AlertDialog`**: Der nimmt im Holzrahmen immer die ganze Höhe
/// und misst seinen Inhalt vorab, was ein `HolzBalken` nicht kann. Hier ist
/// das Blatt so hoch wie sein Inhalt. Wird der zu lang (viele Funde auf
/// einem kleinen Handy), rollt er — **die Knöpfe bleiben stehen**.
class LaufBlatt extends StatelessWidget {
  const LaufBlatt({
    required this.won,
    required this.fussnote,
    required this.inhalt,
    required this.knoepfe,
    super.key,
  });

  final bool won;

  /// Was ein Tipp auf das Wort sagt (ADR-0060).
  final String fussnote;
  final List<Widget> inhalt;
  final Widget knoepfe;

  static const double _maxBreite = 400;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxBreite),
        child: HolzDialog(
          art: RahmenArt.eisen,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 18, 12, 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Tooltip(
                        triggerMode: TooltipTriggerMode.tap,
                        message: fussnote,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: LaufWort(won: won, groesse: won ? 64 : 46),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...inhalt,
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: knoepfe,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
