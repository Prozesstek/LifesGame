import 'package:flutter/material.dart';
import 'package:gear/gear.dart';

import '../../action/staerker_werden.dart';
import '../../ui/bereich_zeichen.dart';
import '../../ui/druck.dart';
import '../../ui/gold_icon.dart';
import '../../ui/palette.dart';
import '../../ui/pixel_art.dart';
import '../../ui/schrift.dart';
import '../../ui/sprung.dart';
import 'lauf_balken.dart';
import 'lauf_blatt.dart';
import 'lauf_knoepfe.dart';
import 'schwerter_zeichen.dart';
import 'siegerblatt_funde.dart';

/// Womit sich das Blatt am Ende eines Laufs schliesst.
sealed class LaufWahl {
  const LaufWahl();
}

/// Gleich zur Startseite.
class LaufZumStart extends LaufWahl {
  const LaufZumStart();
}

/// Zurück zum Eingang.
class LaufZurueck extends LaufWahl {
  const LaufZurueck();
}

/// Noch ein Lauf: nach einer Niederlage dieselbe Etage, nach einem Sieg
/// die nächste.
class LaufWeiter extends LaufWahl {
  const LaufWeiter();
}

/// Ein Tipp der Niederlage führt in seinen Bereich.
class LaufInBereich extends LaufWahl {
  const LaufInBereich(this.weg);

  final StaerkerWeg weg;
}

/// Das Blatt am Ende eines Laufs in der Grube (Frederik, 30.09.) —
/// **Sieg und Niederlage im selben Aufbau.**
///
/// Davor steht der Moment über dem Dungeon (`zeigeLaufEnde`, 23.12.2026).
/// Von oben nach unten, und in dieser Reihenfolge erscheint es auch:
/// „Sieg“ in Gold oder „Niederlage“ in Rot, darunter ruhig
/// die Etage und die Zeit, dann Erfahrung und Gold, die hochzählen, und der
/// Balken bis zum nächsten Level; zuletzt das Haus zur Startseite und
/// ein großer Knopf: „Etage 13“, „Nochmal“ oder „Weiter“.
///
/// **Darunter die Funde** (ADR-0083), nach AktivesBretts Skizze zu #136:
/// Sie drehen sich nacheinander um, tragen den Pfeil gegen das Getragene,
/// öffnen beim Antippen ihr Blatt und lassen sich mit Häkchen verkaufen
/// ([SiegerblattFunde]).
///
/// **Nach einer Niederlage keine Beute und keine Funde, dafür drei Wege**
/// (ADR-0084): Was gefallen ist, hat die Grube schon wieder genommen. An
/// ihre Stelle treten der Balken, wie viel der Boss noch hatte
/// ([LaufWeite]), und drei Tipps aus dem eigenen Stand
/// ([StaerkerWerden]); „Nochmal“ steht gleich darunter. Womit das Blatt
/// sich schliesst, sagt [LaufWahl]. Ein zweiter Sieg bringt nichts (ADR-0032); dann
/// fehlen die Zeilen, und der Tipp auf die Überschrift sagt warum.
class LaufErgebnis extends StatefulWidget {
  const LaufErgebnis({
    required this.won,
    required this.stage,
    required this.seconds,
    this.earnedXp = 0,
    this.earnedGold = 0,
    this.newBest = false,
    this.timedOut = false,
    this.tipps = const <StaerkerTipp>[],
    this.beute = const <GearCopy>[],
    this.xpVorher,
    this.weite,
    this.naechsteEtage = false,
    this.zeigtBuch = false,
    super.key,
  });

  final bool won;
  final int stage;
  final int seconds;
  final int earnedXp;
  final int earnedGold;

  /// Ob die Zeit eine neue Bestzeit ist — dann steht ein Stern daneben.
  final bool newBest;

  /// Ob die Zeit abgelaufen ist (ADR-0046) — dann trägt die Uhr einen
  /// Strich.
  final bool timedOut;

  /// Was in diesem Lauf eingesammelt wurde, in der Reihenfolge des Fundes.
  final List<GearCopy> beute;

  /// Die Erfahrung vor dem Lauf — für den Balken bis zum nächsten Level.
  /// Null zeigt keinen.
  final int? xpVorher;

