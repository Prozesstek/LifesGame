import 'dart:math' as math;

/// **Wer in einem Raum wo steht** (ADR-0108): lose Trupps statt fester
/// Plätze.
///
/// Der Katalog sagt weiter, *wer* in einem Raum ist und wo Wände stehen.
/// Seine Plätze gelten nicht mehr: Von Hand gezeichnet waren sie
/// spiegelgleich, und beim dritten Mal erkannte man sie wieder.
///
/// So wird gestellt:
///
/// 1. Nahkämpfer und Rudel teilen sich in Trupps auf, mal zu dritt, mal
///    zu sechst, ab und zu ist einer allein. Ein Rudel mischt sich nicht
///    mit Fussvolk.
/// 2. Jeder Trupp bekommt eine Mitte, eher weit weg von den anderen, und
///    schart sich mit ausgefranstem Rand darum.
/// 3. Schützen halten sich ein paar Felder neben einem Trupp. Der Troll
///    steht nur, wo er hinpasst.
///
/// **Ohne Winkelfunktionen**: Die Tagesgrube muss auf jedem Gerät
/// dieselbe sein, und Sinus ist nicht überall auf die letzte Stelle
/// gleich. Gerechnet wird mit ganzen Feldern und dem gesäten Würfel.
abstract final class Aufstellung {
  static const int _salt = 0x7a0b;

  /// Ein eigener Würfel: Wo jemand steht, verschiebt keinen Raum.
  static math.Random diceFor(int seed) => math.Random(seed ^ _salt);

  /// Wie weit ein Schütze am liebsten von der Mitte seines Trupps steht,
  /// als Quadrat in Feldern.
  static const int _schuetzenAbstand = 10;

  static const int _einzelgaengerVon = 7;

  /// [raum] mit neu gestellten Gegnern; [dazu] sind die Zeichen der
  /// Horde, die in ihm noch keinen Platz haben.
  static List<String> stelle(
    math.Random wuerfel,
    List<String> raum,
    List<String> dazu,
  ) {
    final fussvolk = <String>[];
    final rudel = <String>[];
    final schuetzen = <String>[];
    final trolle = <String>[];
    void ordne(String zeichen) => switch (zeichen) {
          'k' || 'f' => rudel.add(zeichen),
          's' => schuetzen.add(zeichen),
          't' => trolle.add(zeichen),
          _ => fussvolk.add(zeichen),
        };
    for (final zeichen in raum.join().split('')) {
      if (zeichen != '#' && zeichen != '.') ordne(zeichen);
    }
    dazu.forEach(ordne);
    // Sonst stünde die Horde beisammen und das übrige Fussvolk auch.
    fussvolk.shuffle(wuerfel);

    final feld = _Feld(raum);
    final mitten = <_Platz>[];

    for (final troll in trolle) {
      final mitte = _mitte(wuerfel, feld.weite(), mitten);
      mitten.add(mitte);
      feld.setze(mitte, troll);
    }
    for (final art in <List<String>>[fussvolk, rudel]) {
      var rest = art;
      while (rest.isNotEmpty) {
        final anzahl = math.min(_truppGroesse(wuerfel, art), rest.length);
        final mitte = _mitte(wuerfel, feld.frei, mitten);
        mitten.add(mitte);
        for (final zeichen in rest.take(anzahl)) {
          feld.setze(_nahe(wuerfel, feld.frei, mitte, 0), zeichen);
        }
        rest = rest.sublist(anzahl);
      }
    }
    for (final schuetze in schuetzen) {
      final mitte = mitten.isEmpty
          ? _mitte(wuerfel, feld.frei, mitten)
          : mitten[wuerfel.nextInt(mitten.length)];
      feld.setze(
        _nahe(wuerfel, feld.frei, mitte, _schuetzenAbstand),
        schuetze,
      );
    }
    return feld.zeilen;
  }

  static int _truppGroesse(math.Random wuerfel, List<String> art) {
    if (wuerfel.nextInt(_einzelgaengerVon) == 0) return 1;
    // In grossen Horden dürfen auch die Trupps grösser sein.
    return 3 + wuerfel.nextInt(3 + art.length ~/ 5);
  }

