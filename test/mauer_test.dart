import 'dart:io';
import 'dart:ui' as ui;

import 'package:action_combat/action_combat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/action/action_sprites.dart';
import 'package:lifes_game/action/mauer.dart';

/// Die Mauern der Grube (30.12.2026).
void main() {
  final level = Level.parse('Halle', const <String>[
    '#######',
    '#######',
    '#..@..#',
    '#.##..#',
    '#.....#',
    '#######',
  ]);

  test('vorn ist, wo Boden davor liegt', () {
    expect(Mauer.teilAn(level, 3, 1), Mauerteil.front);
    expect(Mauer.teilAn(level, 3, 0), Mauerteil.krone);
    expect(Mauer.teilAn(level, 0, 3), Mauerteil.krone, reason: 'Seitenwand');
    expect(Mauer.teilAn(level, 3, 5), Mauerteil.krone, reason: 'unten');
    expect(Mauer.teilAn(level, 1, 2), isNull, reason: 'Boden');
  });

  test('alle Reihen gibt es nur, wo dahinter noch Mauer ist', () {
    expect(Mauer.istDick(level, 3, 1), isTrue);
    expect(Mauer.istDick(level, 2, 3), isFalse);
    const feld = ActionBalance.tileSize;
    expect(
      Mauer.duenneHoehe(feld) - feld,
      inInclusiveRange(0, 8),
      reason: 'Mehr verdeckte den Boden dahinter.',
    );
  });

  test('beide Hälften eines Paars gehören zum selben Stück', () {
    for (var y = 0; y < 60; y++) {
      for (var x = 0; x < 60; x += Mauer.felder) {
        expect(Mauer.stueckAn(x, y), Mauer.stueckAn(x + 1, y));
      }
    }
  });

  test('jedes Stück kommt vor, das glatte am häufigsten', () {
    final zahl = <Mauerstueck, int>{};
    for (var y = 0; y < 200; y++) {
      for (var x = 0; x < 200; x += Mauer.felder) {
        final stueck = Mauer.stueckAn(x, y);
        zahl[stueck] = (zahl[stueck] ?? 0) + 1;
      }
    }
    expect(zahl.keys, unorderedEquals(Mauerstueck.values));
    for (final stueck in Mauerstueck.values.skip(1)) {
      expect(zahl[stueck], lessThan(zahl[Mauerstueck.glatt]!));
    }
  });

  test('die Bilder haben die Maße, nach denen gezeichnet wird', () async {
    Future<ui.Image> lade(String datei) async {
      final bytes = File('${GrubeFiguren.folder}/$datei').readAsBytesSync();
      final codec = await ui.instantiateImageCodec(bytes);
      return (await codec.getNextFrame()).image;
    }

    for (final stueck in Mauerstueck.values) {
      final bild = await lade(stueck.datei);
      expect(bild.width, Mauer.bildBreite, reason: stueck.datei);
      expect(
        bild.height,
        Mauer.bildHoehe + 2 * Mauer.luft,
        reason: stueck.datei,
      );
    }
    final krone = await lade(Mauer.krone);
    expect(krone.width, Mauer.bildBreite);
    expect(krone.height, Mauer.bildBreite);
    expect(
      (await lade(Mauer.fackel)).height,
      greaterThan(Mauer.flammenHoehe * 2),
    );
  });
}
