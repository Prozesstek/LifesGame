import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gear/gear.dart';
import 'package:lifes_game/action/pit_balken.dart';
import 'package:lifes_game/ui/dauer.dart';
import 'package:lifes_game/ui/item_glanz.dart';
import 'package:lifes_game/ui/moment_licht.dart';
import 'package:lifes_game/ui/palette.dart';

/// Die Bewegungen der neuen Oberfläche (ADR-0110).
void main() {
  group('Was am Balken nachläuft', () {
    test('ein Verlust bleibt kurz stehen und läuft dann nach', () {
      final getroffen = const BalkenStand.ruhig(1).weiter(0.6, 0.03);
      expect(getroffen.anteil, 0.6);
      expect(getroffen.nachlauf, 1);

      final kurz = getroffen.weiter(0.6, BalkenStand.halt / 2);
      expect(kurz.nachlauf, 1, reason: 'steht noch');

      var spaeter = kurz;
      for (var i = 0; i < 60; i++) {
        spaeter = spaeter.weiter(0.6, 1 / 30);
      }
      expect(spaeter.nachlauf, 0.6);
    });

    test('Heilung holt den Nachlauf ein, statt ihn stehen zu lassen', () {
      final s = const BalkenStand.ruhig(0.4).weiter(0.9, 0.03);
      expect(s.nachlauf, 0.9);
      expect(s.stoss, 0);
    });

    test('wer etwas wirkt, stößt die Oberfläche an, und sie legt sich', () {
      final s = const BalkenStand.ruhig(1).weiter(0.5, 0.03);
      expect(s.stoss, 1);
      expect(s.weiter(0.5, 2).stoss, lessThan(0.05));
    });

    testWidgets('ein neuer Lauf beginnt ohne Nachlauf', (tester) async {
      Future<void> zeige(double anteil, double zeit) => tester.pumpWidget(
        MaterialApp(
          home: PitBar(
            ratio: anteil,
            color: Palette.leben,
            label: 'Leben',
            zeit: zeit,
          ),
        ),
      );
      await zeige(1, 40);
      await zeige(0.2, 40.1);
      await zeige(1, 0);
      expect(find.text('Leben'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Glanz auf Ausrüstung', () {
    test('der Streif beginnt bei Selten, Funken hat nur Legendäres', () {
      expect(ItemGlanz.hatStreif(null), isFalse);
      expect(ItemGlanz.hatStreif(GearRarity.uncommon), isFalse);
      expect(ItemGlanz.hatStreif(GearRarity.rare), isTrue);
      expect(GearRarity.values.where(ItemGlanz.hatFunken), <GearRarity>[
        GearRarity.legendary,
      ]);
    });

    Widget app(GearRarity s, {bool ruhig = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: ruhig),
        child: Center(
          child: ItemGlanz(
            seltenheit: s,
            child: const SizedBox.square(dimension: 60),
          ),
        ),
      ),
    );

    testWidgets('der Streif zieht einmal und hält an', (tester) async {
      ItemGlanz.lebt = true;
      addTearDown(() => ItemGlanz.lebt = false);
      await tester.pumpWidget(app(GearRarity.epic));
      await tester.pump();
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('Legendäres funkelt, und ohne es ruht der Takt', (
      tester,
    ) async {
      ItemGlanz.lebt = true;
      addTearDown(() => ItemGlanz.lebt = false);
      await tester.pumpWidget(app(GearRarity.legendary));
      await tester.pump(Dauer.moment * 2);
      await tester.pump(const Duration(seconds: 1));
      // Der Takt läuft über einen Zeitgeber. Bliebe er nach dem Abbau
      // stehen, fiele der Test hier mit „Timer still pending“ um.
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('ohne Bewegung am Gerät bleibt alles still', (tester) async {
      ItemGlanz.lebt = true;
      addTearDown(() => ItemGlanz.lebt = false);
      await tester.pumpWidget(app(GearRarity.legendary, ruhig: true));
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('Momente', () {
    double deckkraft(WidgetTester tester) =>
        tester.widget<Opacity>(find.byType(Opacity)).opacity;

    testWidgets('die Rune zeichnet sich erst, dann steht das Bild', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Center(child: RunenFreigabe(child: Text('X'))),
        ),
      );
      await tester.pump(Dauer.feier * 0.4);
      expect(deckkraft(tester), 0);
      await tester.pumpAndSettle();
      expect(deckkraft(tester), 1);
    });

    testWidgets('ohne Bewegung am Gerät steht das Bild sofort', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Center(child: RunenFreigabe(child: Text('X'))),
          ),
        ),
      );
      await tester.pump();
      expect(deckkraft(tester), 1);
    });

    testWidgets('der Lichtimpuls läuft einmal und hält an', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Center(child: LichtImpuls(child: Text('12'))),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('12'), findsOneWidget);
    });
  });
}
