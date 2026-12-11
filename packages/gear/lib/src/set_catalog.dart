import 'gear_set.dart';

/// Die Sets des Spiels: drei offene, seit ADR-0077 ein verdientes,
/// seit dem 10.12.2026 zwei.
///
/// **Jedes wirkt auf genau eine Art von Fähigkeit.** Ein Set, das jede
/// Fähigkeit gleich verstärkt, wäre nur ein größerer Bonus — man nimmt das
/// stärkste und ist fertig. So lohnt sich ein Set genau dann, wenn die
/// belegten Plätze dazu passen, und das macht es zu einer Entscheidung im
/// Sinn von [ADR-0013].
///
/// **Welche Stücke dazugehören, steht an den Stücken** (`GearItem.setId`),
/// nicht hier. Sonst gäbe es zwei Listen, die auseinanderlaufen können —
/// derselbe Fallstrick wie bei den Fähigkeiten (`gotchas.md`).
///
/// Die drei Sets kosten fast gleich viel (1880 · 1870 · 1840 Gold), und
/// das ist keine Kosmetik: Wäre eines deutlich billiger, wäre die Wahl
/// zwischen ihnen keine Frage des Spielstils mehr, sondern des Geldbeutels.
/// `set_catalog_test.dart` hält die Spanne fest.
abstract final class GearSets {
  /// Angriff: härter zuschlagen, wenn man es sich leistet.
  static const GearSet eisernerWille = GearSet(
    id: 'set-eiserner-wille',
    name: 'Eiserner Wille',
    target: SetTarget.angriff,
    twoPiece: SetPerk(damageFactor: 1.10),
    fourPiece: SetPerk(damageFactor: 1.25),
    // Fünf Teile seit dem 11.12.2026, mit der Plattenhose.
    size: 5,
    why: 'Für alle, die ihre freien Plätze mit Donnerkeil, Seelenraub und '
        'Sternenfall belegen. Auf den Waffenzug wirkt es bewusst nicht — '
        'den drückt man ohnehin jede Runde.',
  );

  /// Umgebung: die teuerste Art wird bezahlbar.
  static const GearSet sturmruf = GearSet(
    id: 'set-sturmruf',
    name: 'Sturmruf',
    target: SetTarget.umgebung,
    twoPiece: SetPerk(energyDiscount: 1),
    fourPiece: SetPerk(energyDiscount: 2),
    // Fünf Teile seit dem 11.12.2026, mit der Gesteppten Hose.
    size: 5,
    why: 'Umgebungen kosten sechs bis acht Energie und sind damit die '
        'teuerste Art im Spiel. Zwei Punkte Rabatt heißen: eine Runde '
        'früher, jedes Mal.',
  );

  /// Schutz: die Leiste wird zu treffen.
  static const GearSet ruhigerStand = GearSet(
    id: 'set-ruhiger-stand',
    name: 'Ruhiger Stand',
    target: SetTarget.schutz,
    twoPiece: SetPerk(
      timingSpeedFactor: 0.85,
      timingWindowFactor: 1.25,
      protectionFactor: 1.25,
    ),
    fourPiece: SetPerk(
      timingSpeedFactor: 0.7,
      timingWindowFactor: 1.6,
      protectionFactor: 1.6,
    ),
    // Fünf Teile seit dem 10.12.2026, mit der Wächterhose.
    size: 5,
    why: 'Steinhaut und Prisma-Barriere leben von ihrer Perfect-Wirkung — '
        'und die verfehlt man ausgerechnet dann, wenn es eng wird. Eine '
        'breitere, langsamere Leiste macht Schutz verlässlich statt stark.',
  );

  /// Der Held selbst: Lebensraub, und mit allen fünf ein Pakt (ADR-0077;
  /// fünf Teile seit dem 30.11.2026, mit der Vampirhose).
  ///
  /// **Das erste verdiente Set**: Seine Teile sind episch, also erst ab
  /// Sprosse zehn zu haben (`GearGates`). Die drei Sets oben sollen in
  /// dreissig Tagen erreichbar sein; dieses verlangt, dass man schon
  /// Heilfähigkeiten hat, die es zu Schaden machen kann.
  static const GearSet vampir = GearSet(
    id: 'set-vampir',
    name: 'Vampir',
    target: SetTarget.held,
    twoPiece: SetPerk(powers: <String>['kraft-blutdurst']),
    fourPiece: SetPerk(powers: <String>['kraft-blutpakt']),
    size: 5,
    why: 'Jedes Teil raubt Leben. Mit allen fünfen blutet man dauernd, '
        'raubt doppelt — und keine Heilung heilt mehr, sie trifft den '
        'nächsten Gegner. Für alle, die nie aufhören zu schlagen.',
  );

  /// Der Held selbst: Feuer (10.12.2026). **Das zweite verdiente Set**,
  /// vier epische Teile — Panzer, Helm, Stiefel und Hose. Der Drachenzahn
  /// bleibt frei: Ring und Talisman gehören zu keinem Set.
  static const GearSet drache = GearSet(
    id: 'set-drache',
    name: 'Drache',
    target: SetTarget.held,
    twoPiece: SetPerk(powers: <String>['kraft-drachenglut']),
    fourPiece: SetPerk(powers: <String>['kraft-drachenatem']),
    why: 'Mit zwei Teilen brennt, wen du triffst. Mit allen vieren speist '
        'du alle paar Sekunden Feuer in die Menge. Für alle, die mitten '
        'im Gedränge stehen.',
  );

  static const List<GearSet> all = <GearSet>[
    eisernerWille,
    sturmruf,
    ruhigerStand,
    vampir,
    drache,
  ];

  /// Die drei Sets, die von Anfang an zu haben sind — und deshalb gleich
  /// viel kosten müssen (`set_catalog_test.dart`).
  static const List<GearSet> open = <GearSet>[
    eisernerWille,
    sturmruf,
    ruhigerStand,
  ];

  static GearSet? byId(String? id) {
    if (id == null) return null;
    for (final set in all) {
      if (set.id == id) return set;
    }
    return null;
  }
}
