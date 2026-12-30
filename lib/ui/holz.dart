import 'package:flutter/material.dart';

import 'dauer.dart';
import 'druck.dart';
import 'flaeche.dart';
import 'menue_leiste.dart';
import 'palette.dart';
import 'schrift.dart';
import 'tafel_um_inhalt.dart';

/// Die Flächen der Oberfläche: Knopf, Balken, Karte, Dialog, Blatt.
///
/// **Seit ADR-0110 aus Stein und Metall.** Stein trägt Inhalt, Metall
/// drückt man; wie beides aussieht, steht in `lib/ui/flaeche.dart`. Hier
/// stehen die Widgets, die es tragen, und ihre Maße.
///
/// **Die Namen sind älter als das Aussehen.** Bis zum 30.12.2026 war das
/// alles Holz. Umbenannt wurde nichts: Es wären siebzig Dateien, und das
/// Design soll sich zur Not in einem Stück zurücknehmen lassen.
abstract final class Holz {
  /// Wie hoch ein Hauptknopf ist.
  static const double plankeHoehe = 46;

  /// Wie weit der Inhalt vom Rand einer Tafel oder Gruppe wegbleibt.
  static const double kartenRand = 12;

  /// Der Wert für „keine Hervorhebung“ bei [HolzKarte.edgeColor]: eine
  /// Fläche ohne Akzent trägt nur ihre Haarlinie.
  static const Color kante = Palette.haarlinie;

  /// Der Knopf ist 14 × 14 Bildpunkte, dreifach gezeichnet — so groß wie
  /// ein Symbolknopf in der Kopfzeile.
  static const double knopfSeite = 14 * 3;

  /// Hintergrund eines Hauptknopfs — für `ButtonStyle.backgroundBuilder`.
  ///
  /// So bekommen **alle** `FilledButton`s die Platte über das Theme, statt
  /// dass jede der zwanzig Stellen einzeln umgebaut wird.
  static Widget buttonBackground(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) => _knopf(states, child, wichtig: false);

  /// Der Knopf einer wichtigen Aktion: dieselbe Platte, goldene Kante.
  /// **Höchstens einer je Bildschirm** — sonst ist keiner wichtig.
  static Widget wichtigerKnopf(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) => _knopf(states, child, wichtig: true);

  static Widget _knopf(
    Set<WidgetState> states,
    Widget? child, {
    required bool wichtig,
  }) {
    final aus = states.contains(WidgetState.disabled);
    final gedrueckt = states.contains(WidgetState.pressed);

    Widget flaeche = DecoratedBox(
      decoration: Flaeche.knopf(gedrueckt: gedrueckt, wichtig: wichtig),
      child: child,
    );
    // Ausgegraut, nicht ausgeblendet: Ein gesperrter Knopf soll als Knopf
    // lesbar bleiben — er sagt, dass es hier etwas gibt, nur noch nicht.
    if (aus) flaeche = Opacity(opacity: 0.45, child: flaeche);
    return DruckSkala(gedrueckt: gedrueckt, child: flaeche);
  }

  /// Der Stil aller Hauptknöpfe.
  static ButtonStyle buttonStyle() {
    return ButtonStyle(
      backgroundColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? Palette.textOnDarkDim
            : Palette.textOnDark,
      ),
      overlayColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      shadowColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      elevation: const WidgetStatePropertyAll<double>(0),
      shape: const WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(),
      ),
      minimumSize: const WidgetStatePropertyAll<Size>(Size(88, plankeHoehe)),
      padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(horizontal: 20),
      ),
      textStyle: const WidgetStatePropertyAll<TextStyle>(
        TextStyle(
          // Ein Knopf erbt die Schrift des Themes nicht, sobald er einen
          // eigenen Stil hat — ohne sie stünde hier die des Systems.
          fontFamily: Schrift.app,
          fontFeatures: Schrift.ziffern,
          fontWeight: FontWeight.bold,
          fontSize: 15,
          // Helle Schrift auf Holz braucht einen Rand, sonst verschwimmt
          // sie auf den helleren Maserungen.
          shadows: Flaeche.schriftSchatten,
        ),
      ),
      backgroundBuilder: buttonBackground,
    );
  }

  /// Hintergrund eines Symbolknopfs.
  static Widget iconButtonBackground(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) {
    final gedrueckt = states.contains(WidgetState.pressed);
    Widget flaeche = DecoratedBox(
      decoration: Flaeche.knopfKlein(gedrueckt: gedrueckt),
      child: child,
    );
    if (states.contains(WidgetState.disabled)) {
      flaeche = Opacity(opacity: 0.45, child: flaeche);
    }
    return DruckSkala(gedrueckt: gedrueckt, child: flaeche);
  }

  /// Der Stil aller Symbolknöpfe — Zurück, Plus, Zahnrad.
  static ButtonStyle iconButtonStyle() {
    return ButtonStyle(
      foregroundColor: const WidgetStatePropertyAll<Color>(Palette.textOnDark),
      overlayColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      fixedSize: const WidgetStatePropertyAll<Size>(Size.square(knopfSeite)),
      iconSize: const WidgetStatePropertyAll<double>(20),
      shape: const WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(),
      ),
      backgroundBuilder: iconButtonBackground,
    );
  }
}

