import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/ui/holz.dart';
import 'package:lifes_game/ui/holz_raum.dart';
import 'package:lifes_game/ui/palette.dart';

/// In der Theorie ist alles aus Holz, sonst aus Stein (02.01.2027).
void main() {
  double kontrast(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
  }

  List<Color> farben(WidgetTester tester) {
    final karte = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(HolzKarte),
        matching: find.byType(AnimatedContainer),
      ),
    );
    return (karte.decoration! as ShapeDecoration).gradient!.colors;
  }

  const karte = HolzKarte(child: SizedBox(width: 50, height: 50));

  testWidgets('im Holzraum ist eine Karte aus Holz, sonst aus Stein', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HolzRaum(child: Center(child: karte)),
      ),
    );
    expect(farben(tester), contains(Palette.holzFlaeche));

    await tester.pumpWidget(const MaterialApp(home: Center(child: karte)));
    await tester.pumpAndSettle();
    expect(farben(tester), isNot(contains(Palette.holzFlaeche)));
  });

  testWidgets('ein Blatt, das dort aufgeht, ist auch aus Holz', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HolzRaum(
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (_) => const HolzBlatt(child: SizedBox(height: 40)),
              ),
              child: const Text('auf'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('auf'));
    await tester.pumpAndSettle();
    expect(farben(tester), contains(Palette.holzFlaeche));
  });

  test('Schrift ist auf dem Holz lesbar', () {
    for (final grund in <Color>[
      Palette.holzFlaecheHell,
      Palette.holzFlaeche,
      Palette.holzTief,
    ]) {
      expect(kontrast(Palette.text, grund), greaterThan(4.5));
      expect(kontrast(Palette.holzLeise, grund), greaterThan(4.5));
    }
  });
}
