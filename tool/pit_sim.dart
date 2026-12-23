// Die Grube über alle dreissig Stufen, gespielt mit der echten
// Werte-Kurve (ADR-0039).
//
// Das Gegenstück zum Abschnitt „Die Reihe" in `tool/balance_sim.dart`:
// Dort stand, welche Sprosse ein Charakter nach N Tagen schlägt. Hier
// steht dasselbe für die Stufen der Grube. Der Spieler ist `PitBot` —
// bewusst dumm, die Quoten sind also eine **untere** Schranke.
//
// Reines Dart trotz Flutter-Projekt: kein Import zieht Flutter herein.
//
//     dart run tool/pit_sim.dart          # 12 Läufe je Feld
//     dart run tool/pit_sim.dart 40
//     dart run tool/pit_sim.dart mana     # nur: bremst Mana?
//     dart run tool/pit_sim.dart faehigkeiten   # nur: je Fähigkeit
//     dart run tool/pit_sim.dart ausruestung    # nur: je Kraft (ADR-0077)
//     dart run tool/pit_sim.dart itemlevel      # nur: was das Itemlevel trägt (ADR-0109)
//     dart run tool/pit_sim.dart horde          # nur: mit und ohne Horde (ADR-0107)
//     dart run tool/pit_sim.dart beute          # nur: Funde je Lauf (ADR-0083)

import 'package:abilities/abilities.dart';
import 'package:action_combat/action_combat.dart';
import 'package:gear/gear.dart';
import 'package:habits/habits.dart';
import 'package:progression/progression.dart';
import 'package:theory/theory.dart';

void main(List<String> args) {
  // `mana` als erstes Argument rechnet nur die Mana-Tabelle (ADR-0073).
  if (args.isNotEmpty && args.first == 'mana') {
    _mana(args.length > 1 ? int.parse(args[1]) : 12);
    return;
  }
  // `faehigkeiten` rechnet nur die Tabelle je Fähigkeit (ADR-0074).
  if (args.isNotEmpty && args.first == 'faehigkeiten') {
    _jeFaehigkeit(args.length > 1 ? int.parse(args[1]) : 12);
    return;
  }
  // `ausruestung` rechnet nur die Tabelle je Kraft (ADR-0077).
  if (args.isNotEmpty && args.first == 'ausruestung') {
    _jeKraft(args.length > 1 ? int.parse(args[1]) : 12);
    return;
  }
  // `skalierung` vergleicht Körper, Geist und gemischt (Vorlage
  // Skalierung, 08.11.2026).
  if (args.isNotEmpty && args.first == 'skalierung') {
    _skalierung(args.length > 1 ? int.parse(args[1]) : 12);
    return;
  }
  // `horde` vergleicht jede Etage mit und ohne Horde (ADR-0107).
  if (args.isNotEmpty && args.first == 'horde') {
    _horde(args.length > 1 ? int.parse(args[1]) : 24);
    return;
  }
  // `itemlevel` misst, wie weit das Itemlevel die Wand verschiebt.
  if (args.isNotEmpty && args.first == 'itemlevel') {
    _itemlevel(args.length > 1 ? int.parse(args[1]) : 12);
    return;
  }
  // `beute` zählt nur, wie viel in einem Lauf fällt (ADR-0083).
  if (args.isNotEmpty && args.first == 'beute') {
    _beute(args.length > 1 ? int.parse(args[1]) : 40);
    return;
  }
  final laeufe = args.isEmpty ? 12 : int.parse(args.first);

  // „+F" heisst: drei Fähigkeiten auf den Plätzen — Funkenstoß,
  // Steinhaut, Blütentau, also Schaden, Schutz und Heilung, alle drei über
  // den Baum früh erreichbar. Der Vergleich zur Spalte links daneben ist
  // ihr Beitrag.
  //
  // Die Waffe: ohne Laden der Kurzbogen, den jeder trägt (ADR-0016);
  // ausgerüstet die Waffe des besten Satzes.
  // Plätzen. Der Vergleich zur Spalte links daneben ist ihr Beitrag.
  const drei = <String>['funkenstoss', 'steinhaut', 'bluetentau'];
  const bogen = 'basic_attack';
  final gut = _besteWaffe();
  final spalten = <String, _Spalte>{
    'Tag 0': _Spalte(_statsNach(0), bogen),
    'Tag 14': _Spalte(_statsNach(14), bogen),
    'Tag 30': _Spalte(_statsNach(30), bogen),
    'Tag 30+F': _Spalte(_statsNach(30), bogen, drei),
    'Tag 60+G': _Spalte(
      _statsNach(60, bonus: _bestesGear(), mitSeltenheit: true),
      gut,
      const <String>[],
      _legendaereKraefte(),
    ),
    'T60+G+F': _Spalte(
      _statsNach(60, bonus: _bestesGear(), mitSeltenheit: true),
      gut,
      drei,
      _legendaereKraefte(),
    ),
    // Der stärkste denkbare Held: Level 50, sonst wie „T60+G+F“. Seit es
    // hundert Stufen gibt, zeigt diese Spalte, wo die Grube aufhört,
    // schaffbar zu sein.
    'L50+G+F': _Spalte(
      _statsNach(
        60,
        bonus: _bestesGear(),
        mitSeltenheit: true,
        level: LevelCurve.maxLevel,
      ),
      gut,
      drei,
      _legendaereKraefte(),
    ),
  };

  print('Die Grube — $laeufe Läufe je Feld, jede Karte neu gebaut\n');
  for (final e in spalten.entries) {
    final s = e.value.stats;
    print(
      '  ${e.key.padRight(9)} ATK ${s.combatAttack}  HP ${s.combatMaxHp}  '
      'DEF ${s.combatDefense}  EN ${s.energy}  '
      '(×${s.damageMultiplier.toStringAsFixed(2)} Schaden)',
    );
  }
  print('');

  print(
    '  ${'Stufe'.padRight(7)}'
    '${spalten.keys.map((k) => k.padLeft(10)).join()}',
  );

  // **Wer zweimal hintereinander bei null steht, rechnet nicht weiter**
  // („—“): Bei hundert Stufen liefe die Tabelle sonst eine Stunde lang
  // Läufe, die niemand gewinnt. Steht jede Spalte so, endet sie.
  final nullen = <String, int>{for (final k in spalten.keys) k: 0};
  for (var stufe = 1; stufe <= PitStage.count; stufe++) {
    final zeile = StringBuffer('  ${stufe.toString().padRight(7)}');
    for (final e in spalten.entries) {
      if (nullen[e.key]! >= 2) {
        zeile.write('—'.padLeft(10));
        continue;
      }
      final quote = _quote(stufe, e.value, laeufe);
      nullen[e.key] = quote == 0 ? nullen[e.key]! + 1 : 0;
      zeile.write('$quote %'.padLeft(10));
    }
    print(zeile);
    if (nullen.values.every((n) => n >= 2)) {
      print('  … ab hier gewinnt keine Spalte mehr.');
      break;
    }
  }

  _jeWaechter(spalten, laeufe);
  _jeBesetzung(spalten, laeufe);
  _mana(laeufe);
}

