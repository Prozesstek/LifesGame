import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../ui/pixel_art.dart';

/// Das Bild der Truhe — dieselbe wie die Tagestruhe (Raven fc6).
const String beuteTruhe = 'assets/Items/Truhe.webp';

/// Wie die Beute des Wächters aufgeht (ADR-0048).
///
/// Die Truhe wackelt und platzt auf, ein Leuchten in der Farbe der
/// Seltenheit, und das Stück springt heraus. Danach blenden [details]
/// ein. Bis zum 23.12.2026 flog vorher ein Schlüssel ins Schloss.
///
/// **Läuft einmal und hält an.** Sonst käme `pumpAndSettle` in Tests nie
/// zur Ruhe, und ein Blatt, das ewig zappelt, liest sich schlecht.
class LootReveal extends StatefulWidget {
  const LootReveal({
    required this.item,
    required this.glow,
    required this.details,
    this.onBurst,
    super.key,
  });

  /// Das Bild des Stücks.
  final Widget item;

  /// Die Farbe der Seltenheit.
  final Color glow;

  /// Name, Seltenheit, Werte — sie blenden am Ende ein.
  final Widget details;

  /// Im Moment, in dem die Truhe aufplatzt — für den Klang.
  final VoidCallback? onBurst;

  /// Wie lange das Ganze dauert.
  static const Duration duration = Duration(milliseconds: 1100);

  @override
  State<LootReveal> createState() => _LootRevealState();
}

class _LootRevealState extends State<LootReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: LootReveal.duration,
  );
  bool _geplatzt = false;

  /// Wann die Truhe aufplatzt, als Anteil der Dauer.
  static const double _burst = 0.25;

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      if (!_geplatzt && _c.value >= _burst) {
        _geplatzt = true;
        widget.onBurst?.call();
      }
    });
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Wie weit [t] zwischen [von] und [bis] ist, 0 bis 1.
  static double _phase(double t, double von, double bis) =>
      ((t - von) / (bis - von)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value;
        final b = _burst;

        // Die Truhe: wackeln kurz vor dem Aufplatzen, dann weg.
        final wackeln = _phase(t, b * 0.7, b);
        final auf = _phase(t, b, b + 0.12);
        final versatz = math.sin(wackeln * math.pi * 8) * 4 * (1 - auf);

        // Das Leuchten und das Stück.
        final leuchten = _phase(t, b, b + 0.3);
        final stueck = Curves.elasticOut.transform(_phase(t, b, 0.95));
        final details = _phase(t, 0.8, 1);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              height: 130,
              width: 200,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: <Widget>[
                  // Ein Kreis in der Farbe der Seltenheit, der aufgeht und
                  // stehen bleibt — wie weit, sagt, wie selten.
                  if (leuchten > 0)
                    Opacity(
                      opacity: (1 - leuchten * 0.5).clamp(0.0, 1.0),
                      child: Container(
                        width: 40 + 110 * leuchten,
                        height: 40 + 110 * leuchten,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: <Color>[
                              widget.glow.withValues(alpha: 0.8),
                              widget.glow.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (auf < 1)
                    Transform.translate(
                      offset: Offset(versatz, 0),
                      child: Opacity(
                        opacity: 1 - auf,
                        child: Transform.scale(
                          scale: 1 + auf * 0.4,
                          child: const PixelArt(
                            assetPath: beuteTruhe,
                            side: 76,
                            fallback: Icon(Icons.inventory_2, size: 60),
                          ),
                        ),
                      ),
                    ),
                  if (stueck > 0)
                    Transform.translate(
                      offset: Offset(0, 24 * (1 - stueck)),
                      child: Transform.scale(
                        scale: 0.3 + 0.7 * stueck,
                        child: widget.item,
                      ),
                    ),
                ],
              ),
            ),
            Opacity(opacity: details, child: widget.details),
          ],
        );
      },
    );
  }
}
