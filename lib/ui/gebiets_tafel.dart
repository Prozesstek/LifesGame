import 'package:flutter/material.dart';

import 'palette.dart';

/// **Die Tafel eines Gebiets** (01.01.2027, Frederiks Bilder): Metallecken
/// mit Runen und eine Linie, die in der Farbe des Gebiets leuchten, der
/// Grund in seinem Ton — oben auf dem Gewohnheiten-Bildschirm.
///
/// Zwei Bilder übereinander (`tool/gebietstafel.py`), wie bei der
/// `GewohnheitsTafel`: das Metall ohne Farbe und das Licht, das hier
/// eingefärbt wird. In neun Stücken gelegt, die Ecken bleiben.
class GebietsTafel extends StatelessWidget {
  const GebietsTafel({required this.farbe, required this.child, super.key});

  final Color farbe;
  final Widget child;

  static const String tafelPfad = 'assets/UI/Gebiet_Tafel.png';
  static const String lichtPfad = 'assets/UI/Gebiet_Licht.png';

  /// So viele Bildpunkte liegen auf einem Punkt: Die Vorlage ist fein
  /// gezeichnet, auf dem Handy trifft ein Bildpunkt etwa einen echten.
  static const double _fein = 3;

  /// Was gedehnt wird; der Rest sind Ecken und Kanten.
  static const Rect _mitte = Rect.fromLTRB(56, 56, 206, 125);

  /// Wie weit der Grund hinter dem Metall beginnt.
  static const double _rand = 2;

  static DecorationImage _bild(String pfad, {ColorFilter? filter}) =>
      DecorationImage(
        image: AssetImage(pfad),
        centerSlice: _mitte,
        fit: BoxFit.fill,
        scale: _fein,
        filterQuality: FilterQuality.medium,
        colorFilter: filter,
      );

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(_rand),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color.lerp(Palette.surfaceSunken, farbe, 0.27)!,
                    Color.lerp(Palette.surfaceSunken, farbe, 0.15)!,
                  ],
                ),
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(image: _bild(tafelPfad)),
          child: DecoratedBox(
            decoration: BoxDecoration(
              image: _bild(
                lichtPfad,
                filter: ColorFilter.mode(farbe, BlendMode.srcIn),
              ),
            ),
            child: child,
          ),
        ),
      ],
    );
  }
}

/// Ein Balken als Kapsel in einer dunklen Rinne, die Füllung leuchtet.
class KapselBalken extends StatelessWidget {
  const KapselBalken({required this.anteil, required this.farbe, super.key});

  /// 0 bis 1.
  final double anteil;
  final Color farbe;

  static const double _hoehe = 7;
  static const double _rinne = 1.5;

  @override
  Widget build(BuildContext context) {
    final rund = BorderRadius.circular(_hoehe);
    return Container(
      height: _hoehe,
      padding: const EdgeInsets.all(_rinne),
      decoration: BoxDecoration(
        color: Palette.nacht,
        borderRadius: rund,
        border: Border.all(color: farbe.withValues(alpha: 0.45), width: 0.5),
      ),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: anteil.clamp(0, 1).toDouble(),
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: rund,
            gradient: LinearGradient(
              colors: <Color>[farbe, Color.lerp(farbe, Colors.white, 0.3)!],
            ),
            boxShadow: anteil <= 0
                ? null
                : <BoxShadow>[
                    BoxShadow(
                      color: farbe.withValues(alpha: 0.5),
                      blurRadius: 4,
                    ),
                  ],
          ),
        ),
      ),
    );
  }
}