  /// Wie weit eine Niederlage kam, oder null.
  final LaufWeite? weite;

  /// Ob es nach dem Sieg gleich weiter hinab gehen kann. Nicht im
  /// Tutorial — dort führt der Mentor woandershin.
  final bool naechsteEtage;

  /// Ob nach einer Niederlage das Buch dasteht (ADR-0069). Führt schon ein
  /// Tipp in die Theorie, fehlt es: Zwei Knöpfe an dieselbe Stelle.
  final bool zeigtBuch;

  /// Woran Tests die Funde finden.
  static const Key fundeKey = ValueKey<String>('lauf-funde');

  /// Was nach einer Niederlage stärker macht. Nach einem Sieg leer.
  final List<StaerkerTipp> tipps;

  /// Woran Tests „Nochmal“ oder die nächste Etage finden.
  static const Key nochmalKey = ValueKey<String>('lauf-nochmal');

  /// Woran Tests das Buch finden.
  static const Key buchKey = ValueKey<String>('lauf-buch');

  /// Woran Tests „Weiter“ zum Eingang finden — nur, wenn es keinen
  /// nächsten Lauf anzubieten gibt.
  static const Key weiterKey = ValueKey<String>('lauf-weiter');

  /// Woran Tests einen Tipp finden.
  static Key tippKey(StaerkerWeg weg) => ValueKey<String>('tipp-${weg.name}');

  @override
  State<LaufErgebnis> createState() => _LaufErgebnisState();
}

class _LaufErgebnisState extends State<LaufErgebnis>
    with SingleTickerProviderStateMixin {
  /// Der ganze Ablauf, einmal, dann steht alles still — `pumpAndSettle`
  /// in Tests kommt damit zur Ruhe.
  late final AnimationController _ablauf = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  )..forward();

  bool get _hatBeute => widget.earnedXp > 0 || widget.earnedGold > 0;

  bool get _hatTipps => !widget.won && widget.tipps.isNotEmpty;

  String get _fussnote {
    if (!widget.won) {
      return 'Ohne den Boss bleibt nichts: Was gefallen ist, ist wieder '
          'weg. Werte wachsen über Häkchen und Lektionen, nicht über Siege.';
    }
    return _hatBeute
        ? 'Einmal je Etage — wer sie noch einmal räumt, bekommt nichts '
              'mehr. Der größere Teil deiner Werte kommt aus Gewohnheiten '
              'und Theorie.'
        : 'Diese Etage hattest du schon. Erfahrung und Gold gibt es nur '
              'beim ersten Mal.';
  }

  @override
  void dispose() {
    _ablauf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LaufBlatt(
      won: widget.won,
      fussnote: _fussnote,
      inhalt: <Widget>[
        _Fakten(
          stage: widget.stage,
          seconds: widget.seconds,
          newBest: widget.newBest,
          timedOut: widget.timedOut,
        ),
        if (_hatBeute) ...<Widget>[
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _BeuteZahl(
                  ablauf: _ablauf,
                  beginn: 0.12,
                  icon: const Icon(
                    Icons.auto_awesome,
                    size: 26,
                    color: Palette.erfahrung,
                  ),
                  wert: widget.earnedXp,
                  farbe: Palette.erfahrung,
                  semanticLabel: '${widget.earnedXp} Erfahrung',
                ),
                const SizedBox(width: 26),
                _BeuteZahl(
                  ablauf: _ablauf,
                  beginn: 0.24,
                  icon: const GoldIcon(size: 28),
                  wert: widget.earnedGold,
                  farbe: Palette.gold,
                  semanticLabel: '${widget.earnedGold} Gold',
                ),
              ],
            ),
          ),
          if (widget.xpVorher case final vorher?) ...<Widget>[
            const SizedBox(height: 12),
            LevelFortschritt(
              vorher: vorher,
              dazu: widget.earnedXp,
              ablauf: _ablauf,
            ),
          ],
        ],
        if (widget.weite case final weite? when !widget.won) ...<Widget>[
          const SizedBox(height: 14),
          LaufWeiteBalken(weite: weite, ablauf: _ablauf),
        ],
        if (widget.beute.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          SiegerblattFunde(
            key: LaufErgebnis.fundeKey,
            funde: widget.beute,
            // Erst wenn Erfahrung und Gold da sind — ohne sie gleich.
            vorlauf: Duration(milliseconds: _hatBeute ? 1200 : 300),
          ),
        ],
        if (_hatTipps) ...<Widget>[
          const SizedBox(height: 18),
          for (final (i, tipp) in widget.tipps.indexed) ...<Widget>[
            if (i > 0) const SizedBox(height: 8),
            _TippKnopf(ablauf: _ablauf, beginn: 0.35 + 0.12 * i, tipp: tipp),
          ],
        ],
      ],
      knoepfe: _Knoepfe(
        ablauf: _ablauf,
        // Wer verloren hat, will meist sofort wieder hinein.
        beginn: !widget.won || !(_hatBeute || widget.beute.isNotEmpty)
            ? 0.2
            : 0.6,
        haupt: widget.won
            ? (widget.naechsteEtage ? 'Etage ${widget.stage + 1}' : null)
            : 'Nochmal',
        buch:
            !widget.won &&
            widget.zeigtBuch &&
            !widget.tipps.any((t) => t.weg == StaerkerWeg.baum),
      ),
    );
  }
}

