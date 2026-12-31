import 'package:flutter/material.dart';

import 'druck.dart';
import 'flaeche.dart';
import 'gewohnheits_tafel.dart';
import 'halten_und_ziehen.dart';
import 'holz.dart';
import 'palette.dart';
import 'runen_rahmen.dart';

/// **Die Tafel für Aufträge**: eine vertiefte Fläche, darauf Platten —
/// die Dailies am Lagerfeuer nebeneinander (Steckbriefe) und „Heute“ auf
/// der Startseite untereinander (Zettel).
///
/// Bis zum 30.12.2026 waren das Bretter mit angehefteten Zetteln; seit
/// ADR-0110 liegt hier derselbe Stein wie überall.
class Anschlagtafel extends StatelessWidget {
  const Anschlagtafel({
    required this.child,
    this.schild,
    this.onSchild,
    this.runen = false,
    super.key,
  });

  /// Ob sie im [RunenRahmen] liegt — „Heute“ auf der Startseite. Sonst
  /// ist sie eine vertiefte Karte.
  final bool runen;

  /// Was auf dem Schild über der Tafel steht. **Ohne
  /// Schild** (null) beginnt die Tafel gleich mit ihrem Inhalt: „Heute“
  /// braucht seit dem 06.11.2026 keins, zu den Gewohnheiten führt der Kreis.
  final Widget? schild;

  /// Wohin ein Tipp aufs Schild führt; ohne ist es nur ein Schild.
  final VoidCallback? onSchild;

  final Widget child;

  static const EdgeInsets _innenRunen = EdgeInsets.fromLTRB(
    RunenRahmen.breite + 5,
    RunenRahmen.breite + 3,
    RunenRahmen.breite + 5,
    RunenRahmen.breite + 10,
  );

  /// Wie weit das Schild über die Oberkante ragt: die Hälfte.
  static const double schildUeberstand = Holz.plankeHoehe / 2;

