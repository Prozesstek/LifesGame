/// Das Blatt, das eine Fähigkeit vollständig erklärt — und sie anlegt.
///
/// **Es kommt auch bei gesperrten.** Eine graue Kachel, die beim
/// Antippen nichts tut, ist eine Sackgasse; eine, die ihre Werte *und*
/// ihre Bedingung zeigt, ist ein Ziel. Dieselbe Überlegung wie beim
/// gesperrten Stück im Laden (ADR-0034) und beim gesperrten Kreis auf
/// dem Startbildschirm (ADR-0020).
///
/// **Die Zahlen rechnet `pitAbilityStats`, nicht dieses Widget.** Hier
/// steht nur, wie sie stehen.
library;

import 'package:abilities/abilities.dart';
import 'package:action_combat/action_combat.dart';
import 'package:flutter/material.dart';
import 'package:progression/progression.dart';

import '../../action/pit_text.dart';
import '../../gear/widgets/rarity_badge.dart';
import '../../ui/druck.dart';
import '../../ui/holz.dart';
import '../../ui/palette.dart';
import 'ability_slots_row.dart';
import 'ability_werte.dart';
import 'ultimate_platz.dart';

/// Was das Blatt zurückgibt.
///
/// Eigener Typ, weil Abbrechen (`null` vom Blatt), Anlegen und Räumen
/// drei verschiedene Antworten sind — dieselbe Vorsicht wie beim alten
/// Auswahlblatt.
sealed class AbilityPick {
  const AbilityPick();
}

/// Auf den freien Platz mit diesem Index (0 = Platz 2).
final class LegeAuf extends AbilityPick {
  const LegeAuf(this.freeIndex);

  final int freeIndex;
}

/// Von dem Platz herunter, auf dem sie gerade liegt.
final class RaeumePlatz extends AbilityPick {
  const RaeumePlatz();
}

/// Ihr Platz soll etwas anderes tragen: danach wählt man im Raster.
final class TauschePlatz extends AbilityPick {
  const TauschePlatz();
}

/// Auf den Platz der Ultimate (ADR-0073).
final class LegeUltimate extends AbilityPick {
  const LegeUltimate();
}

/// Alles, was das Blatt über eine Fähigkeit wissen muss.
///
/// **Ein Wert statt zehn Parametern.** Die Angaben hängen zusammen —
/// wer „gesperrt" setzt, muss auch die Bedingung mitgeben —, und als ein
/// Wert kann das nicht auseinanderlaufen.
class AbilityCard {
  /// Eine wählbare Fähigkeit aus dem Katalog.
  AbilityCard.faehigkeit({
    required Ability ability,
    required PitAbility pit,
    required this.unlocked,
    required this.currentFreeIndex,
    KampfWerte? werte,
  }) : moveId = ability.moveId,
       name = pit.name,
       description = pit.description,
       stats = pitAbilityStats(pit, werte: werte),
       fs = pit.fs,
       rarityStufe = ability.rarity.index,
       rarityLabel = ability.rarity.label,
       requirement = ability.requirement,
       fromWeapon = false,
       isUltimate = false,
       ultimateOpen = false,
       onUltimateSlot = false;

  /// Eine Ultimate (ADR-0073): **ohne Seltenheit**, und statt der Plätze
  /// steht im Blatt nur ihr eigener.
  AbilityCard.ultimate({
    required Ability ability,
    required PitAbility pit,
    required this.unlocked,
    required this.ultimateOpen,
    required this.onUltimateSlot,
    KampfWerte? werte,
  }) : moveId = ability.moveId,
       name = pit.name,
       description = pit.description,
       stats = pitAbilityStats(pit, werte: werte),
       fs = pit.fs,
       rarityStufe = null,
       rarityLabel = null,
       requirement = ability.requirement,
       currentFreeIndex = null,
       fromWeapon = false,
       isUltimate = true;

  /// Der Waffenzug auf Platz 1. Er wird nicht gewählt, sondern getragen
  /// (ADR-0013) — deshalb ohne Seltenheit und ohne Bedingung.
  AbilityCard.waffe({required PitWeapon waffe, KampfWerte? werte})
    : moveId = waffe.moveId,
      name = waffe.name,
      description =
          'Der Grundangriff: Was die getragene Waffe aus jedem Schlag '
          'macht.',
      stats = pitWeaponStats(waffe, werte: werte),
      fs = waffe.fs,
      rarityStufe = null,
      rarityLabel = null,
      requirement = null,
      unlocked = true,
      currentFreeIndex = null,
      fromWeapon = true,
      isUltimate = false,
      ultimateOpen = false,
      onUltimateSlot = false;

