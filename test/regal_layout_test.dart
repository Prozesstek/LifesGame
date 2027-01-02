import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifes_game/theory/widgets/regal_layout.dart';
import 'package:theory/theory.dart';

/// Die Anordnung im Regal ist reine Rechnung — und genau deshalb
/// prüfbar, ohne etwas zu zeichnen (ADR-0112).
///
/// Was hier schiefgehen kann, sieht man auf einem Screenshot erst beim
/// richtigen Thema: zwei Schilder übereinander, ein Buch über dem Rand,
/// ein Thema mit mehr Büchern, als das Regal fasst.
void main() {
  // Ein großes und ein kleines Handy, abzüglich Kopfzeile und Gebiete.
  const fenster = <Size>[Size(390, 660), Size(360, 450)];

  RegalLayout um(
    String focusId, {
    Size platz = const Size(390, 660),
    bool mitWeiterlesen = false,
  }) => RegalLayout.of(
    theoryGraph,
    focusId,
    width: platz.width,
    minHeight: platz.height,
    mitWeiterlesen: mitWeiterlesen,
  );

  final themen = <String>[
    for (final n in theoryGraph.nodes)
      if (theoryGraph.childrenOf(n.id).isNotEmpty) n.id,
  ];

  test('kein Thema hat mehr Bücher, als das Regal fasst', () {
    for (final id in themen) {
      final anzahl =
          theoryGraph.childrenOf(id).length +
          theoryGraph.placeholdersOf(id).length;
      expect(anzahl, lessThanOrEqualTo(RegalLayout.maxBuecher), reason: id);
    }
  });

  test('angeordnet sind die Kinder und Ankündigungen, sonst nichts', () {
    expect(um('koerper').positions.keys.toSet(), <String>{
      ...theoryGraph.childrenOf('koerper').map((n) => n.id),
      ...theoryGraph.placeholdersOf('koerper').map((p) => p.id),
    });
  });

  test('Befüllte stehen vor Angekündigten', () {
    // Was sich öffnen lässt, liegt näher am Daumen (ADR-0050).
    final reihenfolge = um('koerper').rows.expand((r) => r).toList();
    final befuellt = theoryGraph.childrenOf('koerper').map((n) => n.id);
    expect(reihenfolge.take(befuellt.length).toSet(), befuellt.toSet());
  });

  test('drei je Brett, von unten gefüllt', () {
    expect(um('koerper').rows.map((r) => r.length), <int>[3, 3]);
    expect(um('geist-psychologie').rows.map((r) => r.length), <int>[3, 3, 1]);
  });

  test('der Baum wächst nach oben, das Pult steht unten und mittig', () {
    for (final id in themen) {
      final layout = um(id);
      expect(layout.pult.center.dx, closeTo(195, 0.5), reason: id);
      expect(layout.pult.bottom, lessThan(layout.size.height), reason: id);
      for (final platz in layout.positions.values) {
        expect(platz.buch.bottom, lessThan(layout.pult.center.dy), reason: id);
      }
    }
  });

  test('kein Buch liegt auf einem anderen, kein Schild auf einem Schild', () {
    for (final platz in fenster) {
      for (final id in themen) {
        final plaetze = um(id, platz: platz).positions.values.toList();
        for (var i = 0; i < plaetze.length; i++) {
          for (var j = i + 1; j < plaetze.length; j++) {
            expect(
              plaetze[i].buch.overlaps(plaetze[j].buch),
              isFalse,
              reason: '$id $i/$j',
            );
            expect(
              plaetze[i].schild.overlaps(plaetze[j].schild),
              isFalse,
              reason: '$id $i/$j',
            );
          }
        }
      }
    }
  });

  test('alles liegt auf der Fläche, auch auf einem kleinen Handy', () {
    for (final platz in fenster) {
      for (final id in themen) {
        for (final mit in <bool>[false, true]) {
          final layout = um(id, platz: platz, mitWeiterlesen: mit);
          final flaeche = Offset.zero & layout.size;
          for (final MapEntry(key: kind, value: p)
              in layout.positions.entries) {
            for (final r in <Rect>[p.buch, p.schild]) {
              expect(
                flaeche.contains(r.topLeft) && flaeche.contains(r.bottomRight),
                isTrue,
                reason: '$id/$kind $platz',
              );
            }
          }
          if (mit) expect(layout.weiterlesen.top, greaterThanOrEqualTo(0));
        }
      }
    }
  });

  test('auf einem gewöhnlichen Handy passt alles, ohne zu rollen', () {
    for (final id in themen) {
      expect(um(id, mitWeiterlesen: true).size.height, 660, reason: id);
    }
  });

  test('auf einer breiten Fläche bleibt das Regal in der Mitte', () {
    final layout = um('koerper', platz: const Size(900, 1400));
    expect(layout.regal.width, RegalLayout.maxBreite);
    expect(layout.regal.center.dx, 450);
    expect(layout.regal.bottom, 1400);
  });

  test('zu jedem Buch führt ein Weg, der am Pult beginnt', () {
    for (final id in themen) {
      final layout = um(id);
      for (final kind in layout.positions.keys) {
        final weg = layout.weg(kind);
        expect(layout.pult.contains(weg.first), isTrue, reason: kind);
        expect(
          weg.last.dx,
          closeTo(layout[kind]!.buch.center.dx, 0.5),
          reason: kind,
        );
      }
    }
  });

  test('ein Knoten mit zwei Eltern steht in beiden Gebieten', () {
    expect(um('schlaf-regeneration')['koerper-stress'], isNotNull);
    expect(um('geist')['koerper-stress'], isNotNull);
  });

  test('jeder Knoten hat ein gerastertes Zeichen', () {
    // Sonst steht dort das glatte aus der Schrift. Neues Zeichen:
    // `python tool/theorieregal.py`.
    for (final n in theoryGraph.nodes) {
      expect(
        File('assets/Theorie/Zeichen/${n.iconId}.webp').existsSync(),
        isTrue,
        reason: '${n.id}: ${n.iconId}',
      );
    }
  });

  test('der Name auf dem Schild passt in zwei Zeilen', () {
    for (final n in theoryGraph.nodes) {
      expect(n.regalName.length, lessThanOrEqualTo(24), reason: n.id);
    }
  });
}
