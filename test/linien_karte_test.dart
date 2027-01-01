import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/lagerfeuer/am_feuer.dart';
import 'package:lifes_game/lagerfeuer/widgets/lagerfeuer_karte.dart';
import 'package:lifes_game/ui/linien_karte.dart';
import 'package:lifes_game/ui/palette.dart';

void main() {
  Future<void> zeige(WidgetTester tester, Widget kind) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(child: SizedBox(width: 360, child: kind)),
      ),
    ),
  );

  testWidgets('ein Tipp auf den Inhalt geht durch den Rahmen', (tester) async {
    var tipps = 0;
    await zeige(
      tester,
      LinienKarte(
        padding: EdgeInsets.zero,
        child: TextButton(onPressed: () => tipps++, child: const Text('Ei')),
      ),
    );

    await tester.tap(find.text('Ei'));

    expect(tipps, 1);
  });

  testWidgets('die Linie am Lagerfeuer wird warm, wenn es brennt', (
    tester,
  ) async {
    for (final brennt in <bool>[false, true]) {
      await zeige(
        tester,
        LagerfeuerKarte(
          amFeuer: AmFeuer(
            brennt: brennt,
            rueckfrageOffen: false,
            truheWartet: false,
            aufgabenAbholbar: 0,
          ),
          onOpen: () {},
        ),
      );

      expect(
        tester.widget<LinienKarte>(find.byType(LinienKarte)).licht,
        brennt ? Palette.tintLava : Palette.rahmenLicht,
      );
    }
  });
}
