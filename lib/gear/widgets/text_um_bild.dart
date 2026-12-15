import 'package:flutter/material.dart';

/// Ein kleines Bild links, der Text beginnt rechts daneben und läuft
/// darunter über die ganze Breite weiter — wie in einer Zeitung.
///
/// Flutter kennt kein Umfließen. Der Text wird deshalb einmal zur Probe
/// angelegt und nach der Zeile geteilt, mit der das Bild endet. **Gemessen
/// wird mit genau dem Stil, den das Bild erbt** (`gotchas.md`), sonst
/// bräche er anders um als gerechnet.
class TextUmBild extends StatelessWidget {
  const TextUmBild({
    required this.bild,
    required this.seite,
    required this.text,
    required this.style,
    super.key,
  });

  final Widget bild;

  /// Kantenlänge des Bildes.
  final double seite;

  final String text;
  final TextStyle style;

  static const double _abstand = 10;

  @override
  Widget build(BuildContext context) {
    final stil = DefaultTextStyle.of(context).style.merge(style);
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, grenzen) {
        final schnitt = _schnitt(
          stil,
          scaler,
          Directionality.of(context),
          grenzen.maxWidth - seite - _abstand,
        );
        final rest = text.substring(schnitt).trimLeft();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox.square(dimension: seite, child: bild),
                const SizedBox(width: _abstand),
                Expanded(
                  child: Text(
                    text.substring(0, schnitt).trimRight(),
                    style: style,
                  ),
                ),
              ],
            ),
            if (rest.isNotEmpty) Text(rest, style: style),
          ],
        );
      },
    );
  }

  /// Wo der Text unter das Bild rutscht: nach der ersten Zeile, die bis an
  /// seine Unterkante reicht.
  int _schnitt(
    TextStyle stil,
    TextScaler scaler,
    TextDirection richtung,
    double breite,
  ) {
    final maler = TextPainter(
      text: TextSpan(text: text, style: stil),
      textDirection: richtung,
      textScaler: scaler,
    )..layout(maxWidth: breite);
    var hoehe = 0.0;
    var schnitt = text.length;
    final zeilen = maler.computeLineMetrics();
    for (final (i, zeile) in zeilen.indexed) {
      hoehe += zeile.height;
      if (hoehe < seite || i == zeilen.length - 1) continue;
      schnitt = maler.getPositionForOffset(Offset(0, hoehe + 1)).offset;
      break;
    }
    maler.dispose();
    return schnitt;
  }
}
