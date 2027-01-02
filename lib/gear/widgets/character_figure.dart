import 'package:flutter/material.dart';
import 'package:gear/gear.dart';

import '../../ui/palette.dart';
import '../../ui/pixel_art.dart';
import '../gear_icon.dart';

/// **Wie die Figur steht** (AktivesBrett, 30.11.2026): je nach Waffe eine
/// andere Pose. Ohne Waffe steht sie wie in `Charakter.webp`.
enum FigurPose {
  /// Ein Arm gestreckt, die Klinge nach oben, der andere hängt.
  schwert('assets/character/Charakter_Schwert.webp'),

  /// Der Bogen in der einen Hand, die andere vor der Brust.
  bogen('assets/character/Charakter_Bogen.webp'),

  /// Wie der Bogen, der Stab steht fast senkrecht — auch der Speer.
  stab('assets/character/Charakter_Stab.webp');

  const FigurPose(this.figur);

  /// Die Figur in dieser Pose, deckungsgleich mit `Charakter.webp`.
  final String figur;

  /// Die Hände, die über Waffe und Rüstung liegen — die Finger
  /// umschließen den Griff.
  String get haende => figur.replaceFirst('.webp', '_Hand.webp');
}

/// Die Figur mit allem, was sie trägt — im Ausrüstungs-Bildschirm
/// zwischen den sechs Plätzen.
///
/// **Bis zum 28.09. stand sie in der Mitte der Startseite**
/// (`CharacterStage`, samt Level und Gold darunter). Dort gab sie an
/// vollen Tagen immer mehr Platz an „Heute“ ab, bei fünf offenen
/// Gewohnheiten blieben rund 80 Punkte. Neben den Plätzen zeigt sie, was
/// sie trägt, und die Startseite gehört den Gewohnheiten (Frederik).
class CharacterFigure extends StatelessWidget {
  const CharacterFigure({this.worn = const <String>[], super.key});

  /// Die Item-Ids der angelegten Stücke, in beliebiger Reihenfolge.
  /// Übereinander gelegt wird nach [layers], nicht nach dieser Liste.
  final List<String> worn;

  /// Wo die Figur liegt: die Grundfigur im 64 × 64-Stil, ohne Kleidung.
  static const String assetPath = 'assets/character/Charakter.webp';

  /// In welcher Reihenfolge die Plätze auf der Figur liegen, von unten
  /// nach oben. Die Rüstung reicht bis unter den Helm, die Stiefel
  /// stehen über ihrem Saum, die Waffe liegt vor der Rüstung.
  ///
  /// **Von den Schuhen hat bisher nur der Schattenstiefel ein Bild**; die
  /// übrigen neun lassen die Füsse frei, das geht ohne Eintrag.
  static const List<GearSlot> layers = <GearSlot>[
    GearSlot.ruestung,
    GearSlot.schuhe,
    GearSlot.waffe,
    GearSlot.helm,
  ];

