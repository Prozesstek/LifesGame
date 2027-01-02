import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

/// Ist [daten] ein WebP? Der Kopf sagt es — die Zahl der Bytes nicht: Eine
/// kleine Pixelzeichnung braucht keine hundert.
Matcher get istWebp => predicate<ByteData>(
  (d) =>
      d.lengthInBytes > 12 &&
      d.getUint32(0) == 0x52494646 && // RIFF
      d.getUint32(8) == 0x57454250, // WEBP
  'ein WebP',
);

/// Breite und Höhe, wie Flutter sie liest.
Future<(int, int)> bildGroesse(Uint8List bytes) async {
  final puffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  final bild = await ui.ImageDescriptor.encoded(puffer);
  final groesse = (bild.width, bild.height);
  bild.dispose();
  puffer.dispose();
  return groesse;
}
