import 'package:flutter/material.dart';
import 'package:gear/gear.dart';

import '../ui/pixel_art.dart';

/// Welches Bild zu einem Ausrüstungsstück gehört.
///
/// **Reine Darstellung.** Was ein Stück *tut*, steht in `package:gear`;
/// hier steht nur, wie es aussieht — dieselbe Trennung wie bei
/// [MoveIcons] für die Züge.
///
/// **Jedes der sechzig Stücke hat eins** — seit dem 21.09. die ersten
/// achtundvierzig aus dem Raven-Fantasy-Paket (64 × 64, Frederiks
/// Download), damit Laden, Charakter und Fähigkeiten einen Stil haben.
/// Davor waren es vier gemalte Waffen und achtzehn erzeugte Stücke; das
/// Werkzeug dafür ist entfallen, es hätte die Raven-Bilder beim nächsten
/// Lauf überschrieben. Die zwölf aus ADR-0077 sind gezeichnet
/// (`tool/item_icons.py`), weil das Paket nur bei Frederik liegt.
///
/// **Ein Bild kommt in zwei Schritten dazu:**
///
/// 1. Datei unter `assets/` ablegen, auf 64 × 64 gezeichnet und als
///    [assetSize] Pixel abgelegt. Steht der Ordner noch nicht in
///    `pubspec.yaml`, kommt er dort dazu.
/// 2. Eine Zeile in [_dateien] ergänzen.
///
/// `test/gear_icon_test.dart` prüft danach von selbst mit, dass die Id im
/// Katalog existiert und die Datei wirklich geladen werden kann.
///
/// **Hier steht ein Pfad und kein Dateiname**, anders als bei
/// [MoveIcons]. Der Grund ist der Umweg, den ein Bild nimmt: Gezeichnet
/// wird eine *Klinge*, eingesetzt wird sie als *Übungsklinge*. Die
/// Zeichnungen liegen deshalb nach Art sortiert (`Waffen/Schwerter/`),
/// und welche davon welches Stück darstellt, entscheidet genau diese
/// Tabelle. Die Alternative — jede Datei auf ihre Item-Id umbenennen —
/// hätte die Ordnung zerstört, in der gezeichnet wird, und beim Malen
/// gibt es die Id noch gar nicht.
abstract final class GearIcons {
  /// Item-Id → Pfad der Zeichnung.
  ///
  /// Nach Platz sortiert, innerhalb eines Platzes nach Seltenheit — so,
  /// wie der Katalog sie führt. Welche Nummer aus dem Raven-Paket hinter
  /// welcher Datei steht, hält `assets/RAVEN.md` fest.
  static const Map<String, String> _dateien = <String, String>{
    'gear-kurzbogen': 'assets/Waffen/Boegen/Kurzbogen.webp',
    'gear-uebungsklinge': 'assets/Waffen/Schwerter/Uebungsklinge.webp',
    'gear-streitkolben': 'assets/Waffen/Kolben/Streitkolben.webp',
    'gear-geschliffene-klinge':
        'assets/Waffen/Schwerter/GeschliffeneKlinge.webp',
    'gear-kriegsstab': 'assets/Waffen/Staebe/Kriegsstab.webp',
    // Die Stäbe der Skalierung (08.11.2026) — vorerst der umgefärbte
    // Kriegsstab, bis eigene gezeichnet sind.
    'gear-eichenstab': 'assets/Waffen/Staebe/Eichenstab.webp',
    'gear-wanderstab': 'assets/Waffen/Staebe/Wanderstab.webp',
    'gear-runenstab': 'assets/Waffen/Staebe/Runenstab.webp',
    'gear-sternenstab': 'assets/Waffen/Staebe/Sternenstab.webp',
    'gear-zweihaender': 'assets/Waffen/Schwerter/Zweihaender.webp',
    // Gezeichnet mit pxl: tool/pixel/bogen_verwachsen.px.js (04.11.2026).
    'gear-langbogen': 'assets/Waffen/Boegen/Wurzelbogen.webp',
    'gear-sonnenklinge': 'assets/Waffen/Schwerter/Sonnenklinge.webp',
    'gear-lederwams': 'assets/Ruestung/Lederwams.webp',
    'gear-gestepptes-wams': 'assets/Ruestung/GesteppteWams.webp',
    'gear-schuppenpanzer': 'assets/Ruestung/Schuppenpanzer.webp',
    'gear-kettenpanzer': 'assets/Ruestung/Kettenpanzer.webp',
    'gear-plattenharnisch': 'assets/Ruestung/Plattenharnisch.webp',
    'gear-drachenschuppenpanzer': 'assets/Ruestung/Drachenschuppenpanzer.webp',
    'gear-runenharnisch': 'assets/Ruestung/Runenharnisch.webp',
    'gear-titanenpanzer': 'assets/Ruestung/Titanenpanzer.webp',
    'gear-lederkappe': 'assets/Helme/Lederkappe.webp',
    'gear-eisenhaube': 'assets/Helme/Eisenhaube.webp',
    'gear-schuppenhaube': 'assets/Helme/Schuppenhaube.webp',
    'gear-visierhelm': 'assets/Helme/Visierhelm.webp',
    'gear-turnierhelm': 'assets/Helme/Turnierhelm.webp',
    'gear-drachenhelm': 'assets/Helme/Drachenhelm.webp',
    'gear-runenkrone': 'assets/Helme/Runenkrone.webp',
    'gear-krone-des-hochwaechters': 'assets/Helme/KroneDesHochwaechters.webp',
    'gear-feste-stiefel': 'assets/Schuhe/FesteStiefel.webp',
    'gear-genagelte-stiefel': 'assets/Schuhe/GenagelteStiefel.webp',
    'gear-schienbeinschutz': 'assets/Schuhe/Schienbeinschutz.webp',
    'gear-stahlbeinlinge': 'assets/Schuhe/Stahlbeinlinge.webp',
    'gear-schwere-schienen': 'assets/Schuhe/SchwereSchienen.webp',
    'gear-windlaeufer': 'assets/Schuhe/Windlaeufer.webp',
    'gear-drachenschuppenstiefel': 'assets/Schuhe/Drachenschuppenstiefel.webp',
    'gear-stiefel-des-titanen': 'assets/Schuhe/StiefelDesTitanen.webp',
    'gear-schlichter-ring': 'assets/Ringe/SchlichterRing.webp',
    'gear-kupferring': 'assets/Ringe/Kupferring.webp',
    'gear-taktring': 'assets/Ringe/Taktring.webp',
    'gear-siegelring': 'assets/Ringe/Siegelring.webp',
    'gear-aderring': 'assets/Ringe/Aderring.webp',
    'gear-sternenring': 'assets/Ringe/Sternenring.webp',
    'gear-ring-der-glut': 'assets/Ringe/RingDerGlut.webp',
    'gear-ring-des-erzdaemons': 'assets/Ringe/RingDesErzdaemons.webp',
    'gear-glasperle': 'assets/Talismane/Glasperle.webp',
    'gear-flusskiesel': 'assets/Talismane/Flusskiesel.webp',
    'gear-bernsteinamulett': 'assets/Talismane/Bernsteinamulett.webp',
    'gear-silberamulett': 'assets/Talismane/Silberamulett.webp',
    'gear-runenamulett': 'assets/Talismane/Runenamulett.webp',
    'gear-phoenixfeder': 'assets/Talismane/Phoenixfeder.webp',
    'gear-drachenzahn': 'assets/Talismane/Drachenzahn.webp',
    'gear-herz-des-titanen': 'assets/Talismane/HerzDesTitanen.webp',
    // Seit ADR-0077 — gezeichnet mit `tool/item_icons.py`, nicht Raven.
    'gear-langspeer': 'assets/Waffen/Speere/Langspeer.webp',
    'gear-blutsichel': 'assets/Waffen/Sicheln/Blutsichel.webp',
    'gear-flickenmantel': 'assets/Ruestung/Flickenmantel.webp',
    'gear-nachtmantel': 'assets/Ruestung/Nachtmantel.webp',
    'gear-falkenhaube': 'assets/Helme/Falkenhaube.webp',
    'gear-fledermaushaube': 'assets/Helme/Fledermaushaube.webp',
    'gear-hasenlaeufer': 'assets/Schuhe/Hasenlaeufer.webp',
    'gear-schattenstiefel': 'assets/Schuhe/Schattenstiefel.webp',
    'gear-vampirhose': 'assets/Hosen/Vampirhose.webp',
    'gear-waechterhose': 'assets/Hosen/Waechterhose.webp',
    'gear-plattenhose': 'assets/Hosen/Plattenhose.webp',
    'gear-gesteppte-hose': 'assets/Hosen/GesteppteHose.webp',
    'gear-drachenschuppenhose': 'assets/Hosen/Drachenschuppenhose.webp',
    'gear-seelenring': 'assets/Ringe/Seelenring.webp',
    'gear-frostreif': 'assets/Ringe/Frostreif.webp',
    'gear-echostein': 'assets/Talismane/Echostein.webp',
    'gear-irrlichtamulett': 'assets/Talismane/Irrlichtamulett.webp',
  };

