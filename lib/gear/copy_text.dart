import 'package:gear/gear.dart';

/// Eine Zeile der Werte eines Exemplars: was es bringt, und — wenn auf
/// dem Platz schon etwas liegt — wie viel mehr oder weniger als das.
/// Welcher Wert eine Zeile ist — für sein Zeichen.
enum GearWert {
  angriff(immer: true),
  staerke(immer: true),
  leben(immer: true),
  abwehr(immer: true),
  mana(),
  regeneration(),
  abklingzeit();

  const GearWert({this.immer = false});

  /// Ob er in der Summe auch bei null dasteht.
  final bool immer;
}

class StatLine {
  const StatLine({
    required this.label,
    this.wert,
    required this.value,
    this.diff,
    this.teiler = 1,
    this.einheit = '',
  });

  /// „Angriffsschaden", „Leben", …
  final String label;

  /// Welcher Wert es ist, oder null.
  final GearWert? wert;

  /// Was dieses Exemplar bringt, im Kampfmassstab.
  final int value;

  /// Der Unterschied zum getragenen Stück. Null, wenn nichts getragen
  /// wird oder es dasselbe Exemplar ist.
  final int? diff;

  /// Durch wie viel [value] für die Anzeige geteilt wird. Abklingzeit und
  /// Manaregeneration stehen im Kampfmassstab mal zehn (`GearBonus`).
  final int teiler;

  /// Was hinter der Zahl steht: „ %“, „/s“.
  final String einheit;

  /// „+11“, „+0,8/s“ — die Zahl allein, für eine Tabelle.
  String get zahlText => '${_signed(value)}$einheit';

  /// „+11 Angriffsschaden", „+0,8/s Manaregeneration".
  String get valueText => '$zahlText $label';

  /// „+2“, „−3“, „±0“ — der Unterschied ohne Klammern, für das Blatt.
  /// Leer ohne Vergleich.
  String get diffZahl {
    final d = diff;
    if (d == null) return '';
    if (d == 0) return '±0';
    return '${_signed(d)}$einheit';
  }

  /// „(+2)", „(−3)", „(±0)" — oder leer ohne Vergleich.
  String get diffText {
    final d = diff;
    if (d == null) return '';
    if (d == 0) return '(±0)';
    return '(${_signed(d)})';
  }

  String _signed(int v) {
    final zahl = _zahl(v.abs());
    return v >= 0 ? '+$zahl' : '−$zahl';
  }

  String _zahl(int v) {
    if (teiler == 1) return '$v';
    final text = (v / teiler).toStringAsFixed(1);
    final ohne = text.endsWith('.0')
        ? text.substring(0, text.length - 2)
        : text;
    return ohne.replaceAll('.', ',');
  }
}

/// Wie ein Exemplar sich beschreibt — **eine Stelle** für Laden,
/// Inventar, Beute und Charakter (ADR-0048).
abstract final class CopyText {
  /// „108 %": wie gut der Wurf ist, gemessen am Katalogwert.
  static String quality(GearCopy copy) => '${(copy.quality * 100).round()} %';

  /// „Qualität 108 %" — so heisst der Wurf seit dem 13.11.2026 überall.
  static String qualitaet(GearCopy copy) => 'Qualität ${quality(copy)}';

  /// Die Werte untereinander, samt Unterschied zu [worn].
  ///
  /// Ein Wert steht da, wenn **eines** der beiden Stücke ihn hat: Bringt
  /// das getragene Abwehr und das neue nicht, steht „+0 Abwehr (−3)" —
  /// sonst sähe man nicht, was man aufgibt.
  ///
  /// **Die Namen sind die des Charakters** (13.11.2026): Angriffsschaden,
  /// Fähigkeitsstärke, Leben, Abwehr. Bis dahin hiess es hier „Angriff“,
  /// „Lebenspunkte“ und „Verteidigung“, und Fähigkeitsstärke,
  /// Manaregeneration und Abklingzeit standen gar nicht da.
  static List<StatLine> lines(GearCopy copy, {GearCopy? worn}) {
    final vergleich = worn == null || worn.uid == copy.uid ? null : worn;
    final a = _werte(copy.bonus);
    final b = vergleich == null ? null : _werte(vergleich.bonus);
    return <StatLine>[
      for (final (i, (wert, label, neu, teiler, einheit)) in a.indexed)
        if (neu != 0 || (b != null && b[i].$3 != 0))
          StatLine(
            wert: wert,
            label: label,
            value: neu,
            diff: b == null ? null : neu - b[i].$3,
            teiler: teiler,
            einheit: einheit,
          ),
    ];
  }

  /// **Was alles Angelegte zusammen bringt** (AktivesBrett, 30.11.2026):
  /// die vier Kampfwerte immer, die übrigen, sobald einer da ist.
  static List<StatLine> summe(GearBonus bonus) => <StatLine>[
    for (final (wert, label, zahl, teiler, einheit) in _werte(bonus))
      if (zahl != 0 || wert.immer)
        StatLine(
          wert: wert,
          label: label,
          value: zahl,
          teiler: teiler,
          einheit: einheit,
        ),
  ];

  /// Die Werte eines Bonus in ihrer Reihenfolge — **eine Tabelle** für
  /// Exemplar und Summe.
  static List<(GearWert, String, int, int, String)> _werte(GearBonus b) =>
      <(GearWert, String, int, int, String)>[
        (GearWert.angriff, 'Angriffsschaden', b.attack, 1, ''),
        (GearWert.staerke, 'Fähigkeitsstärke', b.abilityPower, 1, ''),
        (GearWert.leben, 'Leben', b.maxHp, 1, ''),
        (GearWert.abwehr, 'Abwehr', b.defense, 1, ''),
        (GearWert.mana, 'Mana', b.maxEnergy, 1, ''),
        (GearWert.regeneration, 'Manaregeneration', b.manaRegen, 10, '/s'),
        (
          GearWert.abklingzeit,
          'kürzere Abklingzeit',
          b.cooldownReduction,
          10,
          ' %',
        ),
      ];

  /// Ob der Wurf über dem Durchschnitt liegt — dann darf er auffallen.
  static bool isGoodRoll(GearCopy copy) => copy.quality >= 1.05;
}
