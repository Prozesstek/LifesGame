import 'dart:async';

import 'package:lifes_game/combat/widgets/eingangs_glut.dart';
import 'package:lifes_game/combat/widgets/lauf_ende.dart';
import 'package:lifes_game/combat/widgets/schlund_leben.dart';
import 'package:lifes_game/haustier/widgets/haustier_bild.dart';
import 'package:lifes_game/home/widgets/berg_himmel.dart';
import 'package:lifes_game/lagerfeuer/widgets/feuer_bild.dart';
import 'package:lifes_game/theory/widgets/regal_licht.dart';
import 'package:lifes_game/ui/ladebildschirm.dart';
import 'package:lifes_game/ui/pulsieren.dart';
import 'package:lifes_game/ui/schild_leiste.dart';
import 'package:lifes_game/ui/spaeter_laden.dart';
import 'package:lifes_game/ui/item_glanz.dart';
import 'package:lifes_game/ui/umgebung.dart';

/// Läuft vor jeder Testdatei unter `test/`.
///
/// **Der Schlund im Eingang atmet in Tests nicht.** Eine Animation ohne
/// Ende lässt `pumpAndSettle` nie zur Ruhe kommen — jeder Test, der den
/// Eingang der Grube zeigt, liefe sonst in die Zeitgrenze. **Dasselbe
/// gilt für das Lagerfeuer** (ADR-0076), **das Haustier**, das sonst
/// endlos atmet, **was im Tutorial pulsiert** (`Pulsieren`) **und die Figur des
/// Ladebildschirms**.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  EingangsGlut.atmet = false;
  // Feuer, Augen und Nebel im Eingang, und der Sprung in den Schlund.
  SchlundLeben.lebt = false;
  // Strahlen und Funken hinter dem Siegerblatt.
  LaufEnde.lebt = false;
  FeuerBild.flackert = false;
  HaustierBild.lebt = false;
  // Wolken und Schnee hinter der Startseite ziehen ohne Ende.
  BergHimmel.lebt = false;
  Pulsieren.pulsiert = false;
  // Das Schild der Kopfzeile schwingt beim Öffnen ein.
  SchildLeiste.schwingt = false;
  // Funken auf Legendärem stiegen sonst ohne Ende.
  ItemGlanz.lebt = false;
  // Nebel und Funken hinter den Bildschirmen ziehen ohne Ende.
  Umgebung.lebt = false;
  // Bilder werden in Widget-Tests nie fertig entpackt; der Ladebildschirm
  // wartete sonst bis zu seiner Grenze, und die Figur liefe endlos.
  SpaeterLaden.vorbereiten = false;
  SpaeterLaden.voraus = false;
  Ladebildschirm.laeuft = false;
  // Laterne und Kerze im Regal der Theorie.
  RegalLicht.flackert = false;
  await testMain();
}
