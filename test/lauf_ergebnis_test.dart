import 'package:action_combat/action_combat.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/action/staerker_werden.dart';
import 'package:lifes_game/combat/widgets/lauf_balken.dart';
import 'package:lifes_game/combat/widgets/lauf_ende.dart';
import 'package:lifes_game/combat/widgets/lauf_ergebnis.dart';
import 'package:lifes_game/combat/widgets/lauf_knoepfe.dart';
import 'package:lifes_game/combat/widgets/lauf_wort.dart';
import 'package:lifes_game/ui/holz.dart';
import 'package:lifes_game/ui/level_abzeichen.dart';
import 'package:lifes_game/ui/palette.dart';
import 'package:progression/progression.dart';

/// Das Blatt am Ende eines Laufs: Überschrift, Ebene und Zeit, Beute, die
/// hereinkommt, zuletzt „Weiter“ — nach einer Niederlage statt der Beute
/// drei Tipps (ADR-0084).
///
/// Die Grenze aus ADR-0032 bleibt bewacht: Was das Blatt an Beute zeigt,
/// ist genau, was `LadderController.recordRun` gebucht hat. Ein zweiter
/// Sieg bucht nichts und zeigt nichts.
void main() {
  Future<void> zeige(
    WidgetTester tester, {
    bool won = true,
    int xp = 55,
    int gold = 22,
    bool newBest = false,
    bool timedOut = false,
    List<StaerkerTipp> tipps = const <StaerkerTipp>[],
    int? xpVorher,
    LaufWeite? weite,
    bool naechsteEtage = false,
    bool zeigtBuch = false,
    void Function(LaufWahl?)? danach,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  final wahl = await showDialog<LaufWahl>(
                    context: context,
                    builder: (_) => LaufErgebnis(
                      won: won,
                      stage: 12,
                      seconds: 84,
                      earnedXp: xp,
                      earnedGold: gold,
                      newBest: newBest,
                      timedOut: timedOut,
                      tipps: tipps,
                      xpVorher: xpVorher,
                      weite: weite,
                      naechsteEtage: naechsteEtage,
                      zeigtBuch: zeigtBuch,
                    ),
                  );
                  danach?.call(wahl);
                },
                child: const Text('los'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('los'));
    await tester.pump();
  }

  Opacity deckkraftVon(WidgetTester tester, Finder finder) =>
      tester.widget<Opacity>(
        find.ancestor(of: finder, matching: find.byType(Opacity)).first,
      );

  Color? farbeVon(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style?.color;

  group('Sieg', () {
    testWidgets('„Sieg“ in Gold, Etage und Zeit stehen sofort da', (
      tester,
    ) async {
      await zeige(tester);

      expect(find.text('Sieg'), findsOneWidget);
      expect(find.byType(LaufWort), findsOneWidget);
      expect(find.text('Etage: 12'), findsOneWidget);
      expect(find.text('84 s'), findsOneWidget);
      expect(find.byIcon(Icons.timer_outlined), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('Erfahrung und Gold zählen hoch', (tester) async {
      await zeige(tester);
      expect(find.text('+0'), findsNWidgets(2));

      await tester.pumpAndSettle();
      expect(find.text('+0'), findsNothing);
      // Zweimal: die Zahl und ihr unsichtbarer Platzhalter.
      expect(find.text('+55'), findsNWidgets(2));
      expect(find.text('+22'), findsNWidgets(2));
    });

    testWidgets('Weiter erscheint zuletzt und schliesst', (tester) async {
      await zeige(tester);

      await tester.tap(find.byKey(LaufErgebnis.weiterKey), warnIfMissed: false);
      await tester.pump();
      expect(find.byType(LaufErgebnis), findsOneWidget);

      await tester.pumpAndSettle();
      await tester.tap(find.byKey(LaufErgebnis.weiterKey));
      await tester.pumpAndSettle();
      expect(find.byType(LaufErgebnis), findsNothing);
    });

    testWidgets('ein zweiter Sieg zeigt keine Beute und sagt warum', (
      tester,
    ) async {
      await zeige(tester, xp: 0, gold: 0);
      await tester.pumpAndSettle();

      expect(find.textContaining('+'), findsNothing);
      expect(find.byTooltip(RegExp('nur beim ersten Mal')), findsOneWidget);
      expect(find.byKey(LaufErgebnis.weiterKey), findsOneWidget);
    });

    testWidgets('eine neue Bestzeit trägt einen Stern', (tester) async {
      await zeige(tester, newBest: true);
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });

  group('Wie es weitergeht', () {
    testWidgets('die nächste Etage nur, wenn es sie gibt', (tester) async {
      LaufWahl? gewaehlt;
      await zeige(
        tester,
        naechsteEtage: true,
        danach: (wahl) => gewaehlt = wahl,
      );
      await tester.pumpAndSettle();
      expect(find.text('Zurück'), findsNothing);

      await tester.tap(find.text('Etage 13'));
      await tester.pumpAndSettle();
      expect(gewaehlt, isA<LaufWeiter>());

      await zeige(tester);
      await tester.pumpAndSettle();
      expect(find.byKey(LaufErgebnis.nochmalKey), findsNothing);
      expect(find.text('Weiter'), findsOneWidget);
    });

    testWidgets('das Haus führt zur Startseite, nach Sieg und Niederlage', (
      tester,
    ) async {
      for (final won in <bool>[true, false]) {
        LaufWahl? gewaehlt;
        await zeige(tester, won: won, danach: (wahl) => gewaehlt = wahl);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(LaufKnopfZeile.startKey));
        await tester.pumpAndSettle();
        expect(gewaehlt, isA<LaufZumStart>());
      }
    });

    testWidgets('eine Niederlage bietet „Nochmal“ an', (tester) async {
      LaufWahl? gewaehlt;
      await zeige(
        tester,
        won: false,
        xp: 0,
        gold: 0,
        danach: (wahl) => gewaehlt = wahl,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nochmal'));
      await tester.pumpAndSettle();
      expect(gewaehlt, isA<LaufWeiter>());
    });

    testWidgets('das Buch steht nur da, wenn kein Tipp in die Theorie führt', (
      tester,
    ) async {
      await zeige(tester, won: false, xp: 0, gold: 0, zeigtBuch: true);
      await tester.pumpAndSettle();
      expect(find.byKey(LaufErgebnis.buchKey), findsOneWidget);
      await tester.tap(find.byKey(LaufErgebnis.buchKey));
      await tester.pumpAndSettle();

      await zeige(
        tester,
        won: false,
        xp: 0,
        gold: 0,
        zeigtBuch: true,
        tipps: StaerkerWerden.tipps(const StaerkerStand(freiePunkte: 1)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(LaufErgebnis.buchKey), findsNothing);
    });
  });

  group('Die Balken', () {
    testWidgets('das Level steigt, während sich der Balken füllt', (
      tester,
    ) async {
      // Level 2 beginnt bei 100: von 60 aus steigt es mit 55 dazu.
      await zeige(tester, xpVorher: 60);
      LevelAbzeichen abzeichen() =>
          tester.widget<LevelAbzeichen>(find.byType(LevelAbzeichen));
      expect(abzeichen().level, 1);
      await tester.pumpAndSettle();
      expect(abzeichen().level, 2);
      expect(
        tester.widget<HolzBalken>(find.byType(HolzBalken)).value,
        closeTo(LevelCurve.levelFor(115).ratio, 1e-9),
      );
    });

    testWidgets('die Niederlage zeigt, was der Boss noch hatte', (
      tester,
    ) async {
      await zeige(
        tester,
        won: false,
        xp: 0,
        gold: 0,
        weite: const LaufWeite.boss(BossKind.zyklop, 0.174),
      );
      expect(tester.widget<HolzBalken>(find.byType(HolzBalken)).value, 1);
      await tester.pumpAndSettle();
      expect(find.text('Noch 18 %'), findsOneWidget);
      expect(
        tester.widget<HolzBalken>(find.byType(HolzBalken)).value,
        closeTo(0.174, 1e-9),
      );
    });

    test('ein lebender Boss hat nie noch 0 %', () {
      expect(const LaufWeite.boss(BossKind.ettin, 0).text, 'Noch 1 %');
      expect(const LaufWeite.gegner(7, 20).text, '7 / 20 erledigt');
    });
  });

  group('Der Moment davor', () {
    Future<List<bool>> moment(WidgetTester tester, {required bool won}) async {
      final schlaege = <bool>[];
      await tester.pumpWidget(
        MaterialApp(
          home: LaufEnde(
            won: won,
            onEinschlag: () => schlaege.add(won),
            blatt: const Text('Blatt'),
          ),
        ),
      );
      return schlaege;
    }

    for (final won in <bool>[true, false]) {
      testWidgets('${won ? 'Sieg' : 'Niederlage'}: erst das Wort, dann das '
          'Blatt, und es klingt einmal', (tester) async {
        final schlaege = await moment(tester, won: won);
        await tester.pump(const Duration(milliseconds: 700));
        expect(find.byKey(LaufEnde.momentKey), findsOneWidget);
        expect(find.text('Blatt'), findsNothing);

        await tester.pumpAndSettle();
        expect(find.byKey(LaufEnde.momentKey), findsNothing);
        expect(find.text('Blatt'), findsOneWidget);
        expect(schlaege, hasLength(1));
      });
    }

    testWidgets('ein Tipp überspringt ihn, aber nicht der erste Reflex', (
      tester,
    ) async {
      await moment(tester, won: true);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tapAt(const Offset(200, 200));
      await tester.pump();
      expect(find.text('Blatt'), findsNothing);

      await tester.pump(const Duration(milliseconds: 700));
      await tester.tapAt(const Offset(200, 200));
      await tester.pump();
      expect(find.text('Blatt'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('ohne Bewegung steht gleich das Blatt da', (tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: MaterialApp(home: LaufEnde(won: true, blatt: Text('Blatt'))),
        ),
      );
      expect(find.text('Blatt'), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });

  group('Niederlage', () {
    testWidgets('„Niederlage“ in Rot, sonst derselbe Aufbau', (tester) async {
      await zeige(tester, won: false, xp: 0, gold: 0);
      await tester.pumpAndSettle();

      expect(find.text('Niederlage'), findsOneWidget);
      expect(find.text('Sieg'), findsNothing);
      expect(farbeVon(tester, 'Niederlage'), Palette.enemy);
      expect(find.text('Etage: 12'), findsOneWidget);
      expect(find.textContaining('+'), findsNothing);
      expect(find.byKey(LaufKnopfZeile.startKey), findsOneWidget);
    });

    testWidgets('abgelaufene Zeit trägt die durchgestrichene Uhr', (
      tester,
    ) async {
      await zeige(tester, won: false, timedOut: true, xp: 0, gold: 0);
      expect(find.byIcon(Icons.timer_off_outlined), findsOneWidget);
      await tester.pumpAndSettle();
    });

    final dreiTipps = StaerkerWerden.tipps(
      const StaerkerStand(
        leerePlaetze: 1,
        ungenutzteFaehigkeiten: 2,
        freiePunkte: 2,
      ),
    );

    testWidgets('drei Tipps statt Beute, sie kommen nacheinander herein', (
      tester,
    ) async {
      await zeige(tester, won: false, xp: 0, gold: 0, tipps: dreiTipps);
      final erster = find.text(dreiTipps.first.satz);
      expect(deckkraftVon(tester, erster).opacity, 0);

      await tester.pumpAndSettle();
      for (final tipp in dreiTipps) {
        expect(find.text(tipp.satz), findsOneWidget);
        expect(find.byKey(LaufErgebnis.tippKey(tipp.weg)), findsOneWidget);
      }
      expect(find.textContaining('+'), findsNothing);
      expect(find.byTooltip(RegExp('Ohne den Boss')), findsOneWidget);
    });

    testWidgets('ein Tipp schliesst das Blatt und sagt, wohin', (tester) async {
      LaufWahl? gewaehlt;
      await zeige(
        tester,
        won: false,
        xp: 0,
        gold: 0,
        tipps: dreiTipps,
        danach: (wahl) => gewaehlt = wahl,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(LaufErgebnis.tippKey(StaerkerWeg.baum)));
      await tester.pumpAndSettle();
      expect(find.byType(LaufErgebnis), findsNothing);
      expect((gewaehlt! as LaufInBereich).weg, StaerkerWeg.baum);
    });

    testWidgets('ein Sieg zeigt keine Tipps', (tester) async {
      await zeige(tester, tipps: dreiTipps);
      await tester.pumpAndSettle();
      expect(find.text(dreiTipps.first.satz), findsNothing);
    });

    testWidgets('und nennt keinen Verlust an Werten', (tester) async {
      // `konzept.md` 3.7: Das Spiel bestraft nicht.
      await zeige(tester, won: false, xp: 0, gold: 0);
      await tester.pumpAndSettle();

      expect(find.byTooltip(RegExp('Werte wachsen')), findsOneWidget);
      expect(find.textContaining('verlierst'), findsNothing);
    });
  });
}
