import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/combat/widgets/lauf_ende.dart';

/// Vom Ende eines verlorenen Laufs bis zum fertigen Blatt: die Seite geht
/// auf, der Moment läuft ab, das Blatt kommt herein. Mit `pump`, weil
/// dahinter Flame steht und `pumpAndSettle` nie zur Ruhe käme.
Future<void> bisZumBlatt(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  // Der erste Takt nach der Zeit startet den Moment, der zweite endet ihn.
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(LaufEnde.niederlageDauer);
  await tester.pump();
  await tester.pump(const Duration(seconds: 3));
}
