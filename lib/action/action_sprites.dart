import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:action_combat/action_combat.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

import 'waffe_in_der_hand.dart';

/// Was eine Figur gerade tut — und damit, welcher Streifen läuft.
enum Pose {
  idle,
  walk,
  attack,
  attack2,
  hurt,
  death,

  /// Die Angriffe eines Wächters, die eine eigene Animation haben —
  /// bisher nur der Zyklop: Felswurf, Bodenstoss, Ansturm.
  wurf,
  stoss,
  ansturm,

  /// Der Sprung des Schlunds.
  sprung,
}

/// Ein Streifen gleich grosser Bilder nebeneinander, von links nach rechts.
class SpriteStrip {
  const SpriteStrip(this.file, this.frames, {this.fps = 10});

  /// Dateiname unter [GrubeFiguren.folder].
  final String file;
  final int frames;
  final double fps;

  double get duration => frames / fps;

  /// Welches Bild nach [time] Sekunden dran ist.
  ///
  /// Ohne [loop] bleibt der Streifen auf dem letzten Bild stehen — ein
  /// Sterbender soll liegen bleiben, nicht wieder aufstehen.
  int frameAt(double time, {bool loop = true}) {
    final index = (time * fps).floor();
    if (loop) return index % frames;
    return index.clamp(0, frames - 1);
  }
}

/// Wie eine Art Gegner (oder der Held) aussieht.
///
/// **Die Bilder schauen nach rechts.** Nach links wird gespiegelt.
class Figure {
  const Figure({
    required this.strips,
    required this.frameSize,
    required this.footX,
    required this.footY,
    required this.topY,
    required this.scale,
    this.smooth = false,
    this.hover = 0,
    this.haende = const <String, List<Faust>>{},
  });

  /// Fehlt eine Pose, läuft [Pose.idle] — die kleinen Monster haben nur
  /// einen Streifen, und der reicht für alles.
  final Map<Pose, SpriteStrip> strips;

  /// Kantenlänge eines Bildes im Streifen.
  final double frameSize;

  /// Wo im Bild die Füsse stehen. Dort sitzt die Figur auf ihrem Schatten.
  final double footX;
  final double footY;

  /// Wo im Bild der Kopf anfängt.
  final double topY;

  /// Ganzzahlig, damit Pixelkunst scharf bleibt — ausser bei [smooth].
  final double scale;

  /// Ob das Bild **verkleinert** wird. Frederiks eigene Zeichnungen liegen
  /// als 256 × 256 vor (64 × 64 gezeichnet) und sind in der Grube kleiner
  /// als ein Viertel davon. Hart verkleinert fielen Bildpunkte weg, also
  /// weich — dieselbe Regel wie `PixelArt`.
  final bool smooth;

  /// Wie viele Punkte die Figur auf und ab schwebt. Wer fliegt und nur ein
  /// Bild hat, flattert so wenigstens.
  final double hover;

  /// Wo die Faust ist und wie die Waffe darin liegt, je Streifen (nach
  /// Dateiname) und je Bild — dort legt die Grube die Waffe hinein
  /// (`WaffeInDerHand`). Ein Streifen ohne Tabelle trägt, was in seine
  /// Bilder gemalt ist.
  final Map<String, List<Faust>> haende;

  SpriteStrip stripFor(Pose pose) => strips[pose] ?? strips[Pose.idle]!;

  bool has(Pose pose) => strips.containsKey(pose);

  /// Wie hoch die Figur ungefähr über ihren Füssen aufragt — für den
  /// Lebensbalken, der sonst im Kopf steckt.
  double get visibleHeight => (footY - topY) * scale;
}

/// Wer in der Grube wie aussieht.
///
/// **Eine Tabelle, eine Stelle** — wie `GearIcons` für den Laden. Die
/// Simulation kennt nur [EnemyKind]; welches Bild dazugehört, steht hier.
/// Die Bilder stammen aus Frederiks Download-Paket (siehe
/// `assets/Grube/HERKUNFT.md`).
abstract final class GrubeFiguren {
  static const String folder = 'assets/Grube';

