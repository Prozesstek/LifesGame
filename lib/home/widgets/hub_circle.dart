import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../ui/palette.dart';
import '../../ui/bereich_zeichen.dart';
import '../../ui/pixel_art.dart';
import '../../ui/druck.dart';
import '../../ui/halten_und_ziehen.dart';
import '../../mentor/scheinwerfer.dart';

/// Ein Bereich des Spiels als runder Knopf.
///
/// **Er ersetzt seit Issue #35 die Kachelliste.** Fünf Kacheln
/// untereinander waren ein Menü; fünf Kreise um die Figur herum sind ein
/// Ort, an dem die Figur in der Mitte steht. Das ist die Aussage des
/// Produkts, und der Startbildschirm ist die einzige Stelle, an der sie
/// ohne Worte auskommt.
///
/// **Der Kreis trägt Zeichen und Namen.** Ein Zeichen allein sagt nicht,
/// wohin es führt: Ein Neuer sieht Laden und Kampf zum ersten Mal, und
/// kaum ein Zeichen hat eine feste Bedeutung. ADR-0060 nimmt die Namen
/// der Bereiche deshalb ausdrücklich aus. Vom 23. bis 24.10.2026 fehlten
/// sie trotzdem; zurückgeholt, weil Nutzer die App als wenig intuitiv
/// beschrieben.
///
/// **Die Fläche ist seit den ersten Zeichnungen gemalt und nicht
/// gerechnet.** `assets/UI/Kreis_Kugel.webp` liegt unter dem Zeichen, und
/// seit dem 28.10.2026 ist auch das Zeichen gezeichnet ([symbol]). Fehlt
/// eine Datei, bleibt der
/// gezeichnete Kreis von vorher — der Startbildschirm sieht dann
/// schlichter aus und nicht kaputt.
class HubCircle extends StatelessWidget {
  const HubCircle({
    required this.icon,
    required this.label,
    required this.onTap,
    this.lockedReason,
    this.image,
    this.progress,
    this.symbol,
    this.size = diameter,
    this.leuchtet = false,
    this.neu = false,
    super.key,
  });

  /// Ob dieser Kreis als Nächstes dran ist (ADR-0068).
  ///
  /// **Ein Punkt, der bleibt, und drei Pulse dazu.** Der Puls allein wäre
  /// nach zwei Sekunden vorbei, und wer dann erst hinsieht, sähe nichts;
  /// endlos darf er nicht laufen, sonst hängt `pumpAndSettle`. Ein Ring
  /// statt des Punkts sähe aus wie der Fortschritt der Gewohnheiten
  /// daneben.
  final bool leuchtet;

  /// **Hier gibt es etwas Neues** (11.11.2026): derselbe gelbe Punkt wie
  /// beim Mentor, aber ohne den Ring — der heißt „als Nächstes dran“.
  final bool neu;

  /// Der Punkt für Neues, zum Finden in Tests.
  static const Key neuKey = ValueKey<String>('hub-neu');

  /// Wie gross dieser Kreis gezeichnet wird. Standard ist [diameter].
  ///
  /// **Kleiner nur, wenn vier in eine Reihe muessen** (ADR-0057). Vier
  /// Kreise mit ihrem Namen darunter brauchen bei 72 Punkten 352 Punkte
  /// Breite ([labelWidth]); in der Tafel über die ganze Breite bleiben
  /// einem Handy 358. Zeichen und Symbol wachsen und schrumpfen mit,
  /// damit der kleine Kreis aussieht wie der grosse.
  final double size;

  /// Eine **gezeichnete** Figur auf der Knopffläche statt des [icon] —
  /// das Buch auf der Theorie. Fehlt die Datei, steht wieder das [icon] da.
  final String? symbol;

  /// **Wie viel des Kreises jede Figur einnimmt** — ihre sichtbare
  /// Breite oder Höhe, was größer ist, **bei allen gleich** (19.11.2026,
  /// Frederik: „exakt angleichen“). Vorher war das Bild gleich groß und
  /// die Figur darin verschieden (62 bis 66 %). 0,61 ist das Größte,
  /// bei dem die Charakter-Silhouette noch in der Kugel bleibt.
  static const double symbolAnteil = 0.61;