/// **Bremst Mana?** (ADR-0073) Je Tag und Satz: wie oft der Bot gewirkt
/// hat, und in welchem Anteil der Zeit ein Platz bereit war, sich gelohnt
/// hätte — und am Mana hing.
///
/// Zwei Sätze: die drei aus „+F“ (Schaden, Schutz, Heilung) und drei
/// Angriffe, die man im Takt drückt (Funkenstoß, Klingenwirbel,
/// Donnerkeil). Der zweite ist der, an dem sich zeigt, ob Mana bremst —
/// der erste wirkt zwei seiner drei nur in Not.
///
/// Gesucht ist, was ADR-0073 verlangt: Wer alle drei im Takt drückt, ist
/// nach 10 bis 15 Sekunden leer. „Am Mana“ also deutlich über null,
/// auch an Tag 60.
void _mana(int laeufe) {
  const drei = <String>['funkenstoss', 'steinhaut', 'bluetentau'];
  const angriff = <String>['funkenstoss', 'klingenwirbel', 'donnerkeil'];
  final tage = <(String, ActionStats, String, int)>[
    ('Tag 0', _statsNach(0), 'basic_attack', 1),
    ('Tag 30', _statsNach(30), 'basic_attack', 11),
    (
      'Tag 60+G',
      _statsNach(60, bonus: _bestesGear(), mitSeltenheit: true),
      _besteWaffe(),
      25,
    ),
  ];

  print('Mana — wie oft ein Platz am Mana hängt (ADR-0073)\n');
  print(
    '  ${''.padRight(10)}${'Mana'.padLeft(6)}${'/s'.padLeft(6)}'
    '${'Stufe'.padLeft(7)}'
    '${'+F am Mana'.padLeft(12)}${'Würfe/min'.padLeft(11)}'
    '${'Angr. am Mana'.padLeft(15)}${'Würfe/min'.padLeft(11)}',
  );
  for (final (name, stats, waffe, stufe) in tage) {
    final a = _manaLauf(stats, waffe, stufe, drei, laeufe);
    final b = _manaLauf(stats, waffe, stufe, angriff, laeufe);
    print(
      '  ${name.padRight(10)}${'${stats.maxMana}'.padLeft(6)}'
      '${stats.manaRegen.toStringAsFixed(1).padLeft(6)}'
      '${'$stufe'.padLeft(7)}'
      '${'${(a.starvedShare * 100).round()} %'.padLeft(12)}'
      '${a.castsPerMinute.toStringAsFixed(0).padLeft(11)}'
      '${'${(b.starvedShare * 100).round()} %'.padLeft(15)}'
      '${b.castsPerMinute.toStringAsFixed(0).padLeft(11)}',
    );
  }
  print('');
}

