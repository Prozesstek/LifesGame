import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'dauer.dart';
import 'flaeche.dart';
import 'palette.dart';

/// Ob gerade Bewegung gewünscht ist — wer sie am Gerät abgeschaltet hat,
/// sieht das Endbild.
bool _ruhig(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// **Ein Lichtimpuls hinter etwas Neuem** (ADR-0110) — die Zahl beim
/// Aufstieg. Ein Schein und ein Ring gehen auf und verlöschen.
///
/// Läuft einmal und hält an, sonst kämen Tests nie zur Ruhe.
class LichtImpuls extends StatelessWidget {
  const LichtImpuls({
    required this.child,
    this.farbe = Palette.edelgold,
    super.key,
  });

  final Widget child;
  final Color farbe;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: _ruhig(context) ? Duration.zero : Dauer.moment,
      builder: (context, t, kind) =>
          CustomPaint(painter: _ImpulsMaler(t, farbe), child: kind),
      child: child,
    );
  }
}

class _ImpulsMaler extends CustomPainter {
  const _ImpulsMaler(this.t, this.farbe);

  final double t;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final k = Curves.easeOutCubic.transform(t);
    final mitte = size.center(Offset.zero);
    final schein = Rect.fromCircle(center: mitte, radius: 40 + 110 * k);
    canvas
      ..drawCircle(
        mitte,
        schein.width / 2,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              farbe.withValues(alpha: 0.7 * (1 - k)),
              farbe.withValues(alpha: 0),
            ],
          ).createShader(schein),
      )
      ..drawCircle(
        mitte,
        30 + 100 * k,
        Paint()
          ..color = farbe.withValues(alpha: 1 - k)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5 + 4 * (1 - k),
      );
  }

  @override
  bool shouldRepaint(_ImpulsMaler alt) => alt.t != t || alt.farbe != farbe;
}

/// **Eine Rune gibt etwas Neues frei** (ADR-0110): Sie zeichnet sich Strich
/// für Strich, leuchtet auf, und an ihrer Stelle steht [child] — die neue
/// Fähigkeit.
class RunenFreigabe extends StatelessWidget {
  const RunenFreigabe({required this.child, this.seite = 96, super.key});

  final Widget child;
  final double seite;

  /// Bis hierhin ist die Rune gezeichnet, als Anteil der Dauer.
  static const double gezeichnet = 0.5;

  /// Ab hier erscheint, was sie freigibt.
  static const double frei = 0.6;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: seite,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: _ruhig(context) ? Duration.zero : Dauer.feier,
        builder: (context, t, kind) {
          final k = Curves.easeOutCubic.transform(
            ((t - frei) / (1 - frei)).clamp(0.0, 1.0),
          );
          return CustomPaint(
            painter: _RunenMaler(t, k),
            child: Opacity(
              opacity: k,
              child: Transform.scale(scale: 0.7 + 0.3 * k, child: kind),
            ),
          );
        },
        child: Center(child: child),
      ),
    );
  }
}

class _RunenMaler extends CustomPainter {
  const _RunenMaler(this.t, this.k);

  final double t;

  /// Wie weit das Bild schon da ist — so weit ist die Rune weg.
  final double k;

  /// Der Schein, der am Ende hinter dem Bild stehen bleibt.
  static const double _ruheschein = 0.3;

  @override
  void paint(Canvas canvas, Size size) {
    final mitte = size.center(Offset.zero);
    final auf = ((t - 0.4) / 0.6).clamp(0.0, 1.0);
    final licht = 0.55 * math.sin(math.pi * auf) + _ruheschein * k;
    final schein = Rect.fromCircle(center: mitte, radius: size.width * 0.75);
    if (licht > 0) {
      canvas.drawCircle(
        mitte,
        schein.width / 2,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              Palette.magie.withValues(alpha: licht),
              Palette.magie.withValues(alpha: 0),
            ],
          ).createShader(schein),
      );
    }
    if (k >= 1) return;

    final rune = SteinMaler.runen[1];
    final masse = rune.getBounds();
    final gross = size.height * 0.62 / masse.height;
    final bis = (t / RunenFreigabe.gezeichnet).clamp(0.0, 1.0);
    final teile = rune.computeMetrics().toList();
    final gesamt = teile.fold<double>(0, (s, m) => s + m.length);
    var rest = gesamt * bis;
    final stift = Paint()
      ..color = Color.lerp(
        Palette.magie,
        Colors.white,
        0.45,
      )!.withValues(alpha: 1 - k)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5 / gross;
    canvas
      ..save()
      ..translate(mitte.dx, mitte.dy)
      ..scale(gross)
      ..translate(-masse.center.dx, -masse.center.dy);
    for (final teil in teile) {
      if (rest <= 0) break;
      canvas.drawPath(teil.extractPath(0, math.min(rest, teil.length)), stift);
      rest -= teil.length;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RunenMaler alt) => alt.t != t || alt.k != k;
}