  /// Drei Würfe, der fernste von den anderen Trupps gewinnt: verteilt,
  /// aber nicht so gleichmässig, dass man es sieht.
  static _Platz _mitte(
    math.Random wuerfel,
    List<_Platz> frei,
    List<_Platz> andere,
  ) {
    var beste = frei[wuerfel.nextInt(frei.length)];
    for (var i = 0; i < 2; i++) {
      final wurf = frei[wuerfel.nextInt(frei.length)];
      if (_naechster(wurf, andere) > _naechster(beste, andere)) beste = wurf;
    }
    return beste;
  }

  static int _naechster(_Platz von, List<_Platz> andere) =>
      andere.fold(1 << 20, (min, a) => math.min(min, von.quadratZu(a)));

  /// Ein freier Platz um [mitte], am liebsten [abstand] (als Quadrat)
  /// entfernt. Der Wurf je Platz franst den Rand aus.
  static _Platz _nahe(
    math.Random wuerfel,
    List<_Platz> frei,
    _Platz mitte,
    int abstand,
  ) {
    var bester = frei.first;
    var wenigste = double.infinity;
    for (final platz in frei) {
      final daneben = (platz.quadratZu(mitte) - abstand).abs() + 1;
      final wert = daneben * (0.25 + wuerfel.nextDouble() * 1.75);
      if (wert < wenigste) {
        wenigste = wert;
        bester = platz;
      }
    }
    return bester;
  }
}

class _Platz {
  const _Platz(this.x, this.y);

  final int x;
  final int y;

  int quadratZu(_Platz o) => (x - o.x) * (x - o.x) + (y - o.y) * (y - o.y);
}

/// Der leere Raum und was darin noch frei ist — nur, was man von der
/// Mitte aus erreicht: Dort laufen die Gänge.
class _Feld {
  _Feld(List<String> raum)
      : _zeichen = <List<String>>[
          for (final zeile in raum)
            <String>[for (final z in zeile.split('')) z == '#' ? '#' : '.'],
        ] {
    final x = _zeichen.first.length ~/ 2 - 1;
    final y = _zeichen.length ~/ 2 - 1;
    final offen = <_Platz>[
      _Platz(x, y),
      _Platz(x + 1, y),
      _Platz(x, y + 1),
      _Platz(x + 1, y + 1),
    ];
    final gesehen = <(int, int)>{for (final p in offen) (p.x, p.y)};
    while (offen.isNotEmpty) {
      final p = offen.removeLast();
      if (_istBoden(p.x, p.y)) frei.add(p);
      for (final n in <_Platz>[
        _Platz(p.x + 1, p.y),
        _Platz(p.x - 1, p.y),
        _Platz(p.x, p.y + 1),
        _Platz(p.x, p.y - 1),
      ]) {
        if (_istBoden(n.x, n.y) && gesehen.add((n.x, n.y))) offen.add(n);
      }
    }
  }

  final List<List<String>> _zeichen;
  final List<_Platz> frei = <_Platz>[];

  List<String> get zeilen => <String>[for (final z in _zeichen) z.join()];

  bool _istBoden(int x, int y) =>
      y >= 0 &&
      y < _zeichen.length &&
      x >= 0 &&
      x < _zeichen[y].length &&
      _zeichen[y][x] != '#';

  /// Freie Plätze ohne Wand ringsum — für den Troll, der breiter ist als
  /// ein Feld.
  List<_Platz> weite() {
    final weit = <_Platz>[
      for (final p in frei)
        if (<int>[-1, 0, 1].every(
          (dx) => <int>[-1, 0, 1].every((dy) => _istBoden(p.x + dx, p.y + dy)),
        ))
          p,
    ];
    return weit.isEmpty ? frei : weit;
  }

  void setze(_Platz p, String zeichen) {
    _zeichen[p.y][p.x] = zeichen;
    frei.removeWhere((f) => f.x == p.x && f.y == p.y);
  }
}
