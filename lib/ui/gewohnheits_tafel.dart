import 'package:flutter/material.dart';

/// **Die Tafel einer Gewohnheit** (31.12.2026, Frederiks Bild): ein
/// Metallrahmen mit angeschnittenen Ecken, links eine Leiste, die in der
/// Farbe des Gebiets leuchtet — auf „Heute“ und im Gewohnheiten-Bildschirm.
///
/// Zwei Bilder übereinander (`tool/gewohnheitstafel.py`): Rahmen und Grund
/// ohne Farbe, darüber das [licht], das hier eingefärbt wird. So bleibt
/// `GebietFarbe` die einzige Stelle, an der ein Gebiet seine Farbe bekommt.
///
/// In neun Stücken gelegt: Die Ecken bleiben, wie sie sind, egal wie hoch
/// der Inhalt wird.
class GewohnheitsTafel extends StatelessWidget {
  const GewohnheitsTafel({
    required this.child,
    this.licht,
    this.blass = false,
    super.key,
  });

  final Widget child;

  /// Die Farbe der Leiste links. Ohne bleibt sie dunkel.
  final Color? licht;

  /// Erledigt: Die Tafel tritt zurück.
  final bool blass;

  static const String tafelPfad = 'assets/UI/Gewohnheit_Tafel.webp';
  static const String lichtPfad = 'assets/UI/Gewohnheit_Licht.webp';

  /// Wie viele Punkte ein gezeichneter Bildpunkt groß ist.
  static const double bildpunkt = 1.25;

  /// Was gedehnt wird; der Rest sind Ecken und Kanten.
  static const Rect _mitte = Rect.fromLTRB(32, 10, 258, 24);

  static DecorationImage _bild(
    String pfad, {
    double deckung = 1,
    ColorFilter? filter,
  }) => DecorationImage(
    image: AssetImage(pfad),
    centerSlice: _mitte,
    fit: BoxFit.fill,
    scale: 1 / bildpunkt,
    filterQuality: FilterQuality.none,
    opacity: deckung,
    colorFilter: filter,
  );

  @override
  Widget build(BuildContext context) {
    final licht = this.licht;
    return DecoratedBox(
      decoration: BoxDecoration(
        image: _bild(tafelPfad, deckung: blass ? 0.7 : 1),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          image: licht == null
              ? null
              : _bild(
                  lichtPfad,
                  filter: ColorFilter.mode(licht, BlendMode.srcIn),
                ),
        ),
        child: child,
      ),
    );
  }
}