/// Ein Balken — Leben, Mana, Erfahrung.
///
/// Ersetzt `LinearProgressIndicator` dort, wo ein Wert sichtbar sein soll:
/// eine dunkle Rinne im Stein, darin die Füllung mit einem Glanz im
/// oberen Drittel.
class HolzBalken extends StatelessWidget {
  const HolzBalken({
    required this.value,
    required this.color,
    this.zoom = 1,
    super.key,
  });

  /// Zwischen 0 und 1; alles darüber oder darunter wird abgeschnitten.
  final double value;
  final Color color;

  /// 1 oder 2: 12 oder 24 Punkte hoch, samt der Luft darum.
  final int zoom;

  /// Die Luft über und unter der Rinne.
  static const double _luft = 2.5;

  /// Wie weit die Füllung vom Rand der Rinne wegbleibt.
  static const double randInnen = 1.5;

  double get height => 12.0 * zoom;

  @override
  Widget build(BuildContext context) {
    final s = zoom.toDouble();
    final anteil = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);

    return SizedBox(
      height: height,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: _luft * s),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: Palette.trackOnDark,
            border: Border.fromBorderSide(
              BorderSide(color: Palette.rinnenRand),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(randInnen * s),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: anteil,
                heightFactor: 1,
                child: DecoratedBox(decoration: Flaeche.fuellung(color)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Die Tafel eines Dialogs: Stein mit einer Bronzekante — oder einer
/// goldenen, wenn es etwas zu feiern gibt.
class HolzRahmen extends StatelessWidget {
  const HolzRahmen({required this.child, this.golden = false, super.key});

  final Widget child;

  /// Eine Belohnung: Aufstieg, Beute, Errungenschaft.
  final bool golden;

  /// Wie weit der Inhalt vom Rand wegbleibt.
  static const double rand = 10;

  @override
  Widget build(BuildContext context) {
    return TafelUmInhalt(
      decoration: Flaeche.karte(
        dichte: 1,
        farbe: Palette.surfaceSheet,
        betont: golden ? Palette.edelgold : Palette.metallKante,
      ),
      maler: const SteinMaler(),
      rand: rand,
      child: Padding(padding: const EdgeInsets.all(rand), child: child),
    );
  }
}

/// Eine Karte aus Stein — **die** Fläche für alles, was auf dem dunklen
/// Grund liegt.
///
/// **Wer eine Fläche baut, nimmt diese.** Ein `Container` mit
/// `Palette.surface` und runden Ecken hätte weder die angeschnittenen
/// Ecken noch das Licht von oben und fiele daneben auf.
///
/// Ausgenommen sind Kacheln in Rastern (`ItemMaler`), Knöpfe und Kreise.
class HolzKarte extends StatelessWidget {
  const HolzKarte({
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color = Palette.surface,
    this.edgeColor = Holz.kante,
    this.golden = false,
    super.key,
  });

  final Widget child;

  /// Etwas Verdientes: goldene Kante. Eine eigene [edgeColor] geht vor.
  final bool golden;

  /// Abstand des Inhalts vom Rand.
  final EdgeInsetsGeometry padding;

  /// Der Ton des Steins. Nur für die wenigen Flächen, die bewusst anders
  /// getönt sind — etwa ein verdienter oder abgehakter Eintrag.
  final Color color;

  /// Eine andere Farbe als [Holz.kante] hebt die Karte hervor: Ihre Kante
  /// leuchtet dann in dieser Farbe.
  final Color edgeColor;

  /// Wie lange ein Wechsel von [color] oder [edgeColor] dauert. Abhaken
  /// soll sichtbar *passieren*, nicht nur umspringen.
  static const Duration wechsel = Dauer.uebergang;

  @override
  Widget build(BuildContext context) {
    final betont = edgeColor != Holz.kante
        ? edgeColor
        : golden
        ? Palette.edelgold
        : null;
    return Padding(
      padding: const EdgeInsets.all(2),
      child: AnimatedContainer(
        duration: wechsel,
        curve: Curves.easeOut,
        clipBehavior: Clip.antiAlias,
        decoration: Flaeche.karte(
          farbe: color,
          betont: betont,
          dichte: color == Palette.surface ? Flaeche.kartenDichte : 1,
        ),
        // **Ein durchsichtiges Material auf dem Stein.** Listeneinträge
        // und Knöpfe malen ihre Tipp-Welle auf das nächste Material
        // darüber; ohne dieses hier läge die Farbe der Karte dazwischen
        // und verdeckte sie. Flutter meldet das bei `ListTile` sogar.
        child: Material(
          type: MaterialType.transparency,
          child: CustomPaint(
            painter: const SteinMaler(),
            child: Padding(
              padding: padding.add(const EdgeInsets.all(4)),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Der dunkle Streifen hinter einer **Gruppe von Knöpfen** — die Kreise
/// der Startseite, oben und unten bündig am Rand.
class HolzGruppe extends StatelessWidget {
  const HolzGruppe({
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(4, 8, 4, 4),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Palette.backgroundRaised.withValues(alpha: 0.94),
            Palette.nacht.withValues(alpha: 0.94),
          ],
        ),
        border: const Border.symmetric(
          horizontal: BorderSide(color: Palette.haarlinie),
        ),
      ),
      child: Padding(
        padding: padding.add(const EdgeInsets.all(Holz.kartenRand)),
        child: child,
      ),
    );
  }
}

/// Ein Dialog auf einer Steintafel — für `showDialog`.
///
/// Der Dialog selbst wird durchsichtig, die Tafel trägt ihn, innen bleibt
/// ein gewöhnlicher [AlertDialog] mit seinen Knöpfen.
class HolzDialog extends StatelessWidget {
  const HolzDialog({required this.child, this.golden = false, super.key});

  /// Eine Belohnung: goldene Kante.
  final bool golden;

  /// Meist ein [AlertDialog]. Er verliert seine eigenen Ecken und seinen
  /// Schatten.
  final Widget child;

  static const EdgeInsets _abstand = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 24,
  );

  @override
  Widget build(BuildContext context) {
    // **Aus dem Platz, nicht aus dem Bildschirm.** `MediaQuery` meldet im
    // Browser das ganze Fenster, `PhoneFrame` zeigt aber nur 844 Punkte
    // davon — mit der Fenstergröße lief der Dialog dort um 256 über.
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: _abstand,
      child: LayoutBuilder(
        builder: (context, platz) {
          final hoehe = platz.maxHeight - 2 * HolzRahmen.rand;
          return HolzRahmen(
            golden: golden,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: hoehe > 0 ? hoehe : 0),
              child: Theme(
                data: Theme.of(context).copyWith(
                  dialogTheme: DialogThemeData(
                    titleTextStyle: MenueLeiste.titel.copyWith(fontSize: 25),
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    insetPadding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(),
                  ),
                ),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Ein Blatt von unten — für `showModalBottomSheet` mit durchsichtigem
/// Hintergrund.
class HolzBlatt extends StatelessWidget {
  const HolzBlatt({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: HolzKarte(
        padding: EdgeInsets.zero,
        color: Palette.surfaceSheet,
        child: child,
      ),
    );
  }
}
