import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/ui/schild_leiste.dart';
import 'package:habits/habits.dart';
import 'package:lifes_game/habits/habits_controller.dart';
import 'package:lifes_game/habits/habits_screen.dart';
import 'package:lifes_game/habits/widgets/habit_check_tile.dart';
import 'package:lifes_game/habits/widgets/tagebuch.dart';
import 'package:lifes_game/home/widgets/status_leiste.dart';
import 'package:lifes_game/save/save_data.dart';
import 'package:lifes_game/save/save_providers.dart';
import 'package:lifes_game/skills/widgets/gebiets_balken.dart';
import 'package:lifes_game/skills/widgets/gebiet_erklaerung.dart';
import 'package:lifes_game/skills/widgets/gebiets_kacheln.dart';
import 'package:lifes_game/ui/beute_flug.dart';

import 'test_view.dart';

/// ADR-0092: oben die vier Gebiete, auf der Kachel nur noch Erfahrung,
/// Gold und die Kette.
void main() {
  const heute = Day(2026, 10, 30);

  CustomHabit eigene(
    String id,
    String name,
    SkillArea area, {
    HabitGoal? goal,
  }) => CustomHabit(
    id: id,
    name: name,
    area: area,
    difficulty: HabitDifficulty.mittel,
    goal: goal,
  );

  HabitTracker mit(List<CustomHabit> eigene) {
    var tracker = const HabitTracker.empty();
    for (final habit in eigene) {
      tracker = tracker.addCustom(habit, slots: 10).activate(habit.id);
    }
    return tracker;
  }

  final zwei = mit(<CustomHabit>[
    eigene('a', 'Laufen', SkillArea.koerper),
    eigene('b', 'Lesen', SkillArea.geist),
  ]);

  Future<void> bildschirm(WidgetTester tester, HabitTracker tracker) async {
    useTallView(tester);
    final container = ProviderContainer(
      overrides: [
        savedGameProvider.overrideWithValue(SaveData(habits: tracker)),
        todayProvider.overrideWithValue(heute),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: HabitsScreen()),
      ),
    );
    await tester.pump();
  }

  testWidgets('die vier Gebiete stehen über der Liste', (tester) async {
    await bildschirm(tester, zwei);

    for (final area in SkillArea.values) {
      expect(find.byKey(GebietsKacheln.keyFor(area)), findsOneWidget);
    }
    final unten = tester.getBottomLeft(find.byType(GebietsKacheln)).dy;
    final oben = tester.getTopLeft(find.byType(HabitCheckTile).first).dy;
    expect(unten, lessThanOrEqualTo(oben));
  });

  testWidgets('der Stempel verdeckt die Kette nicht', (tester) async {
    await bildschirm(tester, zwei.check('a', heute).tracker);

    final stempel = tester.getRect(find.byType(TagebuchStempel));
    final flamme = tester.getRect(
      find.byIcon(Icons.local_fire_department).first,
    );
    expect(stempel.overlaps(flamme), isFalse);
  });

  testWidgets('das Gold hält neben dem Level keinen Platz frei', (
    tester,
  ) async {
    await bildschirm(tester, zwei);

    final leiste = tester.getSize(find.byType(StatusLeiste));
    expect(leiste.width, StatusLeiste.kleinerRing);
  });

  testWidgets('alle vier sind gleich groß, auch mit langem Namen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.topCenter,
                child: GebietsKacheln(),
              ),
            ),
          ),
        ),
      ),
    );

    final groessen = <Size>{
      for (final area in SkillArea.values)
        tester.getSize(find.byKey(GebietsKacheln.keyFor(area))),
    };
    expect(groessen, hasLength(1));
  });

  testWidgets('Level und Gold stehen in der Titelzeile', (tester) async {
    await bildschirm(tester, zwei);

    expect(
      find.descendant(
        of: find.byType(SchildLeiste),
        matching: find.byType(StatusLeiste),
      ),
      findsOneWidget,
    );
    expect(find.byType(GebietsBalken), findsNothing);
  });

  testWidgets('die Funken fliegen in die Kachel ihres Gebiets', (tester) async {
    await bildschirm(tester, zwei);

    await tester.tap(find.text('Lesen'));
    await tester.pump();

    final maler = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((paint) => paint.foregroundPainter)
        .whereType<BeuteFlugMaler>()
        .single;
    final funken = maler.flug.stuecke.where((s) => s.ziel == FlugZiel.gebiet);
    expect(funken, isNotEmpty);
    final kachel = tester.getCenter(
      find.byKey(GebietsKacheln.keyFor(SkillArea.geist)),
    );
    for (final funke in funken) {
      expect(funke.nach, kachel);
    }

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('ein Mengenziel nennt sein Ziel und hat keinen Knopf', (
    tester,
  ) async {
    await bildschirm(
      tester,
      mit(<CustomHabit>[
        eigene(
          'w',
          'Wasser',
          SkillArea.koerper,
          goal: HabitGoal.menge(target: 5, unit: 'Gläser'),
        ),
      ]),
    );

    expect(find.text('5 Gläser'), findsOneWidget);
    expect(find.byIcon(Icons.add_circle_outline), findsNothing);
  });

  testWidgets('auf dem Eintrag steht kein Kreuz und kein Wecker', (
    tester,
  ) async {
    await bildschirm(tester, zwei);

    Finder aufDerKachel(IconData icon) => find.descendant(
      of: find.byType(HabitCheckTile),
      matching: find.byIcon(icon),
    );
    expect(aufDerKachel(Icons.add_alarm_outlined), findsNothing);
    expect(aufDerKachel(Icons.close), findsNothing);
  });

  testWidgets('die Einträge rollen, das Buch und die Wimpel bleiben', (
    tester,
  ) async {
    await bildschirm(tester, zwei);

    expect(
      find.descendant(
        of: find.byType(ListView),
        matching: find.byType(GebietsKacheln),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(Tagebuch),
        matching: find.byType(HabitCheckTile),
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('ein Tipp auf ein Gebiet erklärt es (19.11.2026)', (
    tester,
  ) async {
    await bildschirm(tester, zwei);

    await tester.tap(find.byKey(GebietsKacheln.keyFor(SkillArea.koerper)));
    await tester.pumpAndSettle();

    expect(find.byKey(GebietErklaerung.karteKey), findsOneWidget);
    expect(find.text('Sport, Schlaf, Essen'), findsOneWidget);
    expect(
      find.text('Angriffsschaden steigt mit jedem Häkchen hier.'),
      findsOneWidget,
    );
  });
}
