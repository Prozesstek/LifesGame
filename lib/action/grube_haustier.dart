import 'package:action_combat/action_combat.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:haustier/haustier.dart';

import '../haustier/haustier_controller.dart';

/// Welches Haustier mit in die Grube geht (23.12.2026) — **eine Stelle**.
///
/// Bisher nur der Drache, und erst, wenn er geschlüpft ist: Ein Ei kämpft
/// nicht. Vogel und Katze bleiben zu Hause, bis sie Kampfbilder haben.
final grubenHaustierProvider = Provider<PitPet?>((ref) {
  final art = ref.watch(haustierProvider).art;
  if (art != HaustierArt.drache) return null;
  final stufe = ref.watch(haustierStufeProvider);
  if (stufe == HaustierStufe.ei) return null;
  return PitPet.drache;
});
