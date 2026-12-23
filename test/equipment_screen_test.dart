import 'package:abilities/abilities.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gear/gear.dart';
import 'package:habits/habits.dart';
import 'package:lifes_game/character/widgets/equipment_slot_tile.dart';
import 'package:lifes_game/character/widgets/faehigkeit_feld.dart';
import 'package:lifes_game/combat/move_icon.dart';
import 'package:lifes_game/gear/equipment_screen.dart';
import 'package:lifes_game/gear/gear_controller.dart';
import 'package:lifes_game/gear/gear_grouping.dart';
import 'package:lifes_game/gear/gear_icon.dart';
import 'package:lifes_game/gear/widgets/character_figure.dart';
import 'package:lifes_game/gear/widgets/gear_sheet.dart';
import 'package:lifes_game/gear/widgets/rarity_badge.dart';
import 'package:lifes_game/gear/widgets/blatt_klappe.dart';
import 'package:lifes_game/gear/weapon_ability_line.dart';
import 'package:lifes_game/habits/habits_controller.dart';
import 'package:lifes_game/ui/palette.dart';
import 'package:lifes_game/save/save_data.dart';
import 'package:lifes_game/save/save_providers.dart';
import 'package:lifes_game/ui/pixel_art.dart';

import 'gear_helpers.dart';
import 'test_view.dart';