/// Ebene und Zeit, ruhig: gedämpfte Farbe, die Zeit nur mit Zeichen.
class _Fakten extends StatelessWidget {
  const _Fakten({
    required this.stage,
    required this.seconds,
    required this.newBest,
    required this.timedOut,
  });

  final int stage;
  final int seconds;
  final bool newBest;
  final bool timedOut;

  static const TextStyle _ruhig = TextStyle(
    fontSize: 15,
    color: Palette.textDim,
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          'Etage $stage, $seconds Sekunden'
          '${timedOut ? ', Zeit abgelaufen' : ''}'
          '${newBest ? ', neue Bestzeit' : ''}',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text('Etage: $stage', style: _ruhig),
          const SizedBox(width: 18),
          Icon(
            timedOut ? Icons.timer_off_outlined : Icons.timer_outlined,
            size: 17,
            color: Palette.textDim,
          ),
          const SizedBox(width: 4),
          Text('$seconds s', style: _ruhig),
          if (newBest) ...<Widget>[
            const SizedBox(width: 4),
            const Icon(Icons.star_rounded, size: 17, color: Palette.gold),
          ],
        ],
      ),
    );
  }
}

/// Erfahrung oder Gold: springt herein und zählt dann hoch.
class _BeuteZahl extends StatelessWidget {
  const _BeuteZahl({
    required this.ablauf,
    required this.beginn,
    required this.icon,
    required this.wert,
    required this.farbe,
    required this.semanticLabel,
  });

  final Animation<double> ablauf;

  /// Wann im [ablauf] die Zahl hereinkommt, als Anteil von 0 bis 1.
  final double beginn;
  final Widget icon;
  final int wert;
  final Color farbe;
  final String semanticLabel;

