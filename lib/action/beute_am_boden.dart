import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:action_combat/action_combat.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gear/gear.dart';

import '../gear/gear_icon.dart';
import '../gear/widgets/rarity_badge.dart';
import 'beute_licht.dart';
import 'beute_regen.dart';
import 'pit_beute.dart';

/// Wie Beute am Boden der Grube aussieht (ADR-0083) — **nur
/// Darstellung**.
///
/// **Man sieht die Gruppe, nicht das Stück**: ein Schwert, ein Stiefel,
/// ein Ring (`GearIcons.gruppeFor`), umrandet in der Farbe der Seltenheit.
/// Welcher Schuh es ist, zeigt erst das Ende des Laufs. Bis die Bilder
/// geladen sind, steht ein Zeichen da ([laden]).
///
/// **Wie in Diablo** (Frederik, 29.12.2026): Der Fund springt in einem
/// Bogen aus dem Gegner, dreht sich, kommt auf und federt nach
/// ([BeuteFlug]). Danach schwebt er schräg über seinem Schatten, und um
/// ihn steht das Licht seiner Seltenheit ([BeuteLicht]).
abstract final class BeuteAmBoden {
  /// Wie groß das Bild steht — etwas größer als ein Feld der Grube.
  static const double kante = 38;

  /// Rand um das Bild im fertigen Sprite: Platz für Umriss und Dicke.
  static const double _luft = 5;

  /// Das Sprite wird größer gemalt als gezeigt, sonst wird es auf einem
  /// Handy mit dreifacher Dichte weich.
  static const double _dichte = 4;

  static final Map<GearSlot, ui.Image> _bilder = <GearSlot, ui.Image>{};
  static final Map<(GearSlot, GearRarity), ui.Image> _sprites =
      <(GearSlot, GearRarity), ui.Image>{};
  static Future<void>? _laden;

  /// Lädt die Bilder einmal je App-Lauf. **Nicht abwarten**: Bis sie da
  /// sind, steht das Zeichen des Platzes da.
  static Future<void> laden() => _laden ??= _ladeAlle();

  static Future<void> _ladeAlle() async {
    await Future.wait(<Future<void>>[
      for (final slot in GearSlot.values) _ladeEins(slot),
    ]);
  }

  static Future<void> _ladeEins(GearSlot slot) async {
    final daten = await rootBundle.load(GearIcons.gruppeFor(slot));
    final codec = await ui.instantiateImageCodec(daten.buffer.asUint8List());
    _bilder[slot] = (await codec.getNextFrame()).image;
  }

  /// Zeichnet jeden Fund samt Licht und Schatten — **über dem Dunkel der
  /// Grube**, sonst wäre er fern vom Helden nur ein Fleck. [zeit] ist die Zeit des Laufs, damit alles mit dem
  /// Trefferstopp anhält.
  static void zeichne(
    Canvas canvas,
    List<ItemDropView> funde,
    PitBeute beute,
    double zeit,
  ) {
    // Von hinten nach vorn: Was tiefer im Bild liegt, liegt davor.
    final sortiert = <ItemDropView>[...funde]
      ..sort((a, b) => a.position.y.compareTo(b.position.y));
    for (final fund in sortiert) {
      final item = beute.fund(fund.nth)?.item;
      if (item == null) continue;
      final flug = BeuteFlug.bei(fund.alter, nth: fund.nth, zeit: zeit);
      final boden = Offset(fund.position.x, fund.position.y) + flug.versatz;
      BeuteLicht.zeichne(
        canvas,
        boden,
        item.rarity,
        seitAufprall: fund.alter - BeuteFlug.dauer,
        zeit: zeit,
        nth: fund.nth,
      );
      // Über dem Schein, sonst wäscht er den Schatten aus.
      _schatten(canvas, boden, flug.hoehe);
      _stueck(
        canvas,
        boden.translate(0, -kante * 0.32 - flug.hoehe),
        item,
        drehung: flug.drehung,
        groesse: flug.groesse,
      );
    }
  }

  /// Zeichnet, was eine Niederlage gerade nimmt (ADR-0084): dasselbe
  /// Stück wie am Boden, im Flug vom Helden weg, kleiner und blasser.
  static void zeichneGehende(
    Canvas canvas,
    List<GehenderFund> gehende,
    PitBeute beute,
  ) {
    for (final fund in gehende) {
      final item = beute.fund(fund.nth)?.item;
      if (fund.sichtbar <= 0 || item == null) continue;
      _stueck(
        canvas,
        Offset(fund.x, fund.y),
        item,
        groesse: fund.groesse,
        deckung: fund.sichtbar,
      );
    }
  }

  /// Je höher der Fund, desto kleiner und blasser sein Schatten.
  static void _schatten(Canvas canvas, Offset boden, double hoehe) {
    final nah = 1 / (1 + hoehe / 22);
    const breite = kante * 0.72;
    canvas.drawOval(
      Rect.fromCenter(
        center: boden,
        width: breite * nah,
        height: breite * nah * BeuteLicht.flach,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.55 * nah),
    );
  }

  static void _stueck(
    Canvas canvas,
    Offset mitte,
    GearItem item, {
    double drehung = 0,
    double groesse = 1,
    double deckung = 1,
  }) {
    final sprite = _sprite(item.slot, item.rarity);
    const seite = kante + _luft * 2;
    canvas
      ..save()
      ..translate(mitte.dx, mitte.dy)
      ..rotate(drehung)
      ..scale(groesse)
      ..drawImageRect(
        sprite,
        Rect.fromLTWH(0, 0, sprite.width.toDouble(), sprite.height.toDouble()),
        Rect.fromCenter(center: Offset.zero, width: seite, height: seite),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(0, 0, 0, deckung),
      )
      ..restore();
  }

