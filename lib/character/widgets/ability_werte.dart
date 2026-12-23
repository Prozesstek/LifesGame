import 'package:flutter/material.dart';
import 'package:habits/habits.dart';

import '../../action/pit_text.dart';
import '../../habits/stat_icon.dart';
import '../../ui/palette.dart';

/// Zeichen und Farbe einer Zeile im Blatt — **eine Tabelle** über den
/// Namen, die `pitAbilityStats` vergibt.
///
/// Ein Name ohne Eintrag bekommt den Blitz; `ability_werte_test.dart`
/// meldet ihn.
abstract final class WerteZeichen {
  static const Color _mana = Palette.gebietGeist;
  static const Color _heil = Palette.success;
  static const Color _hart = Palette.enemy;
  static const Color _sonst = Palette.accent;

  static const Map<String, (IconData, Color)> _tabelle =
      <String, (IconData, Color)>{
        // Kosten und Weite
        'Mana': (Icons.water_drop, _mana),
        'Abklingzeit': (Icons.timer_outlined, _sonst),
        'Reichweite': (Icons.straighten, _sonst),
        'Wurfweite': (Icons.straighten, _sonst),
        'Umkreis': (Icons.adjust, _sonst),
        'Tempo': (Icons.speed, _sonst),
        'Skaliert mit': (Icons.trending_up, _sonst),
        'Lädt sich': (Icons.battery_charging_full, Palette.gold),
        // Schaden
        'Schaden': (Icons.flash_on, _hart),
        'Dauerschaden': (Icons.whatshot, _hart),
        'Brand': (Icons.whatshot, _hart),
        'Spur': (Icons.whatshot, _hart),
        'Kälte': (Icons.ac_unit, _mana),
        'Rammt': (Icons.flash_on, _hart),
        'Falle': (Icons.flash_on, _hart),
        'Hin und zurück': (Icons.sync_alt, _hart),
        'Erster Treffer': (Icons.gps_fixed, _hart),
        'Treffer je Schlag': (Icons.gps_fixed, _hart),
        'Trifft': (Icons.groups, _hart),
        'Springt': (Icons.call_split, _hart),
        'Kritisch': (Icons.star, _hart),
        'Drachenatem': (Icons.whatshot, _hart),
        // Heilung und Schutz
        'Heilung': (Icons.favorite, _heil),
        'Lebensraub': (Icons.bloodtype, _hart),
        'Blutpakt': (Icons.bloodtype, _hart),
        'Schutz': (Icons.shield, _heil),
        'Schild': (Icons.shield, _heil),
        'Rückwurf': (Icons.reply, _heil),
        'Parade': (Icons.back_hand, _heil),
        'Unverwundbar': (Icons.shield, _heil),
        'Zweiter Atem': (Icons.favorite, _heil),
        // Mana
        'Mana zurück': (Icons.water_drop, _mana),
        'Mana je Treffer': (Icons.water_drop, _mana),
        'Ruhepuls': (Icons.water_drop, _mana),
        // Was es mit den Gegnern macht
        'Stillstand': (Icons.pause_circle, _mana),
        'Gefroren': (Icons.ac_unit, _mana),
        'Frostreif': (Icons.ac_unit, _mana),
        'Verlangsamung': (Icons.hourglass_bottom, _mana),
        'Haken': (Icons.phishing, _sonst),
        'Strudel': (Icons.cyclone, _sonst),
        // Was es mit einem selbst macht
        'Sturm': (Icons.double_arrow, _sonst),
        'Sprung': (Icons.double_arrow, _sonst),
        'Stärkung': (Icons.arrow_upward, _heil),
        'Steigerung': (Icons.arrow_upward, _heil),
        'Kampfrausch': (Icons.arrow_upward, _heil),
        'Bestform': (Icons.arrow_upward, _heil),
        'Grundangriff': (Icons.arrow_upward, _heil),
        'Unsichtbar': (Icons.visibility_off, _sonst),
        'Zurück': (Icons.history, _sonst),
        'Je Kill': (Icons.dangerous, _hart),
        'Echo': (Icons.repeat, _sonst),
        // Was es in die Welt setzt
        'Liegt': (Icons.timer_outlined, _sonst),
        'Fels': (Icons.landscape, _sonst),
        'Begleiter': (Icons.pets, _sonst),
        'Abbild': (Icons.people, _sonst),
        'Frisst': (Icons.restaurant, _hart),
        'Irrlichter': (Icons.auto_awesome, _mana),
      };

  static (IconData, Color) von(String label) {
    if (label.startsWith('Wurf ')) return (Icons.casino, _sonst);
    return _tabelle[label] ?? (Icons.bolt, _sonst);
  }

  static bool kennt(String label) =>
      label.startsWith('Wurf ') || _tabelle.containsKey(label);
}