  TextStyle get _stil => TextStyle(
    fontSize: 32,
    height: 1.1,
    fontWeight: FontWeight.bold,
    color: farbe,
    fontFeatures: Schrift.tabelle,
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: ablauf,
        builder: (context, _) {
          final herein = Sprung.abschnitt(ablauf.value, beginn, beginn + 0.2);
          final zaehlt = Curves.easeOut.transform(
            Sprung.abschnitt(ablauf.value, beginn + 0.08, beginn + 0.42),
          );
          return Opacity(
            opacity: (herein * 3).clamp(0.0, 1.0),
            child: Transform.scale(
              scale: Sprung.feder(herein),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  icon,
                  const SizedBox(width: 8),
                  // Die Breite der Endzahl steht von Anfang an, sonst
                  // schöbe das Zählen die Zahl daneben hin und her.
                  Stack(
                    children: <Widget>[
                      Opacity(
                        opacity: 0,
                        child: ExcludeSemantics(
                          child: Text('+$wert', style: _stil),
                        ),
                      ),
                      Text('+${(wert * zaehlt).round()}', style: _stil),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Ein Tipp nach einer Niederlage: das Zeichen des Bereichs, ein Satz,
/// ein Pfeil. Gleitet herein wie eine Zeile Beute; ein Tipp schliesst das
/// Blatt und sagt, wohin.
class _TippKnopf extends StatelessWidget {
  const _TippKnopf({
    required this.ablauf,
    required this.beginn,
    required this.tipp,
  });

  final Animation<double> ablauf;
  final double beginn;
  final StaerkerTipp tipp;

  Widget get _zeichen {
    const groesse = 26.0;
    Widget bild(String pfad, IconData ersatz) => PixelArt(
      assetPath: pfad,
      side: groesse,
      fallback: Icon(ersatz, size: 22),
    );
    return switch (tipp.weg) {
      StaerkerWeg.faehigkeiten => bild(
        BereichZeichen.faehigkeiten,
        Icons.auto_awesome,
      ),
      StaerkerWeg.ausruestung => bild(
        BereichZeichen.ausruestung,
        Icons.shield_outlined,
      ),
      StaerkerWeg.baum => bild(
        BereichZeichen.theorie,
        Icons.account_tree_outlined,
      ),
      StaerkerWeg.gewohnheiten => bild(
        BereichZeichen.gewohnheiten,
        Icons.check_circle_outline,
      ),
      StaerkerWeg.laden => bild(
        BereichZeichen.laden,
        Icons.storefront_outlined,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final herein = CurvedAnimation(
      parent: ablauf,
      curve: Interval(beginn, beginn + 0.2, curve: Curves.easeOutBack),
    );
    return AnimatedBuilder(
      animation: herein,
      builder: (context, child) {
        final t = herein.value;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - t)),
            child: IgnorePointer(ignoring: t < 0.5, child: child),
          ),
        );
      },
      child: Druck(
        child: Material(
          color: Palette.surfaceRaised,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            key: LaufErgebnis.tippKey(tipp.weg),
            borderRadius: BorderRadius.circular(10),
            onTap: () =>
                Navigator.of(context).pop<LaufWahl>(LaufInBereich(tipp.weg)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(
                children: <Widget>[
                  SizedBox.square(dimension: 26, child: _zeichen),
                  const SizedBox(width: 10),
                  Flexible(
                    fit: FlexFit.tight,
                    child: Text(
                      tipp.satz,
                      style: const TextStyle(fontSize: 14, color: Palette.text),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: Palette.textDim,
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

/// Wie es weitergeht: das Haus und groß [haupt], darunter das Buch. Ohne
/// [haupt] ist „Weiter“ der große Knopf.
class _Knoepfe extends StatelessWidget {
  const _Knoepfe({
    required this.ablauf,
    required this.beginn,
    required this.haupt,
    required this.buch,
  });

  final Animation<double> ablauf;
  final double beginn;
  final String? haupt;
  final bool buch;

  static const TextStyle _gross = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  @override
  Widget build(BuildContext context) {
    final sichtbar = CurvedAnimation(
      parent: ablauf,
      curve: Interval(beginn, beginn + 0.2, curve: Curves.easeOut),
    );
    void schliesse(LaufWahl wahl) => Navigator.of(context).pop(wahl);
    final haupt = this.haupt;

    return FadeTransition(
      opacity: sichtbar,
      child: AnimatedBuilder(
        animation: sichtbar,
        // Unsichtbar lässt sich nichts drücken.
        builder: (context, child) =>
            IgnorePointer(ignoring: sichtbar.value < 0.5, child: child),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LaufKnopfZeile(
              onStart: () => schliesse(const LaufZumStart()),
              haupt: haupt == null
                  ? FilledButton(
                      key: LaufErgebnis.weiterKey,
                      onPressed: () => schliesse(const LaufZurueck()),
                      child: const Text('Weiter', style: _gross),
                    )
                  : FilledButton.icon(
                      key: LaufErgebnis.nochmalKey,
                      onPressed: () => schliesse(const LaufWeiter()),
                      // Die Schwerter von „Hinab“ im Eingang.
                      icon: const SchwerterZeichen(size: 24),
                      label: Text(haupt, style: _gross),
                    ),
            ),
            if (buch) ...<Widget>[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: LaufErgebnis.buchKey,
                onPressed: () =>
                    schliesse(const LaufInBereich(StaerkerWeg.baum)),
                icon: const PixelArt(
                  assetPath: BereichZeichen.theorie,
                  side: 22,
                  fallback: Icon(Icons.menu_book_outlined, size: 20),
                ),
                label: const Text('Stärker werden'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
