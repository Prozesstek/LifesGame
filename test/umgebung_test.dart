import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/ui/flaeche.dart';
import 'package:lifes_game/ui/palette.dart';
import 'package:lifes_game/ui/umgebung.dart';
import 'package:lifes_game/ui/umgebung_maler.dart';

/// Die Orte hinter den Bildschirmen (`docs/vorlagen/designphilosophie.md`).
void main() {
  test('jeder Ort malt sich auf jeder Größe', () {
    for (final ort in Ort.values) {
      for (final size in const <Size>[
        Size(360, 640),
        Size(390, 844),
        Size(1280, 800),
        Size(20, 20),
      ]) {
        final recorder = ui.PictureRecorder();
        UmgebungMaler(ort).paint(Canvas(recorder), size);
        recorder.endRecording().dispose();
      }
    }
  });

  test('Schrift bleibt lesbar, auch wo die Welt durch eine Karte scheint', () {
    double kontrast(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      final (hell, dunkel) = x > y ? (x, y) : (y, x);
      return (hell + 0.05) / (dunkel + 0.05);
    }

    // Das Hellste, was in einem Ort oder Bild hinter einer Karte liegt.
    const hell = Color(0xFFD5DEF5);
    final karte = Color.alphaBlend(
      Palette.surface.withValues(alpha: Flaeche.kartenDichte),
      hell,
    );
    expect(kontrast(Palette.text, karte), greaterThanOrEqualTo(4.5));
    expect(kontrast(Palette.textDim, karte), greaterThanOrEqualTo(3));
  });

  Widget app({bool ruhig = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: ruhig),
      child: const Umgebung(
        ort: Ort.halle,
        child: Scaffold(body: Text('davor')),
      ),
    ),
  );

  testWidgets('Nebel zieht, und ohne Bewegung am Gerät steht er', (
    tester,
  ) async {
    Umgebung.lebt = true;
    addTearDown(() => Umgebung.lebt = false);
    await tester.pumpWidget(app());
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(app(ruhig: true));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('davor'), findsOneWidget);
  });
}
