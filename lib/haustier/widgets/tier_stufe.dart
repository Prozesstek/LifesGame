import 'dart:ui';

import 'package:haustier/haustier.dart';

/// **Wie ein Haustier auf einer Stufe aussieht** (01.01.2027, Frederiks
/// Vorlagen, `tool/haustierstufen.py`): welche Datei, und wo darin Kopf,
/// Augen, Hals und Bauch sitzen — damit es blinzeln, schlafen und Zubehör
/// tragen kann. **Eine Tabelle** für alle Arten.
///
/// Alle Maße in Bildpunkten der Datei. Wer ein Bild tauscht, misst hier neu.
class TierStufe {
  const TierStufe(
    this._datei, {
    this.kopf = Offset.zero,
    this.kopfR = 0,
    this.hals = Offset.zero,
    this.bauch = Offset.zero,
    this.augen = const <Rect>[],
    this.lid = const Color(0x00000000),
  });

  final String _datei;
  final Offset kopf;
  final double kopfR;
  final Offset hals;
  final Offset bauch;

  /// Was ein Lid zudeckt, samt Rand. Leer, wenn die Augen schon im Bild zu
  /// sind; eins, wenn das Tier von der Seite zu sehen ist.
  final List<Rect> augen;

  /// Die Farbe um die Augen, aus dem Bild gemessen.
  final Color lid;

  String get pfad => 'assets/Haustier/$_datei.webp';

  /// Wie hoch eine Stufe auf der Fläche des Malers (100 × 100) steht. Die
  /// Vorlagen wachsen stärker; so klein wäre ein Schlüpfling in der Leiste
  /// kaum zu sehen.
  static double hoeheVon(HaustierStufe stufe) => switch (stufe) {
    HaustierStufe.ei => 46,
    HaustierStufe.schluepfling => 48,
    HaustierStufe.jung => 57,
    HaustierStufe.ausgewachsen => 68,
    HaustierStufe.praechtig => 78,
    HaustierStufe.uralt => 87,
  };

  static TierStufe von(HaustierArt art, HaustierStufe stufe) => switch (art) {
    HaustierArt.drache => _drache,
    HaustierArt.eule => _vogel,
    HaustierArt.katze => _katze,
  }[stufe]!;

  static const Map<HaustierStufe, TierStufe> _drache =
      <HaustierStufe, TierStufe>{
        HaustierStufe.ei: TierStufe('Drache_Ei'),
        HaustierStufe.schluepfling: TierStufe(
          'Drache_Schluepfling',
          kopf: Offset(80, 40),
          kopfR: 34,
          hals: Offset(80, 76),
          bauch: Offset(72, 105),
          augen: <Rect>[
            Rect.fromLTWH(51, 32, 16, 23),
            Rect.fromLTWH(84, 32, 23, 24),
          ],
          lid: Color(0xFF76B262),
        ),
        HaustierStufe.jung: TierStufe(
          'Drache_Jung',
          kopf: Offset(70, 42),
          kopfR: 38,
          hals: Offset(68, 83),
          bauch: Offset(68, 118),
          augen: <Rect>[
            Rect.fromLTWH(36, 35, 17, 24),
            Rect.fromLTWH(74, 35, 24, 25),
          ],
          lid: Color(0xFF71B060),
        ),
        HaustierStufe.ausgewachsen: TierStufe(
          'Drache_Ausgewachsen',
          kopf: Offset(78, 52),
          kopfR: 36,
          hals: Offset(82, 95),
          bauch: Offset(78, 140),
          augen: <Rect>[
            Rect.fromLTWH(46, 46, 14, 23),
            Rect.fromLTWH(80, 46, 23, 25),
          ],
          lid: Color(0xFF73B161),
        ),
        HaustierStufe.praechtig: TierStufe(
          'Drache_Praechtig',
          kopf: Offset(104, 62),
          kopfR: 40,
          hals: Offset(102, 104),
          bauch: Offset(95, 170),
          augen: <Rect>[
            Rect.fromLTWH(71, 55, 14, 21),
            Rect.fromLTWH(107, 54, 22, 23),
          ],
          lid: Color(0xFF74B364),
        ),
        HaustierStufe.uralt: TierStufe(
          'Drache_Uralt',
          kopf: Offset(85, 62),
          kopfR: 34,
          hals: Offset(103, 114),
          bauch: Offset(85, 175),
          augen: <Rect>[
            Rect.fromLTWH(58, 66, 9, 12),
            Rect.fromLTWH(82, 65, 20, 16),
          ],
          lid: Color(0xFF73AF70),
        ),
      };

