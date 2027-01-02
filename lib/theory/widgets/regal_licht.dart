import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../ui/palette.dart';
import 'regal_layout.dart';

/// **Laterne und Kerze flackern** (ADR-0112): ein warmer Schein über dem
/// Regalbild, in eigener Ebene, höchstens zehn Bilder je Sekunde.
class RegalLicht extends StatefulWidget {
  const RegalLicht({required this.layout, super.key});

  final RegalLayout layout;

  /// In Tests still (`test/flutter_test_config.dart`).
  static bool flackert = true;

  @override
  State<RegalLicht> createState() => _RegalLichtState();
}

class _RegalLichtState extends State<RegalLicht>
    with SingleTickerProviderStateMixin {
  static const int _sekunden = 8;
  static const int _bilder = _sekunden * 10;

  late final AnimationController _zeit;
  final ValueNotifier<int> _bild = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _zeit = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _sekunden),
    )..addListener(() => _bild.value = (_zeit.value * _bilder).floor());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (RegalLicht.flackert && !still) {
      if (!_zeit.isAnimating) _zeit.repeat();
    } else {
      _zeit.stop();
    }
  }

  @override
  void dispose() {
    _zeit.dispose();
    _bild.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _LichtMaler(layout: widget.layout, bild: _bild),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _LichtMaler extends CustomPainter {
  _LichtMaler({required this.layout, required this.bild})
    : super(repaint: bild);

  final RegalLayout layout;
  final ValueNotifier<int> bild;

  /// Wo es im Regalbild brennt: x, y, Radius.
  static const List<(double, double, double)> _flammen =
      <(double, double, double)>[(378, 205, 230), (726, 1010, 90)];

  @override
  void paint(Canvas canvas, Size size) {
    final t = 2 * math.pi * bild.value / _RegalLichtState._bilder;
    for (final (i, (x, y, r)) in _flammen.indexed) {
      // Ganze Vielfache, damit die Runde ohne Sprung schließt.
      final atem =
          math.sin(t * 3 + i) * 0.5 +
          math.sin(t * 7 + i * 2) * 0.3 +
          math.sin(t * 13) * 0.2;
      final mitte = layout.punkt(x, y);
      final radius = r * layout.mass * (1 + 0.05 * atem);
      canvas.drawCircle(
        mitte,
        radius,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = RadialGradient(
            colors: <Color>[
              Palette.goldOnDark.withValues(alpha: 0.13 + 0.06 * atem),
              Palette.goldOnDark.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: mitte, radius: radius)),
      );
    }
  }

  @override
  bool shouldRepaint(_LichtMaler alt) => alt.layout != layout;
}
