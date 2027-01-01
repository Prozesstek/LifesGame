import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haustier/haustier.dart';
import 'package:lifes_game/haustier/widgets/tier_stufe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ui.Image> lade(String pfad) async {
    final daten = await rootBundle.load(pfad);
    final codec = await ui.instantiateImageCodec(daten.buffer.asUint8List());
    return (await codec.getNextFrame()).image;
  }

  test('jede Art hat auf jeder Stufe ihr eigenes Bild', () {
    final pfade = <String>{
      for (final art in HaustierArt.values)
        for (final stufe in HaustierStufe.values)
          TierStufe.von(art, stufe).pfad,
    };
    expect(
      pfade,
      hasLength(HaustierArt.values.length * HaustierStufe.values.length),
    );
  });

  for (final art in HaustierArt.values) {
    test('${art.label}: Kopf, Augen, Hals und Bauch liegen im Bild', () async {
      for (final stufe in HaustierStufe.values) {
        final tier = TierStufe.von(art, stufe);
        final bild = await lade(tier.pfad);
        final flaeche =
            Offset.zero &
            ui.Size(bild.width.toDouble(), bild.height.toDouble());
        for (final punkt in <Offset>[
          tier.kopf,
          tier.hals,
          tier.bauch,
          for (final auge in tier.augen) ...<Offset>[
            auge.topLeft,
            auge.bottomRight,
          ],
        ]) {
          expect(flaeche.contains(punkt), isTrue, reason: '$stufe $punkt');
        }
      }
    });
  }

  test('mit jeder Stufe wird es größer', () {
    final hoehen = HaustierStufe.values.map(TierStufe.hoeheVon).toList();
    for (var i = 1; i < hoehen.length; i++) {
      expect(hoehen[i], greaterThan(hoehen[i - 1]));
    }
  });
}
