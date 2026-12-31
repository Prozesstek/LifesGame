import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/home/widgets/berg_himmel.dart';

void main() {
  testWidgets('das Bild ist abgelegt und hat die Maße der Vorlage', (
    tester,
  ) async {
    // Der Maler rechnet Feuer und Kristalle aus diesen Maßen.
    await tester.runAsync(() async {
      final daten = await rootBundle.load(BergHimmel.bild);
      final bild = await decodeImageFromList(daten.buffer.asUint8List());
      expect(
        Size(bild.width.toDouble(), bild.height.toDouble()) *
            BergHimmel.bildpunkt,
        BergHimmel.bildGroesse,
      );
    });
  });

  testWidgets('steht in Tests still und zeigt, was davor liegt', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: BergHimmel(child: Text('x'))),
    );
    await tester.pumpAndSettle();

    expect(find.text('x'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lebt sonst, ohne die Seite davor neu zu bauen', (tester) async {
    BergHimmel.lebt = true;
    addTearDown(() => BergHimmel.lebt = false);
    var gebaut = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: BergHimmel(
          child: Builder(
            builder: (_) {
              gebaut++;
              return const Text('x');
            },
          ),
        ),
      ),
    );
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(tester.hasRunningAnimations, isTrue);
    expect(gebaut, 1);
    expect(tester.takeException(), isNull);
  });
}
