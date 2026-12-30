import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gear/gear.dart';

import '../gear/widgets/rarity_badge.dart';
import 'dauer.dart';

/// **Was ein Stück Ausrüstung an Licht zeigt** (ADR-0110):
///
/// - ab Selten zieht **einmal** ein Lichtstreif darüber, wenn es erscheint;
/// - Legendäres lässt **dauerhaft** goldene Partikel aufsteigen — als
///   einzige Seltenheit, sonst wäre es keine Auszeichnung mehr.
///
/// Nimmt keinen Tipp an. In Tests still ([lebt]), und wer Bewegung am Gerät
/// abgeschaltet hat, sieht nur das Stück.
///
/// **Nicht im Rucksack**: Dort liegen bis zu sechzig Stücke, und zwanzig
/// funkelnde sagen nicht mehr, welches besonders ist.
class ItemGlanz extends StatefulWidget {
  const ItemGlanz({
    required this.seltenheit,
    required this.child,
    this.streif = true,
    super.key,
  });

  /// Null für einen leeren Platz — dann nur das Kind.
  final GearRarity? seltenheit;

  /// Ob beim Erscheinen ein Lichtstreif darüberzieht.
  final bool streif;

  final Widget child;

  /// In Tests aus: Partikel ohne Ende ließen `pumpAndSettle` nie zur Ruhe
  /// kommen.
  static bool lebt = true;

  /// Ab welcher Seltenheit der Streif zieht.
  static bool hatStreif(GearRarity? s) =>
      s != null && s.index >= GearRarity.rare.index;

  /// Welche Seltenheit sich dauerhaft bewegt.
  static bool hatFunken(GearRarity? s) => s == GearRarity.legendary;

  @override
  State<ItemGlanz> createState() => _ItemGlanzState();
}

class _ItemGlanzState extends State<ItemGlanz>
    with SingleTickerProviderStateMixin {
  late final AnimationController _streif;
  bool _begonnen = false;

  @override
  void initState() {
    super.initState();
    _streif = AnimationController(vsync: this, duration: Dauer.moment);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_begonnen) return;
    _begonnen = true;
    _ziehe();
  }

  @override
  void didUpdateWidget(ItemGlanz alt) {
    super.didUpdateWidget(alt);
    if (alt.seltenheit != widget.seltenheit) _ziehe();
  }

  bool get _ruhig =>
      !ItemGlanz.lebt ||
      (MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  void _ziehe() {
    if (_ruhig || !widget.streif || !ItemGlanz.hatStreif(widget.seltenheit)) {
      return;
    }
    unawaited(_streif.forward(from: 0));
  }

  @override
  void dispose() {
    _streif.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Verdeckt ein anderer Bildschirm diesen, ruht auch der Takt.
    final funkelt =
        !_ruhig &&
        ItemGlanz.hatFunken(widget.seltenheit) &&
        TickerMode.valuesOf(context).enabled;
    // **Die Hülle steht immer** (`gotchas.md`), sonst baute sich das Kind
    // beim Wechsel neu.
    return Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            // Eigene Ebene: Der Glanz malt oft, das Stück darunter nicht.
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _GlanzMaler(
                  streif: _streif,
                  funken: funkelt ? _Takt.gemeinsam : null,
                  farbe: RarityBadge.colorOnDarkOf(
                    widget.seltenheit ?? GearRarity.legendary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// **Ein Takt für alle Legendären**, höchstens fünfzehn Bilder je Sekunde.
/// Er läuft nur, solange jemand zuhört.
class _Takt extends ChangeNotifier {
  _Takt._();

  static final _Takt gemeinsam = _Takt._();

  static const Duration _bild = Duration(milliseconds: 66);

  Timer? _wecker;
  final Stopwatch _uhr = Stopwatch();

  double get sekunden => _uhr.elapsedMilliseconds / 1000;

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _uhr.start();
    _wecker ??= Timer.periodic(_bild, (_) => notifyListeners());
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (hasListeners) return;
    _wecker?.cancel();
    _wecker = null;
    _uhr.stop();
  }
}

class _GlanzMaler extends CustomPainter {
  _GlanzMaler({required this.streif, required this.funken, required this.farbe})
    : super(repaint: Listenable.merge(<Listenable?>[streif, funken]));

  final Animation<double> streif;
  final _Takt? funken;
  final Color farbe;

  static const int _anzahl = 12;

  /// Ein Funke ist ein Quadrat, wie die Bildpunkte des Stücks.
  static const double _pixel = 2;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    if (funken case final takt?) _funken(canvas, size, takt.sekunden);
    if (streif.isAnimating) _streif(canvas, size, streif.value);
    canvas.restore();
  }

  void _streif(Canvas canvas, Size size, double t) {
    final breite = size.width * 0.34;
    final x = -breite + (size.width + 2 * breite) * t;
    final band = Rect.fromLTWH(
      -breite / 2,
      -size.height,
      breite,
      size.height * 3,
    );
    canvas
      ..save()
      ..translate(x, 0)
      ..rotate(0.24)
      ..drawRect(
        band,
        Paint()
          ..shader = const LinearGradient(
            colors: <Color>[
              Color(0x00FFFFFF),
              Color(0x4DFFFFFF),
              Color(0x00FFFFFF),
            ],
          ).createShader(band),
      )
      ..restore();
  }

  void _funken(Canvas canvas, Size size, double t) {
    final zufall = math.Random(7);
    final stift = Paint()..isAntiAlias = false;
    for (var i = 0; i < _anzahl; i++) {
      final x0 = zufall.nextDouble();
      final tempo = 0.18 + 0.2 * zufall.nextDouble();
      final weg = (t * tempo + zufall.nextDouble()) % 1;
      stift.color = farbe.withValues(alpha: math.sin(weg * math.pi) * 0.9);
      canvas.drawRect(
        Rect.fromLTWH(
          (size.width * (0.12 + 0.76 * x0) + math.sin(t * 2 + i) * 3)
              .roundToDouble(),
          (size.height * (1 - weg * 0.95)).roundToDouble(),
          _pixel,
          _pixel,
        ),
        stift,
      );
    }
  }

  @override
  bool shouldRepaint(_GlanzMaler alt) =>
      alt.funken != funken || alt.farbe != farbe || alt.streif != streif;
}