/// **Alle Werte einer Fähigkeit** (Frederik, 23.12.2026): der Schaden als
/// große Zahl, Kosten und Weite als Kacheln, jede Wirkung mit ihrem
/// Zeichen. Rechnet nichts, die Zahlen kommen aus `pitAbilityStats`.
class AbilityWerte extends StatelessWidget {
  const AbilityWerte({required this.stats, required this.fs, super.key});

  final List<PitStat> stats;

  /// Der Anteil der Fähigkeitsstärke am Schaden, 0 bis 1.
  final double fs;

  static const Set<String> _kacheln = <String>{
    'Mana',
    'Abklingzeit',
    'Reichweite',
    'Wurfweite',
    'Umkreis',
  };

  @override
  Widget build(BuildContext context) {
    final kacheln = <PitStat>[];
    final zeilen = <PitStat>[];
    PitStat? schaden;
    for (final s in stats) {
      // Die Art steht oben beim Namen.
      if (s.label == 'Art') continue;
      if (_kacheln.contains(s.label)) {
        kacheln.add(s);
      } else if (s.label == 'Schaden' && schaden == null) {
        schaden = s;
      } else {
        zeilen.add(s);
      }
    }
    // Neben der großen Zahl steht schon, womit sie skaliert.
    if (schaden != null) zeilen.removeWhere((s) => s.label == 'Skaliert mit');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (schaden case final s?) ...<Widget>[
          _GrosserSchaden(wert: s.value, fs: fs),
          const SizedBox(height: 8),
        ],
        if (kacheln.isNotEmpty)
          Row(
            children: <Widget>[
              for (final (i, s) in kacheln.indexed) ...<Widget>[
                if (i > 0) const SizedBox(width: 6),
                Expanded(child: _Kachel(stat: s)),
              ],
            ],
          ),
        if (zeilen.isNotEmpty) const SizedBox(height: 8),
        for (final s in zeilen) _Zeile(stat: s),
      ],
    );
  }
}

const BorderRadius _ecken = BorderRadius.all(Radius.circular(8));

/// Der Schaden, so groß wie er wichtig ist. Rechts, womit er wächst.
class _GrosserSchaden extends StatelessWidget {
  const _GrosserSchaden({required this.wert, required this.fs});

  final String wert;
  final double fs;

  @override
  Widget build(BuildContext context) {
    final (icon, farbe) = WerteZeichen.von('Schaden');
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _ecken,
        border: Border.all(color: farbe.withValues(alpha: 0.55)),
        gradient: LinearGradient(
          colors: <Color>[
            farbe.withValues(alpha: 0.24),
            farbe.withValues(alpha: 0.05),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 30, color: farbe),
            const SizedBox(width: 6),
            Text(
              wert,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 32,
                height: 1.1,
                fontWeight: FontWeight.bold,
                color: farbe,
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Schaden',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, color: Palette.textDim),
              ),
            ),
            Tooltip(
              message: 'Skaliert mit ${skaliertMit(fs)}',
              triggerMode: TooltipTriggerMode.tap,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (fs < 1) const StatIcon(HabitStat.staerke, size: 22),
                  if (fs > 0 && fs < 1) const SizedBox(width: 4),
                  if (fs > 0) const StatIcon(HabitStat.klarheit, size: 22),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kosten oder Weite: Zeichen, Zahl, klein der Name.
class _Kachel extends StatelessWidget {
  const _Kachel({required this.stat});

  final PitStat stat;

  @override
  Widget build(BuildContext context) {
    final (icon, farbe) = WerteZeichen.von(stat.label);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _ecken,
        color: Palette.surfaceRaised,
        border: Border.all(color: Palette.surfaceSunken),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
        child: Column(
          children: <Widget>[
            Icon(icon, size: 22, color: farbe),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                stat.value,
                style: const TextStyle(
                  fontSize: 17,
                  height: 1.15,
                  fontWeight: FontWeight.bold,
                  color: Palette.text,
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                stat.label,
                style: const TextStyle(fontSize: 11, color: Palette.textDim),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Eine Wirkung: Zeichen, Name, rechts der Wert.
class _Zeile extends StatelessWidget {
  const _Zeile({required this.stat});

  final PitStat stat;

  static const double _nameHoechstens = 120;

  @override
  Widget build(BuildContext context) {
    final (icon, farbe) = WerteZeichen.von(stat.label);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: farbe),
          const SizedBox(width: 8),
          // Der Name nimmt, was er braucht, höchstens [_nameHoechstens];
          // der Wert den Rest — so stehen alle Werte rechts bündig.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _nameHoechstens),
            child: Text(
              stat.label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, color: Palette.textDim),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              // „4 s“ und „10 %“ brechen nicht auseinander.
              stat.value.replaceAllMapped(
                RegExp(r'(\d) (s|%)'),
                (m) => '${m[1]}\u00A0${m[2]}',
              ),
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Palette.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
