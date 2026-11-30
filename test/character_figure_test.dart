import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gear/gear.dart';
import 'package:lifes_game/gear/widgets/character_figure.dart';
import 'package:lifes_game/ui/pixel_art.dart';

/// Helm, Rüstung und Waffe auf der Figur im Ausrüstungs-Bildschirm.
///
/// Dieselben Nähte wie in `gear_icon_test.dart` — jeder Helm hat eine
/// Zeichnung, jede Zeichnung ist da und angemeldet — plus die eine
/// Zusage, an der das Bild hängt: **gleich groß wie die Figur**, sonst
/// sitzt der Helm nicht auf dem Kopf.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('jedes Stück auf Helm, Rüstung und Waffe hat eine Zeichnung', () {
    // Schuhe sind die Ausnahme: Bisher trägt nur der Schattenstiefel ein Bild.
    final plaetze = CharacterFigure.layers.where((s) => s != GearSlot.schuhe);
    for (final slot in plaetze) {
      for (final item in GearCatalog.forSlot(slot)) {
        expect(
          CharacterFigure.overlays,
          contains(item.id),
          reason: '${item.name} steht im Laden, aber die Figur trägt es nicht.',
        );
      }
    }
  });

  test('keine Zeichnung zeigt auf ein Stück, das es nicht gibt', () {
    final ids = GearCatalog.all.map((item) => item.id);
    for (final id in CharacterFigure.overlays.keys) {
      expect(ids, contains(id));
    }
  });

  test('jede Zeichnung ist ein PNG in der Größe der Figur', () async {
    final figur = await rootBundle.load(CharacterFigure.assetPath);
    final breite = figur.getUint32(16);
    final hoehe = figur.getUint32(20);
    expect(breite, PixelArt.assetSize);

    for (final pfad in CharacterFigure.overlays.values) {
      final daten = await rootBundle.load(pfad);
      expect(daten.getUint32(0), 0x89504E47, reason: '$pfad ist kein PNG.');
      expect(daten.getUint32(16), breite, reason: pfad);
      expect(daten.getUint32(20), hoehe, reason: pfad);
    }
  });

  Future<void> zeige(WidgetTester tester, {List<String> worn = const []}) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            height: 400,
            child: CharacterFigure(worn: worn),
          ),
        ),
      ),
    );
  }

  List<String> figurenbilder(WidgetTester tester) => tester
      .widgetList<PixelArt>(find.byType(PixelArt))
      .map((b) => b.assetPath)
      .where((p) => p.startsWith('assets/character/'))
      .toList();

  testWidgets('ohne Helm steht nur die Figur da', (tester) async {
    await zeige(tester);

    expect(figurenbilder(tester), <String>[CharacterFigure.assetPath]);
  });

  testWidgets('Rüstung, Waffe und Helm liegen in dieser Reihenfolge', (
    tester,
  ) async {
    // Absichtlich verdreht übergeben: gestapelt wird nach Platz, nicht
    // nach Liste — sonst läge die Rüstung je nach Zufall über dem Helm.
    await zeige(
      tester,
      worn: <String>['gear-drachenhelm', 'gear-kurzbogen', 'gear-lederwams'],
    );

    expect(figurenbilder(tester), <String>[
      FigurPose.bogen.figur,
      CharacterFigure.overlays['gear-lederwams']!,
      CharacterFigure.overlays['gear-kurzbogen']!,
      CharacterFigure.overlays['gear-drachenhelm']!,
      FigurPose.bogen.haende,
    ]);
  });

  testWidgets('Schattenstiefel stehen über der Rüstung, unter der Waffe', (
    tester,
  ) async {
    await zeige(
      tester,
      worn: <String>[
        'gear-kurzbogen',
        'gear-schattenstiefel',
        'gear-lederwams',
      ],
    );

    expect(figurenbilder(tester), <String>[
      FigurPose.bogen.figur,
      CharacterFigure.overlays['gear-lederwams']!,
      CharacterFigure.overlays['gear-schattenstiefel']!,
      CharacterFigure.overlays['gear-kurzbogen']!,
      FigurPose.bogen.haende,
    ]);
  });

  testWidgets('Schuhe ohne Bild lassen die Füsse frei', (tester) async {
    await zeige(tester, worn: <String>['gear-feste-stiefel']);

    expect(figurenbilder(tester), <String>[CharacterFigure.assetPath]);
  });

  testWidgets('Ring und Talisman zeigen sich nicht auf der Figur', (
    tester,
  ) async {
    final ring = GearCatalog.forSlot(GearSlot.ring).first.id;
    await zeige(tester, worn: <String>[ring]);

    expect(figurenbilder(tester), <String>[CharacterFigure.assetPath]);
  });

  testWidgets('der Kopf im Kreis trägt denselben Helm wie die Figur', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: CharacterKopf(seite: 52, worn: <String>['gear-lederkappe']),
        ),
      ),
    );

    expect(tester.getSize(find.byType(CharacterKopf)), const Size(52, 52));
    final figur = tester.widget<CharacterFigure>(find.byType(CharacterFigure));
    expect(figur.worn, <String>['gear-lederkappe']);
  });

  testWidgets('mit einer Waffe steht die Figur in ihrer Pose', (tester) async {
    // AktivesBrett, 30.11.2026: Bögen wie der Bogen, Stäbe und der Speer
    // wie der Stab, alles andere wie das Schwert.
    const erwartet = <String, FigurPose>{
      'gear-kurzbogen': FigurPose.bogen,
      'gear-langbogen': FigurPose.bogen,
      'gear-eichenstab': FigurPose.stab,
      'gear-langspeer': FigurPose.stab,
      'gear-uebungsklinge': FigurPose.schwert,
      'gear-streitkolben': FigurPose.schwert,
      'gear-blutsichel': FigurPose.schwert,
    };
    for (final MapEntry(key: id, value: pose) in erwartet.entries) {
      expect(CharacterFigure.poseFor(<String>[id]), pose, reason: id);
    }
    expect(CharacterFigure.poseFor(<String>['gear-lederwams']), isNull);
  });

  test('jede Pose hat ihre Figur und ihre Hände', () {
    for (final pose in FigurPose.values) {
      expect(File(pose.figur).existsSync(), isTrue, reason: pose.figur);
      expect(File(pose.haende).existsSync(), isTrue, reason: pose.haende);
    }
  });
}
