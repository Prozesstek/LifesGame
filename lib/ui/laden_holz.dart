import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'druck.dart';
import 'holz.dart';

/// **Das Holz des Ladens** (Frederik, 30.12.2026: „der Laden kann in der
/// Holzoptik von vorher bleiben“). Die App ist sonst Stein und Metall
/// (ADR-0110); im Laden sind Schild, Knöpfe und Fächer aus Holz wie der
/// gemalte Raum, in dem sie stehen. Übernommen aus ADR-0099.
abstract final class LadenHolz {
  /// Legt die Holzknöpfe unter alles, was in [child] steht.
  static Widget knoepfe({required Widget child}) => Builder(
    builder: (context) {
      final thema = Theme.of(context);
      return Theme(
        data: thema.copyWith(
          filledButtonTheme: FilledButtonThemeData(
            style: Holz.buttonStyle().copyWith(backgroundBuilder: _planke),
          ),
          iconButtonTheme: IconButtonThemeData(
            style: Holz.iconButtonStyle().copyWith(backgroundBuilder: _knopf),
          ),
        ),
        child: child,
      );
    },
  );

  static Widget _planke(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) => _flaeche(states, const PlankenMaler(), child);

  static Widget _knopf(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) => _flaeche(
    states,
    KnopfMaler(gedrueckt: states.contains(WidgetState.pressed)),
    child,
  );

  static Widget _flaeche(
    Set<WidgetState> states,
    CustomPainter maler,
    Widget? child,
  ) => DruckSkala(
    gedrueckt: states.contains(WidgetState.pressed),
    child: Opacity(
      opacity: states.contains(WidgetState.disabled) ? 0.45 : 1,
      child: CustomPaint(painter: maler, child: child),
    ),
  );
}

/// Die Töne des Holzes — auch für das Schild.
abstract final class HolzTon {
  static const Color kante = Color(0xFF130505);
  static const Color tief = Color(0xFF5D3A2B);
  static const Color schatten = Color(0xFF894D2D);
  static const Color holz = Color(0xFFA8602F);
  static const Color licht = Color(0xFFC0803C);
  static const Color glanz = Color(0xFFDDA05A);
  static const Color messingHell = Color(0xFFF3DC95);
  static const Color messing = Color(0xFFC9A04A);
  static const Color messingTief = Color(0xFF6E5420);

  /// Die Maserung: lange, unregelmäßige Fasern, nie im Takt. Über 1,15 eine
  /// dunkle Faser, unter −1,45 eine helle.
  static double faser(int laengs, int quer) =>
      math.sin(laengs * 0.23 + quer * 2.1) +
      math.sin(laengs * 0.071 + quer * 5.3);
}

/// Ein Raster aus Bildpunkten, das sich auf eine Fläche malt.
abstract class _PixelMaler extends CustomPainter {
  const _PixelMaler(this.pixel);

  /// Logische Punkte je Bildpunkt.
  final double pixel;

  /// Die Farbe des Bildpunkts — null lässt ihn frei.
  Color? farbe(int x, int y, int w, int h);

  @override
  void paint(Canvas canvas, Size size) {
    final w = (size.width / pixel).round();
    final h = (size.height / pixel).round();
    if (w < 4 || h < 4) return;
    final pw = size.width / w, ph = size.height / h;
    final pfade = <Color, Path>{};
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final c = farbe(x, y, w, h);
        if (c == null) continue;
        (pfade[c] ??= Path()).addRect(
          Rect.fromLTWH(x * pw, y * ph, pw + 0.01, ph + 0.01),
        );
      }
    }
    final p = Paint()..isAntiAlias = false;
    pfade.forEach((c, pfad) => canvas.drawPath(pfad, p..color = c));
  }
}

/// **Die Planke** — Hintergrund jedes Hauptknopfs und des Schilds: ein
/// Brett mit abgeschrägten Ecken, langer Maserung und je Ende einem
/// Messingnagel.
class PlankenMaler extends _PixelMaler {
  const PlankenMaler({double pixel = 2}) : super(pixel);