PitManaLog _manaLauf(
  ActionStats stats,
  String waffe,
  int stufe,
  List<String> faehigkeiten,
  int laeufe,
) {
  final log = PitManaLog();
  for (var seed = 0; seed < laeufe; seed++) {
    final stage = PitStage(stufe);
    final welt = ActionWorld(
      level: LevelBuilder.build(stage: stage, seed: seed),
      heroStats: stats,
      stage: stage,
      abilityIds: faehigkeiten,
      weaponMoveId: waffe,
      seed: seed,
    );
    PitBot.play(welt, mana: log);
    log.addRun(welt);
  }
  return log;
}

/// **Je Fähigkeit** (ADR-0074): Was trägt eine einzelne? Sie ersetzt den
/// Funkenstoß im Satz „+F“ — Steinhaut und Blütentau bleiben —, an Tag 30
/// auf Stufe 11 und 13. Darunter jede Ultimate, zusätzlich zu „+F“.
///
/// **Der Bot ist dumm**: Er springt nicht gezielt, pariert nicht im
/// richtigen Augenblick und spult nicht zurück, wenn es sich lohnt. Wer
/// zielt, liegt darüber; die Zahlen sind eine untere Schranke, und ein
/// Abstand zwischen zwei Zeilen sagt mehr als die Zeile selbst.
void _jeFaehigkeit(int laeufe) {
  final stats = _statsNach(30);
  const bogen = 'basic_attack';
  const rest = <String>['steinhaut', 'bluetentau'];
  const stufen = <int>[11, 13];

  print(
    'Je Fähigkeit — Tag 30, statt Funkenstoß neben Steinhaut und '
    'Blütentau, $laeufe Läufe je Feld\n',
  );
  final kopf = StringBuffer('  ${''.padRight(26)}');
  for (final stufe in stufen) {
    kopf.write('Stufe $stufe'.padLeft(10));
  }
  print(kopf);

  for (final ability in PitAbilities.all) {
    if (rest.contains(ability.id)) continue;
    final zeile = StringBuffer('  ${ability.name.padRight(26)}');
    for (final stufe in stufen) {
      final quote = _siegquote(
        stufe,
        stats,
        bogen,
        <String>[ability.id, ...rest],
        null,
        laeufe,
      );
      zeile.write('$quote %'.padLeft(10));
    }
    print(zeile);
  }

  print('\n  Ultimate, zusätzlich zu Funkenstoß, Steinhaut, Blütentau');
  for (final ult in <PitAbility?>[null, ...PitAbilities.ultimates]) {
    final zeile = StringBuffer('  ${(ult?.name ?? 'ohne').padRight(26)}');
    for (final stufe in stufen) {
      final quote = _siegquote(
        stufe,
        stats,
        bogen,
        const <String>['funkenstoss', ...rest],
        ult?.id,
        laeufe,
      );
      zeile.write('$quote %'.padLeft(10));
    }
    print(zeile);
  }
  print('');
}

/// **Körper, Geist, gemischt** (Vorlage Skalierung, 08.11.2026): drei
/// Helden auf Tag 30 mit voller Ausrüstung, die sich nur darin
/// unterscheiden, wohin ihre Häkchen gingen — Angriff und
/// Fähigkeitsstärke je 13 bis 20 —, jeder mit physischen und mit
/// magischen Fähigkeiten. **Keiner darf weit hinter den anderen liegen**,
/// und wer zu seinem Gebiet passende Fähigkeiten trägt, soll gewinnen.
void _skalierung(int laeufe) {
  const stufen = <int>[20, 22, 24, 26];
  // Angriff, Fähigkeitsstärke und Waffe: Körper mit der besten Klinge,
  // Geist mit dem besten Stab (Zauberwaffen, 08.11.2026).
  final helden = <String, (int, int, String)>{
    'Körper (20/13), Klinge': (20, 13, 'gear-sonnenklinge'),
    'gemischt (17/17), Klinge': (17, 17, 'gear-sonnenklinge'),
    'gemischt (17/17), Stab': (17, 17, 'gear-sternenstab'),
    'Geist (13/20), Stab': (13, 20, 'gear-sternenstab'),
  };
  const saetze = <String, List<String>>{
    'Schläge': <String>['heavy_attack', 'klingenwirbel', 'rammbock'],
    'Magie': <String>['donnerkeil', 'sternenfall', 'kettenblitz'],
  };
  print(
    'Skalierung — Tag 30, volle Ausrüstung, Angriff/Fähigkeitsstärke '
    'aus den Häkchen, $laeufe Läufe je Feld\n',
  );
  final kopf = StringBuffer('  ${''.padRight(38)}');
  for (final stufe in stufen) {
    kopf.write('Stufe $stufe'.padLeft(10));
  }
  print(kopf);
  for (final MapEntry(key: name, value: (angriff, fs, waffeId))
      in helden.entries) {
    final waffeItem = GearCatalog.byId(waffeId)!;
    var bonus = waffeItem.bonus;
    final kraefte = <PitModifier>[
      ...?PitGearPowers.byId(waffeItem.power)?.modifiers,
    ];
    for (final item in _besteStuecke()) {
      if (item.slot == GearSlot.waffe) continue;
      bonus = bonus + item.bonus;
      kraefte.addAll(PitGearPowers.byId(item.power)?.modifiers ?? const []);
    }
    final waffe = AbilityCatalog.weaponMoveFor(waffeId);
    final stats = _statsNach(
      30,
      bonus: bonus,
      mitSeltenheit: true,
      angriff: angriff,
      faehigkeitsstaerke: fs,
    );
    for (final MapEntry(key: satz, value: ids) in saetze.entries) {
      final zeile = StringBuffer('  ${'$name, $satz'.padRight(38)}');
      for (final stufe in stufen) {
        final quote = _siegquote(
          stufe,
          stats,
          waffe,
          ids,
          null,
          laeufe,
          modifiers: kraefte,
        );
        zeile.write('$quote %'.padLeft(10));
      }
      print(zeile);
    }
  }
  print('');
}

