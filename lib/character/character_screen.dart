import 'package:achievements/achievements.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:identity/identity.dart';

import '../achievements/achievements_card.dart';
import '../achievements/achievements_controller.dart';
import '../dev/dev_controller.dart';
import '../progression/level_provider.dart';
import '../ui/palette.dart';
import 'identity_controller.dart';
import 'widgets/identity_card.dart';
import 'widgets/info_blatt.dart';
import 'widgets/name_dialog.dart';
import 'widgets/title_dialog.dart';
import '../skills/widgets/skill_karte.dart';
import '../ui/schild_leiste.dart';
import '../ui/umgebung.dart';

/// Der Charakterbildschirm: Name, Titel, Errungenschaften, Skills.
///
/// **Seit dem 27.12.2026 ohne Werte, Kette, Woche und Wege** (AktivesBrett:
/// „das kann alles raus“). Die Werte des Angelegten stehen in der
/// Ausrüstung, der Wochenrückblick am Lagerfeuer, das Sichern des Stands in
/// den Einstellungen.
class CharacterScreen extends ConsumerWidget {
  const CharacterScreen({super.key});

  static const double _maxWidth = 560;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = ref.watch(playerLevelProvider);
    final identity = ref.watch(identityProvider);
    final achievementStats = ref.watch(achievementStatsProvider);
    final earnedTitleIds = ref.watch(earnedTitleIdsProvider);

    return Umgebung(
      ort: Ort.halle,
      child: Scaffold(
        appBar: SchildLeiste(
          titel: 'Charakter',
          actions: <Widget>[
            // Datenschutz, Gesundheit, Lizenzen — nur ein Zeichen, der Text
            // steht erst im Blatt (ADR-0060, Play Store).
            IconButton(
              key: const Key('info-knopf'),
              icon: const Icon(Icons.info_outline),
              tooltip: 'Info',
              onPressed: () => showInfoBlatt(context),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxWidth),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                children: <Widget>[
                  IdentityCard(
                    identity: identity,
                    earnedTitleIds: earnedTitleIds,
                    level: level,
                    fame: ref.watch(fameProvider),
                    onEditName: () => _editName(context, ref, identity),
                    onChooseTitle: () =>
                        _chooseTitle(context, ref, identity, achievementStats),
                  ),
                  const SizedBox(height: 16),
                  const AchievementsCard(),
                  // Nur sichtbar, wenn wirklich etwas geschenkt wurde. Sonst
                  // stünde auf jedem Charakterbildschirm eine leere Karte
                  // über eine Funktion, die niemand benutzt hat.
                  if (ref.watch(devGrantsProvider).isNotEmpty) ...<Widget>[
                    const SizedBox(height: 16),
                    const _DevGrantsCard(),
                  ],
                  const SizedBox(height: 16),
                  // **Die Skills vor der Kette** (ADR-0085): Was bleibt,
                  // steht über dem, was fallen kann.
                  const SkillKarte(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Fragt den Namen ab und übernimmt ihn.
  ///
  /// Abbrechen gibt null zurück und ändert nichts — ein leeres Feld
  /// dagegen ist eine gültige Antwort und löscht den Namen wieder.
  Future<void> _editName(
    BuildContext context,
    WidgetRef ref,
    Identity identity,
  ) async {
    final name = await showNameDialog(context, current: identity.name);
    if (name == null) return;

    ref.read(identityProvider.notifier).setName(name);
  }

  Future<void> _chooseTitle(
    BuildContext context,
    WidgetRef ref,
    Identity identity,
    AchievementStats stats,
  ) async {
    final selection = await showTitleDialog(
      context,
      current: identity.chosenTitleId,
      stats: stats,
    );
    if (selection == null) return;

    ref.read(identityProvider.notifier).chooseTitle(selection.titleId);
  }
}

/// Was der Entwicklermodus zu den Zahlen beigetragen hat.
///
/// **Der Charakterbildschirm lebt von Zurechenbarkeit** — „18 Angriff,
/// davon 3 aus Ausrüstung". Ein geschenkter Wert, der dort stillschweigend
/// mitzählte, wäre der eine Posten ohne Herkunft. Deshalb steht er hier,
/// benannt und mit einem Hinweis, dass er nicht verdient ist (ADR-0021).
class _DevGrantsCard extends ConsumerWidget {
  const _DevGrantsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grants = ref.watch(devGrantsProvider);
    final zeilen = <String, int>{
      'Erfahrung': grants.bonusXp,
      'Gold': grants.bonusGold,
      'Talentpunkte': grants.bonusTheoryPoints,
      'Fähigkeitspunkte': grants.bonusAbilityPoints,
      'Fähigkeiten': grants.unlockedAbilityIds.length,
    }..removeWhere((_, wert) => wert == 0);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Palette.backgroundRaised,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Palette.goldOnDark.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.science_outlined,
                size: 18,
                color: Palette.goldOnDark,
              ),
              const SizedBox(width: 8),
              const Text(
                'Aus dem Entwicklermodus',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Palette.goldOnDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final zeile in zeilen.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      zeile.key,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Palette.textOnDarkDim,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '+${zeile.value}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Palette.textOnDark,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          const Text(
            'Nicht verdient — geschenkt. Im Dev-Modus zurücksetzbar.',
            style: TextStyle(fontSize: 11, color: Palette.textOnDarkDim),
          ),
        ],
      ),
    );
  }
}
