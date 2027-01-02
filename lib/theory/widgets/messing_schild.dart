import 'package:flutter/material.dart';

/// **Ein Messingschild** (ADR-0112): hängt unter jedem Buch im Regal und
/// trägt „Weiterlesen“ im Bogen. Enden und Ecken bleiben, wie sie sind,
/// gedehnt wird nur die Mitte.
class MessingSchild extends StatelessWidget {
  const MessingSchild({
    required this.child,
    this.blass = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
    super.key,
  });

  final Widget child;

  /// Für ein Buch, das noch zu ist.
  final bool blass;

  final EdgeInsets padding;

  static const String pfad = 'assets/Theorie/Schild_Messing.webp';

  /// Bildpunkte je logischem Punkt.
  static const double _dichte = 3;
  static const Rect _mitte = Rect.fromLTRB(40, 13, 244, 65);

  static const ColorFilter _grau = ColorFilter.matrix(<double>[
    0.34, 0.25, 0.05, 0, 0, //
    0.14, 0.43, 0.05, 0, 0, //
    0.14, 0.25, 0.22, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: const ExactAssetImage(pfad, scale: _dichte),
          centerSlice: Rect.fromLTRB(
            _mitte.left / _dichte,
            _mitte.top / _dichte,
            _mitte.right / _dichte,
            _mitte.bottom / _dichte,
          ),
          filterQuality: FilterQuality.medium,
          colorFilter: blass ? _grau : null,
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
