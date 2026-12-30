import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:action_combat/action_combat.dart';
import 'package:flutter/material.dart';

import 'action_sprites.dart';

/// **Licht und Dunkel in der Grube** (10.12.2026, Frederik: „mach 1 und 2“).
///
/// Die Grube ist abgedunkelt, hell ist es nur um den Helden und unter den
/// Fackeln an den Wänden. **Nur Bild**: Kein Gegner versteckt sich, das
/// Dunkel lässt alles erkennbar ([dunkel] ist bewusst nicht schwarz), und
/// Ankündigungen, Geschosse und Zahlen liegen darüber.
class GrubeLicht {
  GrubeLicht(Level level) : fackeln = fackelnIn(level);

  /// Wie dunkel es fern jeden Lichts ist, 0 bis 1.
  static const double dunkel = 0.72;

  /// Wie weit das Licht des Helden reicht, in Punkten der Welt.
  static const double heldRadius = 200;

  /// Wie weit eine Fackel leuchtet.
  static const double fackelRadius = 170;

  /// Jede wievielte Wand mit Boden davor trägt eine Fackel.
  static const int fackelAbstand = 11;

  /// Wo Fackeln hängen, als Mitte ihres Feldes — einmal je Karte gerechnet.
  final List<Offset> fackeln;

  /// Fackeln hängen an Wänden, unter denen Boden liegt — der Seite, die man
  /// von oben sieht. Welche, entscheidet das Feld selbst, damit dieselbe
  /// Karte immer dieselben Fackeln hat.
  static List<Offset> fackelnIn(Level level) {
    const feld = ActionBalance.tileSize;
    final ergebnis = <Offset>[];
    for (var y = 0; y < level.height - 1; y++) {
      for (var x = 0; x < level.width; x++) {
        if (level.tileAt(x, y) != Tile.wand) continue;
        if (level.tileAt(x, y + 1) == Tile.wand) continue;
        if ((x * 7 + y * 13) % fackelAbstand != 0) continue;
        ergebnis.add(Offset((x + 0.5) * feld, (y + 0.5) * feld));
      }
    }
    return ergebnis;
  }

  /// Flackern einer Fackel, 0,85 bis 1 — jede in ihrem eigenen Takt.
  static double flackern(int i, double zeit) {
    final a = math.sin(zeit * 9.1 + i * 1.7);
    final b = math.sin(zeit * 13.7 + i * 2.3);
    return 0.925 + 0.075 * (a * 0.6 + b * 0.4);
  }

  /// Malt die Fackeln selbst, auf der Wand — unter dem Dunkel.
  void zeichneFackeln(
    Canvas canvas,
    Rect sichtbar,
    double zeit, {
    GrubeBilder? bilder,
  }) {
    for (var i = 0; i < fackeln.length; i++) {
      final f = fackeln[i];
      if (!sichtbar.inflate(fackelRadius).contains(f)) continue;
      final fl = flackern(i, zeit);
      // Frederiks Fackel; ohne Bild die gemalte.
      if (bilder?.drawFackel(canvas, f, ActionBalance.tileSize, fl) ?? false) {
        continue;
      }
      // Halter
      canvas.drawRect(
        Rect.fromCenter(center: f.translate(0, 6), width: 4, height: 10),
        Paint()..color = const Color(0xFF4A3424),
      );
      // Flamme in drei Stufen, auf dem Raster von 2 Punkten.
      final h = 4 + 2 * (fl * 4).roundToDouble() / 2;
      _pixel(canvas, f.translate(0, -h / 2), 8, h + 2, const Color(0xFFE8782A));
      _pixel(canvas, f.translate(0, -h / 2 + 2), 4, h, const Color(0xFFFFC857));
      _pixel(canvas, f.translate(0, 0), 2, 4, const Color(0xFFFFF4D6));
    }
  }

  static void _pixel(Canvas c, Offset mitte, double b, double h, Color f) {
    c.drawRect(
      Rect.fromCenter(center: mitte, width: b, height: h),
      Paint()..color = f,
    );
  }

  /// Das Dunkel über dem, was [sichtbar] ist, mit Löchern für jedes Licht.
  ///
  /// Eine Ebene je Bild: erst schwarz, dann schneiden die Lichter
  /// (`dstOut`) weich hinein. Dazu ein warmer Schein über jeder Fackel.
  void zeichneDunkel(
    Canvas canvas,
    Rect sichtbar, {
    required Offset held,
    required double zeit,
  }) {
    final flaeche = sichtbar.inflate(8);
    canvas.saveLayer(flaeche, Paint());
    canvas.drawRect(
      flaeche,
      Paint()..color = Colors.black.withValues(alpha: dunkel),
    );
    _loch(canvas, held, heldRadius, 1);
    for (var i = 0; i < fackeln.length; i++) {
      final f = fackeln[i];
      if (!flaeche.inflate(fackelRadius).contains(f)) continue;
      _loch(canvas, f + _schein, fackelRadius * flackern(i, zeit), 0.9);
    }
    canvas.restore();

    // Warmes Licht obenauf, nur unter den Fackeln.
    for (var i = 0; i < fackeln.length; i++) {
      final f = fackeln[i];
      if (!flaeche.inflate(fackelRadius).contains(f)) continue;
      final r = fackelRadius * 0.8 * flackern(i, zeit);
      final m = f + _schein;
      canvas.drawCircle(
        m,
        r,
        Paint()
          ..shader = ui.Gradient.radial(m, r, <Color>[
            const Color(0xFFE8782A).withValues(alpha: 0.16),
            const Color(0xFFE8782A).withValues(alpha: 0),
          ]),
      );
    }
  }

  /// Das Licht einer Fackel fällt auf den Boden davor, nicht auf den Fels.
  static const Offset _schein = Offset(0, ActionBalance.tileSize * 1.2);

