import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'flaeche.dart';
import 'palette.dart';

/// **Der Runenrahmen** (31.12.2026, Frederiks Bild): dunkler Grund in einem
/// rissigen Steinrahmen mit Runen in den Ecken — hinter den Gewohnheiten
/// auf der Startseite.
///
/// **Aus seinen Ecken zusammengesetzt, nicht gedehnt** ([RahmenStueck]):
/// „Heute“ ist mal eine Gewohnheit hoch, mal sieben. Ist die Fläche kleiner
/// als das Bild, fällt die Mitte weg; ist sie größer, wird nur ein Streifen
/// in der Mitte länger. Runen und Risse behalten ihre Form.
///
/// Bis das Bild geladen ist, liegt dort eine gewöhnliche Karte.
class RunenRahmen extends StatefulWidget {
  const RunenRahmen({required this.child, super.key});

  final Widget child;

  static const String pfad = 'assets/UI/Runenrahmen.webp';

  /// Wie viele Punkte ein gezeichneter Bildpunkt groß ist. Feiner als bei
  /// der `GewohnheitsTafel` (1,25): Die Runen sind kleiner gezeichnet, und
  /// der Stein soll schmal bleiben.
  static const double bildpunkt = 0.875;

  /// Wie breit der Stein ist: So weit bleibt der Inhalt mindestens weg.
  static const double breite = 19 * bildpunkt;

  @override
  State<RunenRahmen> createState() => _RunenRahmenState();
}

class _RunenRahmenState extends State<RunenRahmen> {
  ImageStream? _strom;
  ImageInfo? _bild;
  late final ImageStreamListener _hoerer;

  @override
  void initState() {
    super.initState();
    _hoerer = ImageStreamListener(
      (info, _) => setState(() {
        _bild?.dispose();
        _bild = info;
      }),
      // Fehlt die Datei, bleibt die Karte.
      onError: (fehler, stapel) {},
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final strom = const AssetImage(
      RunenRahmen.pfad,
    ).resolve(createLocalImageConfiguration(context));
    if (strom.key == _strom?.key) return;
    _strom?.removeListener(_hoerer);
    _strom = strom..addListener(_hoerer);
  }

  @override
  void dispose() {
    _strom?.removeListener(_hoerer);
    _bild?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bild = _bild?.image;
    // Dieselbe Hülle mit und ohne Bild, sonst baute sich der Inhalt beim
    // Laden neu (`gotchas.md`).
    return DecoratedBox(
      decoration: bild == null
          ? Flaeche.karte(farbe: Palette.backgroundRaised)
          : const BoxDecoration(),
      child: CustomPaint(
        painter: bild == null
            ? null
            : _RahmenMaler(
                bild,
                // Am Handy hart; hat ein Bildpunkt keinen ganzen echten,
                // fielen dabei welche weg (`PixelArt`).
                RunenRahmen.bildpunkt *
                            MediaQuery.devicePixelRatioOf(context) >=
                        1
                    ? FilterQuality.none
                    : FilterQuality.medium,
              ),
        child: widget.child,
      ),
    );
  }
}

/// Ein Stück einer Achse: von wo im Bild wohin auf der Fläche.
@immutable
class RahmenStueck {
  const RahmenStueck(this.vonBild, this.bisBild, this.von, this.bis);

  final double vonBild;
  final double bisBild;
  final double von;
  final double bis;

  /// Teilt eine Achse der Länge [ziel] (Punkte) für ein Bild mit [bild]
  /// Bildpunkten: der Anfang vom Anfang, das Ende vom Ende. Reicht das Bild
  /// nicht, füllt sein mittlerer Bildpunkt die Lücke.
  static List<RahmenStueck> teile(double ziel, int bild) {
    const punkt = RunenRahmen.bildpunkt;
    final ganz = bild * punkt;
    if (ziel <= ganz) {
      final mitte = (ziel / 2).floorToDouble();
      return <RahmenStueck>[
        RahmenStueck(0, mitte / punkt, 0, mitte),
        RahmenStueck(
          bild - (ziel - mitte) / punkt,
          bild.toDouble(),
          mitte,
          ziel,
        ),
      ];
    }
    final halb = (bild ~/ 2).toDouble();
    final rest = bild - halb - 1;
    return <RahmenStueck>[
      RahmenStueck(0, halb, 0, halb * punkt),
      RahmenStueck(halb, halb + 1, halb * punkt, ziel - rest * punkt),
      RahmenStueck(halb + 1, bild.toDouble(), ziel - rest * punkt, ziel),
    ];
  }
}

class _RahmenMaler extends CustomPainter {
  const _RahmenMaler(this.bild, this.guete);

  final ui.Image bild;
  final FilterQuality guete;

  @override
  void paint(Canvas canvas, Size size) {
    // Ohne Kantenglättung: Zwischen den Stücken bliebe sonst eine Naht.
    final farbe = Paint()
      ..filterQuality = guete
      ..isAntiAlias = false;
    for (final y in RahmenStueck.teile(size.height, bild.height)) {
      for (final x in RahmenStueck.teile(size.width, bild.width)) {
        canvas.drawImageRect(
          bild,
          Rect.fromLTRB(x.vonBild, y.vonBild, x.bisBild, y.bisBild),
          Rect.fromLTRB(x.von, y.von, x.bis, y.bis),
          farbe,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RahmenMaler alt) =>
      alt.bild != bild || alt.guete != guete;
}
