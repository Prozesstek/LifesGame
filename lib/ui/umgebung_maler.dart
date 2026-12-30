import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'palette.dart';
import 'umgebung.dart';

/// Zeichnet die Orte aus `Umgebung` als Pixelbild: weit hinten hell und
/// dunstig, vorn dunkel. Alles gesät, damit ein Ort immer gleich aussieht.
class UmgebungMaler extends CustomPainter {
  const UmgebungMaler(this.ort);

  final Ort ort;

  /// So viele Punkte misst ein Bildpunkt — wie bei den gemalten Bildern.
  static const double raster = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final b = _Bild(
      canvas,
      (size.width / raster).ceil(),
      (size.height / raster).ceil(),
      math.Random(ort.index * 97 + 11),
    );
    b.himmel(sterne: ort == Ort.sternwarte ? 110 : 45);
    switch (ort) {
      case Ort.steinkreis:
        _steinkreis(b);
      case Ort.halle:
        _halle(b);
      case Ort.sternwarte:
        _sternwarte(b);
      case Ort.archiv:
        _archiv(b);
    }
    b.vignette(size);
  }

  void _steinkreis(_Bild b) {
    b
      ..mond(b.w * 74 ~/ 100, b.h * 41 ~/ 100, 9)
      ..berge(b.h * 50 ~/ 100, 26, _Ton.fern)
      ..berge(b.h * 58 ~/ 100, 16, _Ton.mittel)
      ..boden(b.h * 66 ~/ 100);
    for (final (x, unten, hoch, breit) in const <(int, int, int, int)>[
      (22, 69, 15, 7),
      (44, 67, 11, 5),
      (60, 67, 12, 5),
      (80, 69, 17, 7),
    ]) {
      b.stein(x, unten, hoch, breit, _Ton.mittel);
    }
    b
      ..stein(4, 84, 34, 15, _Ton.nah)
      ..stein(94, 88, 40, 17, _Ton.nah)
      ..stein(30, 97, 13, 11, _Ton.nah)
      ..gras();
  }

  void _halle(_Bild b) {
    b
      ..bogen(50, 34, 74, 17, _Ton.fern)
      ..boden(b.h * 74 ~/ 100, platten: true);
    for (final (x, oben, unten, breit, ton)
        in const <(int, int, int, int, _Ton)>[
          (30, 26, 76, 6, _Ton.fern),
          (70, 26, 76, 6, _Ton.fern),
          (18, 14, 82, 9, _Ton.mittel),
          (82, 40, 82, 9, _Ton.mittel),
          (2, 0, 95, 15, _Ton.nah),
          (98, 0, 95, 15, _Ton.nah),
        ]) {
      b.saeule(x, oben, unten, breit, ton);
    }
    b
      ..schale(17, 88)
      ..schale(83, 88);
  }

  void _sternwarte(_Bild b) {
    b
      ..ring(50, 34, 38, _Ton.fern)
      ..ring(50, 34, 25, _Ton.fern, flach: 0.45)
      ..ring(50, 34, 25, _Ton.fern, schmal: 0.45)
      ..kristall(50, 34, 4)
      ..berge(b.h * 66 ~/ 100, 12, _Ton.fern)
      ..boden(b.h * 76 ~/ 100, platten: true)
      ..saeule(14, 58, 82, 9, _Ton.mittel)
      ..saeule(86, 48, 82, 9, _Ton.mittel)
      ..saeule(50, 72, 82, 12, _Ton.mittel)
      ..saeule(0, 30, 97, 16, _Ton.nah)
      ..saeule(100, 62, 97, 16, _Ton.nah);
  }

  void _archiv(_Bild b) {
    b
      ..wand()
      ..bogen(50, 20, 60, 14, _Ton.fern)
      ..nischen(4, 26)
      ..nischen(74, 96)
      ..boden(b.h * 82 ~/ 100, platten: true)
      ..saeule(31, 0, 86, 7, _Ton.mittel)
      ..saeule(69, 0, 86, 7, _Ton.mittel)
      ..schale(50, 84);
  }

  @override
  bool shouldRepaint(UmgebungMaler alt) => alt.ort != ort;
}

