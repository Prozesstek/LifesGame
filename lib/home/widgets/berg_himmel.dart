import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// **Der Hintergrund der Startseite lebt**: ein Tal bei Nacht mit Berg,
/// Burg und Lagerfeuer (31.12.2026, Frederiks Bild). Die Sterne funkeln,
/// das Licht am Gipfel und die Kristalle atmen, das Feuer flackert und
/// wirft Funken.
///
/// **Es ist immer Nacht.** Bis zum 31.12.2026 stand hier ein Berg bei Tag,
/// dessen Licht der Uhr folgte; das neue Bild hat sein eigenes Licht.
///
/// **Nur Darstellung.** Nichts hier erzeugt oder liest eine Zahl des
/// Spiels.
///
/// **Alles liegt auf dem Raster des Bildes**: Sterne und Funken sind
/// Blöcke in der Größe eines Bildpunkts und bewegen sich in ganzen
/// Blöcken. Wo etwas leuchtet, steht in [_Leuchten.alle], gemessen am Bild —
/// wer das Bild tauscht, misst dort neu.
///
/// **Eigene Ebenen** (`gotchas.md`): Das Bild und was sich darüber
/// bewegt, liegen je in einer `RepaintBoundary`. Das Leben malt
/// höchstens [bilderJeSekunde]-mal je Sekunde neu und die Seite darüber
/// gar nicht mit. In Tests steht er still ([lebt]).
class BergHimmel extends StatefulWidget {
  const BergHimmel({
    required this.child,
    this.schleier = 0,
    this.schleierFarbe = const Color(0xFF000000),
    super.key,
  });

  final Widget child;

  /// Wie stark [schleierFarbe] über dem Bild liegt, 0 bis 1.
  final double schleier;
  final Color schleierFarbe;

  static const String bild = 'assets/UI/Startseite_Nacht.webp';

  /// Die Maße der Vorlage — in ihnen ist gemessen, wo etwas leuchtet.
  static const Size bildGroesse = Size(756, 1344);

  /// Ein Bildpunkt der Zeichnung, in Punkten der Vorlage.
  static const double bildpunkt = 2;

  static const int bilderJeSekunde = 20;

  /// Aus in Tests (`test/flutter_test_config.dart`): Eine Bewegung ohne
  /// Ende ließe `pumpAndSettle` nie zur Ruhe kommen.
  static bool lebt = true;

  @override
  State<BergHimmel> createState() => _BergHimmelState();
}

class _BergHimmelState extends State<BergHimmel>
    with SingleTickerProviderStateMixin {
  // In `initState` angelegt, nicht faul (`gotchas.md`).
  late final Ticker _takt;

  /// Der wievielte Schritt.
  late final ValueNotifier<int> _schritt;

  @override
  void initState() {
    super.initState();
    _schritt = ValueNotifier<int>(0);
    _takt = createTicker(_tick);
    if (BergHimmel.lebt) _takt.start();
  }

  void _tick(Duration vergangen) {
    _schritt.value =
        vergangen.inMilliseconds * BergHimmel.bilderJeSekunde ~/ 1000;
  }

  @override
  void dispose() {
    _takt.dispose();
    _schritt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        RepaintBoundary(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: widget.schleierFarbe,
              image: DecorationImage(
                image: const AssetImage(BergHimmel.bild),
                fit: BoxFit.cover,
                // Hart: Jeder Bildpunkt bleibt scharf (`PixelHintergrund`).
                filterQuality: FilterQuality.none,
                colorFilter: ColorFilter.mode(
                  widget.schleierFarbe.withValues(alpha: widget.schleier),
                  BlendMode.srcATop,
                ),
              ),
            ),
          ),
        ),
        RepaintBoundary(
          child: IgnorePointer(
            child: CustomPaint(painter: _LebenMaler(_schritt)),
          ),
        ),
        widget.child,
      ],
    );
  }
}

/// Eine Stelle im Bild, die leuchtet.
class _Leuchten {
  const _Leuchten(
    this.ort,
    this.radius,
    this.farbe, {
    required this.kraft,
    this.tempo = 0.9,
    this.phase = 0,
  });

  /// Mitte und Reichweite des Scheins, in Punkten der Vorlage.
  final Offset ort;
  final double radius;
  final Color farbe;

  /// Wie hell der Schein höchstens wird.
  final double kraft;

  /// Wie schnell er atmet, und wo er dabei anfängt.
  final double tempo;
  final double phase;

  static const Color _kristall = Color(0xFF2FE6DC);

  static const Offset feuer = Offset(451, 960);

  /// **Eine Tabelle.** Das Feuer steht nicht darin, es flackert.
  static const List<_Leuchten> alle = <_Leuchten>[
    // Das Licht auf dem Gipfel und die Fenster der Burg.
    _Leuchten(Offset(410, 236), 95, _kristall, kraft: 0.42, tempo: 0.6),
    _Leuchten(
      Offset(566, 283),
      26,
      Color(0xFFFFA94D),
      kraft: 0.3,
      tempo: 1.7,
      phase: 2,
    ),
    // Die Kristalle, jeder für sich.
    _Leuchten(Offset(662, 1080), 72, _kristall, kraft: 0.4, phase: 1),
    _Leuchten(Offset(735, 1025), 62, _kristall, kraft: 0.4, phase: 2.6),
    _Leuchten(Offset(130, 1222), 84, _kristall, kraft: 0.42, phase: 4),
    _Leuchten(Offset(612, 897), 48, _kristall, kraft: 0.34, phase: 5.2),
    _Leuchten(Offset(328, 925), 50, _kristall, kraft: 0.34, phase: 3.3),
  ];
}

