import 'package:action_combat/action_combat.dart';
import 'package:flutter/material.dart';

import '../ui/palette.dart';
import 'action_sprites.dart';

/// Zeichnet den Drachen, der als Haustier mitgeht (23.12.2026) — **nur
/// Darstellung**, was er tut, sagt `PetView`.
///
/// Zwei Streifen aus Bildern von 142 × 80: der Flügelschlag (15 Bilder,
/// in Schleife) und der Feuerangriff (30 Bilder, einmal, so lang wie der
/// Angriff in `ActionBalance.petAttackSeconds`). Das Bild schaut nach
/// links und speit nach links; nach rechts wird gespiegelt.
abstract final class DracheBild {
  static const double breite = 142;
  static const double hoehe = 80;
  static const int ruheBilder = 15;
  static const int feuerBilder = 30;
  static const double fps = ActionBalance.petFps;

  /// Wo im Bild die Füße stehen — gemessen am ersten Bild der Ruhe.
  static const double fussX = 75;
  static const double fussY = 66;

  /// Wie hoch der Drache selbst ist, in Bildpunkten (ohne Flügelspitzen
  /// unten und Feuer) — für den Balken darüber.
  static const double koerperOben = 15;

  /// Ein Bildpunkt ist ein Punkt der Welt: Der Drache ist etwa 50 hoch,
  /// kleiner als der Ritter.
  static const double massstab = 1;

  static final Paint _paint = Paint()..filterQuality = FilterQuality.none;

  static void zeichne(
    Canvas canvas,
    PetView drache,
    GrubeBilder bilder,
    double zeit,
  ) {
    final speit = drache.phase == PetPhase.speit;
    final bild = bilder.bild(
      speit ? GrubeFiguren.dracheFeuer : GrubeFiguren.drache,
    );
    final fuss = Offset(drache.position.x, drache.position.y + 8);

    canvas.drawOval(
      Rect.fromCenter(center: fuss, width: 30, height: 10),
      Paint()..color = Colors.black.withValues(alpha: 0.35),
    );
    if (bild == null) return;

    final nummer = speit
        ? (drache.phaseTime * fps).floor().clamp(0, feuerBilder - 1)
        : (zeit * fps).floor() % ruheBilder;
    final liegt = drache.phase == PetPhase.liegt;

    canvas.save();
    canvas.translate(fuss.dx, fuss.dy);
    if (!drache.facingLeft) canvas.scale(-1, 1);
    canvas.scale(massstab, massstab);
    final paint = liegt
        ? (Paint()
            ..filterQuality = FilterQuality.none
            ..colorFilter = ColorFilter.mode(
              Colors.black.withValues(alpha: 0.6),
              BlendMode.srcATop,
            )
            ..color = Colors.white.withValues(alpha: 0.45))
        : _paint;
    canvas.drawImageRect(
      bild,
      Rect.fromLTWH(nummer * breite, 0, breite, hoehe),
      const Rect.fromLTWH(-fussX, -fussY, breite, hoehe),
      paint,
    );
    canvas.restore();

    if (!liegt) _balken(canvas, drache, fuss);
  }

  /// Sein Leben, über dem Kopf — immer zu sehen, wie beim Helden.
  static void _balken(Canvas canvas, PetView drache, Offset fuss) {
    const b = 28.0;
    const h = 4.0;
    final oben = fuss.dy - (fussY - koerperOben) * massstab - 8;
    final links = fuss.dx - b / 2;
    canvas.drawRect(
      Rect.fromLTWH(links - 1, oben - 1, b + 2, h + 2),
      Paint()..color = Colors.black,
    );
    canvas.drawRect(
      Rect.fromLTWH(links, oben, b, h),
      Paint()..color = Palette.trackOnDark,
    );
    canvas.drawRect(
      Rect.fromLTWH(links, oben, b * drache.hpRatio, h),
      Paint()
        ..color = drache.hpRatio <= 1 / 3
            ? Palette.goldOnDark
            : Palette.successOnDark,
    );
  }
}