/// Der Ausrüstungs-Bildschirm (ADR-0057).
///
/// **Die Plätze standen bis zum 28.09. im Charakter**, und die Tests dazu
/// in `character_test.dart`. Sie sind hierher gewandert und um das
/// erweitert, was es dort nicht gab: den Rucksack, die Ordnungen und das
/// Blatt mit den Exemplaren. Seit Issue #137 steht unten der Rucksack aus
/// Exemplaren statt des Katalogs; was man nie hatte, steht in der
/// Sammlung.
void main() {
  const tag = Day(2026, 9, 28);

  Widget appMit(SaveData saved) {
    return ProviderScope(
      overrides: [
        savedGameProvider.overrideWithValue(saved),
        todayProvider.overrideWithValue(tag),
      ],
      child: const MaterialApp(home: EquipmentScreen()),
    );
  }

  /// Alle Waffen gekauft, damit es auf einem Platz wirklich etwas zu
  /// wählen gibt. Gekauft wird angelegt, das erste Stück liegt also drauf.
  SaveData mitAllenWaffen() {
    var loadout = const Loadout.empty();
    for (final item in GearCatalog.forSlot(GearSlot.waffe)) {
      // **Mit der höchsten Sprosse.** Ohne sie greift seit ADR-0034 die
      // Sperre, und die verdienten Waffen fehlen still.
      loadout = loadout.buy(
        angebot(item.id),
        availableGold: item.price,
        highestRung: GearGates.legendaryRung,
      );
    }
    return SaveData(loadout: loadout);
  }

  /// Ein Stück zweimal, mit verschiedenen Würfen.
  GearItem doppelt() => GearCatalog.forSlot(GearSlot.helm).first;

  SaveData mitZweiExemplaren() {
    final item = doppelt();
    final grund = item.bonus.scaled;
    GearCopy exemplar(String uid, int plus) => GearCopy(
      uid: uid,
      itemId: item.id,
      bonus: GearBonus(
        attack: grund.attack,
        maxHp: grund.maxHp,
        defense: grund.defense + plus,
        maxEnergy: grund.maxEnergy,
      ),
      paid: 0,
    );
    final loadout = const Loadout.empty()
        .addFree(exemplar('test-a', 0))
        .addFree(exemplar('test-b', 2));
    return SaveData(loadout: loadout);
  }

  /// Ein Platz über das, was er dem Vorleser sagt — „Waffe: leer“. Zu
  /// sehen ist dort kein Wort mehr, nur Umriss oder Bild.
  Finder aufDenPlaetzen(String text) => find.descendant(
    of: find.byType(EquipmentSlotTile),
    matching: find.bySemanticsLabel(RegExp(RegExp.escape(text))),
  );

  /// Öffnet das Blatt eines Stücks, das man nicht hat. Im Rucksack steht
  /// es nicht mehr (Issue #137); das Blatt selbst gibt es weiter.
  Future<void> blattVon(WidgetTester tester, GearItem item) async {
    useTallView(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          savedGameProvider.overrideWithValue(const SaveData.empty()),
          todayProvider.overrideWithValue(tag),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showGearSheet(context, item),
                  child: const Text('los'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('los'));
    await tester.pumpAndSettle();
  }

  /// Die Kachel genau dieses Exemplars im Rucksack.
  Finder kachelVon(String uid) =>
      find.byWidgetPredicate((w) => w is ExemplarKachel && w.copy.uid == uid);

  group('Die sechs Plätze', () {
    testWidgets('alle Plätze sind sichtbar, auch die leeren', (tester) async {
      useTallView(tester);
      await tester.pumpWidget(appMit(const SaveData.empty()));

      for (final slot in GearSlot.values) {
        // Zwei Ringe seit dem 30.11.2026: „Ring:“ und „Ring 2:“.
        expect(
          aufDenPlaetzen('${slot.label}:'),
          findsOneWidget,
          reason: slot.label,
        );
      }
      expect(aufDenPlaetzen('Ring 2:'), findsOneWidget);
      // Ohne Gekauftes sagt jede Kachel, warum sie leer ist.
      expect(
        aufDenPlaetzen('nichts gekauft'),
        findsNWidgets(GearSlot.values.length + 1),
      );
    });

    testWidgets('die Plätze liegen über einer Silhouette, wie in Diablo', (
      tester,
    ) async {
      // Seit dem 23.12.2026 ohne Figur (AktivesBrett): in der Mitte, was
      // man am Leib trägt, links die Waffe, rechts der Talisman.
      useTallView(tester);
      await tester.pumpWidget(appMit(mitAllenWaffen()));

      expect(find.byType(CharacterFigure), findsNothing);
      final silhouette = find.byKey(const Key('silhouette'));
      expect(silhouette, findsOneWidget);
      final mitte = tester.getCenter(silhouette).dx;
      final helm = tester.getCenter(aufDenPlaetzen('Helm'));
      final schuhe = tester.getCenter(aufDenPlaetzen('Schuhe'));
      expect(helm.dx, closeTo(mitte, 1));
      expect(schuhe.dy, greaterThan(helm.dy));
      expect(tester.getCenter(aufDenPlaetzen('Waffe')).dx, lessThan(mitte));
      expect(
        tester.getCenter(aufDenPlaetzen('Talisman')).dx,
        greaterThan(mitte),
      );
    });

    testWidgets('ein belegter Platz zeigt das Blatt mit den Werten', (
      tester,
    ) async {
      // **Der Wunsch:** Wer auf ein angelegtes Stück tippt, will wissen,
      // was es kann, nicht eine Liste zum Wechseln sehen.
      useTallView(tester);
      await tester.pumpWidget(appMit(mitAllenWaffen()));

      await tester.tap(aufDenPlaetzen('Waffe'));
      await tester.pumpAndSettle();

      expect(find.byType(GearSheet), findsOneWidget);
      expect(find.text('Fähigkeit'), findsOneWidget);
      expect(find.text('Angelegt'), findsOneWidget);
      // Angelegtes lässt sich nicht verkaufen (13.11.2026).
      expect(find.widgetWithText(FilledButton, 'Verkaufen'), findsNothing);
      expect(find.text('Ablegen'), findsOneWidget);
    });

    testWidgets('ein leerer Platz sagt, wie er sich füllt', (tester) async {
      useTallView(tester);
      await tester.pumpWidget(appMit(const SaveData.empty()));

      await tester.tap(aufDenPlaetzen('Waffe'));
      await tester.pumpAndSettle();

      expect(find.byType(GearSheet), findsNothing);
      expect(find.textContaining('noch nichts'), findsOneWidget);
    });

    testWidgets('Ablegen im Blatt räumt den Platz', (tester) async {
      useTallView(tester);
      await tester.pumpWidget(appMit(mitAllenWaffen()));

      await tester.tap(aufDenPlaetzen('Waffe'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ablegen'));
      await tester.pumpAndSettle();
      // Das Blatt schließen, dann steht der Platz wieder frei im Blick.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // Leer, aber nicht „nichts gekauft“: Es liegt nur nichts drauf.
      expect(aufDenPlaetzen('leer'), findsOneWidget);
    });
  });

  group('Ziehen wie beim Deckbau', () {
    /// Hält [item] im Raster gedrückt und zieht es auf den Platz
    /// [ziel]. Gibt nichts zurück: Was passiert ist, prüft der Test am
    /// Spielstand.
    Future<void> ziehe(
      WidgetTester tester,
      GearItem item,
      GearSlot ziel, {
      Finder? kachel,
    }) async {
      final wo = kachel ?? find.text(item.name).last;
      await tester.scrollUntilVisible(
        wo,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final gesture = await tester.startGesture(tester.getCenter(wo));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      // Das Hochrollen läuft ab, erst danach stehen die Plätze fest.
      await tester.pumpAndSettle();

      final platz = tester.getCenter(aufDenPlaetzen(ziel.label));
      await gesture.moveTo(platz + const Offset(0, -20));
      await tester.pump();
      await gesture.moveTo(platz);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
    }

    ProviderContainer containerOf(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(EquipmentScreen)));

    testWidgets('halten, ziehen, loslassen legt das Stück an', (tester) async {
      useTallView(tester);
      await tester.pumpWidget(appMit(mitAllenWaffen()));

      // Nicht das erste (das liegt schon), sondern eines weiter unten
      // im Alphabet, damit das Hochrollen wirklich etwas tut.
      final waffen = GearCatalog.forSlot(GearSlot.waffe).toList()
        ..sort((a, b) => sortKey(b.name).compareTo(sortKey(a.name)));
      final neu = waffen.first;
      expect(
        containerOf(tester).read(loadoutProvider).equippedIn(GearSlot.waffe),
        isNot(neu),
      );

      await ziehe(tester, neu, GearSlot.waffe);

      expect(
        containerOf(tester).read(loadoutProvider).equippedIn(GearSlot.waffe),
        neu,
      );
      expect(aufDenPlaetzen(neu.name), findsOneWidget);
    });

    testWidgets('auf den falschen Platz geht es nicht', (tester) async {
      useTallView(tester);
      await tester.pumpWidget(appMit(mitAllenWaffen()));

      final vorher = containerOf(
        tester,
      ).read(loadoutProvider).equippedIn(GearSlot.waffe);
      final andere = GearCatalog.forSlot(
        GearSlot.waffe,
      ).firstWhere((i) => i != vorher);

      await ziehe(tester, andere, GearSlot.helm);

      final loadout = containerOf(tester).read(loadoutProvider);
      expect(loadout.equippedIn(GearSlot.waffe), vorher);
      expect(loadout.equippedIn(GearSlot.helm), isNull);
    });

    testWidgets('mehrfach besessen: genau das gezogene kommt drauf', (
      tester,
    ) async {
      // Seit Issue #137 ist jedes Exemplar eine Kachel; vorher kam beim
      // Ziehen das beste drauf, weil nicht zu sehen war, welches gemeint
      // ist.
      useTallView(tester);
      await tester.pumpWidget(appMit(mitZweiExemplaren()));
      // Erst ablegen, damit beide im Rucksack liegen.
      containerOf(
        tester,
      ).read(loadoutProvider.notifier).unequip(doppelt().slot);
      await tester.pumpAndSettle();

      await ziehe(
        tester,
        doppelt(),
        doppelt().slot,
        kachel: kachelVon('test-a'),
      );

      expect(
        containerOf(
          tester,
        ).read(loadoutProvider).equippedCopyIn(doppelt().slot)?.uid,
        'test-a',
      );
    });
  });

  group('Der Rucksack (Issue #137)', () {
    testWidgets('nur, was man hat und nicht trägt', (tester) async {
      useTallView(tester);
      await tester.pumpWidget(appMit(mitAllenWaffen()));

      final waffen = GearCatalog.forSlot(GearSlot.waffe);
      // Die erste Waffe liegt (gekauft wird angelegt), die übrigen im
      // Rucksack.
      expect(find.byType(ExemplarKachel), findsNWidgets(waffen.length - 1));
      expect(
        find.bySemanticsLabel('${waffen.length - 1} Stück im Rucksack'),
        findsOneWidget,
      );
    });

    testWidgets('ein leerer Rucksack lässt die Plätze oben stehen', (
      tester,
    ) async {
      // Ein kurzer Inhalt rutschte in einem `Center` in die Mitte
      // (`gotchas.md`).
      useTallView(tester);
      await tester.pumpWidget(appMit(const SaveData.empty()));

      // Seit dem 23.12.2026 steht der Helm oben in der Mitte.
      expect(tester.getTopLeft(aufDenPlaetzen('Helm')).dy, lessThan(200));
    });

    testWidgets('ein leerer Stand hat einen leeren Rucksack', (tester) async {
      // Was man nie hatte, steht in der Sammlung (ADR-0080), nicht hier.
      useTallView(tester);
      await tester.pumpWidget(appMit(const SaveData.empty()));

      expect(find.byType(ExemplarKachel), findsNothing);
    });

    testWidgets('zwei Exemplare sind zwei Kacheln', (tester) async {
      useTallView(tester);
      await tester.pumpWidget(appMit(mitZweiExemplaren()));
      ProviderScope.containerOf(
        tester.element(find.byType(EquipmentScreen)),
      ).read(loadoutProvider.notifier).unequip(doppelt().slot);
      await tester.pumpAndSettle();

      expect(kachelVon('test-a'), findsOneWidget);
      expect(kachelVon('test-b'), findsOneWidget);
    });

    testWidgets('ein Pfeil sagt, ob es besser ist als das Getragene', (
      tester,
    ) async {
      useTallView(tester);
      // test-a liegt (zuerst bekommen), test-b ist zwei Punkte stärker.
      await tester.pumpWidget(appMit(mitZweiExemplaren()));

      expect(
        find.descendant(
          of: kachelVon('test-b'),
          matching: find.byKey(const ValueKey<String>('pfeil-besser')),
        ),
        findsOneWidget,
      );

      ProviderScope.containerOf(
        tester.element(find.byType(EquipmentScreen)),
      ).read(loadoutProvider.notifier).equip('test-b');
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: kachelVon('test-a'),
          matching: find.byKey(const ValueKey<String>('pfeil-schlechter')),
        ),
        findsOneWidget,
      );
    });

    testWidgets('nach Seltenheit stehen die Stufen als Marken da', (
      tester,
    ) async {
      useTallView(tester);
      await tester.pumpWidget(appMit(mitAllenWaffen()));

      // Im alphabetischen Raster gibt es keine Überschriften.
      expect(find.text(GearRarity.legendary.label), findsNothing);

      await tester.tap(find.byIcon(Icons.diamond_outlined));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text(GearRarity.legendary.label),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(GearRarity.legendary.label), findsOneWidget);
    });

    testWidgets('nach Set steht auch, was zu keinem gehört', (tester) async {
      useTallView(tester);
      await tester.pumpWidget(appMit(mitAllenWaffen()));

      await tester.tap(find.byIcon(Icons.link_rounded));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Ohne Set'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Ohne Set'), findsOneWidget);
    });

    /// Die Randfarbe der Kachel, in der [name] steht.
    // Seit dem 30.11.2026 im Holzrahmen wie eine Fähigkeit: Die Seltenheit
    // trägt der Innenrahmen (`FaehigkeitFeld`).
    // Die Farbe des Seltenheitsrahmens — seit dem 01.12.2026 ein Bild
    // (`FaehigkeitFeld`), kein gemalter Rand mehr.
    Color randUm(WidgetTester tester, Finder name) => tester
        .widget<FaehigkeitFeld>(
          find.ancestor(of: name, matching: find.byType(FaehigkeitFeld)).first,
        )
        .farbe;

    testWidgets('ein Stück trägt Rahmen und Namen seiner Stufe', (
      tester,
    ) async {
      // **Der Wunsch** (Frederik, 01.10.): Man soll die Seltenheit sehen,
      // ohne das Blatt zu öffnen.
      useTallView(tester);
      await tester.pumpWidget(appMit(mitAllenWaffen()));

      final waffen = GearCatalog.forSlot(GearSlot.waffe).skip(1);
      for (final item in waffen) {
        final name = find.descendant(
          of: find.byType(ExemplarKachel),
          matching: find.text(item.name),
        );
        expect(
          tester.widget<Text>(name).style!.color,
          RarityBadge.colorOf(item.rarity),
          reason: item.name,
        );
        expect(
          randUm(tester, name),
          RarityBadge.rahmenOf(item.rarity),
          reason: item.name,
        );
      }
    });

    testWidgets('das angelegte zeigt seine Stufe am Platz', (tester) async {
      useTallView(tester);
      await tester.pumpWidget(appMit(mitAllenWaffen()));

      final getragen = GearCatalog.forSlot(GearSlot.waffe).first;
      final amPlatz = find.descendant(
        of: find.byType(EquipmentSlotTile),
        matching: find.text(getragen.name),
      );

      expect(
        tester.widget<Text>(amPlatz).style!.color,
        RarityBadge.colorOf(getragen.rarity),
      );
    });

    testWidgets('gesperrt: Schloss auf der Kachel, kein Verkaufen im Blatt', (
      tester,
    ) async {
      useTallView(tester);
      await tester.pumpWidget(appMit(mitZweiExemplaren()));

      await tester.tap(kachelVon('test-b'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('schloss-test-b')));
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(EquipmentScreen)),
      );
      expect(container.read(loadoutProvider).isLocked('test-b'), isTrue);
      // Im Blatt steht nur das gesperrte Exemplar, und ohne „Verkaufen“.
      expect(find.text('Verkaufen'), findsNothing);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: kachelVon('test-b'),
          matching: find.byKey(const ValueKey<String>('gesperrt')),
        ),
        findsOneWidget,
      );
    });

    testWidgets('kein Aufräumen je Seltenheit und kein Weg zum Laden', (
      tester,
    ) async {
      // AktivesBrett, 01.12.2026: beides ist weg.
      final helme = GearCatalog.forSlot(GearSlot.helm);
      final legendaer = helme.firstWhere(
        (i) => i.rarity == GearRarity.legendary,
      );
      final gewoehnlich = helme.firstWhere(
        (i) => i.rarity == GearRarity.common,
      );
      final stand = SaveData(
        loadout: const Loadout.empty()
            .addFree(angebot(legendaer.id))
            .addFree(angebot(gewoehnlich.id)),
      );
      useTallView(tester);
      await tester.pumpWidget(appMit(stand));

      expect(find.byIcon(Icons.cleaning_services_outlined), findsNothing);
      expect(find.byIcon(Icons.storefront_outlined), findsNothing);
    });

    testWidgets('die Werte stehen alle da, auch bei null', (tester) async {
      useTallView(tester);
      await tester.pumpWidget(appMit(const SaveData()));

      for (final name in <String>['Mana', 'Manaregeneration', 'Abklingzeit']) {
        expect(find.textContaining(name), findsWidgets, reason: name);
      }
    });
  });

  group('Das Blatt', () {
    testWidgets('ein fremdes Stück nennt Werte, Verkauf und Herkunft', (
      tester,
    ) async {
      final item = GearCatalog.all.firstWhere(
        (i) => i.rarity == GearRarity.common,
      );
      await blattVon(tester, item);

      expect(find.byType(GearSheet), findsOneWidget);
      // Seit dem 13.11.2026 ohne Beschreibung, Preis und „Wurf“.
      expect(find.text(item.why), findsNothing);
      expect(find.text('Preis'), findsNothing);
      expect(find.text('${Loadout.refundFor(item)} Gold'), findsOneWidget);
      expect(find.textContaining('Noch nicht im Besitz'), findsOneWidget);
      // Nichts zum Anlegen, man hat es ja nicht.
      expect(find.text('Anlegen'), findsNothing);
    });

    testWidgets('ein Set-Teil zeigt sein Bild und sein Set', (tester) async {
      // **Wer wechselt, soll wissen, ob Ablegen ein Set kostet.** Das
      // stand bis zum 28.09. im Auswahlblatt am Platz, jetzt im Blatt.
      final teil = GearCatalog.all.firstWhere(
        (i) => i.setId != null && GearIcons.forItemId(i.id) != null,
      );
      await blattVon(tester, teil);

      expect(
        find.descendant(
          of: find.byType(GearSheet),
          matching: find.byWidgetPredicate(
            (w) => w is PixelArt && w.assetPath == GearIcons.forItemId(teil.id),
          ),
        ),
        findsOneWidget,
      );
      // Der Name steht da, was das Set bringt, erst nach einem Tipp.
      final set = GearSets.byId(teil.setId)!;
      expect(find.text(set.name), findsOneWidget);
      expect(find.text(setPerkText(set, set.twoPiece)), findsNothing);

      await tester.tap(find.byKey(SetKlappe.knopfKey));
      await tester.pumpAndSettle();
      expect(find.text(setPerkText(set, set.twoPiece)), findsOneWidget);
      expect(find.text(setPerkText(set, set.fourPiece)), findsOneWidget);

      await tester.tap(find.byKey(SetKlappe.knopfKey));
      await tester.pumpAndSettle();
      expect(find.text(setPerkText(set, set.twoPiece)), findsNothing);
    });

    testWidgets('eine Waffe zeigt das Bild ihrer Fähigkeit, und der Text '
        'steht daneben', (tester) async {
      final waffe = GearCatalog.forSlot(GearSlot.waffe).first;
      await blattVon(tester, waffe);

      expect(find.text('Fähigkeit'), findsOneWidget);
      expect(find.text(itemKampf(waffe)!.name!), findsOneWidget);
      expect(find.textContaining('Grundangriff'), findsNothing);
      final bild = find.byWidgetPredicate(
        (w) =>
            w is PixelArt &&
            w.assetPath ==
                MoveIcons.forMoveId(AbilityCatalog.weaponMoveFor(waffe.id)),
      );
      expect(bild, findsOneWidget);
      // Jeder Satz steht für sich rechts neben dem Bild, keiner darunter.
      for (final zeile in itemKampf(waffe)!.zeilen) {
        expect(
          tester.getTopLeft(find.text(zeile)).dx,
          greaterThan(tester.getTopRight(bild).dx),
        );
      }
      // Sie steht offen da und lässt sich zuklappen wie das Set.
      await tester.tap(find.byKey(BlattKlappe.faehigkeitKey));
      await tester.pumpAndSettle();
      expect(bild, findsNothing);
    });

    testWidgets('ein legendäres nennt die Stufe, ab der es geht', (
      tester,
    ) async {
      final legendaer = GearCatalog.all.firstWhere(
        (i) => i.rarity == GearRarity.legendary,
      );
      await blattVon(tester, legendaer);

      expect(
        find.textContaining('Verdient ab Etage ${GearGates.legendaryRung}'),
        findsOneWidget,
      );
    });

    testWidgets('nur das angetippte Exemplar steht da und lässt sich '
        'anlegen', (tester) async {
      useTallView(tester);
      await tester.pumpWidget(appMit(mitZweiExemplaren()));

      // Das erste liegt schon (gekauft wird angelegt), das zweite im
      // Rucksack.
      await tester.tap(kachelVon('test-b'));
      await tester.pumpAndSettle();

      // Das angelegte steht nicht mit im Blatt (26.10.), die Qualität
      // des angetippten beim Namen (13.11.2026).
      expect(find.text('Angelegt'), findsNothing);
      expect(find.text('Anlegen'), findsOneWidget);
      expect(find.textContaining('Qualität'), findsOneWidget);
      // Gegen das Getragene, je Wert (13.11.2026): b hat 2 Abwehr mehr,
      // alles andere gleich.
      final imBlatt = find.descendant(
        of: find.byType(GearSheet),
        matching: find.text('+2'),
      );
      expect(
        tester
            .widgetList<Text>(imBlatt)
            .any((t) => t.style?.color == Palette.success),
        isTrue,
      );
      expect(
        find.descendant(of: find.byType(GearSheet), matching: find.text('±0')),
        findsWidgets,
      );
      expect(
        find.byKey(const ValueKey<String>('schloss-test-a')),
        findsNothing,
      );

      await tester.tap(find.text('Anlegen'));
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(EquipmentScreen)),
      );
      expect(
        container.read(loadoutProvider).equippedCopyIn(doppelt().slot)?.uid,
        'test-b',
      );
    });

    testWidgets('verkaufen fragt nach und nimmt das Exemplar weg', (
      tester,
    ) async {
      useTallView(tester);
      await tester.pumpWidget(appMit(mitZweiExemplaren()));

      await tester.tap(kachelVon('test-b'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Verkaufen'));
      await tester.pumpAndSettle();

      // Die Rückfrage steht, noch ist nichts weg. Ihr „Verkaufen“ liegt
      // über dem des Blatts.
      expect(find.text('${doppelt().name} verkaufen?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Verkaufen').last);
      await tester.pump();
      await tester.pump();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(EquipmentScreen)),
      );
      final uebrig = container
          .read(loadoutProvider)
          .ownedCopies
          .where((c) => c.itemId == doppelt().id);
      expect(uebrig, hasLength(1));

      // Verkauft, ist das Blatt leer — es geht zu, sobald die Feier des
      // ersten Verkaufs vorbei ist.
      await tester.pumpAndSettle();
      await feiernSchliessen(tester);
      expect(find.byType(GearSheet), findsNothing);
    });

    testWidgets('der belegte Platz zeigt sein angelegtes Exemplar', (
      tester,
    ) async {
      useTallView(tester);
      await tester.pumpWidget(appMit(mitZweiExemplaren()));

      await tester.tap(aufDenPlaetzen(doppelt().name).first);
      await tester.pumpAndSettle();

      expect(find.text('Angelegt'), findsOneWidget);
      expect(find.text('Ablegen'), findsOneWidget);
      expect(find.text('Anlegen'), findsNothing);
    });
  });

  group('Die Ordnungen', () {
    test('keine verliert ein Stück, keine zählt eines doppelt', () {
      for (final grouping in GearGrouping.values) {
        final ids = <String>[
          for (final gruppe in groupGear(grouping))
            for (final item in gruppe.items) item.id,
        ];
        expect(ids, hasLength(GearCatalog.all.length), reason: grouping.name);
        expect(ids.toSet(), hasLength(GearCatalog.all.length));
      }
    });

    test('alphabetisch heißt nach deutschem Alphabet', () {
      // **„Übungsklinge" gehört unter U**, nicht hinter „Zweihänder".
      // Dart vergleicht nach Zeichencode, und dort liegt „Ü" hinter „Z".
      final namen = <String>[
        for (final item in groupGear(GearGrouping.alphabetisch).single.items)
          item.name,
      ];
      expect(namen.last, isNot('Übungsklinge'));
      final sortiert = [...namen]
        ..sort((a, b) => sortKey(a).compareTo(sortKey(b)));
      expect(namen, sortiert);
      expect(sortKey('Übungsklinge').compareTo(sortKey('Zweihänder')), -1);
    });

    test('nur die Ordnung nach Seltenheit trägt Marken', () {
      for (final grouping in GearGrouping.values) {
        final mitMarke = groupGear(grouping).where((g) => g.rarity != null);
        expect(
          mitMarke.isNotEmpty,
          grouping == GearGrouping.seltenheit,
          reason: grouping.name,
        );
      }
    });
  });
}