  /// Wie weit eine Figur von der Mitte reichen darf, in halben
  /// Kreisbreiten. Der helle Innenring der Kugel liegt bei
  /// rund 0,85.
  static const double symbolInnen = 0.85;

  /// Wie weit der Schatten unter dem Zeichen liegt, je Kreisbreite.
  static const double _schattenTiefe = 0.04;

  /// Wie groß das Systemzeichen im Verhältnis zum Kreis steht.
  static const double _iconAnteil = 30 / 72;

  /// Kantenlänge des Bildes [pfad] in einem Kreis der Größe [size]: so,
  /// dass die Figur darin [symbolAnteil] des Kreises einnimmt
  /// (`BereichZeichen.anteil`), aber nie über den Rand der Fläche hinaus
  /// (`BereichZeichen.reichweite`).
  static double symbolSideFor(String pfad, double size) {
    final passt = symbolInnen / BereichZeichen.reichweite(pfad);
    final gleich = symbolAnteil / BereichZeichen.anteil(pfad);
    return size * math.min(gleich, passt);
  }

  /// Der Tagesfortschritt als Ring um den Kreis — oder `null` für keinen.
  ///
  /// **Das Häkchen soll auf der Startseite ankommen.** Wer abhakt und
  /// zurückgeht, sieht den Ring um den Gewohnheiten-Kreis wachsen, und ein
  /// voller Tag leuchtet golden. Ohne ihn war der Startbildschirm vor und
  /// nach dem Abhaken derselbe.
  final HubProgress? progress;

  final IconData icon;

  /// Die gezeichnete Fläche, oder `null` für die schlichte.
  ///
  /// **Trägt sie das Zeichen schon selbst** ([HubCircleImage.carriesIcon]),
  /// fällt das [icon] aus. Zwei Figuren übereinander wären eine zu viel.
  final HubCircleImage? image;

  /// Der Name des Bereichs — **nur noch für den Vorleser und die Tests**.
  /// Seit dem 10.11.2026 steht er nicht mehr unter dem Kreis
  /// (AktivesBrett: „mach den Text bei den icons weg und mach die bitte
  /// größer“); das Zeichen trägt allein.
  final String label;

  /// Wird gerufen, wenn der Bereich offen ist.
  final VoidCallback onTap;

  /// Warum der Bereich zu ist, in einem Satz — oder `null`, wenn er offen
  /// ist.
  ///
  /// **Der Satz verschwindet nicht, er wandert.** Auf der alten Kachel
  /// stand er dauerhaft darunter; ADR-0020 nennt ihn ausdrücklich
  /// wichtig, weil eine Sperre ohne Weg jemanden in die Theorie
  /// zurückschickt, wo er nichts mehr zu tun hat. Ein Kreis hat dafür
  /// keinen Platz, also kommt der Satz beim Antippen.
  final String? lockedReason;

  bool get isLocked => lockedReason != null;

  /// Der Punkt am Kreis, der dran ist — damit Tests ihn finden.
  static const Key leuchtKey = ValueKey<String>('hub-leuchtet');

  /// Kantenlänge des Kreises. Vier davon plus Abstand passen bei 390
  /// Pixeln Breite nebeneinander. Bis zum 29.10.2026 waren es 72, dann 56,
  /// damit die Holzleisten ein Fünftel niedriger werden; seit dem
  /// 10.11.2026 wieder 72 — ohne Namen darunter bleibt die Leiste dabei
  /// fast so niedrig, und das Zeichen ist größer zu erkennen. Seit dem
  /// 11.11.2026 78: Der Kreis nimmt den Innenabstand der Leiste ein,
  /// die Leiste selbst bleibt so hoch wie vorher. **Seit dem 19.11.2026
  /// 74, oben wie unten** (Frederik: „wirklich alle gleich groß mit
  /// gleichen Abständen?“) — vorher oben 78, unten 70.
  static const double diameter = 74;

  /// Wie ein Test einen Kreis findet, auch wenn sein Name ein zweites
  /// Mal auf dem Bildschirm steht.
  static Key keyFor(String label) => ValueKey<String>('kreis-$label');

  /// Wie viel Breite ein Kreis in seiner Reihe braucht — samt Ring.
  static double slotWidth(double size) => size + 2 * _ringAbstand;

  /// Wie weit der Fortschrittsring aussen um den Kreis liegt.
  static const double _ringAbstand = 5;