  @override
  Color? farbe(int x, int y, int w, int h) {
    final l = x, r = w - 1 - x, o = y, u = h - 1 - y;
    // Abgeschrägte Ecken, zwei Bildpunkte.
    if (math.min(l, r) + math.min(o, u) < 2) return null;
    if (l == 0 || r == 0 || o == 0 || u == 0) return HolzTon.kante;
    if (math.min(l, r) + math.min(o, u) == 2) return HolzTon.kante;
    // Nägel an beiden Enden, in der Mitte der Höhe.
    final mitteY = h ~/ 2;
    for (final nx in <int>[3, w - 5]) {
      if (x == nx && y == mitteY - 1) return HolzTon.messingHell;
      if ((x == nx + 1 && y == mitteY - 1) || (x == nx && y == mitteY)) {
        return HolzTon.messing;
      }
      if (x == nx + 1 && y == mitteY) return HolzTon.messingTief;
    }
    // Licht oben, Schatten unten, die Enden etwas dunkler.
    if (o == 1) return HolzTon.glanz;
    if (u == 1) return HolzTon.tief;
    if (u == 2) return HolzTon.schatten;
    if (l == 1 || r == 1) return HolzTon.schatten;
    // Ruhiger als am Rahmen: Auf einer Planke steht Schrift.
    final f = HolzTon.faser(x, y);
    if (f > 1.55) return HolzTon.schatten;
    if (f < -1.75) return HolzTon.glanz;
    return y < h / 2 ? HolzTon.licht : HolzTon.holz;
  }

  @override
  bool shouldRepaint(PlankenMaler alt) => alt.pixel != pixel;
}

/// **Der Knopf** — ein Holzklotz mit abgeschrägten Ecken. Gedrückt dreht
/// sich das Licht um: oben links Schatten, unten rechts Glanz.
class KnopfMaler extends _PixelMaler {
  const KnopfMaler({this.gedrueckt = false, double pixel = 3}) : super(pixel);

  final bool gedrueckt;

  @override
  Color? farbe(int x, int y, int w, int h) {
    final l = x, r = w - 1 - x, o = y, u = h - 1 - y;
    if (math.min(l, r) + math.min(o, u) < 2) return null;
    if (l == 0 || r == 0 || o == 0 || u == 0) return HolzTon.kante;
    if (math.min(l, r) + math.min(o, u) == 2) return HolzTon.kante;
    final obenLinks = o == 1 || l == 1;
    final untenRechts = u == 1 || r == 1;
    if (obenLinks && !untenRechts) {
      return gedrueckt ? HolzTon.tief : HolzTon.glanz;
    }
    if (untenRechts && !obenLinks) {
      return gedrueckt ? HolzTon.licht : HolzTon.tief;
    }
    if (u == 2 || r == 2) return gedrueckt ? HolzTon.holz : HolzTon.schatten;
    final f = HolzTon.faser(x * 3, y);
    if (f > 1.3) return HolzTon.schatten;
    return gedrueckt ? HolzTon.schatten : HolzTon.holz;
  }

  @override
  bool shouldRepaint(KnopfMaler alt) =>
      alt.gedrueckt != gedrueckt || alt.pixel != pixel;
}

/// **Der Holzrahmen auf Gehrung** — gemalt, nicht gedehnt.
///
/// Vier Leisten als Trapeze, die in den Ecken schräg auf 45° aneinander
/// stoßen, wie bei einem Bilderrahmen. Licht von oben links. Jeder
/// Bildpunkt wird für die jeweilige Größe ausgerechnet; die Details
/// (Splitter, Astlöcher, Moos) setzt ein Zufall, dessen Startwert
/// aus der Größe kommt — jede Karte anders, aber bei jedem Bild gleich.
class GehrungsMaler extends CustomPainter {
  const GehrungsMaler({this.pixel = 1, this.mitte});

  /// Logische Punkte je Bildpunkt — 1 für Karten, 2 für Dialoge.
  final double pixel;

  /// Womit die Mitte gefüllt wird; null lässt sie frei.
  final Color? mitte;

  /// Breite einer Leiste in Bildpunkten.
  static const int breite = 12;

  // Grün für das Moos.
  static const Color _gHell = Color(0xFF9AD25E);
  static const Color _gMitte = Color(0xFF4F9440);
  static const Color _gTief = Color(0xFF2C5A2A);

