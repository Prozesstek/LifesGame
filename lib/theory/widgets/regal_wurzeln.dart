import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../ui/palette.dart';
import 'regal_layout.dart';

/// **Die Wurzeln**, die vom Pult zu den Büchern wachsen (ADR-0112).
///
/// Zu einem offenen Buch leuchten sie in der Farbe des Gebiets, mit
/// Blättern; zu allen anderen sind sie trockenes Holz. Damit sieht man
/// den zurückgelegten Weg, ohne ein Buch anzutippen.
///
/// Gemalt auf einem groben Raster ([pixel]), damit sie neben dem Regal
/// nicht glatt aussehen.
class RegalWurzeln extends CustomPainter {
  RegalWurzeln({
    required this.layout,
    required this.openIds,
    required this.farbe,
  });

  final RegalLayout layout;
  final Set<String> openIds;

  /// Die Farbe des Gebiets, auf dem Grund.
  final Color farbe;

  /// Logische Punkte je Bildpunkt.
  static const double pixel = 1.35;

  static const int _blattAbstand = 34;

  @override
  void paint(Canvas canvas, Size size) {
    final ids = layout.positions.keys;
    // Erst die trockenen, dann die leuchtenden: Wo sich zwei einen Weg
    // teilen, liegt die leuchtende oben.
    for (final id in ids.where((id) => !openIds.contains(id))) {
      _wurzel(canvas, layout.weg(id), leuchtet: false);
    }
    for (final id in ids.where(openIds.contains)) {
      _wurzel(canvas, layout.weg(id), leuchtet: true);
    }
  }

  void _wurzel(Canvas canvas, List<Offset> stuetzen, {required bool leuchtet}) {
    final punkte = _kurve(stuetzen);
    if (punkte.length < 2) return;

    final rand = <(int, int)>{};
    final kern = <(int, int)>{};
    final licht = <(int, int)>{};
    final blatt = <(int, int)>{};
    final n = punkte.length;
    for (final (i, p) in punkte.indexed) {
      final dicke = 2.9 - 1.7 * i / (n - 1);
      _stempel(rand, p, dicke + 0.9);
      _stempel(kern, p, dicke * 0.7);
      licht.add(((p.dx).floor(), (p.dy - dicke * 0.35).floor()));
      if (i > 20 && i < n - 12 && i % _blattAbstand == 0) {
        final d = punkte[i + 1] - punkte[i - 1];
        final seite = (i ~/ _blattAbstand).isEven ? 0.8 : -0.8;
        final w = math.atan2(d.dy, d.dx) + seite;
        for (var t = 2; t < 9; t++) {
          kern.add((
            (p.dx + math.cos(w) * t).floor(),
            (p.dy + math.sin(w) * t).floor(),
          ));
        }
        if (leuchtet) {
          _stempel(blatt, p + Offset.fromDirection(w, 10), 1.9);
        }
      }
    }

    if (leuchtet) {
      final bahn = Path()
        ..addPolygon(<Offset>[for (final p in punkte) p * pixel], false);
      canvas.drawPath(
        bahn,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..color = farbe.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
    }
    _male(canvas, rand, Palette.wurzelRand);
    _male(
      canvas,
      kern,
      leuchtet ? Color.lerp(farbe, Colors.black, 0.15)! : Palette.wurzelTrocken,
    );
    if (!leuchtet) return;
    _male(canvas, licht, Color.lerp(farbe, Palette.papier, 0.6)!);
    _male(canvas, blatt, Color.lerp(farbe, Colors.white, 0.2)!);
  }

  /// Eine weiche Kurve durch die Stützpunkte (Catmull-Rom), im Raster,
  /// mit einem leisen Schlängeln.
  static List<Offset> _kurve(List<Offset> stuetzen) {
    if (stuetzen.length < 2) return const <Offset>[];
    final p = <Offset>[
      stuetzen[0] * 2 - stuetzen[1],
      ...stuetzen,
      stuetzen.last * 2 - stuetzen[stuetzen.length - 2],
    ];
    const schritte = 50;
    final aus = <Offset>[];
    for (var i = 1; i < p.length - 2; i++) {
      for (var s = 0; s < schritte; s++) {
        final t = s / schritte;
        final a = p[i - 1], b = p[i], c = p[i + 1], d = p[i + 2];
        final q =
            (b * 2 +
                (c - a) * t +
                (a * 2 - b * 5 + c * 4 - d) * (t * t) +
                (b * 3 - a - c * 3 + d) * (t * t * t)) *
            0.5;
        final n = aus.length;
        final schlingern = Offset(
          math.sin(n / 17) * 1.5 * math.min(1, n / 25),
          math.cos(n / 21) * 1.2,
        );
        aus.add(q / pixel + schlingern);
      }
    }
    return aus;
  }

  static void _stempel(Set<(int, int)> feld, Offset m, double r) {
    for (var y = (m.dy - r).floor(); y <= (m.dy + r).floor(); y++) {
      for (var x = (m.dx - r).floor(); x <= (m.dx + r).floor(); x++) {
        final dx = x + 0.5 - m.dx, dy = y + 0.5 - m.dy;
        if (dx * dx + dy * dy <= r * r) feld.add((x, y));
      }
    }
  }

  static void _male(Canvas canvas, Set<(int, int)> feld, Color farbe) {
    final pfad = Path();
    for (final (x, y) in feld) {
      pfad.addRect(
        Rect.fromLTWH(x * pixel, y * pixel, pixel + 0.02, pixel + 0.02),
      );
    }
    canvas.drawPath(
      pfad,
      Paint()
        ..isAntiAlias = false
        ..color = farbe,
    );
  }

  @override
  bool shouldRepaint(RegalWurzeln alt) =>
      alt.layout.focusId != layout.focusId ||
      alt.layout.size != layout.size ||
      alt.farbe != farbe ||
      alt.openIds.length != openIds.length ||
      !alt.openIds.containsAll(openIds);
}