  /// Der Ritter (13.12.2026, AktivesBrett): KI-Vorlagen von Gemini,
  /// **im Stehen ohne Waffe** (14.12.2026): Die Grube legt ihm das
  /// Ladenbild der getragenen Waffe in die Faust ([Figure.haende]); 28
  /// Bilder, 15 aus Geminis GIF hin und zurück, weil der Umhang am Ende
  /// anders weht als am Anfang.
  /// gepixelt ohne Umriss dazu. Rahmen 128 × 128, am Rumpf ausgerichtet,
  /// die Füsse bei (50, 115) — so breit, weil der Hieb einen Ausfallschritt
  /// macht. Das Stehen liegt auf einem Raster von 4 Pixeln; Laufen und Hieb
  /// kamen als weiche GIFs ohne Raster und sind verkleinert (14 Bilder, ein
  /// Schritt mit beiden Beinen; 8 Bilder vom Ausholen bis zum Stoss). Der
  /// Hieb spielt beim Grundangriff und beim Wirken; Zucken und Fallen
  /// spielen das Stehen ([Figure.stripFor]). Grösser gezeichnet als der
  /// Soldat davor, deshalb verkleinert (0,75, vorher 0,6) und weich
  /// ([smooth]).
  static const Figure held = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('Ritter_Idle_Ohne.png', 28, fps: 7),
      Pose.walk: SpriteStrip('Ritter_Lauf_Ohne.png', 14, fps: 14),
      Pose.attack: SpriteStrip('Ritter_Hieb_Ohne.png', 8, fps: 18),
      Pose.attack2: SpriteStrip('Ritter_Hieb_Ohne.png', 8, fps: 18),
    },
    frameSize: 128,
    footX: 50,
    footY: 115,
    topY: 20,
    scale: 0.75,
    smooth: true,
    haende: <String, List<Faust>>{
      'Ritter_Idle_Ohne.png': _faustStehen,
      'Ritter_Lauf_Ohne.png': _faustLaufen,
      'Ritter_Hieb_Ohne.png': _faustHieb,
    },
  );

  /// Die Faust des Ritters im Stehen, je Bild — gemessen am Ausschnitt
  /// der Faust gegen das erste Bild, dann im Rahmen 128 × 128.
  static const List<Faust> _faustStehen = <Faust>[
    Faust(37.5, 77.5),
    Faust(37.5, 77.5),
    Faust(36.5, 76.5),
    Faust(35.5, 75.5),
    Faust(35.5, 75.5),
    Faust(35.5, 75.5),
    Faust(36.5, 76.5),
    Faust(37.5, 77.5),
    Faust(38.5, 78.5),
    Faust(38.5, 78.5),
    Faust(38.5, 78.5),
    Faust(38.5, 77.5),
    Faust(37.5, 76.5),
    Faust(36.5, 76.5),
    Faust(35.5, 75.5),
    Faust(36.5, 76.5),
    Faust(37.5, 76.5),
    Faust(38.5, 77.5),
    Faust(38.5, 78.5),
    Faust(38.5, 78.5),
    Faust(38.5, 78.5),
    Faust(37.5, 77.5),
    Faust(36.5, 76.5),
    Faust(35.5, 75.5),
    Faust(35.5, 75.5),
    Faust(35.5, 75.5),
    Faust(36.5, 76.5),
    Faust(37.5, 77.5),
  ];

  /// Die Faust im Laufen (14.12.2026): derselbe Schritt wie der alte
  /// Lauf mit gemaltem Schwert — Gemini hat ihn ohne Schwert neu gemalt.
  /// Die Klinge schwingt hinten schräg nach unten, ab Bild 3 hoch bis 28°
  /// über die Waagerechte und wieder zurück, je Bild mit AktivesBrett
  /// gestellt. Wo die Hand vor dem Bauch ist, liegt der Griff vor der
  /// Figur ([Faust.finger]).
  static const List<Faust> _faustLaufen = <Faust>[
    Faust(23.3, 67, 45),
    Faust(23.3, 66.9, 51),
    Faust(23.3, 68.1, 36),
    Faust(30, 75, 18, 3.5),
    Faust(36, 77, 12, 3.5),
    Faust(46, 78, 0, 3.5),
    Faust(55, 71, -11, 4.5),
    Faust(58, 67, -21, 3.5),
    Faust(60, 67, -28, 3.5),
    Faust(60, 70, -25, 5),
    Faust(48, 74, -20, 3.5),
    Faust(38, 77, 18, 2.5),
    Faust(30.3, 73.2, 25),
    Faust(26.3, 67.1, 39),
  ];

  /// Die Faust im Hieb (14.12.2026): Gemini hat den alten Hieb ohne
  /// Schwert und Schild neu gemalt, 8 Bilder aus dem GIF (4, 9, 11, 12,
  /// 13, 15, 16, 18). Die Winkel sind am alten, gemalten Schwert
  /// abgemessen: vor der Brust, hoch über dem Kopf, beim Ausholen hinter
  /// dem Kopf, dann der Schlag schräg nach vorn unten.
  static const List<Faust> _faustHieb = <Faust>[
    Faust(18.8, 58.7, -28),
    Faust(24, 39.7, -42),
    Faust(29, 42.7, -45),
    Faust.hinten(86.7, 51.9, -140),
    Faust(79.3, 75.2, 30),
    Faust(87.3, 79.2, 30),
    Faust(88.3, 83.2, 31),
    Faust(88.3, 83.2, 32),
  ];

  /// Der Ritter mit Bogen (13.12.2026): derselbe, aber der Schuss ist ein
  /// eigener Streifen (`Ritter_Bogen.png`, 8 Bilder aus Geminis GIF: Pfeil
  /// greifen, spannen, loslassen, der Umhang weht nach — der fliegende
  /// Pfeil ist herausgeschnitten, den zeichnet die Grube). Das Stehen hält
  /// den Bogen (`Ritter_Bogen_Idle.png`, 12 Bilder aus einem vierten GIF),
  /// das Laufen auch (`Ritter_Bogen_Lauf.png`, 13 Bilder, ein Schritt mit
  /// beiden Beinen aus einem fünften). Welche Figur gilt, sagt [heldMit].
  static const Figure heldBogen = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('Ritter_Bogen_Idle.png', 12, fps: 6),
      Pose.walk: SpriteStrip('Ritter_Bogen_Lauf.png', 13, fps: 13),
      Pose.attack: SpriteStrip('Ritter_Bogen.png', 8, fps: 18),
      Pose.attack2: SpriteStrip('Ritter_Bogen.png', 8, fps: 18),
    },
    frameSize: 128,
    footX: 50,
    footY: 115,
    topY: 20,
    scale: 0.75,
    smooth: true,
  );

  /// Die Bögen — mit ihnen schiesst der Ritter, statt zu hauen.
  static const Set<String> bogenZuege = <String>{
    'basic_attack',
    'longbow_volley',
  };

  /// Wie der Held aussieht, wenn er [waffe] trägt.
  static Figure heldMit(PitWeapon waffe) =>
      bogenZuege.contains(waffe.moveId) ? heldBogen : held;

  /// **Der Goblin** (28.12.2026, AktivesBrett): drei GIFs von Gemini —
  /// Stehen, Laufen, Hieb — auf ihrem Raster gepixelt (gut 3 Pixel je
  /// Bildpunkt), Geminis gemaltes Karo entfernt, ohne Umriss dazu, die Klinge
  /// grau statt weiß und grün; gespiegelt, damit er nach rechts schaut.
  /// Rahmen 105 × 105, alle drei auf denselben Füssen bei (42, 99). Stehen
  /// 30 Bilder, Laufen ein Schritt mit beiden Beinen (21), Hieb einmal
  /// ausholen und zustechen (20, passt in die 1,3 s zwischen zwei Schlägen).
  /// Zucken und Fallen spielen das Stehen. Ersetzt den Ork, dessen Streifen
  /// (`Orc_*.png`) weiter im Ordner liegen. Verkleinert und weich wie der
  /// Ritter.
  static const Figure fussvolk = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('Goblin_Idle.png', 30, fps: 10),
      Pose.walk: SpriteStrip('Goblin_Lauf.png', 21, fps: 18),
      Pose.attack: SpriteStrip('Goblin_Hieb.png', 20, fps: 24),
      Pose.attack2: SpriteStrip('Goblin_Hieb.png', 20, fps: 24),
    },
    frameSize: 105,
    footX: 42,
    footY: 99,
    topY: 31,
    scale: 0.65,
    smooth: true,
  );

  /// **Das Blutauge** (28.12.2026, AktivesBrett): zwei GIFs von Gemini —
  /// Fliegen (27 Bilder, ein Flügelschlag) und Schuss (25 Bilder, der
  /// Feuerball fliegt bei Bild 9 heraus) — auf ihrem Raster gepixelt (3,2
  /// und 3,45 Pixel, damit es in beiden gleich groß ist), Karo und Rauch
  /// entfernt, ohne Umriss dazu; gespiegelt, damit es nach rechts schaut.
  /// Rahmen 150 × 150, die Augenmitte in beiden bei (50, 70), rechts Platz
  /// für das Feuer. Es schwebt, also spielt Fliegen auch beim Laufen.
  /// Ersetzt `BloodshotEye.png` aus dem Paket (liegt weiter im Ordner).
  static const Figure schuetze = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('Auge_Flug.png', 27, fps: 12),
      Pose.walk: SpriteStrip('Auge_Flug.png', 27, fps: 16),
      Pose.attack: SpriteStrip('Auge_Schuss.png', 25, fps: 20),
      Pose.attack2: SpriteStrip('Auge_Schuss.png', 25, fps: 20),
    },
    frameSize: 150,
    footX: 50,
    footY: 109,
    topY: 26,
    scale: 0.45,
    smooth: true,
    hover: 3,
  );

  /// **Der Zyklop** (28.12.2026, AktivesBrett): fünf GIFs von Gemini —
  /// Stehen, Laufen, Felswurf (bückt sich, reisst den Fels hoch, lässt ihn
  /// bei Bild 23 los), Bodenstoss (das Auge glüht, Fäuste hoch, Schlag in
  /// den Boden bei Bild 22, Staub) und Ansturm (rennt mit Staubwolke) —
  /// auf ihrem Raster gepixelt (gut 2,8 Pixel), die Feuerfarben eigens in
  /// der Palette, damit Auge und Glut nicht zu Haut werden; Karo und Saum
  /// entfernt, ohne Umriss, gespiegelt. Der Fels fliegt nach dem Loslassen
  /// als eigenes Bild weiter ([fels]). Bodenstoss und Ansturm beginnen mit
  /// ihrer Ankündigung, der Wurf mit `BossThrowStarted`. Der Nahkampf hat
  /// ein sechstes GIF, den **Schlag** (Faust mit Feuer und Funkenstern,
  /// ohne die ersten 6 Bilder, damit der Aufprall nach gut 0,3 s kommt;
  /// das Weiss im Feuer gelb-orange). Rahmen 238 × 238, Füsse bei
  /// (115, 232). Ersetzt `CrushingCyclops.png` (liegt weiter im Ordner).
  static const Figure endgegner = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('Zyklop_Idle.png', 30, fps: 10),
      Pose.walk: SpriteStrip('Zyklop_Lauf.png', 30, fps: 18),
      Pose.attack: SpriteStrip('Zyklop_Schlag.png', 24, fps: 24),
      Pose.attack2: SpriteStrip('Zyklop_Schlag.png', 24, fps: 24),
      Pose.wurf: SpriteStrip('Zyklop_Wurf.png', 30, fps: 20),
      Pose.stoss: SpriteStrip('Zyklop_Stoss.png', 30, fps: 20),
      Pose.ansturm: SpriteStrip('Zyklop_Ansturm.png', 30, fps: 21),
    },
    frameSize: 238,
    footX: 115,
    footY: 232,
    topY: 119,
    scale: 0.7,
    smooth: true,
  );

  /// Der Zweikopf — der Humongous Ettin aus dem Paket (ADR-0062). So
  /// gross wie der Zyklop: Alle vier Wächter teilen sich Radius und
  /// Massstab, verschieden ist, was sie tun.
  static const Figure ettin = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('HumongousEttin.png', 4, fps: 5),
    },
    frameSize: 16,
    footX: 7.5,
    footY: 16,
    topY: 0,
    scale: 5,
  );

  /// **Der Schlund** (30.12.2026, AktivesBrett): vier GIFs von Gemini —
  /// Stehen, Spucken, Sprung, Schlag, auf ihrem Raster gepixelt (3,4 bis
  /// 4,1 Pixel, so gewählt, dass er überall gleich gross ist), die Augen
  /// leuchtend rot nachgemalt, sonst gingen sie in der Palette unter.
  /// Dazu ein fünftes GIF fürs **Laufen**. Beim **Spucken** ist der Ball
  /// aus dem Bild genommen: Bild 0–9 holt er aus, dann fliegt
  /// [GrubeFiguren.schlundBall] aus dem Maul. Der **Sprung** landet mit
  /// Bild 16 — so lang wie die Ankündigung; die Höhe kommt zusätzlich aus
  /// der Simulation. Beim **Schlag** fehlen die ersten 9 Bilder, damit der
  /// Hieb mit dem Treffer kommt. Rahmen 150 × 150, Füsse bei (68, 145).
  /// Ersetzt `CrimsonSlaad.png` (liegt weiter im Ordner).
  static const Figure slaad = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('Schlund_Idle.png', 30, fps: 10),
      Pose.walk: SpriteStrip('Schlund_Lauf.png', 30, fps: 15),
      Pose.attack: SpriteStrip('Schlund_Schlag.png', 21, fps: 22),
      Pose.attack2: SpriteStrip('Schlund_Schlag.png', 21, fps: 22),
      Pose.wurf: SpriteStrip('Schlund_Spucken.png', 20, fps: 20),
      Pose.sprung: SpriteStrip('Schlund_Sprung.png', 30, fps: 16),
    },
    frameSize: 150,
    footX: 68,
    footY: 145,
    topY: 63,
    scale: 0.97,
    smooth: true,
  );

  /// Der Sumpftroll — der Swamp Troll, der türkise Bruder des Steintrolls.
  static const Figure sumpftroll = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('SwampTroll.png', 4, fps: 5),
    },
    frameSize: 16,
    footX: 8,
    footY: 16,
    topY: 1,
    scale: 5,
  );

  /// **Der Redcap** (28.12.2026, AktivesBrett): drei GIFs von Gemini —
  /// Stehen (21 Bilder), Laufen (22, ein Schritt mit beiden Beinen), Hieb
  /// (30: ausholen, Messer über den Kopf, Schlag mit grau-rotem Schwung) —
  /// auf ihrem Raster gepixelt (gut 4,5 Pixel), Karo, weiße Flecken und die
  /// Lücke im Mützenzipfel bereinigt, ohne Umriss dazu; gespiegelt, damit er
  /// nach rechts schaut. Rahmen 120 × 120, alle drei auf denselben Füßen bei
  /// (50, 112). Der Hieb dauert 0,83 s, so lang wie die Pause zwischen zwei
  /// Schlägen. Ersetzt `RedCap.png` aus dem Paket (liegt weiter im Ordner).
  static const Figure flink = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('Redcap_Idle.png', 21, fps: 10),
      Pose.walk: SpriteStrip('Redcap_Lauf.png', 22, fps: 24),
      Pose.attack: SpriteStrip('Redcap_Hieb.png', 30, fps: 36),
      Pose.attack2: SpriteStrip('Redcap_Hieb.png', 30, fps: 36),
    },
    frameSize: 120,
    footX: 50,
    footY: 112,
    topY: 46,
    scale: 0.45,
    smooth: true,
  );

  /// **Der Troll** (28.12.2026, AktivesBrett): drei GIFs von Gemini —
  /// Stehen, Laufen (langsam und schwer), Hieb mit der Keule — auf ihrem
  /// Raster gepixelt (je GIF ein anderes, 3,2 bis 3,6 Pixel, so gewählt, dass
  /// er überall gleich groß ist), Geminis gemaltes Karo entfernt, ohne Umriss
  /// dazu; gespiegelt, damit er nach rechts schaut. Rahmen 145 × 145, alle
  /// drei auf denselben Füssen bei (43, 139). Stehen 30 Bilder, Laufen ein
  /// Schritt mit beiden Beinen (17), Hieb ausholen, aufschlagen, aufrichten
  /// (30, Aufschlag bei Bild 18; 1,5 s, zwischen zwei Schlägen liegen 2 s).
  /// Ersetzt den Stone Troll aus dem Paket (`StoneTroll.png` liegt weiter
  /// im Ordner). Verkleinert und weich wie der Ritter.
  static const Figure brocken = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('Troll_Idle.png', 30, fps: 10),
      Pose.walk: SpriteStrip('Troll_Lauf.png', 17, fps: 12),
      Pose.attack: SpriteStrip('Troll_Hieb.png', 30, fps: 20),
      Pose.attack2: SpriteStrip('Troll_Hieb.png', 30, fps: 20),
    },
    frameSize: 145,
    footX: 43,
    footY: 139,
    topY: 53,
    scale: 0.8,
    smooth: true,
  );

  // --- Die Gegner der Besetzung (ADR-0062), alle aus demselben Paket:
  // 16 × 16, vier Bilder, ein Streifen für alles. ---

  /// **Der Schleim** (28.12.2026, AktivesBrett): zwei GIFs von Gemini —
  /// Stehen (20 Bilder, er wabbelt auf und ab; auch beim Laufen, nur
  /// schneller) und Biss (30: ausholen, nach vorn schnellen, Schleim spucken,
  /// flach zusammenfallen, zurückziehen) — auf ihrem Raster gepixelt (gut
  /// 4,5 Pixel), Karo und heller Saum entfernt, Glanzlichter lila, ohne
  /// Umriss dazu; gespiegelt. Rahmen 144 × 144, Füße bei (44, 120): Der Biss
  /// schnellt nach rechts aus dem Platz und kommt zurück. Er dauert 1,25 s,
  /// knapp die Pause zwischen zwei Bissen (1,4 s). Ersetzt `DeathSlime.png`
  /// aus dem Paket (liegt weiter im Ordner).
  static const Figure schleim = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('Schleim_Idle.png', 20, fps: 12),
      Pose.walk: SpriteStrip('Schleim_Idle.png', 20, fps: 20),
      Pose.attack: SpriteStrip('Schleim_Biss.png', 30, fps: 24),
      Pose.attack2: SpriteStrip('Schleim_Biss.png', 30, fps: 24),
    },
    frameSize: 144,
    footX: 44,
    footY: 120,
    topY: 65,
    scale: 0.6,
    smooth: true,
  );

  /// **Der Schleimling** (28.12.2026, AktivesBrett): zwei GIFs von Gemini —
  /// Stehen (22 Bilder, er wabbelt; auch beim Laufen, nur schneller) und
  /// Biss (30: ducken, nach vorn schnellen, Maul auf, zurück; ohne den
  /// Schleim, der im GIF aus dem Maul lief) — auf ihrem Raster gepixelt (gut
  /// 4,5 Pixel), Karo und Saum entfernt, ohne Umriss dazu; gespiegelt. Gelb
  /// und kleiner als der Schleim: Man soll sehen, dass er aus ihm kam und
  /// nicht derselbe ist. Rahmen 144 × 144, Füße bei (56, 112). Ersetzt
  /// `OchreJelly.png` aus dem Paket (liegt weiter im Ordner).
  static const Figure schleimling = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('Schleimling_Idle.png', 22, fps: 14),
      Pose.walk: SpriteStrip('Schleimling_Idle.png', 22, fps: 22),
      Pose.attack: SpriteStrip('Schleimling_Biss.png', 30, fps: 30),
      Pose.attack2: SpriteStrip('Schleimling_Biss.png', 30, fps: 30),
    },
    frameSize: 144,
    footX: 56,
    footY: 112,
    topY: 55,
    scale: 0.4,
    smooth: true,
  );

  /// **Der Grimlock** (28.12.2026, AktivesBrett): drei GIFs von Gemini —
  /// Stehen (23 Bilder), Laufen (21, ein Schritt mit beiden Beinen), Hieb
  /// (30: Keule über den Kopf, Schlag mit grauem Schwung auf den Boden) —
  /// auf ihrem Raster gepixelt (gut 4,5 Pixel), Karo und weiße Flecken
  /// entfernt, die Lücke unter dem Arm durchsichtig, ohne Umriss dazu;
  /// gespiegelt. Etwas grösser als der Goblin: Er schlägt härter, und das
  /// soll man ihm ansehen. Rahmen 128 × 128, Füße bei (56, 120). Der Hieb
  /// dauert 1,25 s, knapp die Pause zwischen zwei Schlägen (1,5 s). Ersetzt
  /// `BlindedGrimlock.png` aus dem Paket (liegt weiter im Ordner).
  static const Figure grimlock = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('Grimlock_Idle.png', 23, fps: 10),
      Pose.walk: SpriteStrip('Grimlock_Lauf.png', 21, fps: 16),
      Pose.attack: SpriteStrip('Grimlock_Hieb.png', 30, fps: 24),
      Pose.attack2: SpriteStrip('Grimlock_Hieb.png', 30, fps: 24),
    },
    frameSize: 128,
    footX: 56,
    footY: 120,
    topY: 49,
    scale: 0.62,
    smooth: true,
  );

  /// **Der Kreischpilz** (28.12.2026, AktivesBrett): zwei GIFs von Gemini —
  /// Stehen (30 Bilder: er schreit stumm, der Hut wiegt, Sporen steigen)
  /// und Schrei (30: die Augen glühen auf, ein Lichtblitz bricht aus ihm,
  /// Schallwellen laufen nach aussen) — auf ihrem Raster gepixelt (gut 2,6
  /// Pixel), der schwarze Grund samt Schein entfernt, die dunklen Wurzeln
  /// behalten, ohne Umriss dazu. Rahmen 241 × 241, weil die Wellen weit
  /// über den Pilz reichen; Füße bei (117,5, 233). Der Schrei beginnt, wenn
  /// er den Helden bemerkt (`ActionGame`, `EnemyNoticed`), und der Blitz
  /// kommt nach 1,25 s, knapp vor dem Schrei der Welt (1,6 s). Ersetzt
  /// `ShriekerMushroom.png` aus dem Paket (liegt weiter im Ordner).
  static const Figure kreischer = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('Kreischpilz_Idle.png', 30, fps: 10),
      Pose.attack: SpriteStrip('Kreischpilz_Schrei.png', 30, fps: 8),
      Pose.attack2: SpriteStrip('Kreischpilz_Schrei.png', 30, fps: 8),
    },
    frameSize: 241,
    footX: 117.5,
    footY: 233,
    topY: 121,
    scale: 0.38,
    smooth: true,
  );

  /// **Der Sporenpilz** (28.12.2026, AktivesBrett): drei GIFs von Gemini —
  /// Stehen (30 Bilder, er wiegt sich, die Krallen erhoben), Laufen (30, er
  /// stapft auf seinen Wurzelfüssen) und Angriff (30: ausholen, ein türkiser
  /// Bogen, eine Sporenwolke, die zerstäubt) — auf ihrem Raster gepixelt
  /// (gut 3 Pixel), Karo entfernt, ohne Umriss dazu; gespiegelt. Er schlägt
  /// nicht, er heilt — dafür ein viertes GIF, **Heilen** (30: Arme hoch, der
  /// Hut leuchtet, eine Heilwolke hüllt ihn ein; ihr Weiss minzgrün und
  /// halb durchsichtig, die Kugeln darin deckender). Es läuft, wenn er
  /// einen anderen heilt (`EnemyHealed.healerId`), der Geheilte leuchtet
  /// dabei grün auf (`ActionGame._heilBlitze`). Der Angriff liegt ungenutzt
  /// im Ordner. Rahmen 189 × 189, Füsse bei (87, 183). Ersetzt
  /// `FungalMyconid.png` aus dem Paket (liegt weiter im Ordner).
  static const Figure heiler = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('Sporenpilz_Idle.png', 30, fps: 12),
      Pose.walk: SpriteStrip('Sporenpilz_Lauf.png', 30, fps: 20),
      Pose.attack: SpriteStrip('Sporenpilz_Heilen.png', 30, fps: 15),
      Pose.attack2: SpriteStrip('Sporenpilz_Heilen.png', 30, fps: 15),
    },
    frameSize: 189,
    footX: 87,
    footY: 183,
    topY: 92,
    scale: 0.48,
    smooth: true,
  );

  /// **Das Wächterauge** (28.12.2026, AktivesBrett): zwei GIFs von Gemini —
  /// Schweben (30 Bilder: Stiele und Tentakel winden sich, das grosse Auge
  /// blinzelt; auch beim Fliegen, schneller) und Strahl (30: es glüht auf,
  /// eine Feuerexplosion bricht aus dem Auge, verglimmt) — auf ihrem Raster
  /// gepixelt (gut 3,7 Pixel), Karo und heller Saum entfernt, ohne Umriss
  /// dazu; gespiegelt. Der Strahl beginnt, wenn es zu zielen anfängt
  /// (`BeamCharging`), die Explosion kommt mit dem Strahl der Welt (0,9 s).
  /// Rahmen 87 × 87, Füsse bei (39, 82). Ersetzt `OcularWatcher.png` aus dem Paket
  /// (liegt weiter im Ordner).
  static const Figure strahler = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('Waechterauge_Idle.png', 30, fps: 12),
      Pose.walk: SpriteStrip('Waechterauge_Idle.png', 30, fps: 18),
      Pose.attack: SpriteStrip('Waechterauge_Strahl.png', 30, fps: 15),
      Pose.attack2: SpriteStrip('Waechterauge_Strahl.png', 30, fps: 15),
    },
    frameSize: 87,
    footX: 39,
    footY: 82,
    topY: 8,
    scale: 0.62,
    smooth: true,
  );

  /// **Die Fledermaus** (28.12.2026, AktivesBrett): zwei GIFs von Gemini —
  /// Flattern (13 Bilder, ein Flügelschlag, auch beim Fliegen) und Biss (24
  /// Bilder: ausholen, Augen glühen, zustoßen, zurück) — auf ihrem Raster
  /// von 4 Pixeln gepixelt, Karo, Rauch und die rote Sichel des Bisses
  /// entfernt (wo die Sichel über ihr lag, fehlen sechs Bilder), ohne
  /// Umriss dazu; gespiegelt, damit sie nach rechts schaut. Rahmen
  /// 150 × 150, beide auf denselben Füßen bei (75, 110). Sie schwebt über
  /// ihrem Schatten und wippt dabei. Ersetzt Frederiks Zeichnung
  /// (`Fledermaus.png` liegt weiter im Ordner).
  static const Figure fledermaus = Figure(
    strips: <Pose, SpriteStrip>{
      Pose.idle: SpriteStrip('Fledermaus_Idle.png', 13, fps: 13),
      Pose.walk: SpriteStrip('Fledermaus_Idle.png', 13, fps: 18),
      Pose.attack: SpriteStrip('Fledermaus_Biss.png', 24, fps: 20),
      Pose.attack2: SpriteStrip('Fledermaus_Biss.png', 24, fps: 20),
    },
    frameSize: 150,
    footX: 75,
    footY: 110,
    topY: 44,
    scale: 0.55,
    smooth: true,
    hover: 4,
  );

  /// Der Stein — Frederiks Zeichnung, 256 × 256. Aus ihm sind die Wände
  /// der Grube gebaut, und der Wächter wirft ihn.
  static const String stein = 'Stein.png';

  /// Der Fels des Zyklopen (28.12.2026), aus seiner Wurf-Animation
  /// geschnitten, 45 × 43 — so fliegt, was er losgelassen hat, weiter.
  static const String fels = 'Zyklop_Fels.png';

  /// Der Blutball, den der Schlund spuckt — aus seinem Spucken
  /// geschnitten, Blick nach rechts: vorn der Ball, hinten der Schweif.
  static const String schlundBall = 'Schlund_Ball.png';

  /// Der Pfeil des Bogens (13.12.2026, AktivesBrett): KI-Vorlage auf
  /// ihrem Raster gepixelt, 80 × 14, Spitze nach rechts.
  static const String pfeil = 'Pfeil.png';

  /// So lang steht ein Pfeil in der Grube, in Punkten.
  static const double pfeilLaenge = 30;

  /// So weit über der Mitte des Schützen fliegt er — auf Höhe des Bogens,
  /// nicht am Boden.
  static const double pfeilHoehe = 18;

  /// Der Stern „CRIT!“ über einem kritischen Treffer (16.12.2026,
  /// AktivesBrett): sein Bild, freigestellt — **nicht gepixelt**.
  static const String crit = 'Crit.png';

  /// Der Drache, der als Haustier mitgeht (23.12.2026): Flügelschlag und
  /// Feuer, beide aus Geminis GIFs gepixelt — `DracheBild` zeichnet sie.
  static const String drache = 'Drache_Ruhe.png';
  static const String dracheFeuer = 'Drache_Feuer.png';

  /// So breit steht er bei Grösse 1, in Punkten; er wächst mit der Zahl.
  static const double critBreite = 40;

  /// Der Boden — Frederiks Ziegel, 256 × 256, nahtlos. Eine Kachel liegt
  /// über [bodenFelder] × [bodenFelder] Feldern; auf ein einziges Feld
  /// gelegt, wären die Ziegel zwei Punkte hoch und nur noch Rauschen.
  ///
  /// **Sechs seit dem 27.09.**: Der neue Boden hat sechzehn Ziegelreihen
  /// statt etwa elf. Über sechs Felder sind sie im Spiel so groß wie die
  /// alten (rund zwölf Punkte je Reihe), über vier wären sie ein Drittel
  /// kleiner geworden.
  static const String boden = 'Boden.png';
  static const int bodenFelder = 6;

  /// Frederiks zwei Abwandlungen desselben Bodens (28.09.): Moos und
  /// Risse, die Ziegel an derselben Stelle — deshalb stossen sie nahtlos
  /// an den Grundboden. Sie liegen auf einzelnen Flecken von
  /// [bodenFelder] × [bodenFelder] Feldern, damit sich nicht alle sechs
  /// Felder dasselbe Bild wiederholt.
  static const List<String> bodenFlecken = <String>[
    'BodenMoos.png',
    'BodenRisse.png',
  ];

  /// Jeder wievielte Fleck eine Abwandlung trägt. Mehr, und der
  /// Grundboden wäre die Ausnahme.
  static const int fleckJeder = 3;

  /// Welche Abwandlung auf dem Fleck ([fx], [fy]) liegt, oder `null` für
  /// den Grundboden. Aus dem Ort gewürfelt, nicht aus der Zeit: Derselbe
  /// Fleck sieht in jedem Bild gleich aus, sonst flackerte der Boden.
  static String? fleckAt(int fx, int fy) {
    // Ein gesäter Zufall statt einer eigenen Formel: Die mischte schlecht
    // und legte die Risse auf jeden zweiten Fleck einer Reihe.
    final wurf = math.Random(
      fx * 7919 + fy * 104729,
    ).nextInt(fleckJeder * bodenFlecken.length);
    return wurf < bodenFlecken.length ? bodenFlecken[wurf] : null;
  }

  /// Wo im Bild der Stein liegt; der Rest ist durchsichtig. Die Wand
  /// zeichnet nur diesen Ausschnitt, sonst stünden Lücken zwischen den
  /// Blöcken. `action_sprites_test.dart` misst ihn nach.
  static const Rect steinAusschnitt = Rect.fromLTRB(28, 64, 204, 224);

  static Figure forKind(EnemyKind kind) {
    return switch (kind) {
      EnemyKind.keiner => held,
      EnemyKind.fussvolk => fussvolk,
      EnemyKind.schuetze => schuetze,
      EnemyKind.endgegner => endgegner,
      EnemyKind.flink => flink,
      EnemyKind.brocken => brocken,
      EnemyKind.flatterer => fledermaus,
      EnemyKind.schleim => schleim,
      EnemyKind.schleimling => schleimling,
      EnemyKind.grimlock => grimlock,
      EnemyKind.kreischer => kreischer,
      EnemyKind.heiler => heiler,
      EnemyKind.strahler => strahler,
    };
  }

  /// Wie der Wächter dieser Grube aussieht (ADR-0062).
  ///
  /// **[forKind] kennt nur „der Wächter“** und gibt den Zyklopen zurück;
  /// welcher es wirklich ist, weiss die Simulation
  /// (`ActionWorld.bossKind`). Wer einen Wächter zeichnet, fragt hier.
  static Figure forBoss(BossKind kind) {
    return switch (kind) {
      BossKind.zyklop => endgegner,
      BossKind.ettin => ettin,
      BossKind.slaad => slaad,
      BossKind.sumpftroll => sumpftroll,
    };
  }

  static const List<Figure> all = <Figure>[
    held,
    heldBogen,
    fussvolk,
    schuetze,
    endgegner,
    ettin,
    slaad,
    sumpftroll,
    flink,
    brocken,
    fledermaus,
    schleim,
    schleimling,
    grimlock,
    kreischer,
    heiler,
    strahler,
  ];

  /// Alle Dateien, die geladen werden müssen.
  static Set<String> get files => <String>{
    for (final figure in all)
      for (final strip in figure.strips.values) strip.file,
    stein,
    fels,
    schlundBall,
    pfeil,
    crit,
    drache,
    dracheFeuer,
    boden,
    ...bodenFlecken,
  };
}