  /// Wie stark eine gesperrte Fläche verblasst.
  ///
  /// Die alte Sperre färbte den Kreis grau. Eine Zeichnung lässt sich
  /// nicht umfärben, ohne sie zu ruinieren — sie wird deshalb blasser,
  /// und das Schloss unten rechts bleibt die eigentliche Aussage.
  static const double _lockedOpacity = 0.45;

  @override
  Widget build(BuildContext context) {
    final bild = image;

    // Zwei Farben, weil es zwei Untergründe gibt: der schlichte Kreis
    // steht auf dunklem Grund, das Zeichen auf der Zeichnung dagegen auf
    // Stein. Ein Wert für beides wäre auf einem der beiden
    // unlesbar.
    final farbe = isLocked ? Palette.muted : Palette.accent;

    return Semantics(
      key: keyFor(label),
      button: true,
      enabled: !isLocked,
      label: label,
      child: Druck(
        child: InkWell(
          onTap: () => isLocked ? _sageWarum(context) : onTap(),
          borderRadius: BorderRadius.circular(size),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    if (leuchtet)
                      Positioned(
                        left: -_ringAbstand,
                        top: -_ringAbstand,
                        right: -_ringAbstand,
                        bottom: -_ringAbstand,
                        child: IgnorePointer(
                          child: PlatzLaedtEin(
                            aktiv: true,
                            rund: true,
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    if (bild == null)
                      _SchlichterKreis(icon: icon, farbe: farbe, size: size)
                    else
                      Opacity(
                        opacity: isLocked ? _lockedOpacity : 1,
                        child: SizedBox(
                          width: size,
                          height: size,
                          child: Stack(
                            alignment: Alignment.center,
                            children: <Widget>[
                              Positioned.fill(child: _Grund(bild.assetPath)),
                              if (!bild.carriesIcon)
                                _symbolOder(
                                  Icon(
                                    icon,
                                    size: size * _iconAnteil,
                                    color: Palette.text,
                                  ),
                                ),
                              const Positioned.fill(child: KugelGlanz()),
                            ],
                          ),
                        ),
                      ),
                    if (progress case final p? when p.total > 0) ...<Widget>[
                      Positioned(
                        left: -_ringAbstand,
                        top: -_ringAbstand,
                        right: -_ringAbstand,
                        bottom: -_ringAbstand,
                        child: IgnorePointer(child: _Ring(progress: p)),
                      ),
                      Positioned(right: -6, bottom: -4, child: _Marke(p)),
                    ],
                    if (leuchtet)
                      Positioned(
                        right: -5,
                        top: -5,
                        // **Der gelbe Punkt** (ADR-0095): Hier geht es hin.
                        child: const ZielPunkt(key: leuchtKey, groesse: 18),
                      )
                    else if (neu && !isLocked)
                      const Positioned(
                        right: -5,
                        top: -5,
                        child: ZielPunkt(key: neuKey, groesse: 18),
                      ),
                    if (isLocked)
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Palette.background,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.lock,
                            size: 13,
                            color: Palette.muted,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Die gezeichnete Figur, oder [ersatz], wenn es keine gibt.
  Widget _symbolOder(Widget ersatz) {
    final pfad = symbol;
    if (pfad == null) return ersatz;
    final seite = symbolSideFor(pfad, size);
    return Stack(
      children: <Widget>[
        // Ein Schatten auf dem Glasboden: Das Zeichen schwebt in der Kugel.
        Transform.translate(
          offset: Offset(0, size * _schattenTiefe),
          child: Image.asset(
            pfad,
            width: seite,
            height: seite,
            color: Palette.nacht.withValues(alpha: 0.7),
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
            errorBuilder: (context, error, stack) => const SizedBox.shrink(),
          ),
        ),
        PixelArt(assetPath: pfad, side: seite, fallback: ersatz),
      ],
    );
  }

  void _sageWarum(BuildContext context) {
    final grund = lockedReason;
    if (grund == null) return;

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(grund), duration: const Duration(seconds: 4)),
      );
  }
}

/// Wie weit ein Bereich heute ist — „3 von 5".
class HubProgress {
  const HubProgress({required this.done, required this.total});

  final int done;
  final int total;

  bool get isComplete => total > 0 && done >= total;

  double get fraction => total <= 0 ? 0 : (done / total).clamp(0.0, 1.0);
}

/// Der Ring selbst: läuft beim Wachsen nach, voll ist er golden.
class _Ring extends StatelessWidget {
  const _Ring({required this.progress});

  final HubProgress progress;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: progress.fraction),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, anteil, _) => CustomPaint(
        painter: _RingPainter(
          anteil: anteil,
          farbe: progress.isComplete
              ? Palette.goldOnDark
              : Palette.accentOnDark,
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.anteil, required this.farbe});

  final double anteil;
  final Color farbe;

  static const double _breite = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_breite / 2);
    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _breite
        ..color = Palette.backgroundRaised,
    );
    if (anteil <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * anteil,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _breite
        ..strokeCap = StrokeCap.round
        ..color = farbe,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.anteil != anteil || old.farbe != farbe;
}

/// „3/5" unten rechts, voll ein Häkchen.
class _Marke extends StatelessWidget {
  const _Marke(this.progress);

  final HubProgress progress;

  @override
  Widget build(BuildContext context) {
    final voll = progress.isComplete;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: voll ? Palette.goldOnDark : Palette.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Palette.accentOnDark),
      ),
      child: voll
          ? const Icon(Icons.check, size: 12, color: Palette.background)
          : Text(
              '${progress.done}/${progress.total}',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Palette.textOnDark,
              ),
            ),
    );
  }
}