/// Eine Entfernung: Licht, Körper, Schatten. Weiter weg ist alles heller
/// und einander ähnlicher — das macht die Tiefe.
enum _Ton {
  fern(Color(0xFF3B4870), Color(0xFF303A60), Color(0xFF283153)),
  mittel(Color(0xFF34436A), Color(0xFF232E4E), Color(0xFF1A223D)),
  nah(Color(0xFF2B3A5A), Color(0xFF151D33), Color(0xFF0D1323));

  const _Ton(this.licht, this.koerper, this.schatten);

  final Color licht;
  final Color koerper;
  final Color schatten;
}

/// Die Leinwand in Bildpunkten. **Orte nennen Prozent**, damit sie auf
/// jedem Handy sitzen; Dicken sind Bildpunkte.
class _Bild {
  _Bild(this._canvas, this.w, this.h, this._zufall);

  final Canvas _canvas;
  final int w;
  final int h;
  final math.Random _zufall;
  final Paint _farbe = Paint()..isAntiAlias = false;

  static const Color _oben = Color(0xFF17122E);
  static const Color _mitte = Color(0xFF1C2444);
  static const Color _dunst = Color(0xFF3A4672);
  static const Color _moos = Color(0xFF2F5A55);

  void r(num x, num y, num breit, num hoch, Color farbe) => _canvas.drawRect(
    Rect.fromLTWH(
      x * UmgebungMaler.raster,
      y * UmgebungMaler.raster,
      breit * UmgebungMaler.raster,
      hoch * UmgebungMaler.raster,
    ),
    _farbe..color = farbe,
  );

  int px(num prozent) => (w * prozent / 100).round();
  int py(num prozent) => (h * prozent / 100).round();

  void himmel({required int sterne}) {
    const baender = 14;
    final hoch = h * 0.72;
    r(0, 0, w, h, _oben);
    for (var i = 0; i < baender; i++) {
      final t = i / (baender - 1);
      final farbe = t < 0.55
          ? Color.lerp(_oben, _mitte, t / 0.55)!
          : Color.lerp(_mitte, _dunst, (t - 0.55) / 0.45)!;
      final y = (hoch * i / baender).round();
      r(0, y, w, h - y, farbe);
      // Der Übergang gerastert, wie im gemalten Pixelbild.
      if (i == 0) continue;
      for (var x = i % 2; x < w; x += 2) {
        r(x, y - 1, 1, 1, farbe);
      }
    }
    for (var i = 0; i < sterne; i++) {
      final hell = _zufall.nextDouble();
      r(
        _zufall.nextInt(w),
        _zufall.nextInt((h * 0.5).round()),
        1,
        1,
        const Color(0xFFD6DCFF).withValues(alpha: 0.2 + 0.6 * hell * hell),
      );
    }
  }

  void mond(int cx, int cy, int radius) {
    for (final (mehr, deckung) in const <(int, double)>[(9, .05), (5, .08)]) {
      _scheibe(cx, cy, radius + mehr, Palette.magie.withValues(alpha: deckung));
    }
    _scheibe(cx, cy, radius, const Color(0xFFB9C6E8));
    _scheibe(cx - 2, cy - 2, radius - 3, const Color(0xFFD5DEF5));
    for (final (dx, dy, g) in const <(int, int, int)>[
      (3, 1, 2),
      (-3, 3, 1),
      (1, -4, 1),
    ]) {
      _scheibe(cx + dx, cy + dy, g, const Color(0xFF9FAED6));
    }
  }

  void _scheibe(int cx, int cy, int radius, Color farbe) {
    for (var y = -radius; y <= radius; y++) {
      final halb = math.sqrt(radius * radius - y * y).round();
      r(cx - halb, cy + y, 2 * halb + 1, 1, farbe);
    }
  }

  void berge(int fuss, int hoehe, _Ton ton) {
    final a = _zufall.nextDouble() * 6;
    for (var x = 0; x < w; x++) {
      final welle =
          math.sin(x * 0.055 + a).abs() * 0.6 +
          math.sin(x * 0.17 + a * 2).abs() * 0.28 +
          _zufall.nextDouble() * 0.06;
      final oben = fuss - (hoehe * welle).round();
      r(x, oben, 1, h - oben, ton.koerper);
      r(x, oben, 1, 1 + _zufall.nextInt(2), ton.licht);
    }
  }

