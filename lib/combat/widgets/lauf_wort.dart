import 'package:flutter/material.dart';

import '../../ui/menue_leiste.dart';
import '../../ui/palette.dart';

/// **Das Wort am Ende eines Laufs** — „Sieg“ in Gold, „Niederlage“ in
/// Blutrot, beide in der Schrift der Titel (Frederik, 23.12.2026: ein
/// gemaltes Banner dahinter war verworfen).
///
/// Eine Stelle für den Moment über dem Dungeon ([LaufEnde]) und für die
/// Überschrift beider Blätter (`LaufErgebnis`, `TagesgrubeErgebnis`).
class LaufWort extends StatelessWidget {
  const LaufWort({
    required this.won,
    required this.groesse,
    this.aufDunkel = false,
    this.glanz = 0,
    super.key,
  });

  final bool won;

  /// Die Schriftgröße.
  final double groesse;

  /// Ob es über dem abgedunkelten Dungeon steht statt auf Pergament.
  final bool aufDunkel;

  /// Wo der Lichtstreif im Gold steht, 0 bis 1. An beiden Enden ist er
  /// nicht zu sehen.
  final double glanz;

  static const Color _blut = Color(0xFFC4281B);

  /// Das Gold von oben nach unten; auf Pergament dunkler, sonst wäre es
  /// kaum zu lesen.
  static const List<Color> _hell = <Color>[
    Color(0xFFFFF6CF),
    Color(0xFFF7D468),
    Color(0xFFC98A1E),
    Color(0xFFF3C85A),
  ];
  static const List<Color> _dunkel = <Color>[
    Color(0xFFC98A14),
    Color(0xFFA66A08),
    Color(0xFF7A4A04),
    Color(0xFF9A6208),
  ];

  @override
  Widget build(BuildContext context) {
    final stil = MenueLeiste.titel.copyWith(fontSize: groesse);
    if (!won) {
      return Text(
        'Niederlage',
        maxLines: 1,
        style: stil.copyWith(
          color: aufDunkel ? _blut : Palette.enemy,
          shadows: aufDunkel
              ? const <Shadow>[
                  Shadow(blurRadius: 4, offset: Offset(0, 3)),
                  Shadow(color: Color(0xAA7A0D06), blurRadius: 28),
                ]
              : null,
        ),
      );
    }
    // Höhere Zeile als sonst: Der Verlauf färbt nur, was in der Fläche
    // liegt, und der Bogen des „g“ hinge sonst weiß darunter heraus.
    final weit = stil.copyWith(letterSpacing: groesse * 0.04, height: 1.4);
    return Stack(
      children: <Widget>[
        // Darunter Schatten und Schein: Im Gold selbst nähme der Verlauf
        // auch sie mit.
        if (aufDunkel)
          ExcludeSemantics(
            child: Text(
              'Sieg',
              maxLines: 1,
              style: weit.copyWith(
                color: const Color(0xFF3A2204),
                shadows: <Shadow>[
                  Shadow(offset: Offset(0, groesse * 0.035)),
                  const Shadow(color: Color(0xCCE8A52A), blurRadius: 36),
                  const Shadow(color: Color(0xAA000000), blurRadius: 10),
                ],
              ),
            ),
          ),
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (flaeche) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: aufDunkel ? _hell : _dunkel,
            stops: const <double>[0.2, 0.48, 0.66, 0.85],
          ).createShader(flaeche),
          child: Text(
            'Sieg',
            maxLines: 1,
            style: weit.copyWith(color: Colors.white),
          ),
        ),
        if (glanz > 0 && glanz < 1)
          Positioned.fill(
            child: ExcludeSemantics(
              child: ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (flaeche) {
                  final x = -1.6 + 3.2 * glanz;
                  return LinearGradient(
                    begin: Alignment(x - 0.35, -0.6),
                    end: Alignment(x + 0.35, 0.6),
                    colors: const <Color>[
                      Color(0x00FFFFFF),
                      Color(0xE6FFFFFF),
                      Color(0x00FFFFFF),
                    ],
                  ).createShader(flaeche);
                },
                child: Text(
                  'Sieg',
                  maxLines: 1,
                  style: weit.copyWith(color: Colors.white),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
