import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Malt [decoration] um das, was wirklich zu sehen ist — nicht um den
/// ganzen Platz.
///
/// **Ein `AlertDialog` nimmt immer die volle Höhe**: Er richtet sich in
/// seinem Platz mittig aus (`Align`), und ein Rahmen darum war deshalb so
/// hoch wie der Bildschirm. Dieses Widget sucht beim Malen die Fläche, die
/// darin ausgerichtet wird, und legt die Tafel genau dahinter. Findet es
/// keine — ein Dialog ohne `AlertDialog` misst sich selbst —, gilt die
/// eigene Größe.
class TafelUmInhalt extends SingleChildRenderObjectWidget {
  const TafelUmInhalt({
    required this.decoration,
    required this.maler,
    required this.rand,
    required Widget super.child,
    super.key,
  });

  final Decoration decoration;

  /// Was auf der Tafel liegt, unter dem Inhalt.
  final CustomPainter maler;

  /// So weit steht die Tafel über den Inhalt hinaus.
  final double rand;

  @override
  RenderTafelUmInhalt createRenderObject(BuildContext context) =>
      RenderTafelUmInhalt(decoration, maler, rand);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTafelUmInhalt renderObject,
  ) => renderObject.setze(decoration, maler, rand);
}

class RenderTafelUmInhalt extends RenderProxyBox {
  RenderTafelUmInhalt(this._decoration, this._maler, this._rand);

  Decoration _decoration;
  CustomPainter _maler;
  double _rand;
  BoxPainter? _painter;

  void setze(Decoration decoration, CustomPainter maler, double rand) {
    if (decoration != _decoration) {
      _painter?.dispose();
      _painter = null;
    }
    _decoration = decoration;
    _maler = maler;
    _rand = rand;
    markNeedsPaint();
  }

  /// Wo die Tafel liegt, in eigenen Koordinaten.
  Rect get tafel {
    RenderObject? knoten = child;
    while (knoten != null && knoten is! RenderPositionedBox) {
      // Nur geradeaus: Sobald etwas mehrere Kinder hat, ist es Inhalt.
      if (knoten is! RenderObjectWithChildMixin) return Offset.zero & size;
      knoten = knoten.child;
    }
    final inhalt = (knoten as RenderPositionedBox?)?.child;
    if (inhalt == null) return Offset.zero & size;
    return MatrixUtils.transformRect(
      inhalt.getTransformTo(this),
      Offset.zero & inhalt.size,
    ).inflate(_rand);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final rect = tafel;
    final canvas = context.canvas;
    (_painter ??= _decoration.createBoxPainter(markNeedsPaint)).paint(
      canvas,
      offset + rect.topLeft,
      ImageConfiguration(size: rect.size),
    );
    canvas
      ..save()
      ..translate(offset.dx + rect.left, offset.dy + rect.top);
    _maler.paint(canvas, rect.size);
    canvas.restore();
    super.paint(context, offset);
  }

  @override
  void dispose() {
    _painter?.dispose();
    super.dispose();
  }
}