/// **Wie viel fällt** (ADR-0083): Funde je Lauf, Tag 30 mit Funkenstoß,
/// Steinhaut und Blütentau, je Ebene. Gezählt wird, was **fällt** — der
/// Bot läuft keinem Fund nach, er sammelt nur ein, was ihm vor die Füße
/// fällt. Ein Mensch, der hinläuft, kommt auf die erste Spalte.
void _horde(int laeufe) {
  const drei = <String>['funkenstoss', 'steinhaut', 'bluetentau'];
  final bogen = _Spalte(_statsNach(14), 'basic_attack', drei);
  final monat = _Spalte(_statsNach(30), 'basic_attack', drei);
  _Spalte voll(int level) => _Spalte(
    _statsNach(60, bonus: _bestesGear(), mitSeltenheit: true, level: level),
    _besteWaffe(),
    drei,
    _legendaereKraefte(),
  );
  final spalten = <(String, _Spalte, List<int>)>[
    ('Tag 14+F', bogen, <int>[2, 4, 6]),
    ('Tag 30+F', monat, <int>[6, 8, 10]),
    ('Level 30', voll(30), <int>[18, 22, 26, 28]),
    ('Level 50', voll(LevelCurve.maxLevel), <int>[32, 36, 40]),
  ];
  print('Mit und ohne Horde — $laeufe Läufe je Feld, jeweils ohne / mit\n');
  print(
    '  Held       Etage   Gegner      Siege          Zeit abgelaufen   '
    'Sekunden im Sieg   Funde',
  );
  for (final (name, spalte, etagen) in spalten) {
    for (final etage in etagen) {
      final ohne = _hordenLauf(etage, spalte, laeufe, horde: false);
      final mit = _hordenLauf(etage, spalte, laeufe, horde: true);
      String paar(num Function(_HordenZahl z) was, [String einheit = '']) =>
          '${was(ohne).round()}$einheit / ${was(mit).round()}$einheit';
      print(
        '  ${name.padRight(10)} ${'$etage'.padLeft(5)}   '
        '${paar((z) => z.gegner).padRight(10)}  '
        '${paar((z) => z.siege, ' %').padRight(14)} '
        '${paar((z) => z.uhr, ' %').padRight(17)} '
        '${paar((z) => z.sekunden).padRight(18)} '
        '${ohne.funde.toStringAsFixed(1)} / ${mit.funde.toStringAsFixed(1)}',
      );
    }
  }
}

typedef _HordenZahl = ({
  double gegner,
  double siege,
  double uhr,
  double sekunden,
  double funde,
});

_HordenZahl _hordenLauf(
  int etage,
  _Spalte spalte,
  int laeufe, {
  required bool horde,
}) {
  var gegner = 0;
  var siege = 0;
  var uhr = 0;
  var sekunden = 0.0;
  var funde = 0;
  for (var seed = 0; seed < laeufe; seed++) {
    final stage = PitStage(etage);
    final welt = ActionWorld(
      level: LevelBuilder.build(stage: stage, seed: seed, horde: horde),
      heroStats: spalte.stats,
      stage: stage,
      abilityIds: spalte.abilities,
      weaponMoveId: spalte.weapon,
      modifiers: spalte.modifiers,
      dropsItems: true,
      seed: seed,
    );
    gegner += welt.level.trashCount;
    PitBot.play(welt);
    if (welt.isWon) {
      siege++;
      sekunden += welt.elapsed;
      funde += welt.itemsDropped;
    } else if (welt.elapsed >= stage.timeLimitSeconds) {
      uhr++;
    }
  }
  return (
    gegner: gegner / laeufe,
    siege: siege * 100 / laeufe,
    uhr: uhr * 100 / laeufe,
    sekunden: siege == 0 ? 0 : sekunden / siege,
    funde: siege == 0 ? 0 : funde / siege,
  );
}