  final String moveId;
  final String name;
  final String description;
  final List<PitStat> stats;

  /// Der Anteil der Fähigkeitsstärke am Schaden (`PitAbility.fs`).
  final double fs;

  /// „Angriff“, „Schutz“, „Passiv“ — ohne die Erklärung dahinter.
  String get art =>
      stats.firstWhere((s) => s.label == 'Art').value.split(' — ').first;

  /// Nummer und Wortlaut der Seltenheit, oder null beim Waffenzug.
  final int? rarityStufe;
  final String? rarityLabel;

  /// Die Bedingung im Klartext. Das Blatt zeigt sie nur, solange sie
  /// nicht erfüllt ist.
  final String? requirement;

  final bool unlocked;
  final bool fromWeapon;

  /// Ob sie eine Ultimate ist, ob ihr Platz offen ist (Level 15), und ob
  /// sie gerade darauf liegt.
  final bool isUltimate;
  final bool ultimateOpen;
  final bool onUltimateSlot;

  /// Auf welchem **freien** Platz sie gerade liegt (0 = Platz 2), oder
  /// null.
  final int? currentFreeIndex;
}

/// Zeigt das Blatt und gibt zurück, was der Spieler damit vorhat.
///
/// [kannTauschen]: ob es noch eine andere Fähigkeit für ihren Platz gibt.
Future<AbilityPick?> showAbilitySheet(
  BuildContext context, {
  required AbilityCard karte,
  required List<String?> freiePlaetze,
  bool kannTauschen = false,
}) {
  return showModalBottomSheet<AbilityPick>(
    context: context,
    backgroundColor: Colors.transparent,
    elevation: 0,
    isScrollControlled: true,
    builder: (sheetContext) => _Blatt(
      karte: karte,
      freiePlaetze: freiePlaetze,
      kannTauschen: kannTauschen,
    ),
  );
}

class _Blatt extends StatelessWidget {
  const _Blatt({
    required this.karte,
    required this.freiePlaetze,
    required this.kannTauschen,
  });

  final AbilityCard karte;
  final bool kannTauschen;

  /// Was auf den offenen freien Plätzen liegt — ein Eintrag je Platz,
  /// `null` für leer. Die Länge ist die Zahl der **offenen** Plätze.
  final List<String?> freiePlaetze;

  @override
  Widget build(BuildContext context) {
    return HolzBlatt(
      child: SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          children: <Widget>[
            _Kopf(karte: karte),
            const SizedBox(height: 10),
            Text(
              karte.description,
              style: const TextStyle(fontSize: 14, color: Palette.textDim),
            ),
            const SizedBox(height: 12),
            AbilityWerte(stats: karte.stats, fs: karte.fs),
            // Woher sie kommt, zählt nur, solange sie fehlt.
            if (!karte.unlocked) ...<Widget>[
              const SizedBox(height: 12),
              _Bedingung(karte: karte),
            ],
            const SizedBox(height: 16),
            ..._handlungen(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _handlungen(BuildContext context) {
    if (karte.fromWeapon) {
      return const <Widget>[
        Text(
          'Kommt von der getragenen Waffe und liegt immer auf Platz 1. '
          'Wechseln geht im Laden.',
          style: TextStyle(fontSize: 12, color: Palette.textDim),
        ),
      ];
    }

    if (karte.isUltimate) return _ultimateHandlungen(context);

    if (freiePlaetze.isEmpty) {
      return const <Widget>[
        Text(
          'Noch kein freier Platz offen — der zweite geht mit dem Level '
          'auf.',
          style: TextStyle(fontSize: 12, color: Palette.textDim),
        ),
      ];
    }

    return <Widget>[
      Row(
        children: <Widget>[
          for (var i = 0; i < freiePlaetze.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: _PlatzKnopf(
                // Platz 1 gehört der Waffe, die freien zählen ab 2.
                nummer: i + 2,
                belegtMit: freiePlaetze[i],
                istHier: karte.currentFreeIndex == i,
                onTap: karte.unlocked && karte.currentFreeIndex != i
                    ? () => Navigator.of(context).pop(LegeAuf(i))
                    : null,
              ),
            ),
          ],
        ],
      ),
      if (karte.currentFreeIndex != null) ...<Widget>[
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            if (kannTauschen) ...<Widget>[
              const Expanded(
                child: _Handlung(
                  icon: Icons.swap_horiz,
                  text: 'Tauschen',
                  pick: TauschePlatz(),
                ),
              ),
              const SizedBox(width: 8),
            ],
            const Expanded(
              child: _Handlung(
                icon: Icons.close,
                text: 'Platz räumen',
                pick: RaeumePlatz(),
              ),
            ),
          ],
        ),
      ],
    ];
  }

  /// Eine Ultimate hat nur einen Platz, ihren eigenen.
  List<Widget> _ultimateHandlungen(BuildContext context) {
    if (!karte.ultimateOpen) {
      return <Widget>[
        Text(
          'Der Platz der Ultimate geht auf Level '
          '${AbilitySlots.ultimateLevel} auf.',
          style: const TextStyle(fontSize: 12, color: Palette.textDim),
        ),
      ];
    }
    if (karte.onUltimateSlot) {
      return <Widget>[
        const _Handlung(
          icon: Icons.close,
          text: 'Platz räumen',
          pick: RaeumePlatz(),
        ),
      ];
    }
    return <Widget>[
      Druck(
        child: OutlinedButton.icon(
          key: const Key('lege-ultimate'),
          onPressed: karte.unlocked
              ? () => Navigator.of(context).pop(const LegeUltimate())
              : null,
          icon: const Icon(Icons.auto_awesome, size: 18),
          label: const Text('Auf den Platz der Ultimate'),
        ),
      ),
    ];
  }
}

/// Ein Knopf unten im Blatt: Er schließt es und gibt [pick] zurück.
class _Handlung extends StatelessWidget {
  const _Handlung({required this.icon, required this.text, required this.pick});