  /// Der Pfad zum Bild, oder `null` wenn es für dieses Stück keins gibt.
  static String? forItemId(String itemId) => _dateien[itemId];

  /// Alle Item-Ids, für die es ein Bild gibt.
  static Iterable<String> get itemIds => _dateien.keys;

  /// **Das Bild einer Gruppe** (ADR-0083): Beute am Boden der Grube und
  /// auf der Rückseite im Siegerblatt zeigt nur, *welcher Platz* es ist —
  /// ein Schwert, ein Stiefel —, nicht welches Stück. Gezeichnet wird der
  /// Umriss dieses Bildes in der Farbe der Seltenheit, damit es nicht wie
  /// ein bestimmtes Stück aussieht.
  static String gruppeFor(GearSlot slot) {
    return switch (slot) {
      GearSlot.waffe => 'assets/Waffen/Schwerter/Uebungsklinge.webp',
      GearSlot.ruestung => 'assets/Ruestung/Lederwams.webp',
      GearSlot.helm => 'assets/Helme/Eisenhaube.webp',
      GearSlot.schuhe => 'assets/Schuhe/FesteStiefel.webp',
      GearSlot.ring => 'assets/Ringe/SchlichterRing.webp',
      GearSlot.talisman => 'assets/Talismane/Bernsteinamulett.webp',
      GearSlot.hose => 'assets/Hosen/Waechterhose.webp',
    };
  }

  /// Das Ersatzzeichen für einen Platz, solange die Bilder fehlen.
  static IconData fallbackFor(GearSlot slot) {
    return switch (slot) {
      GearSlot.waffe => Icons.colorize,
      GearSlot.ruestung => Icons.shield_outlined,
      GearSlot.helm => Icons.sports_motorsports_outlined,
      GearSlot.schuhe => Icons.directions_walk,
      GearSlot.ring => Icons.circle_outlined,
      GearSlot.talisman => Icons.auto_awesome_outlined,
      GearSlot.hose => Icons.straighten,
    };
  }

  /// **Gezeichnet auf 64 × 64, abgelegt als 256 × 256** — dieselbe
  /// Vorgabe wie bei [MoveIcons].
  ///
  /// Die Zahlen standen hier dreimal, wortgleich. Seit `PixelArt` daraus
  /// eine Entscheidung ableitet — hart skalieren oder weich — darf es sie
  /// nur noch einmal geben.
  static const int artSize = PixelArt.artSize;
  static const int assetSize = PixelArt.assetSize;
}