/// **Was das Itemlevel trägt** (ADR-0109): derselbe Held mit seinen
/// Stücken auf Level 1 und auf ihrem vollen Level, mit zwei Ringen. „+Form“
/// hebt alle vier Werte wie die Tagesform eines ganz erledigten Tages.
void _itemlevel(int laeufe) {
  const drei = <String>['funkenstoss', 'steinhaut', 'bluetentau'];
  final frueh = <GearItem>[
    for (final slot in GearSlot.values)
      (<GearItem>[
        for (final i in GearCatalog.forSlot(slot))
          if (i.rarity.index <= GearRarity.uncommon.index) i,
      ]..sort((a, b) => b.bonus.total.compareTo(a.bonus.total))).first,
  ];
  final bestes = _besteStuecke();
  final helden = <(String, int, List<GearItem>, List<int>)>[
    ('Level 17, Ungewöhnliches', 17, frueh, <int>[14, 16, 18, 20]),
    ('Level 29, bestes Gear', 29, bestes, <int>[30, 32, 34, 36]),
    ('Level 50, bestes Gear', 50, bestes, <int>[36, 40, 44, 48]),
  ];
  print(
    'Itemlevel — $laeufe Läufe je Feld, Siege ohne / mit Itemlevel, '
    'zwei Ringe\n',
  );
  for (final (name, level, stuecke, etagen) in helden) {
    final alle = <GearItem>[
      ...stuecke,
      stuecke.firstWhere((i) => i.slot == GearSlot.ring),
    ];
    final waffe = stuecke.firstWhere((i) => i.slot == GearSlot.waffe);
    final ruestung = stuecke.firstWhere((i) => i.slot == GearSlot.ruestung);
    final basis = _statsNach(level < 20 ? 30 : 60, level: level);
    for (final form in <double>[
      1,
      1 + HabitRewards.formPerCheck + HabitRewards.formAllDone,
    ]) {
      final zeile = StringBuffer(
        '  ${'$name${form > 1 ? ' +Form' : ''}'.padRight(34)}',
      );
      for (final etage in etagen) {
        int quote(int itemLevel) {
          var g = const GearBonus();
          for (final i in alle) {
            g = g + i.bonus.scaledAt(itemLevel);
          }
          final stats = PitPower.hero(
            attack: basis.attack,
            maxHp: basis.maxHp,
            defense: basis.defense,
            abilityPower: basis.abilityPower,
            level: level,
            levelFactor: PowerCurve.factorFor(level),
            weaponFactor: waffe.rarity.powerFactor,
            armorFactor: ruestung.rarity.powerFactor,
            formAttack: form,
            formHp: form,
            formDefense: form,
            formMana: form,
            gearAttack: g.attack,
            gearMaxHp: g.maxHp,
            gearDefense: g.defense,
            gearAbilityPower: g.abilityPower,
            gearEnergy: g.maxEnergy,
            gearManaRegen: g.manaRegen,
            cooldownReduction: g.cooldownReduction / 1000,
          );
          return _siegquote(
            etage,
            stats,
            AbilityCatalog.weaponMoveFor(waffe.id),
            drei,
            null,
            laeufe,
            modifiers: <PitModifier>[
              for (final i in stuecke)
                ...?PitGearPowers.byId(i.power)?.modifiers,
            ],
          );
        }

        final mit = ItemLevel.forStage(etage, heroLevel: level);
        zeile.write('  $etage: ${quote(ItemLevel.min)} / ${quote(mit)} %');
      }
      print(zeile);
    }
  }
}

/// Wie viel in einem Lauf fällt (ADR-0083).
void _beute(int laeufe) {
  final stats = _statsNach(30);
  const plaetze = <String>['funkenstoss', 'steinhaut', 'bluetentau'];
  print(
    'Funde je Lauf — Tag 30, Bogen, Funkenstoß, Steinhaut, Blütentau, '
    '$laeufe Läufe je Ebene\n',
  );
  print(
    '  Ebene   gefallen   vom Bot geholt   Siege   '
    'gefallen je Sieg',
  );
  for (final ebene in <int>[1, 5, 10, 15, 20, 30]) {
    var gefallen = 0;
    var geholt = 0;
    var siege = 0;
    var gefallenImSieg = 0;
    for (var seed = 0; seed < laeufe; seed++) {
      final stage = PitStage(ebene);
      final welt = ActionWorld(
        level: LevelBuilder.build(stage: stage, seed: seed),
        heroStats: stats,
        stage: stage,
        abilityIds: plaetze,
        weaponMoveId: 'basic_attack',
        dropsItems: true,
        seed: seed,
      );
      PitBot.play(welt);
      gefallen += welt.itemsDropped;
      geholt += welt.collectedItems.length;
      if (welt.isWon) {
        siege++;
        gefallenImSieg += welt.itemsDropped;
      }
    }
    String zahl(num wert) => wert.toStringAsFixed(1).padLeft(8);
    print(
      '  ${'$ebene'.padLeft(5)}${zahl(gefallen / laeufe)}   '
      '${zahl(geholt / laeufe)}         '
      '${'${(siege * 100 / laeufe).round()} %'.padLeft(5)}   '
      '${zahl(siege == 0 ? 0 : gefallenImSieg / siege)}',
    );
  }
  print('');
}

