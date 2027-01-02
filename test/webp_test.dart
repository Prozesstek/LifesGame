import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/gear/widgets/character_figure.dart';

import 'bild_helfer.dart';

/// Unter `assets/` liegt nur WebP (02.01.2027) — gut halb so groß wie PNG.
void main() {
  test('kein PNG und kein JPG unter assets/', () {
    final andere = <String>[
      for (final f in Directory('assets').listSync(recursive: true))
        if (RegExp(r'\.(png|jpe?g)$', caseSensitive: false).hasMatch(f.path))
          f.path,
    ];
    expect(andere, isEmpty, reason: 'Umwandeln mit: python tool/webp.py');
  });

  test('Flutter kann jedes Bild öffnen', () async {
    final bilder = Directory('assets')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.webp'))
        .toList();
    expect(bilder.length, greaterThan(300));
    for (final f in bilder) {
      final (breite, hoehe) = await bildGroesse(f.readAsBytesSync());
      expect(breite * hoehe, greaterThan(0), reason: f.path);
    }
  });

  test('jedes Bild, das im Code steht, gibt es', () {
    final pfad = RegExp(r"'(assets/[\w/.-]+\.\w+)'");
    final fehlen = <String>{
      for (final ordner in <String>['lib', 'packages/theory/lib'])
        for (final f in Directory(ordner).listSync(recursive: true))
          if (f is File && f.path.endsWith('.dart'))
            for (final m in pfad.allMatches(f.readAsStringSync()))
              if (!File(m[1]!).existsSync()) m[1]!,
    };
    expect(fehlen, isEmpty);
  });

  test('die Hände jeder Pose sind ein eigenes Bild', () {
    for (final pose in FigurPose.values) {
      expect(pose.haende, isNot(pose.figur));
      expect(File(pose.haende).existsSync(), isTrue, reason: pose.haende);
    }
  });
}