  /// Item-Id → Zeichnung **auf der Figur**, nicht das Ladenbild.
  ///
  /// Jede Datei liegt auf derselben 256er-Fläche wie [assetPath] und
  /// sitzt deckungsgleich darüber — kein Versatz, keine Rechnung. Ein
  /// neues Stück ohne Eintrag hier steht im Laden, nur die Figur trägt
  /// es nicht; `test/character_figure_test.dart` meldet das für jeden
  /// Platz in [layers].
  ///
  /// **Die Helme sind gezeichnet, Rüstungen und Waffen erzeugt**, aus den
  /// Ladenbildern mit `tool/figur_ausruestung.py`. Wer eine davon von
  /// Hand ersetzt, nimmt sie dort aus der Liste.
  static const Map<String, String> overlays = <String, String>{
    // Helm — gezeichnet
    'gear-lederkappe': 'assets/character/Charakter_Lederkappe.webp',
    'gear-eisenhaube': 'assets/character/Charakter_Eisenhaube.webp',
    'gear-schuppenhaube': 'assets/character/Charakter_Schuppenhaube.webp',
    'gear-visierhelm': 'assets/character/Charakter_Visierhelm.webp',
    'gear-turnierhelm': 'assets/character/Charakter_Turnierhelm.webp',
    'gear-drachenhelm': 'assets/character/Charakter_Drachenhelm.webp',
    'gear-runenkrone': 'assets/character/Charakter_Runenkrone.webp',
    'gear-krone-des-hochwaechters':
        'assets/character/Charakter_KroneDesHochwaechters.webp',
    // Seit ADR-0077 — umgefärbte Lederkappe, `tool/item_icons.py`
    'gear-falkenhaube': 'assets/character/Charakter_Falkenhaube.webp',
    'gear-fledermaushaube': 'assets/character/Charakter_Fledermaushaube.webp',
    // Rüstung — erzeugt
    'gear-lederwams': 'assets/character/Charakter_Lederwams.webp',
    'gear-gestepptes-wams': 'assets/character/Charakter_GesteppteWams.webp',
    'gear-schuppenpanzer': 'assets/character/Charakter_Schuppenpanzer.webp',
    'gear-kettenpanzer': 'assets/character/Charakter_Kettenpanzer.webp',
    'gear-plattenharnisch': 'assets/character/Charakter_Plattenharnisch.webp',
    'gear-drachenschuppenpanzer':
        'assets/character/Charakter_Drachenschuppenpanzer.webp',
    'gear-runenharnisch': 'assets/character/Charakter_Runenharnisch.webp',
    'gear-titanenpanzer': 'assets/character/Charakter_Titanenpanzer.webp',
    // Seit ADR-0077 — umgefärbtes Lederwams, `tool/item_icons.py`
    'gear-flickenmantel': 'assets/character/Charakter_Flickenmantel.webp',
    'gear-nachtmantel': 'assets/character/Charakter_Nachtmantel.webp',
    // Schuhe — gezeichnet, `tool/pixel/schattenstiefel.px.js`
    'gear-schattenstiefel': 'assets/character/Charakter_Schattenstiefel.webp',
    // Waffe — erzeugt mit `tool/figur_posen.py`: das Ladenbild in der
    // Faust seiner Pose (30.11.2026)
    'gear-kurzbogen': 'assets/character/Charakter_Kurzbogen.webp',
    'gear-uebungsklinge': 'assets/character/Charakter_Uebungsklinge.webp',
    'gear-streitkolben': 'assets/character/Charakter_Streitkolben.webp',
    'gear-geschliffene-klinge':
        'assets/character/Charakter_GeschliffeneKlinge.webp',
    'gear-kriegsstab': 'assets/character/Charakter_Kriegsstab.webp',
    'gear-eichenstab': 'assets/character/Charakter_Eichenstab.webp',
    'gear-wanderstab': 'assets/character/Charakter_Wanderstab.webp',
    'gear-runenstab': 'assets/character/Charakter_Runenstab.webp',
    'gear-sternenstab': 'assets/character/Charakter_Sternenstab.webp',
    'gear-zweihaender': 'assets/character/Charakter_Zweihaender.webp',
    'gear-langbogen': 'assets/character/Charakter_Langbogen.webp',
    'gear-sonnenklinge': 'assets/character/Charakter_Sonnenklinge.webp',
    'gear-langspeer': 'assets/character/Charakter_Langspeer.webp',
    'gear-blutsichel': 'assets/character/Charakter_Blutsichel.webp',
  };

  /// **Welche Pose eine Waffe verlangt** — nach der Art ihres Ladenbilds:
  /// Bögen wie der Bogen, Stäbe und Speere wie der Stab, alles andere wie
  /// das Schwert. Ohne Waffe null.
  static FigurPose? poseFor(Iterable<String> worn) {
    for (final id in worn) {
      final item = GearCatalog.byId(id);
      if (item == null || item.slot != GearSlot.waffe) continue;
      final pfad = GearIcons.forItemId(id) ?? '';
      if (pfad.contains('/Boegen/')) return FigurPose.bogen;
      if (pfad.contains('/Staebe/') || pfad.contains('/Speere/')) {
        return FigurPose.stab;
      }
      return FigurPose.schwert;
    }
    return null;
  }