extension PoseTiming on Pose {
  /// Schläge und Treffer laufen einmal durch, alles andere in Schleife.
  bool get playsOnce =>
      this == Pose.attack ||
      this == Pose.attack2 ||
      this == Pose.hurt ||
      this == Pose.wurf ||
      this == Pose.stoss ||
      this == Pose.ansturm ||
      this == Pose.sprung;
}

/// Welche Pose gilt — eine Regel, eine Stelle.
///
/// Ein Schlag schlägt alles, ein Treffer das Laufen. Sonst würde ein
/// getroffener Ork mitten im Schlag zurückzucken und der Schlag wäre nie
/// zu sehen.
Pose poseFor({
  required double attackLeft,
  required Pose attackPose,
  required double hurtLeft,
  required bool isMoving,
}) {
  if (attackLeft > 0) return attackPose;
  if (hurtLeft > 0) return Pose.hurt;
  if (isMoving) return Pose.walk;
  return Pose.idle;
}

/// Die geladenen Bilder der Grube.
class GrubeBilder {
  GrubeBilder._(this._images, this._waffen);

  final Map<String, ui.Image> _images;

  /// Das Ladenbild jeder Waffe, nach ihrem Zug — für die Hand.
  final Map<String, ui.Image> _waffen;

  /// Das Bild der Waffe mit dem Zug [zug], wenn es geladen ist.
  ui.Image? waffe(String zug) => _waffen[zug];