class _Stern {
  const _Stern(this.ort, this.phase, this.hell);

  final Offset ort;
  final double phase;
  final double hell;
}

/// Ein Funke über dem Feuer; alles 0 bis 1 außer der Phase.
class _Funke {
  const _Funke(this.start, this.seite, this.tempo, this.phase);

  final double start;
  final double seite;
  final double tempo;
  final double phase;
}

class _LebenMaler extends CustomPainter {
  _LebenMaler(this.schritt) : super(repaint: schritt);

  final ValueNotifier<int> schritt;

  /// Die gemalten Sterne, die heller aufblitzen.
  static const List<Offset> _gemalt = <Offset>[
    Offset(422, 24),
    Offset(397, 64),
    Offset(279, 66),
    Offset(316, 100),
    Offset(592, 118),
    Offset(180, 149),
    Offset(573, 170),
    Offset(289, 246),
  ];

  /// So weit reicht der freie Himmel für die kleinen Sterne dazu.
  static const Rect _himmel = Rect.fromLTRB(165, 8, 748, 175);

  static final List<_Stern> _sterne = () {
    final w = math.Random(7);
    double phase() => w.nextDouble() * math.pi * 2;
    return <_Stern>[
      for (final ort in _gemalt) _Stern(ort, phase(), 1),
      for (var i = 0; i < 30; i++)
        _Stern(
          Offset(
            _himmel.left + w.nextDouble() * _himmel.width,
            _himmel.top + w.nextDouble() * _himmel.height,
          ),
          phase(),
          0.3 + w.nextDouble() * 0.35,
        ),
    ];
  }();

  static final List<_Funke> _funken = () {
    final w = math.Random(3);
    return <_Funke>[
      for (var i = 0; i < 12; i++)
        _Funke(
          w.nextDouble(),
          w.nextDouble() * 2 - 1,
          0.16 + w.nextDouble() * 0.2,
          w.nextDouble() * math.pi * 2,
        ),
    ];
  }();

  /// Wie hoch ein Funke steigt, in Punkten der Vorlage.
  static const double _steigt = 120;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = schritt.value / BergHimmel.bilderJeSekunde;

    // Wie `BoxFit.cover` das Bild legt.
    const bild = BergHimmel.bildGroesse;
    final s = math.max(size.width / bild.width, size.height / bild.height);
    final ox = (size.width - bild.width * s) / 2;
    final oy = (size.height - bild.height * s) / 2;
    final b = BergHimmel.bildpunkt * s;
    Offset ort(Offset v) => Offset(ox + v.dx * s, oy + v.dy * s);
    final farbe = Paint();
    // Auf dem Raster des Bildes, nicht des Bildschirms.
    void block(Offset v, Color c, [int dx = 0, int dy = 0]) {
      const p = BergHimmel.bildpunkt;
      final ecke = ort(
        Offset(((v.dx / p).floor() + dx) * p, ((v.dy / p).floor() + dy) * p),
      );
      canvas.drawRect(ecke & Size.square(b), farbe..color = c);
    }

    canvas.clipRect(Offset.zero & size);

    for (final stern in _sterne) {
      final f = 0.5 + 0.5 * math.sin(t * 1.3 + stern.phase);
      final hell = stern.hell * f * f;
      const weiss = Color(0xFFDDF6FF);
      block(stern.ort, weiss.withValues(alpha: hell));
      // Die großen bekommen auf der Spitze des Funkelns ein Kreuz.
      if (stern.hell < 1 || f < 0.7) continue;
      final arm = weiss.withValues(alpha: (f - 0.7) * 1.6);
      block(stern.ort, arm, 1);
      block(stern.ort, arm, -1);
      block(stern.ort, arm, 0, 1);
      block(stern.ort, arm, 0, -1);
    }

    for (final l in _Leuchten.alle) {
      final atem = 0.5 + 0.5 * math.sin(t * l.tempo + l.phase);
      _schein(canvas, ort(l.ort), l.radius * s, l.farbe, l.kraft * atem);
    }

    // Das Feuer flackert: drei Wellen, die nie zusammenpassen.
    final flackern =
        0.6 +
        0.2 * math.sin(t * 9.1) +
        0.12 * math.sin(t * 15.7 + 1) +
        0.08 * math.sin(t * 4.3 + 2);
    _schein(
      canvas,
      ort(_Leuchten.feuer),
      110 * s,
      const Color(0xFFFF8A2B),
      0.5 * flackern,
    );
    for (final funke in _funken) {
      final weg = (funke.start + t * funke.tempo) % 1;
      final seite =
          funke.seite * 16 * (0.4 + weg) +
          math.sin(t * 2 + funke.phase) * 5 * weg;
      block(
        _Leuchten.feuer + Offset(seite, -weg * _steigt),
        Color.lerp(
          const Color(0xFFFFD36B),
          const Color(0xFFFF5A1F),
          weg,
        )!.withValues(alpha: 1 - weg),
      );
    }
  }

  static void _schein(
    Canvas canvas,
    Offset mitte,
    double radius,
    Color farbe,
    double kraft,
  ) {
    final kreis = Rect.fromCircle(center: mitte, radius: radius);
    canvas.drawRect(
      kreis,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = RadialGradient(
          colors: <Color>[
            farbe.withValues(alpha: kraft.clamp(0.0, 1.0)),
            farbe.withValues(alpha: 0),
          ],
        ).createShader(kreis),
    );
  }

  @override
  bool shouldRepaint(_LebenMaler old) => old.schritt != schritt;
}