int _siegquote(
  int stufe,
  ActionStats stats,
  String waffe,
  List<String> faehigkeiten,
  String? ultimate,
  int laeufe, {
  List<PitModifier> modifiers = const <PitModifier>[],
}) {
  var siege = 0;
  for (var seed = 0; seed < laeufe; seed++) {
    final stage = PitStage(stufe);
    final welt = ActionWorld(
      level: LevelBuilder.build(stage: stage, seed: seed),
      heroStats: stats,
      stage: stage,
      abilityIds: faehigkeiten,
      ultimateId: ultimate,
      weaponMoveId: waffe,
      modifiers: modifiers,
      seed: seed,
    );
    PitBot.play(welt);
    if (welt.isWon) siege++;
  }
  return (siege * 100 / laeufe).round();
}

/// **Was jede Kraft der neuen Ausrüstung trägt** (ADR-0077): Tag 30,
/// Bogen, Funkenstoß, Steinhaut und Blütentau — und dazu genau eine
/// Kraft, ohne die Werte ihres Stücks. Darunter die zwei neuen Waffen
/// und das Vampirset mit seiner Sichel.
///
/// Der Bot geht nicht gezielt in den Frost und lässt die Irrlichter
/// nicht vorausfliegen; die Zahlen sind wie überall eine untere Schranke.
void _jeKraft(int laeufe) {
  final stats = _statsNach(30);
  const bogen = 'basic_attack';
  const plaetze = <String>['funkenstoss', 'steinhaut', 'bluetentau'];
  const stufen = <int>[11, 13];

  print(
    'Je Kraft — Tag 30, Bogen, Funkenstoß, Steinhaut, Blütentau, '
    '$laeufe Läufe je Feld\n',
  );
  final kopf = StringBuffer('  ${''.padRight(28)}');
  for (final stufe in stufen) {
    kopf.write('Stufe $stufe'.padLeft(10));
  }
  print(kopf);

  void zeile(String name, String waffe, List<PitModifier> kraefte) {
    final text = StringBuffer('  ${name.padRight(28)}');
    for (final stufe in stufen) {
      final quote = _siegquote(
        stufe,
        stats,
        waffe,
        plaetze,
        null,
        laeufe,
        modifiers: kraefte,
      );
      text.write('$quote %'.padLeft(10));
    }
    print(text);
  }

  zeile('ohne', bogen, const <PitModifier>[]);
  for (final kraft in <PitGearPower>[
    PitGearPowers.frostreif,
    PitGearPowers.irrlichter,
    PitGearPowers.flickwerk,
    PitGearPowers.falkenblick,
    PitGearPowers.hasenlauf,
    PitGearPowers.seelenernte,
    PitGearPowers.echo,
  ]) {
    zeile(kraft.name, bogen, kraft.modifiers);
  }

  print('\n  Die zwei neuen Waffen, ohne Kraft');
  zeile('Speerstich', 'spear_thrust', const <PitModifier>[]);
  zeile('Sichelhieb', 'sickle_reap', const <PitModifier>[]);

  // Nach Platz, nicht nach Preis: Das erste Teil ist die Sichel.
  final vampir = <GearItem>[...GearCatalog.piecesOf(GearSets.vampir.id)]
    ..sort((a, b) => a.slot.index.compareTo(b.slot.index));
  List<PitModifier> teile(int n) => <PitModifier>[
    for (final item in vampir.take(n))
      ...?PitGearPowers.byId(item.power)?.modifiers,
    for (final id in GearSets.vampir.perkFor(n)?.powers ?? <String>[])
      ...?PitGearPowers.byId(id)?.modifiers,
  ];
  print('\n  Das Vampirset, mit der Sichel');
  zeile('ein Teil (die Sichel)', 'sickle_reap', teile(1));
  zeile('zwei Teile', 'sickle_reap', teile(2));
  zeile('vier Teile: Blutpakt', 'sickle_reap', teile(4));

  // Das Drachenset (10.12.2026): nur die Kräfte des Sets, ohne Werte.
  print('\n  Das Drachenset, mit dem Bogen');
  zeile('zwei Teile: Drachenglut', bogen, PitGearPowers.drachenglut.modifiers);
  zeile('vier Teile: Drachenatem', bogen, PitGearPowers.drachenatem.modifiers);
  print('');
}

