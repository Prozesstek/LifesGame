import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../gear/widgets/character_figure.dart';
import '../../ui/palette.dart';
import '../../ui/sprung.dart';
import 'lauf_wort.dart';

/// Zeigt erst den Moment, dann das [blatt] — und gibt zurück, womit das
/// Blatt sich geschlossen hat.
///
/// [worn] ist die angelegte Ausrüstung: Beim Sieg steht die eigene Figur
/// in den Strahlen. [onEinschlag] klingt, wenn das Wort aufschlägt.
Future<T?> zeigeLaufEnde<T>(
  BuildContext context, {
  required bool won,
  required Widget blatt,
  List<String> worn = const <String>[],
  VoidCallback? onEinschlag,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 180),
    transitionBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
    pageBuilder: (_, _, _) =>
        LaufEnde(won: won, worn: worn, onEinschlag: onEinschlag, blatt: blatt),
  );
}

/// **Der Moment am Ende eines Laufs**, danach das Blatt (Frederik,
/// 23.12.2026: „Gold und Wucht“, „Düster, dann Ansporn“).
///
/// **Sieg:** Es blitzt, das goldene Wort knallt herein, hinter der
/// eigenen Figur drehen sich Strahlen, Funken regnen — und beides bleibt
/// hinter dem Blatt stehen. **Niederlage:** Die Farbe weicht aus dem
/// Dungeon, das Wort blendet langsam in Blutrot ein.
///
/// Nur Darstellung: Gebucht ist der Lauf, bevor das hier aufgeht. Ein Tipp
/// überspringt den Moment, aber erst nach [_tippAb] — wer eben noch auf
/// eine Fähigkeit getippt hat, soll ihn nicht aus Versehen wegwischen.
class LaufEnde extends StatefulWidget {
  const LaufEnde({
    required this.won,
    required this.blatt,
    this.worn = const <String>[],
    this.onEinschlag,
    super.key,
  });

  final bool won;
  final Widget blatt;
  final List<String> worn;
  final VoidCallback? onEinschlag;

  static const Duration siegDauer = Duration(milliseconds: 2100);
  static const Duration niederlageDauer = Duration(milliseconds: 1900);

  /// Ob Strahlen und Funken laufen. **In Tests nicht**
  /// (`test/flutter_test_config.dart`): Sie enden nie.
  static bool lebt = true;

  /// Woran Tests den Moment finden.
  static const Key momentKey = ValueKey<String>('lauf-ende-moment');

  @override
  State<LaufEnde> createState() => _LaufEndeState();
}

class _LaufEndeState extends State<LaufEnde> with TickerProviderStateMixin {
  late final AnimationController _moment;
  late final AnimationController _dreh;
  bool _blattDa = false;
  bool _eingeschlagen = false;
  bool _begonnen = false;

  /// Wann das Wort aufschlägt, als Anteil des Moments.
  double get _einschlag => widget.won ? 0.16 : 0.12;

  static const double _tippAb = 0.35;

  /// Ab hier räumt der Moment den Platz für das Blatt.
  static const double _abgang = 0.88;

