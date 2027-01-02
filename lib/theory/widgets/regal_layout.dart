import 'dart:math' as math;
import 'dart:ui';

import 'package:theory/theory.dart';

/// Wo ein Buch steht und wo sein Schild hängt.
///
/// [einzeilig] steht ein Schild auf dem obersten Brett: Dort ist nach
/// unten kaum Platz, zur Seite schon.
typedef RegalPlatz = ({Rect buch, Rect schild, bool einzeilig});

/// Wo die Bücher **einer Ebene** im Regal stehen (ADR-0112).
///
/// **Reine Rechnung, kein Widget.** Die Anordnung ist der Teil, der
/// schiefgehen kann — überlappende Schilder, ein Buch neben dem Brett,
/// ein Pult unter dem Rand. Als Funktion lässt sich das prüfen, ohne
/// etwas zu rendern.
///
/// Unten steht das Pult mit dem Knoten, an dem man gerade ist, darüber
/// genau eine Ebene seiner Kinder (ADR-0026). Befüllt wird von unten:
/// drei Bücher je Brett, das siebte mittig auf dem schmalen obersten.
///
/// Alle Maße stehen in **Bildpunkten des Regalbilds** ([bild]). Wer das
/// Bild tauscht, misst hier neu.
class RegalLayout {
  const RegalLayout._({
    required this.focusId,
    required this.size,
    required this.regal,
    required this.positions,
    required this.rows,
    required this.pult,
    required this.pultSchild,
    required this.weiterlesen,
  });

  /// Baut die Anordnung um [focusId] herum.
  ///
  /// [minHeight] ist die Höhe des Fensters: Das Regal steht immer unten
  /// auf, was oben übersteht, ist abgeschnitten. Erst wenn Bücher oder
  /// das Schild „Weiterlesen“ ([mitWeiterlesen]) nicht hineinpassen,
  /// wird die Fläche höher und rollt.
  factory RegalLayout.of(
    TheoryGraph graph,
    String focusId, {
    required double width,
    required double minHeight,
    bool mitWeiterlesen = false,
  }) {
    // Angekündigte stehen hinter den befüllten (ADR-0050): Was sich
    // öffnen lässt, liegt näher am Daumen.
    final ids = <String>[
      for (final kind in graph.childrenOf(focusId)) kind.id,
      for (final angekuendigt in graph.placeholdersOf(focusId)) angekuendigt.id,
    ];
    final rows = <List<String>>[
      for (var i = 0; i < ids.length; i += jeBrett)
        ids.sublist(i, math.min(i + jeBrett, ids.length)),
    ];

    final regalBreite = math.min(width, maxBreite);
    final mass = regalBreite / bild.width;
    final oben = mitWeiterlesen
        ? _weiterlesen.top - _luft
        : rows.length > 2
        ? _bretter[2].fach
        : 0.0;
    final noetig = oben == 0 && rows.length <= 2
        ? (bild.height - _bretter[1].fach) * mass
        : (bild.height - oben) * mass;
    final height = math.max(minHeight, noetig);
    final regal = Rect.fromLTWH(
      (width - regalBreite) / 2,
      height - bild.height * mass,
      regalBreite,
      bild.height * mass,
    );
    Rect lege(Rect r) => Rect.fromLTRB(
      regal.left + r.left * mass,
      regal.top + r.top * mass,
      regal.left + r.right * mass,
      regal.top + r.bottom * mass,
    );

    final positions = <String, RegalPlatz>{};
    for (final (r, row) in rows.indexed) {
      final brett = _bretter[math.min(r, _bretter.length - 1)];
      for (final (i, id) in row.indexed) {
        final x = spalten(row.length)[i];
        final breite = buchBild.width * brett.mass;
        final hoehe = buchBild.height * brett.mass;
        positions[id] = (
          buch: lege(
            Rect.fromLTWH(x - breite / 2, brett.boden - hoehe, breite, hoehe),
          ),
          schild: lege(
            Rect.fromLTWH(
              x - (r < 2 ? _schildBreite : _schildBreiteOben) / 2,
              brett.boden + (r < 2 ? 4 : -8),
              r < 2 ? _schildBreite : _schildBreiteOben,
              brett.schildHoehe,
            ),
          ),
          einzeilig: r >= 2,
        );
      }
    }

    return RegalLayout._(
      focusId: focusId,
      size: Size(width, height),
      regal: regal,
      positions: Map<String, RegalPlatz>.unmodifiable(positions),
      rows: List<List<String>>.unmodifiable(rows),
      pult: lege(_pult),
      pultSchild: lege(_pultSchild),
      weiterlesen: lege(_weiterlesen),
    );
  }