/// Dieselbe Rechnung mit **einer festen Rolle** der Besetzung (ADR-0062):
/// Die übrigen Rollen und der Wächter bleiben, wie der Startwert sie
/// würfelt. Eine Art, die deutlich unter ihren Nachbarn liegt, ist die,
/// wegen der man einen Lauf neu würfeln will.
void _jeBesetzung(Map<String, _Spalte> spalten, int laeufe) {
  final rollen = <String, List<(String, PitCast Function(PitCast))>>{
    'Nahkampf neben dem Fussvolk': <(String, PitCast Function(PitCast))>[
      for (final kind in PitCast.secondMelees)
        (
          kind?.name ?? 'niemand',
          (c) => PitCast(
            secondMelee: kind,
            ranged: c.ranged,
            swarm: c.swarm,
            special: c.special,
          ),
        ),
    ],
    'Wer schiesst': <(String, PitCast Function(PitCast))>[
      for (final kind in PitCast.rangeds)
        (
          kind.name,
          (c) => PitCast(
            secondMelee: c.secondMelee,
            ranged: kind,
            swarm: c.swarm,
            special: c.special,
          ),
        ),
    ],
    'Das Rudel': <(String, PitCast Function(PitCast))>[
      for (final kind in PitCast.swarms)
        (
          kind.name,
          (c) => PitCast(
            secondMelee: c.secondMelee,
            ranged: c.ranged,
            swarm: kind,
            special: c.special,
          ),
        ),
    ],
    'Der Sondergegner': <(String, PitCast Function(PitCast))>[
      for (final kind in <EnemyKind?>[null, ...PitCast.specials])
        (
          kind?.name ?? 'niemand',
          (c) => PitCast(
            secondMelee: c.secondMelee,
            ranged: c.ranged,
            swarm: c.swarm,
            special: kind,
          ),
        ),
    ],
  };
  // Je eine Spalte dort, wo sie etwas sagt: der frische Charakter oben,
  // der ausgerüstete unten.
  const felder = <(String, int)>[
    ('Tag 0', 1),
    ('Tag 0', 2),
    ('Tag 30+F', 11),
    ('T60+G+F', 30),
  ];

  print('Je Besetzung — eine Rolle fest, der Rest gewürfelt\n');
  print(
    '  ${''.padRight(30)}'
    '${felder.map((f) => '${f.$1} St.${f.$2}'.padLeft(16)).join()}',
  );
  for (final rolle in rollen.entries) {
    print('  ${rolle.key}');
    for (final (name, umbesetzen) in rolle.value) {
      final zeile = StringBuffer('    ${name.padRight(28)}');
      for (final (spalte, stufe) in felder) {
        final quote = _quote(
          stufe,
          spalten[spalte]!,
          laeufe,
          umbesetzen: umbesetzen,
        );
        zeile.write('$quote %'.padLeft(16));
      }
      print(zeile);
    }
  }
  print('');
}

/// Dieselbe Rechnung, aber mit **festem** Wächter (ADR-0062): Gewürfelt
/// wird er im Spiel, hier steht jeder einzeln da. Ein Wächter, der auf
/// einer Stufe deutlich unter den anderen liegt, ist dort der Lauf, den
/// man neu würfeln will — und das ist der Befund, den diese Tabelle
/// sichtbar machen soll.
///
/// Die Stufen sind die, an denen sich etwas ändert: 1 (nur der erste
/// Angriff), 4 (der zweite), 8 (der dritte, in Wut), dazu Mitte und Ende.
void _jeWaechter(Map<String, _Spalte> spalten, int laeufe) {
  const stufen = <int>[1, 4, 8, 15, 22, 30];
  const gezeigt = <String>['Tag 0', 'Tag 30+F', 'T60+G+F'];

  print('\nJe Wächter — derselbe Startwert, derselbe Bau, anderer Wächter\n');
  for (final name in gezeigt) {
    final spalte = spalten[name];
    if (spalte == null) continue;
    print('  $name');
    print(
      '  ${'Stufe'.padRight(7)}'
      '${BossKind.values.map((b) => b.name.padLeft(12)).join()}',
    );
    for (final stufe in stufen) {
      final zeile = StringBuffer('  ${stufe.toString().padRight(7)}');
      for (final boss in BossKind.values) {
        zeile.write(
          '${_quote(stufe, spalte, laeufe, boss: boss)} %'.padLeft(12),
        );
      }
      print(zeile);
    }
    print('');
  }
}

class _Spalte {
  const _Spalte(
    this.stats,
    this.weapon, [
    this.abilities = const <String>[],
    this.modifiers = const <PitModifier>[],
  ]);

  final ActionStats stats;
  final String weapon;
  final List<String> abilities;

  /// Die legendären Kräfte der getragenen Stücke.
  final List<PitModifier> modifiers;
}

int _quote(
  int stufe,
  _Spalte spalte,
  int laeufe, {
  BossKind? boss,
  PitCast Function(PitCast)? umbesetzen,
}) {
  var siege = 0;
  for (var seed = 0; seed < laeufe; seed++) {
    final stage = PitStage(stufe);
    final welt = ActionWorld(
      level: LevelBuilder.build(
        stage: stage,
        seed: seed,
        boss: boss,
        cast: umbesetzen?.call(PitCast.forSeed(seed)),
      ),
      heroStats: spalte.stats,
      stage: stage,
      abilityIds: spalte.abilities,
      weaponMoveId: spalte.weapon,
      modifiers: spalte.modifiers,
      seed: seed,
    );
    PitBot.play(welt);
    if (welt.isWon) siege++;
  }
  return (siege * 100 / laeufe).round();
}