  static const Map<HaustierStufe, TierStufe> _vogel =
      <HaustierStufe, TierStufe>{
        HaustierStufe.ei: TierStufe('Vogel_Ei'),
        HaustierStufe.schluepfling: TierStufe(
          'Vogel_Schluepfling',
          kopf: Offset(83, 42),
          kopfR: 34,
          hals: Offset(80, 76),
          bauch: Offset(82, 100),
          augen: <Rect>[
            Rect.fromLTWH(51, 32, 17, 21),
            Rect.fromLTWH(86, 32, 21, 23),
          ],
          lid: Color(0xFF95CADB),
        ),
        HaustierStufe.jung: TierStufe(
          'Vogel_Jung',
          kopf: Offset(42, 52),
          kopfR: 38,
          hals: Offset(40, 86),
          bauch: Offset(45, 130),
          augen: <Rect>[
            Rect.fromLTWH(9, 43, 16, 22),
            Rect.fromLTWH(44, 43, 22, 23),
          ],
          lid: Color(0xFF99CBD9),
        ),
        HaustierStufe.ausgewachsen: TierStufe(
          'Vogel_Ausgewachsen',
          kopf: Offset(38, 55),
          kopfR: 34,
          hals: Offset(38, 92),
          bauch: Offset(32, 150),
          augen: <Rect>[
            Rect.fromLTWH(7, 49, 12, 22),
            Rect.fromLTWH(36, 50, 24, 23),
          ],
          lid: Color(0xFF96C6C4),
        ),
        HaustierStufe.praechtig: TierStufe(
          'Vogel_Praechtig',
          kopf: Offset(48, 62),
          kopfR: 30,
          hals: Offset(48, 100),
          bauch: Offset(38, 160),
          augen: <Rect>[Rect.fromLTWH(36, 55, 17, 17)],
          lid: Color(0xFF5FBDBC),
        ),
        HaustierStufe.uralt: TierStufe(
          'Vogel_Uralt',
          kopf: Offset(130, 85),
          kopfR: 28,
          hals: Offset(138, 125),
          bauch: Offset(122, 180),
          augen: <Rect>[Rect.fromLTWH(120, 83, 14, 13)],
          lid: Color(0xFF64B2B1),
        ),
      };

  static const Map<HaustierStufe, TierStufe> _katze =
      <HaustierStufe, TierStufe>{
        HaustierStufe.ei: TierStufe('Katze_Ei'),
        HaustierStufe.schluepfling: TierStufe(
          'Katze_Schluepfling',
          kopf: Offset(85, 38),
          kopfR: 34,
          hals: Offset(85, 66),
          bauch: Offset(85, 95),
        ),
        HaustierStufe.jung: TierStufe(
          'Katze_Jung',
          kopf: Offset(48, 52),
          kopfR: 38,
          hals: Offset(50, 86),
          bauch: Offset(48, 110),
          augen: <Rect>[
            Rect.fromLTWH(21, 44, 18, 19),
            Rect.fromLTWH(56, 44, 22, 21),
          ],
          lid: Color(0xFFEDCC98),
        ),
        HaustierStufe.ausgewachsen: TierStufe(
          'Katze_Ausgewachsen',
          kopf: Offset(50, 62),
          kopfR: 38,
          hals: Offset(52, 106),
          bauch: Offset(52, 135),
          augen: <Rect>[
            Rect.fromLTWH(23, 56, 18, 20),
            Rect.fromLTWH(57, 56, 24, 21),
          ],
          lid: Color(0xFFE6BC83),
        ),
        HaustierStufe.praechtig: TierStufe(
          'Katze_Praechtig',
          kopf: Offset(58, 75),
          kopfR: 38,
          hals: Offset(60, 118),
          bauch: Offset(55, 155),
          augen: <Rect>[
            Rect.fromLTWH(31, 66, 18, 17),
            Rect.fromLTWH(65, 66, 22, 17),
          ],
          lid: Color(0xFFD9A667),
        ),
        HaustierStufe.uralt: TierStufe(
          'Katze_Uralt',
          kopf: Offset(65, 68),
          kopfR: 36,
          hals: Offset(65, 125),
          bauch: Offset(62, 155),
          augen: <Rect>[
            Rect.fromLTWH(41, 64, 14, 13),
            Rect.fromLTWH(69, 63, 21, 14),
          ],
          lid: Color(0xFFD3AA6B),
        ),
      };
}
