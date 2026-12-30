import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'palette.dart';

/// Zeigt die App am Rechner in Handygröße, im Hochformat.
///
/// **Warum das nötig ist.** Das Ziel ist ein Handy im Hochformat, entwickelt
/// wird aber gegen Chrome — und ein Browserfenster ist breit. Ohne Rahmen
/// sieht man beim Bauen nie das Format, für das gebaut wird, und
/// Layoutfehler fallen erst auf dem Gerät auf. Ein `GridView`, das auf
/// breiten Fenstern Zeilen verschluckt, ist genau so einmal durchgerutscht
/// (`docs/context/gotchas.md`).
///
/// **Dieses Widget sitzt über `MaterialApp`.** Das ist der Grund für den
/// [Directionality]- und [DefaultTextStyle]-Aufbau weiter unten: Oberhalb
/// der App gibt es keine Textrichtung und keinen Standardstil, ein nacktes
/// [Text] wirft dort. Genau daran ist die erste Fassung gescheitert — mit
/// einem Überlauf quer über den Bildschirm statt einer Fehlermeldung.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({required this.child, this.enabled, super.key});

  final Widget child;

  /// Ob der Rahmen gezeigt wird — `null` heißt [showsFrameByDefault].
  ///
  /// Als Parameter und nicht als feste Abfrage, damit ein Test den Rahmen
  /// prüfen kann; sonst bliebe genau dieses Widget ungetestet, weil
  /// `kIsWeb` im Test immer falsch ist (`gotchas.md`).
  final bool? enabled;

  /// Ob der Rahmen von sich aus erscheint: **im Browser am Rechner, ja —
  /// im Browser auf einem Handy, nein.**
  ///
  /// `kIsWeb` allein reicht dafür nicht, und das ist seit der PWA keine
  /// Spitzfindigkeit mehr: Auf dem Startbildschirm eines iPhones läuft
  /// dieselbe Web-Fassung, und dort *ist* der Bildschirm bereits das
  /// Gerät. Die Größenprüfung in [build] fängt das nicht zuverlässig ab —
  /// ein iPhone Pro Max misst 430 × 932 Punkte, der Rahmen braucht
  /// 406 × 860. Er passt also und würde gezeichnet: ein Handy im Handy,
  /// mit schwarzem Rand drumherum.
  ///
  /// [defaultTargetPlatform] meldet im Browser das Gerät, auf dem der
  /// Browser läuft — genau die Unterscheidung, die hier gebraucht wird.
  static bool get showsFrameByDefault => kIsWeb && !_isHandheld;

  static bool get _isHandheld =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android;

  /// Die Maße eines gängigen Handys in logischen Pixeln.
  ///
  /// Bewusst eher schmal gewählt: Was hier passt, passt auf breiteren
  /// Geräten auch. Andersherum gilt das nicht.
  static const Size phoneSize = Size(390, 844);

  /// Ab welcher kürzesten Seite ein Gerät als Tablet zählt — dieselbe
  /// Grenze, ab der Android das Hochformat nicht mehr einhält.
  ///
  /// **Warum der Rahmen dort erscheint:** Mit targetSdk 36 dreht Android
  /// eine App auf Tablets und aufgeklappten Faltbaren mit, egal was im
  /// Manifest steht. Gebaut ist alles für ein Handy im Hochformat; auf
  /// 1280 × 800 gestreckt zerfiele es. Im Rahmen sieht das Tablet ein
  /// Handy, verkleinert, wenn es quer nicht ganz passt.
  static const double tabletShortestSide = 600;

  /// Dicke des gezeichneten Gehäuserands.
  static const double _bezel = 8;

  @override
  Widget build(BuildContext context) {
    final vonSelbst = enabled == null;
    if (!(enabled ?? (showsFrameByDefault || _isHandheld))) return child;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Auf einem Handy oder Tablet entscheidet die Größe: Ein Handy
        // ist selbst der Rahmen, ein Tablet bekommt einen.
        if (vonSelbst && _isHandheld) {
          if (constraints.biggest.shortestSide < tabletShortestSide) {
            return child;
          }
          return Directionality(
            textDirection: TextDirection.ltr,
            child: ColoredBox(
              color: Palette.scheinwerfer,
              child: Center(
                child: FittedBox(child: _Screen(child: child)),
              ),
            ),
          );
        }

        // Passt der Rahmen samt Gehäuse nicht ins Fenster, wird die App
        // einfach normal gezeigt. Ein Rahmen, der selbst überläuft, wäre
        // schlimmer als gar keiner.
        final needed = phoneSize + const Offset(_bezel, _bezel) * 2;
        final fits =
            constraints.hasBoundedHeight &&
            constraints.maxHeight >= needed.height &&
            constraints.maxWidth >= needed.width;

        if (!fits) return child;

        return Directionality(
          textDirection: TextDirection.ltr,
          child: ColoredBox(
            color: Palette.scheinwerfer,
            child: Center(child: _Screen(child: child)),
          ),
        );
      },
    );
  }
}

class _Screen extends StatelessWidget {
  const _Screen({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: PhoneFrame.phoneSize.width + PhoneFrame._bezel * 2,
      height: PhoneFrame.phoneSize.height + PhoneFrame._bezel * 2,
      decoration: BoxDecoration(
        color: Palette.metallKante,
        borderRadius: BorderRadius.circular(38),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Color(0x66000000), blurRadius: 28, spreadRadius: 4),
        ],
      ),
      padding: const EdgeInsets.all(PhoneFrame._bezel),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: SizedBox(
          width: PhoneFrame.phoneSize.width,
          height: PhoneFrame.phoneSize.height,
          child: child,
        ),
      ),
    );
  }
}