/// Was der Weg der Grundlagen an Erfahrung bringt, jede Seite fehlerfrei
/// (ADR-0070): neun Knoten. Seit ADR-0078 nicht mehr vom Start weg
/// bezahlbar, sondern mit den ersten Aufstiegen — wer Gewohnheiten
/// abhakt, hat sie nach ein paar Tagen gelesen.
final int _grundlagenXp =
    theoryBasicsPath.length *
    (TheoryRewards.xpForPass + TheoryRewards.xpPerfectBonus);

/// Derselbe Aufbau wie in `tool/balance_sim.dart`: die ersten fünf
/// Vorlagen, jeden Tag abgehakt.
///
/// **Seit ADR-0042 mit Level und Seltenheit**, zusammengesetzt über
/// `PitPower.hero` wie in der App. Das Level zählt nur Gewohnheiten und
/// den Weg der Grundlagen — der übrige Baum, Reihe und Errungenschaften
/// brächten mehr. Die Quoten bleiben damit eine **untere** Schranke.
///
/// **An Tag 0 ist nichts gelesen** (ADR-0070). Bis dahin stand hier das
/// Handbuch mit 275 Erfahrung für jeden Tag, also Level 3 schon im
/// ersten Lauf. Seit ADR-0068 geht es aber nach dem ersten Häkchen
/// hinab, vor jeder Seite — „Tag 0" ist jetzt wirklich Level 1.
ActionStats _statsNach(
  int tage, {
  GearBonus bonus = const GearBonus(),
  bool mitSeltenheit = false,
  int? level,
  int? angriff,
  int? faehigkeitsstaerke,
}) {
  final gewaehlt = HabitCatalog.all
      .take(HabitRewards.maxActiveHabits)
      .map((t) => t.id)
      .toList();

  var tracker = const HabitTracker.empty();
  for (final id in gewaehlt) {
    tracker = tracker.activate(id);
  }

  var tag = const Day(2026, 1, 1);
  for (var i = 0; i < tage; i++) {
    for (final id in gewaehlt) {
      tracker = tracker.check(id, tag).tracker;
    }
    tag = tag.next;
  }

  final gelesen = tage == 0 ? 0 : _grundlagenXp;
  final stufe = level ?? LevelCurve.levelFor(tracker.totalXp + gelesen).level;
  final waffe = _bestesIn(GearSlot.waffe).rarity.powerFactor;
  final ruestung = _bestesIn(GearSlot.ruestung).rarity.powerFactor;

  final s = tracker.stats;
  return PitPower.hero(
    attack: (angriff ?? s.attack) + bonus.attack,
    maxHp: s.maxHp + bonus.maxHp,
    defense: s.defense + bonus.defense,
    // Seit der Skalierung: Geist ist Fähigkeitsstärke, Mana kommt aus dem
    // Level und der Ausrüstung.
    level: stufe,
    abilityPower: (faehigkeitsstaerke ?? s.abilityPower) + bonus.abilityPower,
    gearEnergy: bonus.maxEnergy * ActionBalance.powerScale,
    gearManaRegen: bonus.manaRegen * ActionBalance.powerScale,
    cooldownReduction: bonus.cooldownReduction / 100,
    levelFactor: PowerCurve.factorFor(stufe),
    weaponFactor: mitSeltenheit ? waffe : 1,
    armorFactor: mitSeltenheit ? ruestung : 1,
  );
}

/// Das beste Stück je Platz — dieselbe grobe Rechnung wie in
/// `tool/balance_sim.dart`.
/// Das beste Stück je Platz — dieselbe grobe Rechnung wie in
/// `tool/balance_sim.dart`: die grösste Summe aus den vier Werten.
List<GearItem> _besteStuecke() {
  return <GearItem>[for (final slot in GearSlot.values) _bestesIn(slot)];
}

GearItem _bestesIn(GearSlot slot) {
  final stuecke = GearCatalog.forSlot(slot);
  var bestes = stuecke.first;
  var besteSumme = -1;
  for (final item in stuecke) {
    final wert =
        item.bonus.attack * 8 +
        item.bonus.abilityPower * 8 +
        item.bonus.maxHp +
        item.bonus.defense * 8 +
        item.bonus.maxEnergy * 8;
    if (wert > besteSumme) {
      besteSumme = wert;
      bestes = item;
    }
  }
  return bestes;
}

GearBonus _bestesGear() {
  var summe = const GearBonus();
  for (final item in _besteStuecke()) {
    summe = summe + item.bonus;
  }
  return summe;
}

/// Die Kräfte der besten Stücke — seit ADR-0077 an jeder Seltenheit.
/// Sets rechnet die Simulation nicht: Die besten Stücke je Platz sind
/// kein Set.
List<PitModifier> _legendaereKraefte() {
  return <PitModifier>[
    for (final item in _besteStuecke())
      ...?PitGearPowers.byId(item.power)?.modifiers,
  ];
}

/// Der Waffenzug der Waffe, die `_besteStuecke` auf den Waffenplatz legt.
String _besteWaffe() {
  return AbilityCatalog.weaponMoveFor(_bestesIn(GearSlot.waffe).id);
}
