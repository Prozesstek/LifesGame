import 'package:action_combat/action_combat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/action/grube_licht.dart';

void main() {
  group('Fackeln', () {
    test('hängen nur an Wänden mit Boden darunter', () {
      final level = LevelBuilder.build(stage: PitStage(6), seed: 11);
      final fackeln = GrubeLicht.fackelnIn(level);
      expect(fackeln, isNotEmpty);
      const feld = ActionBalance.tileSize;
      for (final f in fackeln) {
        final x = (f.dx / feld).floor();
        final y = (f.dy / feld).floor();
        expect(level.tileAt(x, y), Tile.wand);
        expect(level.tileAt(x, y + 1), isNot(Tile.wand));
      }
    });

    test('dieselbe Karte hat dieselben Fackeln', () {
      final a = LevelBuilder.build(stage: PitStage(3), seed: 5);
      final b = LevelBuilder.build(stage: PitStage(3), seed: 5);
      expect(GrubeLicht.fackelnIn(a), GrubeLicht.fackelnIn(b));
    });

    test('flackern bleibt in seinen Grenzen', () {
      for (var t = 0.0; t < 10; t += 0.013) {
        final f = GrubeLicht.flackern(3, t);
        expect(f, inInclusiveRange(0.85, 1.0));
      }
    });
  });

  group('Flecken', () {
    test('bleiben liegen und verblassen am Ende', () {
      final flecken = Flecken()..fallen(const Vec2(10, 10), EnemyKind.schleim);
      flecken.update(Flecken.lebt - Flecken.verblasst - 1);
      expect(flecken.alle.single.deckkraft, 1);
      flecken.update(Flecken.verblasst / 2 + 1);
      expect(flecken.alle.single.deckkraft, closeTo(0.5, 0.01));
      flecken.update(Flecken.verblasst);
      expect(flecken.alle, isEmpty);
    });

    test('nie mehr als hoechstens, der älteste geht zuerst', () {
      final flecken = Flecken();
      for (var i = 0; i < Flecken.hoechstens + 5; i++) {
        flecken.fallen(Vec2(i.toDouble(), 0), EnemyKind.fussvolk);
      }
      expect(flecken.alle, hasLength(Flecken.hoechstens));
      expect(flecken.alle.first.mitte.dx, 5);
    });

    test('Schleim ist grün, Fussvolk rot', () {
      final (schleim, _, _) = Fleck.farbenFuer(EnemyKind.schleim);
      final (fuss, _, _) = Fleck.farbenFuer(EnemyKind.fussvolk);
      expect(schleim.g, greaterThan(schleim.r));
      expect(fuss.r, greaterThan(fuss.g));
    });
  });
}
