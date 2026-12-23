import 'package:action_combat/action_combat.dart';
import 'package:flutter/material.dart';

import '../einstellungen/einstellungen_screen.dart';
import '../einstellungen/zahnrad_knopf.dart';
import 'action_game.dart';

/// Das Zahnrad oben rechts **während eines Laufs** — eine Stelle für
/// Dungeon und Tagesdungeon.
///
/// **Der Lauf hält an, solange die Einstellungen offen sind**, und geht
/// danach weiter, wo er war. Was gerade gezielt oder gelaufen wurde,
/// zählt nicht mehr: Der Finger liegt längst woanders.
class LaufZahnrad extends StatelessWidget {
  const LaufZahnrad({required this.game, super.key});

  final ActionGame game;

  /// Damit Tests ihn finden.
  static const Key knopfKey = ValueKey<String>('lauf-zahnrad');

  Future<void> _oeffne(BuildContext context) async {
    if (game.sim.isOver || game.paused) return;
    game
      ..pauseEngine()
      ..cancelAim()
      ..moveInput = Vec2.zero;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const EinstellungenScreen(imLauf: true),
      ),
    );
    if (context.mounted) game.resumeEngine();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ZahnradKnopf(key: knopfKey, onTap: () => _oeffne(context)),
    );
  }
}