  void boden(int oben, {bool platten = false}) {
    r(0, oben, w, h - oben, _Ton.mittel.schatten);
    r(0, oben, w, 1, _Ton.fern.koerper);
    final tief = h - oben;
    for (var i = 1; i < 9; i++) {
      final y = oben + (tief * i * i / 81).round();
      if (platten) {
        r(0, y, w, 1, _Ton.nah.schatten);
        r(0, y + 1, w, 1, _Ton.mittel.koerper.withValues(alpha: 0.5));
        // Fugen laufen auf den Fluchtpunkt zu.
        for (var k = -7; k <= 7; k++) {
          final x = w / 2 + k * w * (0.07 + 0.16 * i / 9);
          r(
            x.round(),
            y,
            1,
            (tief * (2 * i + 1) / 81).ceil(),
            _Ton.nah.schatten,
          );
        }
      } else {
        for (var k = 0; k < 10; k++) {
          r(
            _zufall.nextInt(w),
            y + _zufall.nextInt(4),
            2 + _zufall.nextInt(8),
            1,
            k.isEven ? _Ton.mittel.koerper : _Ton.nah.schatten,
          );
        }
      }
    }
  }

  void gras() {
    for (var x = 0; x < w; x++) {
      final hoch = 2 + _zufall.nextInt(6);
      r(x, h - hoch - 3, 1, hoch + 3, _Ton.nah.schatten);
      if (_zufall.nextInt(5) == 0) r(x, h - hoch - 3, 1, 2, _moos);
    }
  }

  /// Ein stehender Stein mit leuchtender Rune.
  void stein(num x, num unten, int hoch, int breit, _Ton ton) {
    final fuss = py(unten), mitte = px(x);
    for (var i = 0; i < hoch; i++) {
      final t = i / hoch;
      // Oben schmaler und schief abgebrochen.
      final b = (breit * (0.72 + 0.28 * t)).round();
      final links = mitte - b ~/ 2;
      final bruch = i < 3 ? (3 - i) * breit ~/ 5 : 0;
      final y = fuss - hoch + i;
      r(links + bruch, y, b - bruch, 1, ton.koerper);
      r(links + bruch, y, 1 + breit ~/ 8, 1, ton.licht);
      r(links + b - 1 - breit ~/ 6, y, 1 + breit ~/ 6, 1, ton.schatten);
    }
    for (var i = 0; i < hoch * breit ~/ 26; i++) {
      final y = fuss - 1 - _zufall.nextInt(math.max(1, hoch - 5));
      final dx = _zufall.nextInt(math.max(1, breit - 4)) - breit ~/ 2 + 2;
      r(
        mitte + dx,
        y,
        1 + _zufall.nextInt(3),
        1,
        i.isEven ? ton.schatten : _moos,
      );
    }
    _rune(mitte, fuss - (hoch * 0.6).round(), ton == _Ton.nah ? 1 : 0.7);
  }

  /// Fünf mal sieben Bildpunkte, dahinter ein Schein.
  void _rune(int cx, int cy, double staerke) {
    const zeichen = <List<String>>[
      <String>['..#..', '.#.#.', '#...#', '.#.#.', '..#..', '..#..', '..#..'],
      <String>['#....', '##...', '#.#..', '#..#.', '#.#..', '#....', '#....'],
      <String>['..#..', '.###.', '#.#.#', '..#..', '..#..', '.#.#.', '#...#'],
    ];
    if (staerke == 1) {
      for (final radius in const <int>[7, 5]) {
        _scheibe(cx, cy, radius, Palette.magie.withValues(alpha: 0.07));
      }
      final bild = zeichen[_zufall.nextInt(zeichen.length)];
      for (var y = 0; y < bild.length; y++) {
        for (var x = 0; x < 5; x++) {
          if (bild[y][x] == '#') r(cx - 2 + x, cy - 3 + y, 1, 1, Palette.magie);
        }
      }
      return;
    }
    r(cx, cy - 1, 1, 3, Palette.magie.withValues(alpha: staerke));
  }

