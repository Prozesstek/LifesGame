import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'palette.dart';
import 'umgebung_maler.dart';

/// Welcher Ort hinter einem Bildschirm liegt.
enum Ort {
  /// Stehende Steine unter dem Mond: die Gewohnheiten.
  steinkreis,

  /// Eine verfallene Säulenhalle: Charakter und Einstellungen.
  halle,

  /// Eine offene Sternwarte: Statistik und Rückblicke.
  sternwarte,

  /// Ein Archiv mit Nischen voller Funde: die Sammlung.
  archiv,
}

/// **Die Welt hinter einem Bildschirm** (`docs/vorlagen/designphilosophie.md`):
/// Jeder Bereich liegt an einem eigenen Ort, die Oberfläche steht davor.
///
/// Für die Bereiche ohne gemaltes Bild. Der Ort ist gezeichnet, auf einem
/// Raster von [UmgebungMaler.raster] Punkten, und steht still; darüber
/// ziehen Nebel und ein paar magische Funken — in eigener Ebene, höchstens
/// zwölf Bilder je Sekunde, damit nichts davor neu gemalt wird. In Tests
/// still ([lebt]), ebenso, wenn Bewegung am Gerät abgeschaltet ist.
///
/// Legt sich um das `Scaffold`; dessen Grund macht es selbst durchsichtig.
class Umgebung extends StatelessWidget {
  const Umgebung({required this.ort, required this.child, super.key});

  final Ort ort;
  final Widget child;

  /// Ob Nebel und Funken sich bewegen.
  static bool lebt = true;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        RepaintBoundary(child: CustomPaint(painter: UmgebungMaler(ort))),
        const IgnorePointer(child: RepaintBoundary(child: _Nebel())),
        Theme(
          data: Theme.of(
            context,
          ).copyWith(scaffoldBackgroundColor: Colors.transparent),
          child: child,
        ),
      ],
    );
  }
}

class _Nebel extends StatefulWidget {
  const _Nebel();

  @override
  State<_Nebel> createState() => _NebelState();
}

class _NebelState extends State<_Nebel> with SingleTickerProviderStateMixin {
  static const double _bild = 1 / 12;

  final ValueNotifier<double> _zeit = ValueNotifier<double>(0);
  late final Ticker _takt;

  @override
  void initState() {
    super.initState();
    _takt = createTicker((seit) {
      final t = seit.inMicroseconds / Duration.microsecondsPerSecond;
      if (t - _zeit.value >= _bild) _zeit.value = t;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final soll = Umgebung.lebt && !MediaQuery.disableAnimationsOf(context);
    if (soll == _takt.isActive) return;
    if (soll) {
      _zeit.value = 0;
      _takt.start();
    } else {
      _takt.stop();
    }
  }

  @override
  void dispose() {
    _takt.dispose();
    _zeit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _NebelMaler(_zeit));
}

class _NebelMaler extends CustomPainter {
  _NebelMaler(this.zeit) : super(repaint: zeit);

  final ValueNotifier<double> zeit;

  static const double _r = UmgebungMaler.raster;
  static const int _funken = 14;

  @override
  void paint(Canvas canvas, Size size) {
    final t = zeit.value;
    // Drei Schwaden, je tiefer, desto schneller und dichter.
    for (var i = 0; i < 3; i++) {
      final y = size.height * (0.56 + i * 0.13);
      final hoehe = size.height * 0.16;
      final weg = math.sin(t * (0.05 + i * 0.02) + i * 2.1);
      final mitte = size.width * (0.5 + 0.45 * weg);
      final rect = Rect.fromCenter(
        center: Offset(mitte, y),
        width: size.width * 1.7,
        height: hoehe,
      );
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            radius: 0.5,
            transform: _Gestreckt(rect),
            colors: <Color>[
              const Color(0xFF8FA6D8).withValues(alpha: 0.10 + i * 0.03),
              const Color(0x008FA6D8),
            ],
          ).createShader(rect),
      );
    }
    final wuerfel = math.Random(5);
    for (var i = 0; i < _funken; i++) {
      final x0 = wuerfel.nextDouble(), y0 = wuerfel.nextDouble();
      final tempo = 0.012 + wuerfel.nextDouble() * 0.02;
      final y = (y0 - t * tempo) % 1.0;
      final x = x0 + 0.02 * math.sin(t * 0.5 + i);
      // Blendet unten ein und oben aus, statt zu springen.
      final sichtbar = math.sin(y * math.pi);
      canvas.drawRect(
        Rect.fromLTWH(
          (x * size.width / _r).floor() * _r,
          (y * size.height / _r).floor() * _r,
          _r / 2,
          _r / 2,
        ),
        Paint()
          ..color = (i.isEven ? Palette.magie : Palette.gebietWissenschaft)
              .withValues(alpha: 0.55 * sichtbar),
      );
    }
  }

  @override
  bool shouldRepaint(_NebelMaler alt) => false;
}

/// Zieht den runden Verlauf auf die Breite der Schwade.
class _Gestreckt extends GradientTransform {
  const _Gestreckt(this.rect);

  final Rect rect;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final c = rect.center;
    return Matrix4.identity()
      ..translateByDouble(c.dx, c.dy, 0, 1)
      ..scaleByDouble(rect.width / rect.height, 1, 1, 1)
      ..translateByDouble(-c.dx, -c.dy, 0, 1);
  }
}
