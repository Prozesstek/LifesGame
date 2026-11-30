import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/gear/widgets/podest_hintergrund.dart';

/// Der Saal hinter der Ausrüstung: Das Podest liegt unter den Füßen, und
/// das Bild füllt den Bildschirm trotzdem (30.11.2026).
void main() {
  const podest = PodestHintergrund.podest;

  for (final (flaeche, fuesse) in const <(Size, Offset)>[
    (Size(390, 844), Offset(195, 400)),
    (Size(360, 640), Offset(180, 380)),
    (Size(800, 600), Offset(400, 150)),
    (Size(390, 844), Offset(20, 800)),
  ]) {
    test('$flaeche, Füße bei $fuesse', () {
      final lage = PodestHintergrund.lage(flaeche, fuesse);
      final s = lage.width / PodestHintergrund.raster.width;
      expect(lage.height / PodestHintergrund.raster.height, closeTo(s, 1e-9));
      final unter = lage.topLeft + podest * s;
      expect(unter.dx, closeTo(fuesse.dx, 1e-9));
      expect(unter.dy, closeTo(fuesse.dy, 1e-9));
      expect(lage.left, lessThanOrEqualTo(1e-9));
      expect(lage.top, lessThanOrEqualTo(1e-9));
      expect(lage.right, greaterThanOrEqualTo(flaeche.width - 1e-9));
      expect(lage.bottom, greaterThanOrEqualTo(flaeche.height - 1e-9));
    });
  }
}