  /// Eine Säule aus Trommeln, oben gebrochen, wenn sie im Bild endet.
  void saeule(num x, num oben, num unten, int breit, _Ton ton) {
    final mitte = px(x), kopf = py(oben), fuss = py(unten);
    final links = mitte - breit ~/ 2;
    for (var y = kopf; y < fuss; y++) {
      final i = y - kopf;
      final bruch = kopf > 0 && i < 4 ? (4 - i) * breit ~/ 6 : 0;
      r(links + bruch, y, breit - bruch, 1, ton.koerper);
      r(links + bruch, y, 1 + breit ~/ 7, 1, ton.licht);
      r(links + breit - 1 - breit ~/ 4, y, 1 + breit ~/ 4, 1, ton.schatten);
      // Kannelur
      if (breit > 8) {
        r(links + breit ~/ 3, y, 1, 1, ton.schatten.withValues(alpha: 0.7));
        r(links + breit ~/ 2, y, 1, 1, ton.licht.withValues(alpha: 0.25));
      }
      final fuge = breit + 5;
      if (i > 5 && i % fuge == 0) {
        r(links, y, breit, 1, ton.schatten);
        r(links, y + 1, breit * 2 ~/ 3, 1, ton.licht.withValues(alpha: 0.4));
      }
    }
    for (final (dy, mehr) in const <(int, int)>[(0, 2), (2, 1)]) {
      r(links - mehr, fuss - 4 + 2 - dy, breit + 2 * mehr, 2, ton.koerper);
      r(links - mehr, fuss - 4 + 2 - dy, breit + 2 * mehr, 1, ton.licht);
    }
    for (var i = 0; i < (fuss - kopf) ~/ 9; i++) {
      final y = kopf + 5 + _zufall.nextInt(math.max(1, fuss - kopf - 8));
      r(links + _zufall.nextInt(breit), y, 1, 1 + _zufall.nextInt(4), _moos);
    }
  }

  /// Ein hoher Bogen, durch den Licht fällt.
  void bogen(num x, num oben, num unten, int halb, _Ton ton) {
    final cx = px(x), kopf = py(oben), fuss = py(unten);
    for (var rand = 4; rand >= 0; rand -= 2) {
      final b = halb + rand;
      final farbe = switch (rand) {
        4 => ton.schatten,
        2 => ton.licht,
        _ => const Color(0xFF4A6394),
      };
      for (var y = 0; y <= b; y++) {
        final breit = math.sqrt(b * b - y * y).round();
        r(cx - breit, kopf + halb - y, 2 * breit + 1, 1, farbe);
      }
      r(cx - b, kopf + halb, 2 * b + 1, fuss - kopf - halb, farbe);
    }
    // Weiter hinten: ein Turm im Dunst.
    r(cx - 3, kopf + halb + 6, 7, fuss - kopf - halb - 6, ton.licht);
    r(cx - 4, kopf + halb + 4, 9, 2, ton.licht);
    r(cx, kopf + halb + 10, 1, 2, Palette.magie);
    _strahl(cx, fuss, halb);
  }

  void _strahl(int cx, int oben, int halb) {
    for (var y = oben; y < h; y++) {
      final t = (y - oben) / (h - oben);
      final b = halb + (y - oben) ~/ 3;
      r(
        cx - b,
        y,
        2 * b,
        1,
        const Color(0xFF6F8FD0).withValues(alpha: 0.16 * (1 - t)),
      );
    }
  }

