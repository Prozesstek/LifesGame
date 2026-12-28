import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/sound_effects.dart';
import '../gear/gear_controller.dart';

/// Was das Ende eines Laufs aus der App braucht — eine Stelle für den
/// Dungeon und den Tagesdungeon.

/// Wie das Wort klingt, wenn es aufschlägt.
void klingeLaufEnde(WidgetRef ref, {required bool won}) {
  final klang = ref.read(soundPlayerProvider);
  if (!won) return klang.play(SoundEffect.niederlage);
  klang
    ..play(SoundEffect.einschlag)
    ..play(SoundEffect.sieg);
}

/// Was die Figur in den Strahlen trägt.
List<String> getrageneIds(WidgetRef ref) => <String>[
  for (final copy in ref.read(loadoutProvider).getragene) copy.itemId,
];