  final IconData icon;
  final String text;
  final AbilityPick pick;

  @override
  Widget build(BuildContext context) {
    return Druck(
      child: OutlinedButton.icon(
        onPressed: () => Navigator.of(context).pop(pick),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        icon: Icon(icon, size: 18),
        label: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

/// Bild im Rahmen der Seltenheit, daneben Name, Seltenheit und Art.
class _Kopf extends StatelessWidget {
  const _Kopf({required this.karte});

  final AbilityCard karte;

  static const double _bildSeite = 72;

  @override
  Widget build(BuildContext context) {
    final stufe = karte.rarityStufe;
    final bild = Container(
      color: Palette.surfaceRaised,
      padding: const EdgeInsets.all(3),
      child: MoveBild(
        moveId: karte.moveId,
        side: _bildSeite,
        fallback: const Icon(Icons.bolt, size: 40, color: Palette.accent),
      ),
    );
    return Row(
      children: <Widget>[
        if (karte.isUltimate)
          UltimateRand(radius: 6, child: bild)
        else
          DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border.all(
                color: stufe == null
                    ? Palette.accent
                    : RarityBadge.rahmenOfStufe(stufe),
                width: 3,
              ),
            ),
            child: bild,
          ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                karte.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 23,
                  height: 1.1,
                  fontWeight: FontWeight.bold,
                  color: Palette.text,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  if (stufe != null)
                    RarityBadge.stufe(
                      stufe: stufe,
                      label: karte.rarityLabel ?? '',
                      faded: !karte.unlocked,
                    ),
                  Text(
                    karte.art,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Palette.textDim,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Was es braucht, um sie freizuschalten.
class _Bedingung extends StatelessWidget {
  const _Bedingung({required this.karte});

  final AbilityCard karte;

  @override
  Widget build(BuildContext context) {
    final bedingung = karte.requirement;
    if (bedingung == null) return const SizedBox.shrink();
    const farbe = Palette.gold;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: farbe.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: farbe.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.lock_outline, size: 16, color: farbe),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              bedingung,
              style: const TextStyle(fontSize: 12, color: farbe),
            ),
          ),
        ],
      ),
    );
  }
}

/// Einer der drei Platz-Knöpfe: Nummer oben, was dort liegt darunter.
///
/// **Er sagt vorher, was er überschreibt.** Ein „Anlegen", das den
/// nächsten freien Platz nimmt, ist kürzer — aber sobald alle drei
/// belegt sind, ersetzt es blind.
class _PlatzKnopf extends StatelessWidget {
  const _PlatzKnopf({
    required this.nummer,
    required this.belegtMit,
    required this.istHier,
    required this.onTap,
  });

  final int nummer;

  /// Was dort gerade liegt, oder null für leer.
  final String? belegtMit;

  /// Ob die gezeigte Fähigkeit selbst hier liegt.
  final bool istHier;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final aus = onTap == null;
    final rand = istHier
        ? Palette.accent
        : (aus ? Palette.muted : Palette.surfaceSunken);

    return Semantics(
      button: !aus,
      label: 'Platz $nummer, ${belegtMit ?? 'leer'}',
      child: Druck(
        enabled: !aus,
        child: Material(
          color: Palette.surfaceRaised,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: rand),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Platz $nummer',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: aus ? Palette.muted : Palette.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    istHier ? 'liegt hier' : (belegtMit ?? 'leer'),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      color: istHier ? Palette.accent : Palette.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