  void ring(
    num x,
    num y,
    int radius,
    _Ton ton, {
    double flach = 1,
    double schmal = 1,
  }) {
    final cx = px(x), cy = py(y);
    final schritte = radius * 8;
    for (var i = 0; i < schritte; i++) {
      final a = i * 2 * math.pi / schritte;
      final dx = math.cos(a) * radius * schmal;
      final dy = math.sin(a) * radius * flach;
      r((cx + dx).round(), (cy + dy).round(), 2, 2, ton.koerper);
      r((cx + dx).round(), (cy + dy).round(), 1, 1, const Color(0xFF5E70A6));
    }
    if (flach < 1 || schmal < 1) return;
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      r(
        (cx + math.cos(a) * (radius - 3)).round(),
        (cy + math.sin(a) * (radius - 3)).round(),
        2,
        2,
        Palette.magie.withValues(alpha: 0.55),
      );
    }
  }

  void kristall(num x, num y, int halb) {
    final cx = px(x), cy = py(y);
    _scheibe(cx, cy, halb * 3, Palette.magie.withValues(alpha: 0.07));
    _scheibe(cx, cy, halb * 2, Palette.magie.withValues(alpha: 0.10));
    for (var dy = -2 * halb; dy <= 2 * halb; dy++) {
      final b = halb - dy.abs() ~/ 2;
      r(cx - b, cy + dy, b, 1, const Color(0xFF8FE3F2));
      r(cx, cy + dy, b + 1, 1, const Color(0xFF2F8CB0));
    }
  }

  void wand() {
    r(0, 0, w, h, const Color(0xFF1B2240));
    for (var y = 0; y < h; y += 6) {
      r(0, y, w, 1, const Color(0xFF141A33));
      for (var x = (y ~/ 6).isEven ? 0 : 6; x < w; x += 12) {
        r(x, y, 1, 6, const Color(0xFF141A33));
        if (_zufall.nextInt(4) == 0) {
          r(x + 1, y + 1, 11, 5, const Color(0xFF222B4E));
        }
      }
    }
  }

  /// Regale voller Fundstücke zwischen [links] und [rechts] Prozent.
  void nischen(num links, num rechts) {
    final x0 = px(links), breit = px(rechts) - x0;
    const hoch = 24;
    const schein = <Color>[
      Palette.magie,
      Palette.gebietWissenschaft,
      Color(0xFF6E7FB8),
    ];
    for (var y = 6; y + hoch < h * 0.8; y += hoch + 6) {
      r(x0 - 1, y - 1, breit + 2, hoch + 2, _Ton.fern.koerper);
      r(x0, y, breit, hoch, const Color(0xFF0F142A));
      r(x0, y + hoch - 2, breit, 2, _Ton.fern.licht);
      var x = x0 + 2;
      while (x < x0 + breit - 5) {
        final b = 2 + _zufall.nextInt(3);
        final s = 6 + _zufall.nextInt(10);
        final farbe = schein[_zufall.nextInt(schein.length)];
        final grund = Color.lerp(farbe, const Color(0xFF0F142A), 0.62)!;
        r(x, y + hoch - 2 - s, b, s, grund);
        r(x, y + hoch - 2 - s, 1, s, Color.lerp(grund, farbe, 0.4)!);
        if (_zufall.nextInt(4) == 0) r(x, y + hoch - s, b, 1, farbe);
        x += b + 1 + _zufall.nextInt(3);
      }
    }
  }

  /// Eine Feuerschale mit kaltem Licht.
  void schale(num x, num unten) {
    final cx = px(x), fuss = py(unten);
    for (final radius in const <int>[16, 11, 7]) {
      _scheibe(cx, fuss - 18, radius, Palette.magie.withValues(alpha: 0.05));
    }
    r(cx - 1, fuss - 11, 3, 11, _Ton.nah.licht);
    r(cx - 4, fuss - 1, 9, 2, _Ton.nah.licht);
    r(cx - 5, fuss - 14, 11, 2, _Ton.fern.licht);
    r(cx - 4, fuss - 12, 9, 2, _Ton.nah.licht);
    for (final (dx, hoch, farbe) in const <(int, int, Color)>[
      (-3, 4, Color(0xFF2B7FA8)),
      (-1, 8, Palette.magie),
      (0, 10, Color(0xFFA6EAF5)),
      (1, 7, Palette.magie),
      (3, 5, Color(0xFF2B7FA8)),
    ]) {
      r(cx + dx, fuss - 14 - hoch, 1, hoch, farbe);
    }
  }

  /// Die Ränder ins Dunkel, damit Schrift und Karten vorn stehen.
  void vignette(Size size) {
    final rect = Offset.zero & size;
    _canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Palette.nacht.withValues(alpha: 0.6),
            Palette.nacht.withValues(alpha: 0.1),
            Palette.nacht.withValues(alpha: 0.55),
          ],
        ).createShader(rect),
    );
  }
}