  /// Ausgerechnete Rahmen, je Größe in Bildpunkten — **als kleines
  /// Bild, ein Bildpunkt ein Pixel** (18.12.2026). Vorher lag jeder Rahmen
  /// als Pfade aus Tausenden Rechtecken da, und die wurden in jedem Bild neu
  /// gerastert: Im Rucksack mit 65 Stücken ruckelte das Rollen, im Browser
  /// am meisten. Jetzt ist ein Rahmen ein `drawImageRect`. Höchstens
  /// [_merkGrenze] Einträge, die ältesten fliegen zuerst.
  static final Map<(int, int), ui.Image> _gemerkt = <(int, int), ui.Image>{};
  static const int _merkGrenze = 64;

  @override
  void paint(Canvas canvas, Size size) {
    final w = (size.width / pixel).round();
    final h = (size.height / pixel).round();
    if (w <= 2 * breite + 8 || h <= 2 * breite + 8) return;
    final pw = size.width / w;
    final ph = size.height / h;

    if (mitte case final m?) {
      canvas.drawRect(
        Rect.fromLTRB(
          breite * pw,
          breite * ph,
          size.width - breite * pw,
          size.height - breite * ph,
        ),
        Paint()..color = m,
      );
    }
    final schluessel = (w, h);
    final bild = _gemerkt.remove(schluessel) ?? _rechne(w, h);
    _gemerkt[schluessel] = bild;
    if (_gemerkt.length > _merkGrenze) _gemerkt.remove(_gemerkt.keys.first);

    canvas.drawImageRect(
      bild,
      Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      Offset.zero & size,
      Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false,
    );
  }

  /// Wie viele Rahmen gerade ausgerechnet bereitliegen — für Tests.
  @visibleForTesting
  static int get gemerkt => _gemerkt.length;

  /// Alle Bildpunkte eines Rahmens der Größe [w] × [h]: erst das Holz,
  /// dann die Details, zuletzt die Eckbeschläge obenauf.
  _Bild _bild(int w, int h) {
    final bild = _Bild(w, h);
    _holzMalen(bild);
    final zufall = math.Random(w * 7919 + h * 104729);
    _splitter(bild, zufall);
    _aeste(bild, zufall);
    _moos(bild, zufall);
    _ecken(bild);
    return bild;
  }