  @override
  Widget build(BuildContext context) {
    final schild = this.schild;
    final ueberstand = schild == null ? 0.0 : schildUeberstand;
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.only(top: ueberstand),
          child: runen
              ? RunenRahmen(
                  child: Padding(padding: _innenRunen, child: child),
                )
              : DecoratedBox(
                  decoration: Flaeche.karte(farbe: Palette.backgroundRaised),
                  child: Padding(
                    // Oben bleibt die untere Hälfte des Schilds frei.
                    padding: EdgeInsets.fromLTRB(
                      Holz.kartenRand + 6,
                      schild == null ? 18 : schildUeberstand + 16,
                      Holz.kartenRand + 6,
                      20,
                    ),
                    child: child,
                  ),
                ),
        ),
        if (schild != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Druck(
                enabled: onSchild != null,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onSchild,
                  child: _Schild(child: schild),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Das Schild über der Tafel: eine Metallplatte mit Bronzekante.
class _Schild extends StatelessWidget {
  const _Schild({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: Flaeche.knopf(),
      child: SizedBox(
        height: Holz.plankeHoehe,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Center(
            widthFactor: 1,
            child: DefaultTextStyle.merge(
              style: const TextStyle(
                color: Palette.textOnDark,
                fontSize: 15,
                fontWeight: FontWeight.bold,
                shadows: Flaeche.schriftSchatten,
              ),
              child: IconTheme.merge(
                data: const IconThemeData(color: Palette.textOnDark),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Eine Platte auf der [Anschlagtafel].
///
/// Ist sie [abgestempelt], liegt ein Stempel darüber. **Er schlägt nur
/// auf, wenn er gerade dazukommt** — wer die Tafel öffnet, sieht ihn
/// liegen.
class Steckbrief extends StatefulWidget {
  const Steckbrief({
    required this.child,
    this.abgestempelt = false,
    this.innen = const EdgeInsets.fromLTRB(8, 12, 8, 10),
    this.stempelGroesse = 50,
    this.stempelText,
    this.streifen,
    this.mitStempel = true,
    this.laedtEin = false,
    this.gewohnheit = false,
    super.key,
  });

  final Widget child;

  /// Ob die Platte kurz aufleuchtet: Sie ist jetzt dran.
  final bool laedtEin;

  /// Ob sie eine Gewohnheit trägt: dann ist sie die gemalte
  /// [GewohnheitsTafel], sonst schlichter Stein.
  final bool gewohnheit;

  /// Ob ein abgestempeltes Blatt den Stempel trägt. Ohne wird nur das
  /// Papier dunkler — wo oben rechts schon etwas steht (19.11.2026).
  final bool mitStempel;

  /// Ein Streifen am linken Rand: die Farbe des Gebiets
  /// einer Gewohnheit (ADR-0090). Ohne keiner.
  final Color? streifen;

  /// Wie breit er auf schlichtem Stein ist.
  static const double streifenBreite = 4;

  final bool abgestempelt;

  /// Wie weit der Inhalt vom Rand bleibt.
  final EdgeInsets innen;

  /// Ein Zettel ist niedriger als ein Steckbrief, sein Stempel kleiner.
  final double stempelGroesse;

  /// Was der Stempel dem Vorleser sagt. Ohne sagt es das Blatt selbst.
  final String? stempelText;

  /// Woran Tests den Stempel finden.
  static const Key stempelKey = ValueKey<String>('steckbrief-stempel');

  /// Die Luft über einer Platte, damit zwei untereinander nicht kleben.
  static const double luft = 7;

  static const Duration aufschlag = Duration(milliseconds: 280);

  @override
  State<Steckbrief> createState() => _SteckbriefState();
}

class _SteckbriefState extends State<Steckbrief>
    with SingleTickerProviderStateMixin {
  late final AnimationController _stempel;

  @override
  void initState() {
    super.initState();
    _stempel = AnimationController(
      vsync: this,
      duration: Steckbrief.aufschlag,
      value: widget.abgestempelt ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(Steckbrief alt) {
    super.didUpdateWidget(alt);
    if (widget.abgestempelt == alt.abgestempelt) return;
    if (!widget.abgestempelt) {
      _stempel.value = 0;
      return;
    }
    final ruhig = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (ruhig) {
      _stempel.value = 1;
    } else {
      _stempel.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _stempel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final farbe = widget.abgestempelt ? Palette.surfaceRaised : Palette.surface;
    return Padding(
      padding: const EdgeInsets.only(top: Steckbrief.luft),
      child: PlatzLaedtEin(
        aktiv: widget.laedtEin,
        child: _grund(
          farbe,
          Padding(
            padding: widget.innen.copyWith(
              bottom: widget.innen.bottom + _Platte.staerke,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                widget.child,
                // **Über dem Bild, nicht über dem Satz**: Abgeholt bleibt
                // lesbar, was es war.
                if (widget.abgestempelt && widget.mitStempel)
                  Positioned(
                    top: -_Stempel.ueberstand,
                    right: -_Stempel.ueberstand,
                    child: IgnorePointer(child: _aufschlagend()),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _grund(Color farbe, Widget child) => widget.gewohnheit
      ? GewohnheitsTafel(
          licht: widget.streifen,
          blass: widget.abgestempelt,
          child: child,
        )
      : CustomPaint(
          painter: _Platte(farbe: farbe, streifen: widget.streifen),
          child: child,
        );

  /// Der Stempel fällt groß und durchsichtig herab und sitzt dann.
  Widget _aufschlagend() {
    return AnimatedBuilder(
      animation: _stempel,
      builder: (context, child) {
        final t = Curves.easeIn.transform(_stempel.value);
        return Opacity(
          opacity: (t * 2).clamp(0.0, 1.0),
          child: Transform.scale(scale: 1 + 0.9 * (1 - t), child: child),
        );
      },
      child: _Stempel(
        key: Steckbrief.stempelKey,
        seite: widget.stempelGroesse,
        text: widget.stempelText,
      ),
    );
  }
}

/// Ein grünes Häkchen im Doppelring, schräg aufgedrückt.
class _Stempel extends StatelessWidget {
  const _Stempel({required this.seite, this.text, super.key});

  final double seite;
  final String? text;

  /// Wie weit er oben rechts über den Inhalt hinausragt.
  static const double ueberstand = 6;

  @override
  Widget build(BuildContext context) {
    final tinte = Palette.success.withValues(alpha: 0.85);
    return Transform.rotate(
      angle: -0.3,
      child: Container(
        width: seite,
        height: seite,
        padding: EdgeInsets.all(seite * 0.06),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: tinte, width: seite * 0.06),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: tinte, width: 1.2),
          ),
          child: Icon(
            Icons.check_rounded,
            size: seite * 0.6,
            color: tinte,
            semanticLabel: text,
          ),
        ),
      ),
    );
  }
}

/// Die Platte: Schatten, Stein mit Licht von oben, Haarlinie — und links
/// der Streifen des Gebiets, dessen Farbe ein Stück hineinleuchtet.
class _Platte extends CustomPainter {
  const _Platte({required this.farbe, this.streifen});

  final Color farbe;
  final Color? streifen;

  /// So weit liegt der Schatten unter der Platte hervor.
  static const double staerke = 3;

  /// Wie weit die Farbe des Streifens in die Platte leuchtet.
  static const double _schein = 40;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height - staerke);
    final form = Flaeche.form();
    final umriss = form.getOuterPath(rect);
    canvas
      ..drawPath(
        umriss.shift(const Offset(0, staerke)),
        Paint()..color = Palette.blattSchatten,
      )
      ..drawPath(
        umriss,
        Paint()..shader = Flaeche.verlauf(farbe).createShader(rect),
      );
    if (streifen case final Color s) {
      final schein = Rect.fromLTWH(0, 0, _schein, rect.height);
      canvas
        ..save()
        ..clipPath(umriss)
        ..drawRect(
          schein,
          Paint()
            ..shader = LinearGradient(
              colors: <Color>[s.withValues(alpha: 0.3), s.withValues(alpha: 0)],
            ).createShader(schein),
        )
        ..drawRect(
          Rect.fromLTWH(0, 0, Steckbrief.streifenBreite, rect.height),
          Paint()..color = s,
        )
        ..restore();
    }
    form.paint(canvas, rect);
  }

  @override
  bool shouldRepaint(_Platte alt) =>
      alt.farbe != farbe || alt.streifen != streifen;
}
