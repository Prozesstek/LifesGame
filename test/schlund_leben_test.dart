import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/combat/widgets/schlund_leben.dart';

void main() {
  test('das Bild füllt die Fläche wie BoxFit.cover, mittig', () {
    const flaeche = Size(390, 844);
    final (oben, s) = SchlundLeben.aufFlaeche(Offset.zero, flaeche);
    final (unten, _) = SchlundLeben.aufFlaeche(
      Offset(SchlundLeben.bild.width, SchlundLeben.bild.height),
      flaeche,
    );
    expect(s, closeTo(844 / 336, 1e-9));
    expect(oben.dy, closeTo(0, 1e-9));
    expect(unten.dy, closeTo(844, 1e-9));
    // Links und rechts gleich viel abgeschnitten.
    expect(oben.dx, closeTo(390 - unten.dx, 1e-9));
  });

  test('die Augen glimmen, leuchten auf und blinzeln einmal je Takt', () {
    final werte = <double>[
      for (var t = 0.0; t < SchlundLeben.augenTakt; t += 0.05)
        SchlundLeben.augen(t),
    ];
    expect(werte.every((w) => w >= 0 && w <= 1), isTrue);
    expect(werte.where((w) => w == 0), isNotEmpty);
    expect(werte.where((w) => w == 1), isNotEmpty);
  });

  test('das Feuer flackert, erlischt aber nie', () {
    for (var t = 0.0; t < 20; t += 0.01) {
      expect(SchlundLeben.flackern(0, t), inInclusiveRange(0.7, 1));
      expect(SchlundLeben.flackern(1, t), inInclusiveRange(0.7, 1));
    }
  });
}