  /// Malt den Rahmen einmal in ein Bild von [w] × [h] Pixeln.
  ui.Image _rechne(int w, int h) {
    final bild = _bild(w, h);
    final pfade = <Color, Path>{};
    bild.jeder(
      (x, y, c) =>
          (pfade[c] ??= Path())
            ..addRect(Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1)),
    );
    final aufnahme = ui.PictureRecorder();
    final leinwand = Canvas(aufnahme);
    final farbe = Paint()..isAntiAlias = false;
    for (final MapEntry(key: c, value: p) in pfade.entries) {
      leinwand.drawPath(p, farbe..color = c);
    }
    final bildchen = aufnahme.endRecording();
    final ergebnis = bildchen.toImageSync(w, h);
    bildchen.dispose();
    return ergebnis;
  }

  /// Die Farbe des Bildpunkts [x], [y] in einem Rahmen der Größe [w] × [h]
  /// — null, wenn dort nichts liegt. Für Tests.
  @visibleForTesting
  Color? farbeBei(int w, int h, int x, int y) => _bild(w, h).bei(x, y);

  // ---- Grundholz ----------------------------------------------------------

  void _holzMalen(_Bild b) {
    for (var y = 0; y < b.h; y++) {
      for (var x = 0; x < b.w; x++) {
        final l = x, r = b.w - 1 - x, o = y, u = b.h - 1 - y;
        final quer = math.min(math.min(l, r), math.min(o, u));
        if (quer >= breite) {
          if (x < b.w - breite) x = b.w - breite - 1;
          continue;
        }
        b.setze(x, y, _leiste(l, r, o, u, quer));
      }
    }
  }

  Color _leiste(int l, int r, int o, int u, int quer) {
    final String seite;
    final int laengs;
    if (o == quer && o <= l && o <= r) {
      seite = 'o';
      laengs = l;
    } else if (u == quer && u <= l && u <= r) {
      seite = 'u';
      laengs = l + 7;
    } else if (l == quer) {
      seite = 'l';
      laengs = o + 3;
    } else {
      seite = 'r';
      laengs = o + 11;
    }
    final hell = seite == 'o' || seite == 'l';
    final glanz = HolzTon.glanz;
    final licht = HolzTon.licht;
    final holz = HolzTon.holz;
    final schatten = HolzTon.schatten;
    final tief = HolzTon.tief;

    if (quer == 0 || quer == breite - 1) return HolzTon.kante;
    final ecke = math.min(l, r) < breite && math.min(o, u) < breite;
    if (ecke && math.min(l, r) == math.min(o, u)) return tief;
    if (quer == 1) return hell ? glanz : schatten;
    if (quer == breite - 2) return hell ? schatten : tief;

    final faser =
        math.sin(laengs * 0.23 + quer * 2.1) +
        math.sin(laengs * 0.071 + quer * 5.3);
    final grund = switch (seite) {
      'o' => licht,
      'l' => holz,
      _ => schatten,
    };
    if (faser > 1.15) return hell ? schatten : tief;
    if (faser < -1.45) return hell ? glanz : holz;
    return grund;
  }

  // ---- Details ------------------------------------------------------------

  /// Eine Stelle auf einer Leiste: Seite 0 oben, 1 rechts, 2 unten,
  /// 3 links; `laengs` ab der Ecke, `quer` von außen.
  (int, int) _auf(_Bild b, int seite, int laengs, int quer) => switch (seite) {
    0 => (laengs, quer),
    1 => (b.w - 1 - quer, laengs),
    2 => (laengs, b.h - 1 - quer),
    _ => (quer, laengs),
  };

  int _laenge(_Bild b, int seite) => seite.isEven ? b.w : b.h;

  /// Splitter an der Außenkante und kurze Risse ins Holz.
  void _splitter(_Bild b, math.Random z) {
    for (var i = 0; i < 3; i++) {
      final seite = z.nextInt(4);
      final a = breite + 6 + z.nextInt(_laenge(b, seite) - 2 * breite - 12);
      // Die Ecke fehlt: außen zwei Punkte, eine Reihe tiefer einer; die
      // neue Kante wird dunkel.
      for (final (dl, dq) in <(int, int)>[(0, 0), (1, 0), (0, 1)]) {
        final (x, y) = _auf(b, seite, a + dl, dq);
        b.loesche(x, y);
      }
      for (final (dl, dq) in <(int, int)>[(-1, 0), (2, 0), (1, 1), (0, 2)]) {
        final (x, y) = _auf(b, seite, a + dl, dq);
        b.setze(x, y, HolzTon.kante);
      }
      // Manchmal läuft ein Riss weiter ins Holz.
      if (z.nextBool()) {
        for (var q = 3; q < 6; q++) {
          final (x, y) = _auf(b, seite, a + (q - 3), q);
          b.setze(x, y, HolzTon.tief);
        }
      }
    }
  }

  /// Ein oder zwei Astlöcher: dunkler Kern, ein Ring, Licht oben, und
  /// die Fasern weichen ihm aus.
  void _aeste(_Bild b, math.Random z) {
    for (var i = 0; i < 1 + z.nextInt(2); i++) {
      final seite = z.nextInt(4);
      final a = breite + 6 + z.nextInt(_laenge(b, seite) - 2 * breite - 14);
      for (final (dl, dq, c) in <(int, int, Color)>[
        // Ring
        (-1, 4, HolzTon.schatten),
        (0, 3, HolzTon.schatten),
        (1, 3, HolzTon.schatten),
        (2, 4, HolzTon.schatten),
        (2, 5, HolzTon.schatten),
        (2, 6, HolzTon.tief),
        (1, 7, HolzTon.tief),
        (0, 7, HolzTon.tief),
        (-1, 6, HolzTon.tief),
        (-1, 5, HolzTon.schatten),
        // Kern
        (0, 4, HolzTon.tief),
        (1, 4, HolzTon.tief),
        (0, 5, HolzTon.kante),
        (1, 5, HolzTon.tief),
        (0, 6, HolzTon.tief), (1, 6, HolzTon.tief),
        // Licht oben am Rand
        (0, 2, HolzTon.glanz), (1, 2, HolzTon.glanz),
        // Fasern, die ausweichen
        (-3, 3, HolzTon.schatten),
        (-2, 2, HolzTon.schatten),
        (3, 2, HolzTon.schatten),
        (4, 3, HolzTon.schatten),
        (-3, 8, HolzTon.schatten),
        (4, 8, HolzTon.schatten),
      ]) {
        final (x, y) = _auf(b, seite, a + dl, dq);
        b.setze(x, y, c);
      }
    }
  }

  /// Moos in den unteren Ecken — wo sich Feuchtigkeit sammelt: dicht am
  /// Boden, dünner nach oben, ein Stück die Seitenleiste hoch.
  void _moos(_Bild b, math.Random z) {
    for (final links in <bool>[true, false]) {
      for (var i = 0; i < 26; i++) {
        final dx = z.nextInt(14);
        final dy = z.nextInt(9);
        // Je weiter von der Ecke, desto seltener.
        if (dx + 2 * dy > 14 || z.nextDouble() < (dx + dy) / 22) continue;
        // Neben dem Eckbeschlag, sonst läge es darunter.
        final x = links ? breite + dx : b.w - 1 - breite - dx;
        final y = b.h - 2 - dy;
        final c = dy == 0
            ? _gTief
            : z.nextInt(3) == 0
            ? _gHell
            : _gMitte;
        b.setze(x, y, c);
      }
    }
  }

  /// Die Ecken: ein L-förmiger Beschlag über der Fuge, mit zwei
  /// Messingnieten.
  void _ecken(_Bild b) {
    final hell = HolzTon.messingHell;
    final mitte = HolzTon.messing;
    final tief = HolzTon.messingTief;
    // Das L in der Ecke oben links, für die anderen gespiegelt.
    const arm = 11, dick = 4;
    for (final (sx, sy) in <(bool, bool)>[
      (false, false),
      (true, false),
      (false, true),
      (true, true),
    ]) {
      int px(int x) => sx ? b.w - 1 - x : x;
      int py(int y) => sy ? b.h - 1 - y : y;
      for (var y = 0; y <= arm; y++) {
        for (var x = 0; x <= arm; x++) {
          final imL = (y <= dick && x <= arm) || (x <= dick && y <= arm);
          if (!imL) continue;
          final rand =
              x == 0 ||
              y == 0 ||
              x == arm ||
              y == arm ||
              (x > dick && y == dick) ||
              (y > dick && x == dick);
          final c = rand
              ? HolzTon.kante
              : (x == 1 || y == 1)
              ? hell
              : (x == dick - 1 || y == dick - 1)
              ? tief
              : mitte;
          b.setze(px(x), py(y), c);
        }
      }
      // Zwei Nieten, eine je Arm.
      for (final (nx, ny) in <(int, int)>[(8, 2), (2, 8)]) {
        b.setze(px(nx), py(ny), hell);
        b.setze(px(nx + 1), py(ny), tief);
        b.setze(px(nx), py(ny + 1), tief);
      }
    }
  }

  @override
  bool shouldRepaint(GehrungsMaler alt) =>
      alt.pixel != pixel || alt.mitte != mitte;
}

/// Die Bildpunkte des Rahmens, bevor sie gemalt werden.
class _Bild {
  _Bild(this.w, this.h) : _p = List<Color?>.filled(w * h, null);

  final int w, h;
  final List<Color?> _p;

  void setze(int x, int y, Color c) {
    if (x < 0 || y < 0 || x >= w || y >= h) return;
    _p[y * w + x] = c;
  }

  void loesche(int x, int y) {
    if (x < 0 || y < 0 || x >= w || y >= h) return;
    _p[y * w + x] = null;
  }

  Color? bei(int x, int y) => _p[y * w + x];

  void jeder(void Function(int x, int y, Color c) tu) {
    for (var i = 0; i < _p.length; i++) {
      final c = _p[i];
      if (c != null) tu(i % w, i ~/ w, c);
    }
  }
}