/// Eine gezeichnete Knopffläche.
///
/// **Warum ein Typ und nicht zwei Parameter.** Pfad und „trägt das
/// Zeichen schon" gehören zusammen: Wer die Fläche wechselt, ohne die
/// zweite Angabe nachzuziehen, bekommt entweder zwei Figuren übereinander
/// oder einen leeren Kreis. Als ein Wert kann das nicht auseinanderlaufen.
enum HubCircleImage {
  /// Die leere Fläche. Das Zeichen des Bereichs liegt darauf.
  plain('assets/UI/Kreis_Kugel.webp', carriesIcon: false);

  // Bis zum 28.10.2026 gab es die Charakter-Fassung
  // (`assets/UI/CharacterButton.png`) mit eingezeichneter Figur. Seitdem
  // trägt auch der Charakter ein Zeichen, den Helm (`HomeScreen`).

  const HubCircleImage(this.assetPath, {required this.carriesIcon});

  final String assetPath;

  /// Ob die Zeichnung ihr Zeichen selbst mitbringt.
  final bool carriesIcon;
}

/// Der ungezeichnete Kreis — Rand, Fläche, Zeichen.
///
/// **Er ist beides**: die Darstellung ohne Bild und der Rückfall, wenn
/// eine Bilddatei fehlt. Zweimal derselbe Kreis an zwei Stellen wäre
/// genau die Sorte Verdopplung, die irgendwann nur an einer Stelle
/// nachgezogen wird.
class _SchlichterKreis extends StatelessWidget {
  const _SchlichterKreis({
    required this.icon,
    required this.farbe,
    required this.size,
  });

  final IconData icon;
  final Color farbe;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Palette.surface,
        shape: BoxShape.circle,
        border: Border.all(color: farbe, width: 2),
      ),
      child: Icon(icon, size: size * HubCircle._iconAnteil, color: farbe),
    );
  }
}

/// **Das Licht vor dem Zeichen**: Spiegelung, Glanz und Schein. Erst damit
/// liegt das Zeichen im Glas und nicht darauf.
class KugelGlanz extends StatelessWidget {
  const KugelGlanz({super.key});

  static const String pfad = 'assets/UI/Kreis_Glanz.webp';

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Image.asset(
        pfad,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stack) => const SizedBox.shrink(),
      ),
    );
  }
}

/// **Die Glaskugel hinter dem Zeichen** (31.12.2026, Frederiks Bild).
/// Fehlt die Datei, bleibt ein gemalter dunkler Kreis.
///
/// Weich verkleinert statt hart: Die Kugel hat 102 Bildpunkte, mehr als
/// die 64 der übrigen Zeichnungen (`PixelArt`), und liegt vierfach
/// vergrößert ab.
class _Grund extends StatelessWidget {
  const _Grund(this.assetPath);

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stack) => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Palette.nacht,
          border: Border.all(color: Palette.metallKante, width: 1.6),
        ),
      ),
    );
  }
}