  /// Ein Bild unter [GrubeFiguren.folder], wenn es geladen ist.
  ui.Image? bild(String file) => _images[file];

  static Future<GrubeBilder>? _laden;

  /// Lädt einmal je App-Lauf. Ein neuer Lauf in der Grube bekommt
  /// dieselben Bilder, statt sie ein zweites Mal zu entpacken.
  static Future<GrubeBilder> load() {
    return _laden ??= _loadAll().then((bilder) => _fertig = bilder);
  }

  /// Die Bilder, **wenn sie schon da sind** — sonst null. Der Lauf nimmt
  /// sie damit im allerersten Bild, statt einen Takt Würfel zu zeigen.
  static GrubeBilder? get fertig => _fertig;
  static GrubeBilder? _fertig;

  /// Wie viel davon schon da ist, von 0 bis 1 — für den Balken des
  /// Ladebildschirms (`lib/ui/ladebildschirm.dart`).
  static final ValueNotifier<double> fortschritt = ValueNotifier<double>(0);

  /// **Alle zugleich, nicht eins nach dem anderen.** Im Browser ist jedes
  /// Bild eine eigene Anfrage; nacheinander standen gut dreißig davon in
  /// der Schlange, und der Lauf zeigte so lange Würfel (07.11.2026).
  static Future<GrubeBilder> _loadAll() async {
    final files = GrubeFiguren.files.toList();
    final waffen = WaffeInDerHand.dateien;
    final alle = files.length + waffen.length;
    var fertig = 0;
    final images = <String, ui.Image>{};
    final waffenBilder = <String, ui.Image>{};
    await Future.wait(<Future<void>>[
      for (final file in files)
        _ladeEins('${GrubeFiguren.folder}/$file').then((bild) {
          images[file] = bild;
          fortschritt.value = ++fertig / alle;
        }),
      for (final MapEntry(key: zug, value: pfad) in waffen.entries)
        _ladeEins(pfad).then((bild) {
          waffenBilder[zug] = bild;
          fortschritt.value = ++fertig / alle;
        }),
    ]);
    return GrubeBilder._(images, waffenBilder);
  }