  static void _loch(Canvas c, Offset mitte, double r, double staerke) {
    c.drawCircle(
      mitte,
      r,
      Paint()
        ..blendMode = BlendMode.dstOut
        ..shader = ui.Gradient.radial(
          mitte,
          r,
          <Color>[
            Colors.black.withValues(alpha: staerke),
            Colors.black.withValues(alpha: staerke * 0.85),
            Colors.black.withValues(alpha: 0),
          ],
          const <double>[0, 0.45, 1],
        ),
    );
  }
}

/// **Was liegen bleibt**: Ein gefallener Gegner lässt einen Fleck zurück,
/// der nach [lebt] Sekunden verblasst. Am Ende sieht man, wo gekämpft
/// wurde. Nur Bild.
class Flecken {
  /// So lange liegt ein Fleck, die letzten [verblasst] Sekunden blasser.
  static const double lebt = 28;
  static const double verblasst = 6;

  /// Mehr liegen nie — der älteste geht zuerst.
  static const int hoechstens = 60;

  final List<Fleck> _flecken = <Fleck>[];
  int _wurf = 0;

  List<Fleck> get alle => List<Fleck>.unmodifiable(_flecken);

  void fallen(Vec2 at, EnemyKind kind) {
    if (_flecken.length >= hoechstens) _flecken.removeAt(0);
    _flecken.add(Fleck.aus(Offset(at.x, at.y), kind, _wurf++));
  }

  void update(double dt) {
    for (final f in _flecken) {
      f.alter += dt;
    }
    _flecken.removeWhere((f) => f.alter >= lebt);
  }

  void zeichne(Canvas canvas, Rect sichtbar) {
    final paint = Paint();
    for (final f in _flecken) {
      if (!sichtbar.inflate(48).contains(f.mitte)) continue;
      final deckkraft = f.deckkraft;
      if (deckkraft <= 0) continue;
      for (final (rect, hell) in f.kleckse) {
        paint.color = (hell ? f.hell : f.farbe).withValues(
          alpha: 0.75 * deckkraft,
        );
        canvas.drawRect(rect, paint);
      }
    }
  }
}

/// Ein Fleck: Farbe nach Art, Form aus Würfeln auf einem Raster von
/// 4 Punkten, damit er zum Pixelboden passt.
class Fleck {
  Fleck._(this.mitte, this.farbe, this.hell, this.kleckse);

  factory Fleck.aus(Offset mitte, EnemyKind kind, int wurf) {
    final (farbe, hell, groesse) = farbenFuer(kind);
    final zufall = math.Random(wurf * 7919 + 17);
    const raster = 4.0;
    final kleckse = <(Rect, bool)>[];
    final teile = 4 + (groesse * 3).round();
    for (var i = 0; i < teile; i++) {
      final winkel = zufall.nextDouble() * math.pi * 2;
      final weit = zufall.nextDouble() * 10 * groesse;
      final b = (2 + zufall.nextInt(3)) * raster * groesse.clamp(0.6, 1.6);
      final x = ((mitte.dx + math.cos(winkel) * weit) / raster).round();
      final y = ((mitte.dy + math.sin(winkel) * weit * 0.6) / raster).round();
      kleckse.add((
        Rect.fromCenter(
          center: Offset(x * raster, y * raster),
          width: (b / raster).roundToDouble() * raster,
          height: (b * 0.6 / raster).ceilToDouble() * raster,
        ),
        i == 0,
      ));
    }
    // Spritzer daneben, einzelne Punkte.
    for (var i = 0; i < 3 + zufall.nextInt(3); i++) {
      final winkel = zufall.nextDouble() * math.pi * 2;
      final weit = (14 + zufall.nextDouble() * 10) * groesse;
      final x = ((mitte.dx + math.cos(winkel) * weit) / raster).round();
      final y = ((mitte.dy + math.sin(winkel) * weit * 0.6) / raster).round();
      kleckse.add((
        Rect.fromLTWH(x * raster, y * raster, raster, raster),
        false,
      ));
    }
    return Fleck._(mitte, farbe, hell, kleckse);
  }

  final Offset mitte;
  final Color farbe;
  final Color hell;
  final List<(Rect, bool)> kleckse;
  double alter = 0;

  double get deckkraft {
    final rest = Flecken.lebt - alter;
    if (rest <= 0) return 0;
    return (rest / Flecken.verblasst).clamp(0.0, 1.0);
  }

  /// Welche Farbe der Fleck einer Art trägt, ein hellerer Ton für die
  /// Mitte, und wie gross er ist.
  static (Color, Color, double) farbenFuer(EnemyKind kind) => switch (kind) {
    EnemyKind.schleim || EnemyKind.schleimling => (
      const Color(0xFF3E7A2A),
      const Color(0xFF6FB04A),
      kind == EnemyKind.schleim ? 1.1 : 0.7,
    ),
    EnemyKind.kreischer ||
    EnemyKind.heiler => (const Color(0xFF5B3F6E), const Color(0xFF8A6AA0), 0.9),
    EnemyKind.strahler => (
      const Color(0xFF2E4A6E),
      const Color(0xFF5A7FA8),
      0.9,
    ),
    EnemyKind.flatterer => (
      const Color(0xFF4A1218),
      const Color(0xFF6E1E24),
      0.6,
    ),
    EnemyKind.brocken || EnemyKind.grimlock => (
      const Color(0xFF4A1218),
      const Color(0xFF7A2028),
      1.3,
    ),
    EnemyKind.endgegner => (
      const Color(0xFF4A1218),
      const Color(0xFF7A2028),
      1.8,
    ),
    _ => (const Color(0xFF4A1218), const Color(0xFF7A2028), 1.0),
  };
}
