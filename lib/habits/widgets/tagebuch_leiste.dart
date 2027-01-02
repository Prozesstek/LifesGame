import 'package:flutter/material.dart';

import '../../theory/widgets/buch_stil.dart';
import '../../ui/druck.dart';
import '../../ui/menue_leiste.dart';
import '../../ui/schild_leiste.dart';

/// **Das Schriftband über dem Tagebuch** (02.01.2027, Frederiks Bild):
/// hängt bei den Gewohnheiten, wo sonst das Schild an Ketten hängt.
class Schriftband extends StatelessWidget {
  const Schriftband({required this.titel, super.key});

  final String titel;

  static const String pfad = 'assets/UI/Schriftband.webp';

  /// Maße des Bildes, in seinen Bildpunkten, und das freie Feld darin.
  static const Size _bild = Size(1163, 274);
  static const Rect _feld = Rect.fromLTRB(165, 30, 998, 176);

  static const double _breite = 300;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 6),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _breite),
        child: AspectRatio(
          aspectRatio: _bild.aspectRatio,
          child: LayoutBuilder(
            builder: (context, platz) {
              final mass = platz.maxWidth / _bild.width;
              return Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: Image.asset(
                      pfad,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.medium,
                    ),
                  ),
                  Positioned.fromRect(
                    rect: Rect.fromLTRB(
                      _feld.left * mass,
                      _feld.top * mass,
                      _feld.right * mass,
                      _feld.bottom * mass,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        titel,
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(
                          fontFamily: MenueLeiste.schrift,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          height: 1,
                          color: BuchStil.tinte,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Der Zurück-Knopf aus Stein. Ein gewöhnlicher [BackButton] mit eigenem
/// Bild, damit Weg, Tooltip und Vorleser bleiben, wie sie sind.
class ZurueckStein extends StatelessWidget {
  const ZurueckStein({super.key});

  static const String pfad = 'assets/UI/Knopf_Zurueck.webp';
  static const double groesse = 42;

  @override
  Widget build(BuildContext context) {
    return Druck(
      child: ActionIconTheme(
        data: ActionIconThemeData(
          backButtonIconBuilder: (_) => Image.asset(
            pfad,
            width: groesse,
            height: groesse,
            filterQuality: FilterQuality.medium,
          ),
        ),
        child: BackButton(
          style: ButtonStyle(
            // Ohne die Metallplatte des Themes.
            backgroundBuilder: (_, _, child) => child ?? const SizedBox(),
            padding: const WidgetStatePropertyAll<EdgeInsets>(EdgeInsets.zero),
            fixedSize: const WidgetStatePropertyAll<Size>(
              Size.square(SchildLeiste.hoehe - 4),
            ),
          ),
        ),
      ),
    );
  }
}

/// **Der Plus-Knopf unten rechts** (ADR-0089), ein Beschlag wie an den
/// Ecken des Buchs.
class PlusMedaillon extends StatelessWidget {
  const PlusMedaillon({required this.onTap, super.key});

  final VoidCallback onTap;

  static const String pfad = 'assets/UI/Medaillon_Plus.webp';
  static const double groesse = 72;

  @override
  Widget build(BuildContext context) {
    return Druck(
      child: Tooltip(
        message: 'Neue Gewohnheit',
        child: Semantics(
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Image.asset(
              pfad,
              width: groesse,
              height: groesse,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }
}