  /// Die Zeichnungen, die über der Figur liegen, von unten nach oben —
  /// zuletzt die Hände der Pose.
  static List<String> overlaysFor(Iterable<String> worn) {
    final ids = worn.toSet();
    final pose = poseFor(ids);
    return <String>[
      for (final slot in layers)
        for (final item in GearCatalog.forSlot(slot))
          if (ids.contains(item.id) && overlays[item.id] != null)
            overlays[item.id]!,
      ?pose?.haende,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return _Figur(
      figur: poseFor(worn)?.figur ?? assetPath,
      overlays: overlaysFor(worn),
    );
  }
}

/// Das Bild selbst — oder ein Platzhalter, wenn es fehlt.
///
/// **Der Platzhalter ist kein Beiwerk.** Die Bilder dieses Projekts sind
/// schon einmal wieder aus dem Repo geflogen (Sitzung 27.08.), und ein
/// `Image.asset` auf eine fehlende Datei wirft. Ein Startbildschirm, der
/// wegen eines fehlenden Bildes gar nicht erscheint, wäre der teuerste
/// denkbare Preis für eine Zeichnung.
class _Figur extends StatelessWidget {
  const _Figur({required this.figur, required this.overlays});

  final String figur;
  final List<String> overlays;

  @override
  Widget build(BuildContext context) {
    // Die Zeichnung ist quadratisch und bekommt die kürzere Seite der
    // Fläche. Ob hart oder weich skaliert wird, entscheidet `PixelArt`.
    // Jedes Stück bekommt dieselbe Seite und liegt damit deckungsgleich.
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.biggest.shortestSide;
        return Stack(
          alignment: Alignment.center,
          children: <Widget>[
            PixelArt(
              assetPath: figur,
              side: side,
              fallback: const _KeineFigur(),
            ),
            for (final bild in overlays)
              PixelArt(
                key: ValueKey<String>(bild),
                assetPath: bild,
                side: side,
                fallback: const SizedBox.shrink(),
              ),
          ],
        );
      },
    );
  }
}

class _KeineFigur extends StatelessWidget {
  const _KeineFigur();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.person_outline, size: 56, color: Palette.muted),
          SizedBox(height: 8),
          Text(
            'Noch kein Bild',
            style: TextStyle(fontSize: 12, color: Palette.muted),
          ),
        ],
      ),
    );
  }
}

/// **Der Kopf der eigenen Figur im Kreis** — wie der Mentor neben seinen
/// Sätzen (`MentorBild`), samt Helm, wenn einer getragen wird
/// (Frederik, 07.11.2026). Ein Ausschnitt aus [CharacterFigure], kein
/// eigenes Bild: Jeder Helm, der auf die Figur passt, passt auch hier.
class CharacterKopf extends StatelessWidget {
  const CharacterKopf({required this.seite, this.worn = const [], super.key});

  final double seite;

  /// Wie bei [CharacterFigure].
  final List<String> worn;

  /// Der Ausschnitt auf der 256er-Fläche: Kopf samt Helm, ohne Rumpf.
  /// Gemessen an `Charakter.webp` (Kopf 88–168 × 24–108) und den höchsten
  /// Helmen (Lederkappe ab 12).
  static const Rect ausschnitt = Rect.fromLTWH(73, 8, 110, 110);

  @override
  Widget build(BuildContext context) {
    final k = seite / ausschnitt.width;
    return Container(
      width: seite,
      height: seite,
      decoration: BoxDecoration(
        color: Palette.backgroundRaised,
        shape: BoxShape.circle,
        border: Border.all(color: Palette.metallKante, width: 2),
      ),
      child: ClipOval(
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: <Widget>[
            Positioned(
              left: -ausschnitt.left * k,
              top: -ausschnitt.top * k,
              width: PixelArt.assetSize * k,
              height: PixelArt.assetSize * k,
              child: CharacterFigure(worn: worn),
            ),
          ],
        ),
      ),
    );
  }
}
