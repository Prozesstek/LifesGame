import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/ui/runen_rahmen.dart';

import 'bild_helfer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const bild = 505;
  const punkt = RunenRahmen.bildpunkt;

  test('das Bild ist abgelegt', () async {
    final daten = await rootBundle.load(RunenRahmen.pfad);
    expect(daten, istWebp);
  });

  test('die Stücke liegen lückenlos, von einer Gewohnheit bis zur Tafel', () {
    for (final ziel in <double>[60, 91.5, 280, bild * punkt, 700]) {
      final stuecke = RahmenStueck.teile(ziel, bild);
      expect(stuecke.first.von, 0);
      expect(stuecke.last.bis, ziel);
      for (var i = 1; i < stuecke.length; i++) {
        expect(stuecke[i].von, stuecke[i - 1].bis, reason: '$ziel');
      }
    }
  });

  test('Anfang und Ende werden nie gedehnt', () {
    for (final ziel in <double>[60, 91.5, 280, 700]) {
      final stuecke = RahmenStueck.teile(ziel, bild);
      for (final s in <RahmenStueck>[stuecke.first, stuecke.last]) {
        expect(
          (s.bis - s.von) / (s.bisBild - s.vonBild),
          closeTo(punkt, 1e-6),
          reason: '$ziel',
        );
      }
      expect(stuecke.first.vonBild, 0);
      expect(stuecke.last.bisBild, bild);
    }
  });
}