  static Future<ui.Image> _ladeEins(String pfad) async {
    final data = await rootBundle.load(pfad);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    return (await codec.getNextFrame()).image;
  }

  static final Paint _paint = Paint()..filterQuality = FilterQuality.none;
  static final Paint _weich = Paint()..filterQuality = FilterQuality.medium;

  /// Legt den Boden über [area], an der Welt ausgerichtet — nicht an
  /// [area]. Sonst liefe das Muster mit der Kamera mit, und genau daran
  /// sieht man, dass man läuft. Gibt `false` zurück, solange das Bild
  /// fehlt; dann bleibt das Schachbrett.
  bool drawFloor(Canvas canvas, Rect area, double tileSize) {
    final image = _images[GrubeFiguren.boden];
    if (image == null) return false;
    final massstab = GrubeFiguren.bodenFelder * tileSize / image.width;
    final shader = ImageShader(
      image,
      TileMode.repeated,
      TileMode.repeated,
      Float64List.fromList(<double>[
        massstab, 0, 0, 0, //
        0, massstab, 0, 0,
        0, 0, 1, 0,
        0, 0, 0, 1,
      ]),
      filterQuality: FilterQuality.medium,
    );
    canvas.drawRect(area, Paint()..shader = shader);
    _drawFloorPatches(canvas, area, image.width * massstab);
    return true;
  }

