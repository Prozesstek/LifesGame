import 'dart:ui';

import '../ui/palette.dart';

/// **Der Staub unter schweren Füssen**: kleine Pixelwolken, die hinter dem
/// Helden, dem Troll und dem Boss aufsteigen. Nur Darstellung.
class Laufstaub {
  final List<_Wolke> _wolken = <_Wolke>[];
  final Map<int, _Spur> _spuren = <int, _Spur>{};
  int _nummer = 0;

  /// Alle so viele Punkte Weg ein Wölkchen — etwa einmal je Schritt.
  static const double schrittweite = 46;
  static const double dauer = 0.42;

  /// Weiter in einem Bild heisst gesprungen, nicht gelaufen.
  static const double _sprung = 40;

  int get anzahl => _wolken.length;

  /// Die Figur [id] steht jetzt mit den Füssen auf [fuss].
  void lauf(int id, Offset fuss, {double groesse = 1}) {
    final spur = _spuren.putIfAbsent(id, () => _Spur(fuss));
    final weg = fuss - spur.letzter;
    spur.letzter = fuss;
    final laenge = weg.distance;
    if (laenge == 0 || laenge > _sprung) return;
    spur.seit += laenge;
    if (spur.seit < schrittweite * groesse) return;
    spur.seit = 0;
    final zurueck = -weg / laenge;
    for (var i = 0; i < 3; i++) {
      final seite = (_nummer++ % 5 - 2) * 2.2;
      _wolken.add(
        _Wolke(
          ort: fuss + zurueck * (5.0 + i * 3) + Offset(seite, 0),
          zug: zurueck * (10.0 + i * 5) + Offset(0, -9.0 - i * 4),
          groesse: (4.0 - i * 0.7) * groesse,
        ),
      );
    }
  }

  void advance(double dt) {
    for (final wolke in _wolken) {
      wolke.alter += dt;
    }
    _wolken.removeWhere((w) => w.alter >= dauer);
  }

  void vergiss(Set<int> lebend) =>
      _spuren.removeWhere((id, _) => !lebend.contains(id));

  void zeichne(Canvas canvas) {
    final farbe = Paint()..isAntiAlias = false;
    for (final wolke in _wolken) {
      final t = wolke.alter / dauer;
      final seite = wolke.groesse * (1 + t * 0.9);
      farbe.color = Palette.textOnDarkDim.withValues(alpha: 0.62 * (1 - t));
      canvas.drawRect(
        Rect.fromCenter(
          center: wolke.ort + wolke.zug * wolke.alter,
          width: seite,
          height: seite * 0.8,
        ),
        farbe,
      );
    }
  }
}

class _Spur {
  _Spur(this.letzter);

  Offset letzter;
  double seit = 0;
}

class _Wolke {
  _Wolke({required this.ort, required this.zug, required this.groesse});

  final Offset ort;
  final Offset zug;
  final double groesse;
  double alter = 0;
}