  /// Das Bild des Regals, in seinen Bildpunkten.
  static const Size bild = Size(756, 1344);

  /// Die Bilder der Bücher, alle auf derselben Fläche.
  static const Size buchBild = Size(380, 266);

  /// Breiter wird das Regal nicht, auch nicht auf einem Tablet.
  static const double maxBreite = 520;

  static const int jeBrett = 3;

  /// Mehr Bücher fasst das Regal nicht. Wächst ein Thema darüber hinaus,
  /// braucht das Bild ein viertes Brett — ein Test meldet es.
  static const int maxBuecher = 7;

  static const double _luft = 8;

  /// Die Bretter von unten nach oben: wo ein Buch aufsteht, wo sein Fach
  /// oben beginnt, wie groß es darin ist, wie viel Platz sein Schild hat.
  static const List<
    ({double boden, double fach, double mass, double schildHoehe})
  >
  _bretter = <({double boden, double fach, double mass, double schildHoehe})>[
    (boden: 894, fach: 705, mass: 0.5, schildHoehe: 84),
    (boden: 676, fach: 525, mass: 0.5, schildHoehe: 80),
    (boden: 508, fach: 385, mass: 0.46, schildHoehe: 46),
  ];

  static const double _mitte = 378;
  static const double _spalte = 205;
  static const double _schildBreite = 201;
  static const double _schildBreiteOben = 380;

  static const Rect _pult = Rect.fromLTWH(264, 990, 228, 228 * 545 / 400);
  static const Rect _pultSchild = Rect.fromLTWH(238, 1152, 280, 80);

  /// Das Schild im Bogen, unter der Laterne.
  static const Rect _weiterlesen = Rect.fromLTWH(148, 252, 460, 78);

  /// Wo die Bücher einer Reihe stehen: eins mittig, zwei und drei in
  /// gleichem Abstand.
  static List<double> spalten(int anzahl) => switch (anzahl) {
    1 => const <double>[_mitte],
    2 => const <double>[_mitte - _spalte / 2, _mitte + _spalte / 2],
    _ => const <double>[_mitte - _spalte, _mitte, _mitte + _spalte],
  };

  /// Der Knoten auf dem Pult.
  final String focusId;

  final Size size;

  /// Wo das Bild des Regals liegt. Oben darf es über die Fläche stehen.
  final Rect regal;

  final Map<String, RegalPlatz> positions;

  /// Die Kinder, in Reihen von unten nach oben.
  final List<List<String>> rows;

  final Rect pult;
  final Rect pultSchild;
  final Rect weiterlesen;

  /// Logische Punkte je Bildpunkt des Regals.
  double get mass => regal.width / bild.width;

  RegalPlatz? operator [](String nodeId) => positions[nodeId];

  /// Ein Punkt des Regalbilds auf der Fläche.
  Offset punkt(double x, double y) =>
      Offset(regal.left + x * mass, regal.top + y * mass);

  /// **Der Weg der Wurzel** vom Pult zum Buch [id], als Stützpunkte.
  ///
  /// Zur untersten Reihe geht es gerade hinüber, zu den oberen durch die
  /// Lücken zwischen den Büchern — quer über ein Buch liefe keine.
  List<Offset> weg(String id) {
    for (final (r, row) in rows.indexed) {
      final i = row.indexOf(id);
      if (i < 0) continue;
      final x = spalten(row.length)[i];
      return <Offset>[for (final (px, py) in _stuetzen(r, x)) punkt(px, py)];
    }
    return const <Offset>[];
  }

  static List<(double, double)> _stuetzen(int reihe, double x) {
    const links = _mitte - _spalte / 2;
    const rechts = _mitte + _spalte / 2;
    final luecke = x <= _mitte ? links : rechts;
    return switch (reihe) {
      0 => <(double, double)>[
        (_mitte + (x - _mitte) * 0.12, 1030),
        (_mitte + (x - _mitte) * 0.45, 985),
        (_mitte + (x - _mitte) * 0.8, 1000),
        (x, 940),
      ],
      1 => <(double, double)>[
        (_mitte + (luecke - _mitte) * 0.25, 1030),
        (luecke, 960),
        (luecke, 820),
        (x + (luecke - x) * 0.45, 768),
        (x, 720),
      ],
      _ => const <(double, double)>[
        (_mitte + 22, 1030),
        (rechts, 955),
        (rechts, 800),
        (rechts, 640),
        (430, 575),
        (_mitte, 530),
      ],
    };
  }
}