  /// Legt Moos und Risse auf einzelne Flecken, genau über eine Kachel
  /// des Grundbodens — so passen die Ziegel an den Rändern.
  void _drawFloorPatches(Canvas canvas, Rect area, double fleck) {
    canvas.save();
    canvas.clipRect(area);
    for (var fy = (area.top / fleck).floor(); fy * fleck < area.bottom; fy++) {
      for (
        var fx = (area.left / fleck).floor();
        fx * fleck < area.right;
        fx++
      ) {
        final file = GrubeFiguren.fleckAt(fx, fy);
        final image = file == null ? null : _images[file];
        if (image == null) continue;
        canvas.drawImageRect(
          image,
          Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
          Rect.fromLTWH(fx * fleck, fy * fleck, fleck, fleck),
          _weich,
        );
      }
    }
    canvas.restore();
  }

  /// Zeichnet einen Pfeil mit der Mitte bei [mitte], gedreht in
  /// [richtung] (im Bild zeigt er nach rechts). Ohne Bild nichts.
  bool drawArrow(Canvas canvas, Offset mitte, Offset richtung) {
    final image = _images[GrubeFiguren.pfeil];
    if (image == null) return false;
    const laenge = GrubeFiguren.pfeilLaenge;
    final hoehe = laenge * image.height / image.width;
    canvas.save();
    canvas.translate(mitte.dx, mitte.dy);
    canvas.rotate(math.atan2(richtung.dy, richtung.dx));
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromCenter(center: Offset.zero, width: laenge, height: hoehe),
      _weich,
    );
    canvas.restore();
    return true;
  }

  /// Zeichnet den Stern „CRIT!“, unten mittig bei [unten]. Ohne Bild
  /// nichts, dann bleibt die goldene Zahl allein.
  void drawCrit(
    Canvas canvas,
    Offset unten, {
    required double breite,
    required double deckkraft,
  }) {
    final image = _images[GrubeFiguren.crit];
    if (image == null) return;
    final hoehe = breite * image.height / image.width;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(unten.dx - breite / 2, unten.dy - hoehe, breite, hoehe),
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.fromRGBO(255, 255, 255, deckkraft),
    );
  }

  /// Zeichnet den Stein in [dst] — als Wandblock oder als Wurf.
  ///
  /// [rotation] dreht um die Mitte von [dst]; ein geworfener Brocken
  /// rollt.
  void drawStone(Canvas canvas, Rect dst, {double rotation = 0}) {
    final image = _images[GrubeFiguren.stein];
    if (image == null) return;
    if (rotation == 0) {
      canvas.drawImageRect(image, GrubeFiguren.steinAusschnitt, dst, _weich);
      return;
    }
    canvas.save();
    canvas.translate(dst.center.dx, dst.center.dy);
    canvas.rotate(rotation);
    canvas.drawImageRect(
      image,
      GrubeFiguren.steinAusschnitt,
      Rect.fromCenter(
        center: Offset.zero,
        width: dst.width,
        height: dst.height,
      ),
      _weich,
    );
    canvas.restore();
  }

  /// Zeichnet den Fels des Zyklopen in [dst], um [rotation] gedreht.
  /// Fehlt das Bild, `false` — dann zeichnet der Aufrufer den Stein.
  bool drawFels(Canvas canvas, Rect dst, {double rotation = 0}) {
    final image = _images[GrubeFiguren.fels];
    if (image == null) return false;
    canvas.save();
    canvas.translate(dst.center.dx, dst.center.dy);
    canvas.rotate(rotation);
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromCenter(
        center: Offset.zero,
        width: dst.width,
        height: dst.height,
      ),
      _weich,
    );
    canvas.restore();
    return true;
  }

  /// Zeichnet den Blutball des Schlunds an [mitte], in Flugrichtung
  /// [richtung] gedreht: Der Ball liegt auf der Stelle des Geschosses, der
  /// Schweif dahinter.
  bool drawSchlundBall(Canvas canvas, Offset mitte, Offset richtung) {
    final image = _images[GrubeFiguren.schlundBall];
    if (image == null) return false;
    const massstab = 0.6;
    final w = image.width.toDouble();
    final h = image.height.toDouble();
    canvas.save();
    canvas.translate(mitte.dx, mitte.dy);
    canvas.rotate(math.atan2(richtung.dy, richtung.dx));
    canvas.scale(massstab);
    // Der Ball sitzt vorn, 16 Bildpunkte vor dem rechten Rand.
    canvas.drawImage(image, Offset(-(w - 16), -h / 2), _weich);
    canvas.restore();
    return true;
  }

  /// Zeichnet ein Bild der Figur so, dass ihre Füsse auf [foot] stehen.
  void draw(
    Canvas canvas, {
    required Figure figure,
    required Pose pose,
    required double time,
    required Offset foot,
    required bool faceLeft,
    bool loop = true,
    double opacity = 1,
    double sizeFactor = 1,
    double flash = 0,
    Color flashColor = const Color(0xFFFFFFFF),
    ui.Image? waffe,
    String? waffenZug,
  }) {
    final strip = figure.stripFor(pose);
    final image = _images[strip.file];
    if (image == null) return;

    final frame = strip.frameAt(time, loop: loop);
    final size = figure.frameSize;
    final src = Rect.fromLTWH(frame * size, 0, size, size);
    final scale = figure.scale * sizeFactor;

    // Schweben: ein ruhiges Auf und Ab, gut anderthalbmal je Sekunde.
    final schweben = figure.hover <= 0
        ? 0.0
        : figure.hover * (0.5 + 0.5 * math.sin(time * math.pi * 3));

    canvas.save();
    canvas.translate(foot.dx, foot.dy - schweben);
    if (faceLeft) canvas.scale(-1, 1);
    final dst = Rect.fromLTWH(
      -figure.footX * scale,
      -figure.footY * scale,
      size * scale,
      size * scale,
    );
    final guete = figure.smooth ? FilterQuality.medium : FilterQuality.none;
    final paint = opacity >= 1 && flash <= 0
        ? (figure.smooth ? _weich : _paint)
        : (Paint()
            ..filterQuality = guete
            ..color = Color.fromRGBO(255, 255, 255, opacity));
    // Die Waffe in der Faust: Griff hinter der Figur, Klinge davor.
    final hand = figure.haende[strip.file];
    final halten = waffe != null && hand != null && frame < hand.length;
    void zeichneWaffe({required bool vorn}) {
      if (!halten) return;
      final faust = hand[frame];
      WaffeInDerHand.zeichne(
        canvas,
        waffe,
        hand: Offset(
          (faust.x - figure.footX) * scale,
          (faust.y - figure.footY) * scale,
        ),
        winkel: faust.winkel,
        finger: faust.finger,
        ganzHinten: faust.ganzHinten,
        faktor: scale,
        vorn: vorn,
        paint: paint,
        spiegeln:
            waffenZug != null && WaffeInDerHand.gespiegelt.contains(waffenZug),
      );
    }

    zeichneWaffe(vorn: false);
    canvas.drawImageRect(image, src, dst, paint);
    zeichneWaffe(vorn: true);

    // Ein Treffer blitzt weiss auf, eine Heilung grün — nur die Figur,
    // nicht ihr Rahmen.
    if (flash > 0) {
      canvas.drawImageRect(
        image,
        src,
        dst,
        Paint()
          ..filterQuality = guete
          ..colorFilter = ColorFilter.mode(
            flashColor.withValues(alpha: flash.clamp(0.0, 1.0)),
            BlendMode.srcATop,
          ),
      );
    }
    canvas.restore();
  }
}
