import 'dart:math' as math;

import 'package:action_combat/action_combat.dart';
import 'package:test/test.dart';

Level _bau(int stufe, int seed) =>
    LevelBuilder.build(stage: PitStage(stufe), seed: seed);

String _sortiert(String zeichen) => (zeichen.split('')..sort()).join();

void main() {
  group('Die Aufstellung (ADR-0108)', () {
    test('niemand geht verloren, und keine Wand verschiebt sich', () {
      for (final raum in RoomCatalog.rooms) {
        for (var seed = 0; seed < 20; seed++) {
          final neu = Aufstellung.stelle(
            math.Random(seed),
            raum,
            const <String>['E', 'E', 'k'],
          );
          String wer(List<String> r) => r.join().replaceAll(RegExp('[.#]'), '');
          String waende(List<String> r) =>
              r.join('\n').replaceAll(RegExp('[^#\n]'), '.');

          expect(_sortiert(wer(neu)), _sortiert('${wer(raum)}EEk'));
          expect(waende(neu), waende(raum));
        }
      }
    });

    test('derselbe Raum steht jedes Mal anders', () {
      final raum = RoomCatalog.rooms.first;
      final bilder = <String>{
        for (var seed = 0; seed < 50; seed++)
          Aufstellung.stelle(math.Random(seed), raum, const <String>[])
              .join('\n'),
      };

      expect(bilder, hasLength(50));
    });

    test('kein Raum ist spiegelgleich wie im Katalog', () {
      for (final raum in RoomCatalog.rooms) {
        for (var seed = 0; seed < 20; seed++) {
          final neu =
              Aufstellung.stelle(math.Random(seed), raum, const <String>[]);
          final gespiegelt = <String>[
            for (final zeile in neu) zeile.split('').reversed.join(),
          ];
          expect(neu, isNot(gespiegelt));
        }
      }
    });

    test('sie stehen in Trupps, nicht gleichmässig verteilt', () {
      // Der nächste Nachbar ist deutlich näher, als wenn jeder für sich
      // ausgewürfelt würde: 16 auf 140 Felder lägen im Schnitt 1,5
      // Felder auseinander.
      final raum = List<String>.filled(10, '.' * 14);
      var summe = 0.0;
      var anzahl = 0;
      for (var seed = 0; seed < 60; seed++) {
        final neu = Aufstellung.stelle(
          math.Random(seed),
          raum,
          List<String>.filled(16, 'e'),
        );
        final orte = <Vec2>[
          for (var y = 0; y < neu.length; y++)
            for (var x = 0; x < neu[y].length; x++)
              if (neu[y][x] == 'e') Vec2(x.toDouble(), y.toDouble()),
        ];
        for (final o in orte) {
          summe += orte
              .where((p) => !identical(p, o))
              .map((p) => p.distanceTo(o))
              .reduce(math.min);
          anzahl++;
        }
      }
      expect(summe / anzahl, lessThan(1.35));
    });

    test('kaum einer steht genau in der Mitte seines Feldes', () {
      final level = _bau(20, 3);
      final verstreut = level.spawns.where((s) => !s.versatz.isZero).length;
      final fest = level.spawns.where(
        (s) => s.kind == EnemyKind.endgegner || s.kind == EnemyKind.brocken,
      );

      expect(verstreut, level.spawns.length - fest.length);
      expect(fest.every((s) => s.versatz.isZero), isTrue);
    });

    test('niemand steckt in einer Wand', () {
      for (final stufe in <int>[1, 30]) {
        for (var seed = 0; seed < 30; seed++) {
          final level = _bau(stufe, seed);
          final welt = ActionWorld(
            level: level,
            heroStats: ActionStats.gereift,
            stage: PitStage(stufe),
            seed: seed,
          );
          for (final v in welt.views) {
            const size = ActionBalance.tileSize;
            for (var y = ((v.position.y - v.radius) / size).floor();
                y <= ((v.position.y + v.radius) / size).floor();
                y++) {
              for (var x = ((v.position.x - v.radius) / size).floor();
                  x <= ((v.position.x + v.radius) / size).floor();
                  x++) {
                if (!level.isWallAt(x, y)) continue;
                final nah = Vec2(
                  v.position.x.clamp(x * size, (x + 1) * size),
                  v.position.y.clamp(y * size, (y + 1) * size),
                );
                expect(
                  nah.distanceTo(v.position),
                  greaterThanOrEqualTo(v.radius - 0.01),
                  reason: 'Stufe $stufe, $seed: ${v.kind}',
                );
              }
            }
          }
        }
      }
    });
  });
}
