import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/combat/widgets/loot_reveal.dart';

/// Wie die Beute aufgeht (ADR-0048). Bis zum 23.12.2026 flog vorher ein
/// Schlüssel ins Schloss — die Schlüssel gibt es nicht mehr.
void main() {
  Future<int Function()> spiele(WidgetTester tester) async {
    var geplatzt = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: LootReveal(
              glow: Colors.purple,
              onBurst: () => geplatzt++,
              item: const Text('Stück'),
              details: const Text('Werte'),
            ),
          ),
        ),
      ),
    );
    return () => geplatzt;
  }

  testWidgets('die Truhe springt auf, dann steht das Stück still', (
    tester,
  ) async {
    final geplatzt = await spiele(tester);
    expect(find.text('Stück'), findsNothing);
    expect(geplatzt(), 0);

    await tester.pump(LootReveal.duration ~/ 2);
    expect(find.text('Stück'), findsOneWidget);

    await tester.pumpAndSettle();
    // Einmal aufgeplatzt, die Werte voll zu sehen, und die Animation
    // steht.
    expect(geplatzt(), 1);
    final werte = tester.widget<Opacity>(
      find.ancestor(of: find.text('Werte'), matching: find.byType(Opacity)),
    );
    expect(werte.opacity, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