  @override
  void initState() {
    super.initState();
    _moment = AnimationController(
      vsync: this,
      duration: widget.won ? LaufEnde.siegDauer : LaufEnde.niederlageDauer,
    )..addListener(_beobachte);
    _dreh = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_begonnen) return;
    _begonnen = true;
    // Wer Bewegung im System abgeschaltet hat, bekommt gleich das Blatt.
    if (MediaQuery.disableAnimationsOf(context)) {
      _blattDa = true;
      _schlageEin();
      return;
    }
    if (widget.won && LaufEnde.lebt) _dreh.repeat();
    _moment.forward();
  }

  void _beobachte() {
    if (_moment.value >= _einschlag) _schlageEin();
    if (_moment.isCompleted && !_blattDa) setState(() => _blattDa = true);
  }

  void _schlageEin() {
    if (_eingeschlagen) return;
    _eingeschlagen = true;
    HapticFeedback.heavyImpact();
    widget.onEinschlag?.call();
  }

  void _ueberspringe() {
    if (_blattDa || _moment.value < _tippAb) return;
    _moment.value = 1;
    if (!_blattDa) setState(() => _blattDa = true);
  }

  @override
  void dispose() {
    _moment.dispose();
    _dreh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _ueberspringe,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (!widget.won) _Entfaerbt(verlauf: _moment, fertig: _blattDa),
            RepaintBoundary(
              child: CustomPaint(
                painter: _GrundMaler(
                  won: widget.won,
                  moment: _moment,
                  dreh: _dreh,
                  fertig: _blattDa,
                ),
              ),
            ),
            if (!_blattDa)
              AnimatedBuilder(
                key: LaufEnde.momentKey,
                animation: _moment,
                builder: (_, _) => widget.won ? _sieg() : _niederlage(),
              ),
            if (_blattDa) _BlattAuftritt(child: widget.blatt),
          ],
        ),
      ),
    );
  }

  /// Wie weit [von]–[bis] des Moments vergangen ist, 0 bis 1.
  double _teil(double von, double bis) =>
      ((_moment.value - von) / (bis - von)).clamp(0.0, 1.0);

  Widget _sieg() {
    final ab = _teil(_abgang, 1);
    // Das Wort fällt aus der Nähe herein und prallt kurz nach.
    final fall = Curves.easeIn.transform(_teil(0.04, _einschlag));
    final nach = _teil(_einschlag, 0.34);
    final groesse = fall < 1
        ? 3.2 - 2.2 * fall
        : 1 - 0.12 * math.sin(nach * math.pi * 3) * (1 - nach);
    final held = Sprung.feder(_teil(0.2, 0.6), von: 0);

    return Opacity(
      opacity: 1 - ab,
      child: LayoutBuilder(
        builder: (context, platz) {
          final seite = math.min(platz.maxWidth * 0.66, 300.0);
          final schrift = math.min(platz.maxWidth * 0.31, 130.0);
          final mitte = platz.maxHeight * _GrundMaler.mitteY;
          return Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned(
                left: (platz.maxWidth - seite) / 2,
                top: mitte - seite * 0.55 - 40 * ab,
                width: seite,
                height: seite,
                child: Transform.scale(
                  scale: held,
                  alignment: Alignment.bottomCenter,
                  child: CharacterFigure(worn: widget.worn),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: mitte + seite * 0.38 - 40 * ab,
                child: Center(
                  child: Opacity(
                    opacity: _teil(0.04, 0.1),
                    child: Transform.scale(
                      scale: groesse,
                      child: Semantics(
                        liveRegion: true,
                        child: LaufWort(
                          won: true,
                          groesse: schrift,
                          aufDunkel: true,
                          glanz: _teil(0.4, 0.7),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _niederlage() {
    final herein = Curves.easeOut.transform(_teil(0.1, 0.55));
    final ab = _teil(_abgang, 1);
    return Opacity(
      opacity: herein * (1 - ab),
      child: Align(
        alignment: const Alignment(0, -0.12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: FittedBox(
            // Es wächst die ganze Zeit kaum merklich — still, nicht starr.
            child: Transform.scale(
              scale: 0.94 + 0.06 * _moment.value,
              child: Semantics(
                liveRegion: true,
                child: const LaufWort(won: false, groesse: 68, aufDunkel: true),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Das Blatt kommt herein: kurz größer werdend, nicht mit einem Schlag.
class _BlattAuftritt extends StatelessWidget {
  const _BlattAuftritt({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
      ),
      child: SafeArea(child: RepaintBoundary(child: child)),
    );
  }
}

/// Zieht dem Dungeon dahinter die Farbe aus.
class _Entfaerbt extends StatelessWidget {
  const _Entfaerbt({required this.verlauf, required this.fertig});

  final Animation<double> verlauf;
  final bool fertig;

  /// Die Matrix, die um [anteil] entfärbt (Gewichte nach Rec. 709).
  static List<double> matrix(double anteil) {
    const r = 0.2126, g = 0.7152, b = 0.0722;
    final s = 1 - anteil;
    return <double>[
      r + (1 - r) * s, g * (1 - s), b * (1 - s), 0, 0, //
      r * (1 - s), g + (1 - g) * s, b * (1 - s), 0, 0,
      r * (1 - s), g * (1 - s), b + (1 - b) * s, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: verlauf,
      builder: (_, _) => BackdropFilter(
        filter: ColorFilter.matrix(
          matrix(fertig ? 1 : (verlauf.value / 0.35).clamp(0.0, 1.0)),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// Was hinter Wort und Blatt liegt: das Dunkel, beim Sieg Blitz, Strahlen
/// und Funken, bei der Niederlage ein roter Rand.
class _GrundMaler extends CustomPainter {
  _GrundMaler({
    required this.won,
    required this.moment,
    required this.dreh,
    required this.fertig,
  }) : super(repaint: Listenable.merge(<Listenable>[moment, dreh]));

  final bool won;
  final Animation<double> moment;
  final Animation<double> dreh;

  /// Ob das Blatt schon steht — dann gilt der Endstand.
  final bool fertig;

  /// Wo die Strahlen entspringen, als Anteil der Höhe.
  static const double mitteY = 0.4;

  static const int _strahlen = 14;
  static const int _funken = 46;

  /// Ein Funke ist ein Quadrat auf diesem Raster — wie die Pixelbilder.
  static const double _pixel = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final t = fertig ? 1.0 : moment.value;
    final flaeche = Offset.zero & size;
    final dunkel = (t / 0.25).clamp(0.0, 1.0);
    canvas.drawRect(
      flaeche,
      Paint()
        ..color = Palette.scheinwerfer.withValues(
          alpha: (won ? 0.74 : 0.62) * dunkel,
        ),
    );
    if (won) {
      _strahlenkranz(canvas, size, ((t - 0.16) / 0.2).clamp(0.0, 1.0));
      _funkenregen(canvas, size, ((t - 0.16) / 0.15).clamp(0.0, 1.0));
      // Der Blitz im Augenblick des Aufschlags.
      final blitz = t < 0.16 ? 0.0 : 1 - ((t - 0.16) / 0.14).clamp(0.0, 1.0);
      if (blitz > 0) {
        canvas.drawRect(
          flaeche,
          Paint()
            ..color = const Color(0xFFFFF3C4).withValues(alpha: blitz * .6),
        );
      }
    } else {
      canvas.drawRect(
        flaeche,
        Paint()
          ..shader = RadialGradient(
            radius: 1.1,
            colors: <Color>[
              const Color(0x00500A05),
              const Color(0xFF500A05).withValues(alpha: 0.75 * dunkel),
            ],
            stops: const <double>[0.45, 1],
          ).createShader(flaeche),
      );
    }
  }

  void _strahlenkranz(Canvas canvas, Size size, double staerke) {
    if (staerke <= 0) return;
    final mitte = Offset(size.width / 2, size.height * mitteY);
    final weite = size.longestSide * 0.75 * (0.4 + 0.6 * staerke);
    final kreis = Rect.fromCircle(center: mitte, radius: weite);
    final farbe = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          const Color(0xFFFFE9A0).withValues(alpha: 0.6 * staerke),
          const Color(0xFFE0A93A).withValues(alpha: 0.26 * staerke),
          const Color(0x00E0A93A),
        ],
        stops: const <double>[0, 0.4, 1],
      ).createShader(kreis);
    const schritt = 2 * math.pi / _strahlen;
    final weg = Path();
    for (var i = 0; i < _strahlen; i++) {
      weg
        ..moveTo(mitte.dx, mitte.dy)
        // Abwechselnd breit und schmal, sonst wirkt es wie ein Rad.
        ..arcTo(
          kreis,
          dreh.value * 2 * math.pi + i * schritt,
          schritt * (i.isEven ? 0.52 : 0.3),
          false,
        )
        ..close();
    }
    canvas.drawPath(weg, farbe);
  }

  /// Goldene Funken, die langsam sinken. Aus der Zeit gerechnet, jeder
  /// kommt oben wieder herein — `dreh` läuft im Kreis, deshalb fällt jeder
  /// eine ganze Zahl von Bildhöhen je Runde und springt nie.
  void _funkenregen(Canvas canvas, Size size, double staerke) {
    if (staerke <= 0) return;
    final zufall = math.Random(11);
    final farbe = Paint()..isAntiAlias = false;
    const farben = <Color>[
      Color(0xFFFFF0B0),
      Color(0xFFF5D56E),
      Color(0xFFE0A93A),
    ];
    for (var i = 0; i < _funken; i++) {
      final x0 = zufall.nextDouble();
      final y0 = zufall.nextDouble();
      final runden = 2 + zufall.nextInt(3);
      final phase = zufall.nextDouble() * 2 * math.pi;
      final gross = 1 + zufall.nextInt(2);
      final y = (y0 + dreh.value * runden) % 1;
      final x =
          x0 * size.width +
          math.sin(dreh.value * 2 * math.pi * runden * 2 + phase) * 14;
      final funkeln =
          0.45 + 0.55 * math.sin(dreh.value * 2 * math.pi * 12 + phase).abs();
      final seite = gross * _pixel;
      canvas.drawRect(
        Rect.fromLTWH(
          (x / _pixel).floor() * _pixel,
          (y * size.height / _pixel).floor() * _pixel,
          seite,
          seite,
        ),
        farbe
          ..color = farben[i % farben.length].withValues(
            alpha: staerke * funkeln,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_GrundMaler alt) => alt.fertig != fertig || alt.won != won;
}
