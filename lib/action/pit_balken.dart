import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ui/palette.dart';

/// Was an einem Balken nachläuft — reine Rechnung, testbar.
///
/// **Ohne eigenen Takt**: Gerechnet wird aus der Zeit des Laufs. Steht der
/// Lauf still, steht auch der Balken.
@immutable
class BalkenStand {
  const BalkenStand({
    required this.anteil,
    required this.nachlauf,
    this.ruhe = 0,
    this.stoss = 0,
  });

  /// Der Anfang: nichts läuft nach.
  const BalkenStand.ruhig(this.anteil) : nachlauf = anteil, ruhe = 0, stoss = 0;

  /// Wie voll er ist, 0 bis 1.
  final double anteil;

  /// Bis hierhin steht noch hell, was gerade verloren ging.
  final double nachlauf;

  /// So viele Sekunden steht es noch, bevor es nachläuft.
  final double ruhe;

  /// Wie kräftig die Oberfläche gerade schwappt, 0 bis 1.
  final double stoss;

  /// So lange bleibt ein Verlust stehen, ehe er abläuft.
  static const double halt = 0.24;

  /// Wie viel des Balkens je Sekunde nachläuft.
  static const double tempo = 0.6;

  /// Wie schnell sich ein Stoß legt.
  static const double beruhigung = 2.2;

  /// Der Stand [dt] Sekunden später, wenn der Balken jetzt [neu] voll ist.
  BalkenStand weiter(double neu, double dt) {
    final verlust = neu < anteil;
    final ruheJetzt = verlust ? halt : math.max(0.0, ruhe - dt);
    final gelaufen = ruheJetzt > 0 ? nachlauf : nachlauf - tempo * dt;
    return BalkenStand(
      anteil: neu,
      nachlauf: math.max(neu, gelaufen),
      ruhe: ruheJetzt,
      stoss: verlust ? 1 : stoss * math.exp(-beruhigung * dt),
    );
  }
}

/// Ein Balken der Kopfzeile mit Beschriftung darauf: Leben oder Mana.
class PitBar extends StatefulWidget {
  const PitBar({
    required this.ratio,
    required this.color,
    required this.label,
    this.zeit = 0,
    this.schwappt = false,
    this.height = 14,
    super.key,
  });

  final double ratio;
  final Color color;
  final String label;

  /// Die Zeit des Laufs in Sekunden (`ActionWorld.elapsed`).
  final double zeit;

  /// Mana: Die Oberfläche schwappt leicht und kräftiger, wenn man etwas
  /// wirkt. Leben hat stattdessen eine gerade Kante, und was verloren
  /// ging, bleibt kurz hell stehen.
  final bool schwappt;

  final double height;

  @override
  State<PitBar> createState() => _PitBarState();
}

class _PitBarState extends State<PitBar> {
  late BalkenStand _stand = BalkenStand.ruhig(widget.ratio);

  @override
  void didUpdateWidget(PitBar alt) {
    super.didUpdateWidget(alt);
    final dt = widget.zeit - alt.zeit;
    // Ein neuer Lauf beginnt wieder bei null: nichts nachlaufen lassen.
    _stand = dt < 0
        ? BalkenStand.ruhig(widget.ratio)
        : _stand.weiter(widget.ratio, dt);
  }

  @override
  Widget build(BuildContext context) {
    final ruhig = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return SizedBox(
      height: widget.height,
      child: CustomPaint(
        painter: _BalkenMaler(
          stand: _stand,
          farbe: widget.color,
          zeit: widget.zeit,
          schwappt: widget.schwappt && !ruhig,
        ),
        child: Center(
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: widget.height < 14 ? 8 : 10,
              height: 1,
              fontWeight: FontWeight.bold,
              color: Palette.textOnDark,
              shadows: const <Shadow>[Shadow(blurRadius: 2)],
            ),
          ),
        ),
      ),
    );
  }
}

class _BalkenMaler extends CustomPainter {
  const _BalkenMaler({
    required this.stand,
    required this.farbe,
    required this.zeit,
    required this.schwappt,
  });

  final BalkenStand stand;
  final Color farbe;
  final double zeit;
  final bool schwappt;

  @override
  void paint(Canvas canvas, Size size) {
    final rinne = Offset.zero & size;
    canvas.drawRect(rinne, Paint()..color = Palette.trackOnDark);
    final innen = rinne.deflate(1);
    canvas
      ..save()
      ..clipRect(innen);
    final bis = innen.left + innen.width * stand.anteil;
    if (schwappt) {
      _welle(
        canvas,
        innen,
        bis + 3,
        1.3,
        0,
        Color.lerp(farbe, Colors.black, 0.35)!,
      );
      _welle(canvas, innen, bis, -1.7, 2, farbe);
    } else {
      if (stand.nachlauf > stand.anteil) {
        canvas.drawRect(
          Rect.fromLTRB(
            bis,
            innen.top,
            innen.left + innen.width * stand.nachlauf,
            innen.bottom,
          ),
          Paint()..color = Palette.lebenVerloren,
        );
      }
      canvas.drawRect(
        Rect.fromLTRB(innen.left, innen.top, bis, innen.bottom),
        Paint()..color = farbe,
      );
    }
    // Der Glanz im oberen Drittel, wie auf jedem Balken.
    canvas
      ..drawRect(
        Rect.fromLTRB(innen.left, innen.top, bis, innen.top + innen.height / 3),
        Paint()..color = Colors.white.withValues(alpha: 0.22),
      )
      ..restore()
      ..drawRect(
        rinne.deflate(0.5),
        Paint()
          ..color = Palette.rinnenRand
          ..style = PaintingStyle.stroke,
      );
  }

  /// Eine Füllung, deren rechte Kante schwappt.
  void _welle(
    Canvas canvas,
    Rect innen,
    double bis,
    double tempo,
    double phase,
    Color ton,
  ) {
    if (stand.anteil <= 0) return;
    // Voll steht sie still: Dort gibt es keine Oberfläche.
    final hub = stand.anteil >= 1 ? 0.0 : 1.4 + 5 * stand.stoss;
    final weg = Path()..moveTo(innen.left, innen.top);
    for (var y = 0.0; y <= innen.height; y += 1) {
      weg.lineTo(
        bis + math.sin(y * 0.5 + zeit * 3 * tempo + phase) * hub,
        innen.top + y,
      );
    }
    weg
      ..lineTo(innen.left, innen.bottom)
      ..close();
    canvas.drawPath(weg, Paint()..color = ton);
  }

  @override
  bool shouldRepaint(_BalkenMaler alt) =>
      schwappt && alt.zeit != zeit ||
      alt.stand != stand ||
      alt.farbe != farbe ||
      alt.schwappt != schwappt;
}