  /// Das fertige Bild je Platz und Seltenheit, einmal gemalt: der Umriss
  /// kostet zwölf Lagen, und die fielen sonst in jedem Bild an. Das
  /// Zeichen vor dem Laden wird nicht behalten, wenn das Bild da ist.
  static ui.Image _sprite(GearSlot slot, GearRarity rarity) {
    final bild = _bilder[slot];
    if (bild == null) {
      return _zeichen.putIfAbsent((
        slot,
        rarity,
      ), () => _male((canvas) => _maleZeichen(canvas, slot, rarity)));
    }
    return _sprites.putIfAbsent((
      slot,
      rarity,
    ), () => _male((canvas) => _maleBild(canvas, bild, rarity)));
  }

  static final Map<(GearSlot, GearRarity), ui.Image> _zeichen =
      <(GearSlot, GearRarity), ui.Image>{};

  static ui.Image _male(void Function(Canvas canvas) malen) {
    final recorder = ui.PictureRecorder();
    malen(Canvas(recorder)..scale(_dichte));
    final picture = recorder.endRecording();
    final seite = ((kante + _luft * 2) * _dichte).round();
    final image = picture.toImageSync(seite, seite);
    picture.dispose();
    return image;
  }

  /// Unten eine dunkle Kante, die dem Stück Dicke gibt, darum der Umriss
  /// in der Farbe der Seltenheit, darauf das Bild.
  static void _maleBild(Canvas canvas, ui.Image bild, GearRarity rarity) {
    final farbe = RarityBadge.colorOnDarkOf(rarity);
    final von = Rect.fromLTWH(
      0,
      0,
      bild.width.toDouble(),
      bild.height.toDouble(),
    );
    const nach = Rect.fromLTWH(_luft, _luft, kante, kante);
    void lage(Offset versatz, [Color? ton]) => canvas.drawImageRect(
      bild,
      von,
      nach.shift(versatz),
      Paint()
        ..filterQuality = FilterQuality.medium
        ..colorFilter = ton == null
            ? null
            : ColorFilter.mode(ton, BlendMode.srcIn),
    );

    const rand = 1.3;
    final kanteUnten = Color.lerp(farbe, Colors.black, 0.6)!;
    for (final tief in <double>[3.4, 2.4]) {
      for (final x in <double>[-rand, 0, rand]) {
        lage(Offset(x, tief), kanteUnten);
      }
    }
    for (var i = 0; i < 8; i++) {
      final w = i * math.pi / 4;
      lage(Offset(math.cos(w) * rand, math.sin(w) * rand), farbe);
    }
    lage(Offset.zero);
  }

  static void _maleZeichen(Canvas canvas, GearSlot slot, GearRarity rarity) {
    final icon = GearIcons.fallbackFor(slot);
    final text = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: kante * 0.8,
          color: RarityBadge.colorOnDarkOf(rarity),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    const mitte = _luft + kante / 2;
    text
      ..paint(canvas, Offset(mitte - text.width / 2, mitte - text.height / 2))
      ..dispose();
  }
}

/// Wo ein Fund im Flug steht, wie hoch und wie gedreht — reine Rechnung.
class BeuteFlug {
  const BeuteFlug._({
    required this.versatz,
    required this.hoehe,
    required this.drehung,
    required this.groesse,
  });

  /// Wo er über dem Boden steht, gegen seinen Liegeplatz: Er kommt vom
  /// gefallenen Gegner.
  final Offset versatz;
  final double hoehe;
  final double drehung;
  final double groesse;

  /// So lange fliegt er, bis er zum ersten Mal aufkommt. Muss kürzer sein
  /// als `ActionBalance.itemPickupDelay`, sonst holt man ihn aus der Luft.
  static const double dauer = 0.4;

  /// So lange federt er nach.
  static const double federn = 0.22;

  static const double _bogen = 50;
  static const double _nachfedern = 9;

  /// Wie hoch er im Liegen schwebt.
  static const double schweben = 4;

  /// Woher er kommt — die Grube legt ihn neben den Gefallenen.
  static const Offset _herkunft = Offset(10, -6);

  static BeuteFlug bei(double alter, {required int nth, required double zeit}) {
    // Jeder liegt ein wenig anders schräg.
    final seite = nth.isEven ? 1.0 : -1.0;
    final schraeg = seite * (0.14 + 0.05 * (nth % 4));
    if (alter < dauer) {
      final t = (alter / dauer).clamp(0.0, 1.0);
      return BeuteFlug._(
        versatz: _herkunft * (1 - t),
        hoehe: _bogen * 4 * t * (1 - t),
        drehung: schraeg - seite * 2 * math.pi * (1 - t),
        groesse: 0.6 + 0.4 * t,
      );
    }
    final danach = alter - dauer;
    if (danach < federn) {
      final t = danach / federn;
      return BeuteFlug._(
        versatz: Offset.zero,
        hoehe: _nachfedern * 4 * t * (1 - t),
        drehung: schraeg,
        groesse: 1,
      );
    }
    // Aus dem Liegen langsam ins Schweben, ohne Sprung.
    final auf = ((danach - federn) / 0.4).clamp(0.0, 1.0);
    return BeuteFlug._(
      versatz: Offset.zero,
      hoehe: auf * (schweben + 2 * math.sin(zeit * 2.6 + nth)),
      drehung: schraeg + auf * 0.04 * math.sin(zeit * 1.7 + nth),
      groesse: 1,
    );
  }
}
