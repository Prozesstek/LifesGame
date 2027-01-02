import 'dart:ui' as ui;

import 'package:action_combat/action_combat.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/action/action_sprites.dart';
import 'package:lifes_game/action/bodenplatten.dart';
import 'package:lifes_game/action/boss_text.dart';
import 'package:lifes_game/action/figure_state.dart';
import 'package:lifes_game/action/laufstaub.dart';

EntityView _view({
  required Vec2 at,
  Vec2 facing = const Vec2(1, 0),
  EnemyKind kind = EnemyKind.fussvolk,
}) {
  return EntityView(
    id: 1,
    faction: Faction.gegner,
    kind: kind,
    position: at,
    radius: 10,
    hpRatio: 1,
    facing: facing,
    isAlive: true,
  );
}

void main() {
  group('Die Streifen passen zu ihren Dateien', () {
    // **Die Zahlen in `GrubeFiguren` sind abgezählt, nicht gelesen.** Ein
    // Streifen mit sechs statt acht Bildern liefe trotzdem — er zeigte
    // nur ab dem siebten Bild ins Leere. Dieser Test liest die Dateien.
    testWidgets('jede Datei ist angemeldet und so breit wie ihre Bilder', (
      tester,
    ) async {
      await tester.runAsync(() async {
        for (final figure in GrubeFiguren.all) {
          for (final strip in figure.strips.values) {
            final data = await rootBundle.load(
              '${GrubeFiguren.folder}/${strip.file}',
            );
            final codec = await ui.instantiateImageCodec(
              data.buffer.asUint8List(),
            );
            final image = (await codec.getNextFrame()).image;

            expect(
              image.width,
              (strip.frames * figure.frameSize).round(),
              reason: strip.file,
            );
            expect(image.height, figure.frameSize.round(), reason: strip.file);
          }
        }
      });
    });

    testWidgets('jede Bodenplatte ist angemeldet und quadratisch', (
      tester,
    ) async {
      // Fehlt eine, liegt still das Schachbrett da — niemand merkt es.
      expect(GrubeFiguren.files, contains(GrubeFiguren.crit));
      await tester.runAsync(() async {
        for (final platte in Bodenplatte.values) {
          expect(GrubeFiguren.files, contains(platte.datei));
          final data = await rootBundle.load(
            '${GrubeFiguren.folder}/${platte.datei}',
          );
          final codec = await ui.instantiateImageCodec(
            data.buffer.asUint8List(),
          );
          final image = (await codec.getNextFrame()).image;
          expect(image.width, Bodenbelag.bildKante, reason: platte.datei);
          expect(image.height, Bodenbelag.bildKante, reason: platte.datei);
        }
      });
    });

    testWidgets('jeder Auslauf ist angemeldet und ragt gleich weit über', (
      tester,
    ) async {
      // Sonst säße das Gras verschoben über seiner Platte.
      const soll = Bodenbelag.bildKante + 2 * Bodenbelag.ueberhang;
      await tester.runAsync(() async {
        for (final rand in Bodenplatte.values.map((p) => p.rand).nonNulls) {
          expect(GrubeFiguren.files, contains(rand));
          final data = await rootBundle.load('${GrubeFiguren.folder}/$rand');
          final codec = await ui.instantiateImageCodec(
            data.buffer.asUint8List(),
          );
          final image = (await codec.getNextFrame()).image;
          expect(image.width, soll, reason: rand);
          expect(image.height, soll, reason: rand);
        }
      });
    });

    test(
      'die Platten sind fest gewürfelt, alle kommen vor, glatt überwiegt',
      () {
        final zaehler = <Bodenplatte, int>{};
        for (var y = 0; y < 60; y++) {
          for (var x = 0; x < 60; x++) {
            final hier = Bodenbelag.an(x, y);
            expect(Bodenbelag.an(x, y), hier);
            zaehler[hier.platte] = (zaehler[hier.platte] ?? 0) + 1;
          }
        }
        expect(zaehler.keys.toSet(), Bodenplatte.values.toSet());
        expect(zaehler[Bodenplatte.glatt], greaterThan(3600 ~/ 2));
      },
    );

    testWidgets('der Ausschnitt des Steins liegt genau um den Stein', (
      tester,
    ) async {
      // Stimmt er nicht, stehen zwischen den Wandblöcken Lücken — oder
      // der Stein ist angeschnitten.
      await tester.runAsync(() async {
        final data = await rootBundle.load(
          '${GrubeFiguren.folder}/${GrubeFiguren.stein}',
        );
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final image = (await codec.getNextFrame()).image;
        final rgba = (await image.toByteData())!;

        var links = image.width, oben = image.height, rechts = 0, unten = 0;
        for (var y = 0; y < image.height; y++) {
          for (var x = 0; x < image.width; x++) {
            final alpha = rgba.getUint8((y * image.width + x) * 4 + 3);
            if (alpha == 0) continue;
            if (x < links) links = x;
            if (y < oben) oben = y;
            if (x + 1 > rechts) rechts = x + 1;
            if (y + 1 > unten) unten = y + 1;
          }
        }
        expect(
          Rect.fromLTRB(
            links.toDouble(),
            oben.toDouble(),
            rechts.toDouble(),
            unten.toDouble(),
          ),
          GrubeFiguren.steinAusschnitt,
        );
      });
    });

    test('jede Art in der Grube hat eine Figur', () {
      for (final kind in EnemyKind.values) {
        expect(GrubeFiguren.forKind(kind).has(Pose.idle), isTrue);
      }
    });

    test('keine zwei Arten teilen sich ein Bild', () {
      // Jede Art verlangt eine andere Antwort (`EnemyKind`). Sähen zwei
      // gleich aus — der Schleim und sein Schleimling, das Blutauge und
      // das Wächterauge —, wüsste man nicht, welche gefragt ist.
      final bilder = <String, EnemyKind>{};
      for (final kind in EnemyKind.values) {
        final datei = GrubeFiguren.forKind(kind).stripFor(Pose.idle).file;
        expect(
          bilder.containsKey(datei),
          isFalse,
          reason: '$kind und ${bilder[datei]} teilen sich $datei',
        );
        bilder[datei] = kind;
        expect(GrubeFiguren.all, contains(GrubeFiguren.forKind(kind)));
      }
    });

    test('jeder Wächter hat ein eigenes Bild und einen eigenen Namen', () {
      // ADR-0062: Vier Wächter, je Lauf einer. Sähen zwei gleich aus oder
      // hiessen gleich, wüsste man nicht, worauf man sich einstellen muss.
      final bilder = <String>{
        for (final boss in BossKind.values)
          GrubeFiguren.forBoss(boss).stripFor(Pose.idle).file,
      };
      final namen = <String>{
        for (final boss in BossKind.values) BossText.nameOf(boss),
      };
      final zeilen = <String>{
        for (final boss in BossKind.values) BossText.hintOf(boss),
      };

      expect(bilder, hasLength(BossKind.values.length));
      expect(namen, hasLength(BossKind.values.length));
      expect(zeilen, hasLength(BossKind.values.length));
      for (final boss in BossKind.values) {
        expect(GrubeFiguren.all, contains(GrubeFiguren.forBoss(boss)));
      }
    });

    test('alle vier Wächter sind gleich gross gezeichnet', () {
      // Sie teilen sich den Radius (`ActionBalance.bossRadius`). Ein
      // Bild, das grösser wäre als sein Kreis, liesse sich dort treffen,
      // wo nichts ist.
      // Gemessen wird, was zu sehen ist, nicht der Rahmen: Der Zyklop
      // (28.12.2026) liegt in einem grossen Rahmen, weil sein Staub weit
      // reicht. Ein paar Punkte Spiel bleiben, wie schon zwischen den alten.
      final hoehen = <double>[
        for (final boss in BossKind.values)
          GrubeFiguren.forBoss(boss).visibleHeight,
      ];
      for (final hoehe in hoehen) {
        expect(hoehe, closeTo(80, 6));
      }
    });

    test('die Füsse liegen im Bild, der Kopf darüber', () {
      for (final figure in GrubeFiguren.all) {
        expect(figure.footY, lessThanOrEqualTo(figure.frameSize));
        expect(figure.topY, lessThan(figure.footY));
        expect(figure.visibleHeight, greaterThan(0));
      }
    });
  });

  group('Welches Bild dran ist', () {
    const strip = SpriteStrip('x.png', 4, fps: 10);

    test('in Schleife beginnt der Streifen von vorn', () {
      expect(strip.frameAt(0), 0);
      expect(strip.frameAt(0.35), 3);
      expect(strip.frameAt(0.45), 0);
    });

    test('ohne Schleife bleibt er auf dem letzten Bild liegen', () {
      expect(strip.frameAt(0.45, loop: false), 3);
      expect(strip.frameAt(99, loop: false), 3);
    });
  });

  group('Welche Pose gilt', () {
    test('ein Schlag schlägt den Treffer, ein Treffer das Laufen', () {
      expect(
        poseFor(
          attackLeft: 0.1,
          attackPose: Pose.attack2,
          hurtLeft: 0.1,
          isMoving: true,
        ),
        Pose.attack2,
      );
      expect(
        poseFor(
          attackLeft: 0,
          attackPose: Pose.attack,
          hurtLeft: 0.1,
          isMoving: true,
        ),
        Pose.hurt,
      );
      expect(
        poseFor(
          attackLeft: 0,
          attackPose: Pose.attack,
          hurtLeft: 0,
          isMoving: true,
        ),
        Pose.walk,
      );
      expect(
        poseFor(
          attackLeft: 0,
          attackPose: Pose.attack,
          hurtLeft: 0,
          isMoving: false,
        ),
        Pose.idle,
      );
    });
  });

  group('Was eine Figur tut', () {
    const dt = 1 / 60;

    test('wer sich bewegt, läuft; wer steht, steht', () {
      final state = FigureState(Vec2.zero, figure: GrubeFiguren.fussvolk);
      var at = Vec2.zero;

      for (var i = 0; i < 30; i++) {
        at = at + const Vec2(1.5, 0); // 90 Punkte je Sekunde
        state.update(_view(at: at), dt);
      }
      expect(state.pose, Pose.walk);

      for (var i = 0; i < 30; i++) {
        state.update(_view(at: at), dt);
      }
      expect(state.pose, Pose.idle);
    });

    test('der Blick folgt der Richtung, rein senkrecht behält er sie', () {
      final state = FigureState(Vec2.zero, figure: GrubeFiguren.fussvolk);

      state.update(_view(at: Vec2.zero, facing: const Vec2(-1, 0)), dt);
      expect(state.facesLeft, isTrue);

      state.update(_view(at: Vec2.zero, facing: const Vec2(0, 1)), dt);
      expect(state.facesLeft, isTrue);

      // Umgedreht wird sich erst, wenn der Blick bleibt.
      for (var i = 0; i < 4; i++) {
        state.update(_view(at: Vec2.zero, facing: const Vec2(1, 0.2)), dt);
      }
      expect(state.facesLeft, isFalse);
    });

    test('ein Schlag dauert so lange wie sein Streifen, dann endet er', () {
      final figure = GrubeFiguren.fussvolk;
      final state = FigureState(Vec2.zero, figure: figure);
      state.swing(Pose.attack);

      final dauer = figure.stripFor(Pose.attack).duration;
      var zeit = 0.0;
      while (zeit < dauer - dt) {
        state.update(_view(at: Vec2.zero), dt);
        zeit += dt;
      }
      expect(state.pose, Pose.attack);

      for (var i = 0; i < 5; i++) {
        state.update(_view(at: Vec2.zero), dt);
      }
      expect(state.pose, Pose.idle);
    });

    test('ein Treffer unterbricht weder Stand noch Schlag', () {
      final state = FigureState(Vec2.zero, figure: GrubeFiguren.held);

      // Ein eigenes Bild fürs Zucken hat bisher keiner: Dann bleibt die
      // Figur, wie sie ist, statt kurz stillzustehen.
      state.hit();
      state.update(_view(at: Vec2.zero), dt);
      expect(state.pose, Pose.idle);

      state.swing(Pose.attack);
      state.hit();
      state.update(_view(at: Vec2.zero), dt);
      expect(state.pose, Pose.attack);
    });
  });

  group('Laufen ohne zu rutschen', () {
    const dt = 1 / 60;

    /// Wie weit der Streifen in einer Sekunde läuft, bei [tempo].
    double streifenZeit(Figure figur, double tempo) {
      final state = FigureState(Vec2.zero, figure: figur);
      var at = Vec2.zero;
      void lauf() {
        at = at + Vec2(tempo * dt, 0);
        state.update(_view(at: at), dt);
      }

      for (var i = 0; i < 60; i++) {
        lauf();
      }
      final vorher = state.poseTime;
      for (var i = 0; i < 60; i++) {
        lauf();
      }
      return state.poseTime - vorher;
    }

    test('die Füsse gehen so weit wie die Figur', () {
      const figur = GrubeFiguren.fussvolk;
      final streifen = figur.stripFor(Pose.walk);
      const tempo = ActionBalance.trashSpeed;

      final weg =
          streifenZeit(figur, tempo) /
          streifen.duration *
          streifen.weg! *
          figur.scale;

      expect(weg, closeTo(tempo, 1));
    });

    test('niemand strampelt', () {
      expect(
        streifenZeit(GrubeFiguren.fussvolk, 2000),
        closeTo(FigureState.schnellster, 0.02),
      );
    });

    test('ein Schritt lang zur Seite sehen dreht den Läufer nicht um', () {
      final state = FigureState(Vec2.zero, figure: GrubeFiguren.held);
      state.update(_view(at: Vec2.zero, facing: const Vec2(1, 0)), dt);

      state.update(_view(at: Vec2.zero, facing: const Vec2(-1, 0)), dt);
      expect(state.facesLeft, isFalse);

      for (var i = 0; i < 4; i++) {
        state.update(_view(at: Vec2.zero, facing: const Vec2(-1, 0)), dt);
      }
      expect(state.facesLeft, isTrue);
    });

    test('beim Anlaufen nach vorn, beim Anhalten zurück, dann gerade', () {
      final state = FigureState(Vec2.zero, figure: GrubeFiguren.held);
      var at = Vec2.zero;
      for (var i = 0; i < 6; i++) {
        at = at + const Vec2(2, 0);
        state.update(_view(at: at), dt);
      }
      expect(state.neigung, greaterThan(0.03));

      for (var i = 0; i < 120; i++) {
        at = at + const Vec2(2, 0);
        state.update(_view(at: at), dt);
      }
      expect(state.neigung, closeTo(0, 0.005));

      for (var i = 0; i < 6; i++) {
        state.update(_view(at: at), dt);
      }
      expect(state.neigung, lessThan(-0.03));
    });

    test('Staub kommt vom Laufen, nicht vom Stehen oder Springen', () {
      final staub = Laufstaub()..lauf(1, Offset.zero);
      staub.lauf(1, const Offset(500, 0));
      expect(staub.anzahl, 0);

      for (var i = 1; i <= 30; i++) {
        staub.lauf(1, Offset(500 + i * 2.0, 0));
      }
      expect(staub.anzahl, greaterThan(0));

      staub.advance(Laufstaub.dauer);
      expect(staub.anzahl, 0);
    });
  });

  group('Wer fällt', () {
    test('kippt um, liegt, verblasst und verschwindet', () {
      final fallen = FallenFigure(
        figure: GrubeFiguren.fussvolk,
        at: Vec2.zero,
        facesLeft: false,
      );

      expect(fallen.opacity, 1);
      fallen.age = fallen.duration * 0.5;
      expect(fallen.opacity, 1);
      fallen.age = fallen.duration * 0.9;
      expect(fallen.opacity, inExclusiveRange(0, 1));
      fallen.age = fallen.duration;
      expect(fallen.isAlive, isFalse);
    });

    test('wer keinen Sterbe-Streifen hat, verschwindet trotzdem', () {
      final fallen = FallenFigure(
        figure: GrubeFiguren.schuetze,
        at: Vec2.zero,
        facesLeft: false,
      );

      expect(fallen.duration, FallenFigure.shrinkTime + FallenFigure.lieTime);
    });
  });
}
