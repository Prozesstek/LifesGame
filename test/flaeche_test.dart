import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/ui/flaeche.dart';
import 'package:lifes_game/ui/holz.dart';
import 'package:lifes_game/ui/palette.dart';
import 'package:lifes_game/ui/tafel_um_inhalt.dart';

/// Stein und Metall (ADR-0110).
void main() {
  BorderSide kanteVon(Decoration d) =>
      ((d as ShapeDecoration).shape as OutlinedBorder).side;

  test('eine ruhige Karte trägt die Haarlinie, eine betonte leuchtet', () {
    expect(kanteVon(Flaeche.karte()).color, Palette.haarlinie);
    final betont = kanteVon(Flaeche.karte(betont: Palette.magie));
    expect(betont.color.withValues(alpha: 1), Palette.magie);
    expect(betont.width, greaterThan(kanteVon(Flaeche.karte()).width));
  });

  test('nur der wichtige Knopf hat eine goldene Kante', () {
    expect(kanteVon(Flaeche.knopf(wichtig: true)).color, Palette.edelgold);
    expect(kanteVon(Flaeche.knopf()).color, Palette.metallKante);
  });

  test('gedrückt liegt ein Knopf tiefer: kein Schatten mehr', () {
    expect((Flaeche.knopf() as ShapeDecoration).shadows, isNotEmpty);
    expect((Flaeche.knopf(gedrueckt: true) as ShapeDecoration).shadows, isNull);
  });

  test('Gewöhnliches leuchtet kaum, eine Farbe deutlich', () {
    expect(
      ItemMaler.kraft(const Color(0xFF5F6E84)),
      lessThan(ItemMaler.kraft(const Color(0xFF8E5FC2))),
    );
  });

  test('winzige Flächen malen nichts und werfen nicht', () {
    for (final maler in const <CustomPainter>[
      SteinMaler(),
      ItemMaler(Palette.mystik),
    ]) {
      for (final size in const <Size>[Size.zero, Size(3, 3), Size(300, 200)]) {
        final recorder = ui.PictureRecorder();
        maler.paint(Canvas(recorder), size);
        recorder.endRecording().dispose();
      }
    }
  });

  testWidgets('ein Balken füllt sich so weit, wie sein Wert sagt', (
    tester,
  ) async {
    Future<double> breiteBei(double wert) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 203,
              child: HolzBalken(value: wert, color: Palette.leben),
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(DecoratedBox).last).width;
    }

    const rinne = 203 - 2 * HolzBalken.randInnen;
    expect(await breiteBei(0.5), closeTo(rinne / 2, 0.01));
    expect(await breiteBei(2), closeTo(rinne, 0.01));
    expect(await breiteBei(-1), 0);
    expect(await breiteBei(double.nan), 0);
  });

  testWidgets('eine Karte leuchtet nur mit Akzent oder als Belohnung', (
    tester,
  ) async {
    Future<Color> kante(HolzKarte karte) async {
      await tester.pumpWidget(MaterialApp(home: karte));
      final c = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      return kanteVon(c.decoration!).color.withValues(alpha: 1);
    }

    const kind = SizedBox(height: 20);
    expect(await kante(const HolzKarte(child: kind)), Palette.haarlinie);
    expect(
      await kante(const HolzKarte(golden: true, child: kind)),
      Palette.edelgold,
    );
    expect(
      await kante(
        const HolzKarte(golden: true, edgeColor: Palette.magie, child: kind),
      ),
      Palette.magie,
      reason: 'Eine eigene Kante geht vor.',
    );
  });

  testWidgets('ein Dialog trägt die Tafel um seinen Inhalt, nicht um den '
      'ganzen Bildschirm', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HolzDialog(
          child: AlertDialog(
            title: Text('Wirklich?'),
            content: Text('Ein kurzer Satz.'),
          ),
        ),
      ),
    );
    final tafel = tester
        .renderObject<RenderTafelUmInhalt>(find.byType(TafelUmInhalt))
        .tafel;
    final satz = tester.getRect(find.text('Ein kurzer Satz.'));
    expect(tafel.height, lessThan(300));
    expect(tafel.height, greaterThan(satz.height));
  });
}
