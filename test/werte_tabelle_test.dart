import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/gear/copy_text.dart';
import 'package:lifes_game/gear/widgets/werte_tabelle.dart';

void main() {
  testWidgets('Zahlen und Unterschiede stehen linksbündig untereinander', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: WerteTabelle(
            zeilen: <StatLine>[
              StatLine(label: 'Angriffsschaden', value: 7, diff: -120),
              StatLine(label: 'Leben', value: 1495, diff: 3),
            ],
          ),
        ),
      ),
    );
    double links(String text) => tester.getTopLeft(find.text(text)).dx;
    expect(links('Leben'), links('Angriffsschaden'));
    expect(links('+1495'), links('+7'));
    expect(links('+3'), links('−120'));
  });
}
