# Fallstricke

> Dinge, die überraschend waren oder Zeit gekostet haben. Ein Eintrag hier spart
> dem anderen im Team denselben Abend. Neueste oben.

## Ein `AlertDialog` nimmt immer die volle Höhe

Er richtet sich in seinem Platz mittig aus (`Align`). Ein Rahmen um den
Dialog misst deshalb den ganzen Bildschirm, nicht den Kasten in der Mitte
(30.12.2026, nur in der Vorschau zu sehen, kein Test meldet es).

**Abhilfe:** `TafelUmInhalt` sucht beim Malen die ausgerichtete Fläche und
legt die Tafel darum. Der Dialog selbst bleibt durchsichtig: Wer
`backgroundColor` setzt, legt einen Kasten auf die Tafel.

## Zwei `flutter test` auf dieselbe Datei hängen einander auf

Gleichzeitig gestartet schreiben beide denselben Zwischenspeicher unter
`build/test_cache`. Einer fällt mit „Cannot copy file“ um und **beendet
sich nicht** (30.12.2026).

**Abhilfe:** je Lauf ein eigenes `--dart-define=TEIL=…`, dann hat jeder
seinen eigenen Zwischenspeicher — und ein `timeout` davor.

## Ein weicher Trennstrich bricht um, wird aber nicht gezeichnet

Flutter (3.44, Skia/SkParagraph) behandelt U+00AD als Umbruchstelle —
und zeichnet am Zeilenende **keinen** Strich: „trai / niert“ steht dann
ohne Hinweis untereinander (12.11.2026 gerendert). `hyphens: auto` gibt
es nicht.

**Abhilfe:** `Blocksatz` (`lib/theory/widgets/blocksatz.dart`) legt den
Absatz zur Probe an und setzt an jeder Zeile, die an einem weichen Strich
endet, einen echten. Wo die Trennung erlaubt ist, rechnet
`Silbentrennung`.

## Wer zur Probe misst, darf nicht anders zeichnen

`Blocksatz` misst mit einem `TextPainter` ohne geerbten Stil. Das Bild
erbte über `DefaultTextStyle` den Buchstabenabstand des Themes und brach
anders um: Striche standen mitten in der Zeile, und neben der Initiale
fehlten ganze Wörter, weil die Teilung an der gemessenen Stelle lag
(12.11.2026, nur in der Vorschau zu sehen).

**Regel:** Wer mit `TextPainter` vorausrechnet, wo umbrochen wird, legt
um das Bild ein `DefaultTextStyle(style: TextStyle())` — oder misst mit
genau dem Stil, den das Bild erbt. `test/blocksatz_test.dart` gibt dem
Theme absichtlich einen Buchstabenabstand.

## Die Release-APK kommt ohne `INTERNET` nicht ins Netz

Flutter setzt `android.permission.INTERNET` nur in
`android/app/src/debug/AndroidManifest.xml`. Im Debug-Build geht jede
Anfrage, die Release-APK scheitert still — bis zum Feedback (11.11.2026)
brauchte die App kein Netz, und niemand merkte es.

**Regel:** Wer etwas ins Netz schickt, prüft
`android/app/src/main/AndroidManifest.xml`.

## Was über den Rand eines `Stack` ragt, nimmt keinen Tipp an

Das X auf der Vorschau im Feedback-Blatt saß mit `Positioned(top: -10)`
halb außerhalb — sichtbar, aber Flutter prüft Tipps nur innerhalb der
Fläche des Elternteils. Dazu hatte die Vorschau keine Größe, solange das
Bild dekodierte. Gefunden hat es ein Widget-Test.

**Regel:** Tippflächen ganz in ihren Stapel legen und Bildern eine feste
Fläche geben.

## Ein Maler, der nur bei eigenen Anlässen neu malt, verpasst ein Ziel, das wandert

Der Schleier des Scheinwerfers misst seine Löcher beim Malen aus — gemalt
wurde aber nur beim Ein- und Ausblenden und beim Rollen. Nach der ersten
Seite fährt die untere Leiste mit dem Kreis „Fähigkeiten“ herein,
**nachdem** der Schleier steht: Das Loch blieb an der alten Stelle unter
dem Bildschirm, und der Kreis, auf den der Mentor zeigte, stand im
Dunkeln (08.11.2026). Im Endbild eines Tests sah alles richtig aus —
dort wird zufällig neu gemalt. Erst Zwischenbilder alle 50 ms zeigten
es.

Dasselbe in der anderen Richtung: Ein Ziel, das ausblendet, ist noch
eingebaut, und sein Licht lag eine halbe Sekunde auf leerem Grund.

**Abhilfe:** Der Schleier misst nach jedem Bild, das ohnehin entsteht,
und malt neu, wenn sich ein Loch geändert hat (`_beobachte`); fordert
selbst kein Bild an, `pumpAndSettle` kommt zur Ruhe. Das Licht ist nie
heller als die Deckkraft seines Ziels (`_sichtbarkeit`).

**Regel:** Wer etwas zeichnet, das von der Lage **anderer** Widgets
abhängt, prüft es mit Zwischenbildern über einen Übergang, nicht nur am
Ende.

## Wer beim Erscheinen wächst, schiebt alles daneben mit

`EinblendLeiste` wuchs beim Hereinfahren von 0 auf ihre Höhe
(`AnimatedAlign`, `heightFactor`), und `DerReiheNach` liess Elemente 40
Punkte von unten heranfliegen. Jedes für sich sah gut aus; zusammen
rutschten Mentor und „Heute“ eine halbe Sekunde lang um 30 Punkte, und
mit der ersten Gewohnheit sprang der Mentor um 70, weil der erste Screen
mittig stand und der zweite oben (Frederik, 08.11.2026: „baut sich das
manchmal komisch auf“).

**Regel:** Im Tutorial hat jedes Element seinen Platz vom ersten Bild an
und ändert nur die Deckkraft. Wer etwas erscheinen lässt, reserviert den
Platz vorher.

## Bilder, die nebenher laden, laufen als Würfel durchs Spiel

`ActionGame.onLoad` lud die Bilder der Grube bewusst ohne `await` und
**eins nach dem anderen**. Am Rechner merkt das niemand; im Browser ist
jedes Bild eine eigene Anfrage, und gut dreißig in Reihe dauerten
Sekunden — so lange liefen die Würfel des Prototyps, und Uhr und Gegner
schon mit (07.11.2026).

**Regel:** Mehrere Dateien mit `Future.wait` laden, nicht in einer
Schleife mit `await`. Was ein Bildschirm zum Spielen braucht, wird
**vor** dem Öffnen geholt (`oeffneGeladen(vorbereiten:)`), nicht danach.

## Ein nachgeladener Bildschirm braucht im Test einen Takt mehr

Grube, Tagesgrube, Statistik, Prototyp und Dorf werden seit dem
06.11.2026 erst beim ersten Öffnen geladen (`deferred as`,
`oeffneGeladen`). `loadLibrary` ist im Widget-Test erst fertig, wenn ein
`pump` mit vergangener Zeit läuft; geschoben wird danach. Ein Test mit
`tap`, `pump()`, `pump(1 s)` findet den Bildschirm dann nicht — „No
element“, ohne Hinweis auf das Nachladen.

Und: Die Dart-VM prüft es. Wer `grube.PitScreen` baut, ohne vorher
`grube.loadLibrary()` abzuwarten, bekommt „Deferred library grube was
not loaded“.

**Regel:** Nach einem Tipp, der nachlädt, `nachgeladen(tester)` aus
`test/nachladen.dart`. Wer einen Bildschirm `deferred` importiert,
öffnet ihn nur über `oeffneGeladen`.

## Was ohne Ende läuft, malt ohne eigene Ebene den ganzen Bildschirm

Das Haustier atmet, `Pulsieren` pulsiert, das Dreieck des Mentors wippt —
jedes über ein `AnimationController.repeat()`. Eine Animation markiert
ihr Bild als schmutzig, und Flutter malt dann **alles bis zur nächsten
`RepaintBoundary`** neu. Gab es keine, war das die ganze Seite: Berg,
Holzrahmen, Anschlagtafel, sechzigmal je Sekunde, solange das Tier auf
der Startseite steht. Das Tutorial ruckelte, weil dort fast immer
etwas pulsiert.

Beim Buch dasselbe eine Ebene tiefer: Papier (gut tausend gemalte
Fasern) und Text lagen auf einer Ebene, und der Text schreibt sich Wort
für Wort — jedes Wort malte das Papier neu. Der Kommentar „die Fasern
einmal malen“ stand daneben; `isComplex` ist nur ein Hinweis.

Kein Test und kein Analyzer meldet das; im Debug-Build im Browser
fühlt es sich wie allgemeine Langsamkeit an.

**Regel:** Wer `repeat()` schreibt, legt das Animierte in eine
`RepaintBoundary`. Teures Gemaltes, das sich nicht ändert, bekommt eine
eigene, getrennt von dem, was sich darüber bewegt.
`test/eigene_ebene_test.dart` zählt mit, wie oft der Nachbar malt.

## Im Handy-Browser schieben Chrome und Flutter beide — das Feld verschwindet

Seit Chrome 108 verkleinert Android beim Öffnen der Tastatur nur den
sichtbaren Ausschnitt und **schiebt die Seite hoch**, bis das Eingabefeld zu
sehen ist (`interactive-widget=resizes-visual`). Flutter web misst denselben
Ausschnitt (`visualViewport`), meldet die Tastatur als `viewInsets` und rückt
Dialoge und Blätter **selbst** nach oben. Zusammen ist das Feld zweimal
verschoben und steht über dem Bildschirm. Kein Test sieht das, und am
Rechner gibt es keine Tastatur.

**Abhilfe:** `interactive-widget=resizes-content` — die Seite wird kleiner,
statt verschoben zu werden. Ein `<meta name="viewport">` in `index.html`
hilft dabei **nicht**: Flutter entfernt beim Start jedes und setzt sein
eigenes (`FullPageEmbeddingStrategy._applyViewportMeta`). Deshalb hängt ein
Skript in `web/index.html` den Wert an Flutters Tag an, sobald es erscheint.

**Prüfen:** `flutter build web --release`, `build/web` ausliefern und mit
`chrome --headless=new --dump-dom` nach `meta[name=viewport]` sehen.

## `pump(dauer)` beendet eine Animation nicht

Die große Flamme (`TagesFlammeFeier`) blendet nach einem Tipp in 220 ms
aus und meldet sich dann ab. Der Test pumpte genau so lange:

```dart
await tester.pump();                    // der Ticker startet
await tester.pump(TagesFlammeFeier.weg); // 220 ms später
await tester.pump();
expect(feier, findsNothing);             // steht noch da
```

Der Wert stand auf 1.0, fertig war die Animation trotzdem nicht.
`AnimationController` hält eine Dauer erst für vorbei, wenn **mehr** Zeit
vergangen ist (`timeInSeconds > _durationInSeconds`,
`animation_controller.dart`). Ein Bild ohne weitere Zeit ändert daran
nichts, also kam `AnimationStatus.completed` nie, und kein
Status-Lauscher lief. Im Spiel fällt das nie auf — dort folgt ein Bild
dem nächsten.

**Regel:** Wer im Test auf das Ende einer Animation wartet, pumpt einen
Hauch über ihre Dauer — oder `pumpAndSettle`.

## Eine Hülle, die wegfällt, baut das Kind neu — samt Zustand

Ein Steckbrief der Tagesaufgaben ist nur dann ein Knopf, wenn es etwas
abzuholen gibt. Der erste Entwurf schrieb das so:

```dart
if (!abholbar) return blatt;
return Semantics(child: Druck(child: GestureDetector(child: blatt)));
```

Beim Abholen fällt die Hülle weg, und das Blatt steht an einer anderen
Stelle im Baum. Flutter baut es dann **neu**, mit neuem `State` — und
der neue `Steckbrief` beginnt mit dem Stempel schon auf 1. Der Stempel,
der beim Abholen aufschlagen sollte, lag einfach da. Kein Fehler, keine
Meldung, und alle Tests grün, weil keiner nach dem Aufschlagen fragte.

Gesehen hat es die Vorschau: Das Zwischenbild 120 ms nach dem Abholen
sah aus wie das Endbild.

**Abhilfe:** Die Hülle bleibt immer stehen und wird nur abgeschaltet
(`onTap: null`, `Druck(enabled: false)`). Der Schlüssel, an dem Tests
das Abholbare finden, sitzt am Knopf darin, nicht an der Hülle — ein
wechselnder `Key` baut ebenfalls neu.

**Am selben Tag ein zweites Mal, eine Ebene höher:** Der Ring des
Mentors (`Zeigefinger`) stand nur um „Heute“, solange der Schritt
„abhaken“ dran war, und gab sonst sein Ziel bloß zurück. Mit dem ersten
Häkchen fiel er weg — und die ganze Karte baute sich neu. Beim
allerersten Häkchen überhaupt sprang deshalb seit ADR-0079 der Kreis
nicht auf, und die Flamme zündete nicht. Gemerkt hat es erst ein Test
für den Stempel. Jetzt blendet der Ring aus (`ZeigeRing.sichtbar`).

**Regel:** Wer ein Widget mit Zustand bedingt einhüllt, hüllt es immer
ein und schaltet die Hülle ab. Eine Animation, die beim Wechsel
laufen soll, bekommt einen Test, der ein Zwischenbild ansieht — **auf
dem Bildschirm, auf dem sie läuft**, samt allem, was dort darum liegt.

## Ein `TextPainter` im Maler kennt die Schrift der App nicht

Das Jahresraster der Statistik (ADR-0087) malt die Monatsnamen mit einem
`TextPainter` in einem `CustomPainter`. Ein `TextStyle` ohne Schriftart
nimmt dort **nicht** die Schrift des Themes — die kommt nur über
`DefaultTextStyle` an `Text`-Widgets. Gerendert standen die Monate als
schwarze Kästchen da (die Ersatzschrift der Tests); im Browser wäre es
eine andere Schrift als im Rest der Seite.

**Abhilfe:** den Stil im `build` aus `DefaultTextStyle.of(context)`
holen und dem Maler mitgeben.

## `scrollUntilVisible` hört auf, sobald das Ziel gebaut ist

`tester.scrollUntilVisible(finder, …)` rollt, **bis der Finder etwas
findet** — nicht, bis es auf dem Bildschirm steht. Eine `ListView` baut
über ihren `cacheExtent` Kinder weit unterhalb des Bildes; dann rollt der
Test gar nicht, und der folgende `tap` geht ins Leere („Offset … outside
the bounds of the root“). Steht dazu ein zweites `Scrollable` im Bild
(das Jahresraster rollt quer), wirft er „Too many elements“.

**Abhilfe:** `tester.ensureVisible(finder)` und danach `pumpAndSettle`.

## Ein linearer Würfel macht aus gleichen Abständen gleiche Würfe

Die Beute der Grube (ADR-0083) würfelt jeden Fund mit eigenem Würfel:

```dart
GearDice(run * 31 + stage * 7727 + nth * 104729 + 11)
```

`GearDice` ist ein Park-Miller-Würfel, und der ist **linear**: Startwert
mal Faktor, modulo einer Zahl. Startwerte im gleichen Abstand — Fund 1,
2, 3 — ergeben erste Würfe im gleichen Abstand. War der erste Fund
legendär, waren es die Nachbarn meist auch. Auf Ebene 22 brachte jeder
zwölfte Lauf drei Legendäre und fast keiner eins oder zwei; richtig
wären 23 % mit einem und 0,2 % mit dreien. Der Laden hatte dasselbe
schwächer (`Tag * 31 + Platz * 7919`): doppelt so viele Tage mit nur
zwei Seltenheiten.

Gefunden hat es ein Spieler: „in einem Level habe ich 3 Legendarys
bekommen und in den nächsten 5 nicht mal ein Lilanes“. Die Tests
prüften, dass ein Wurf wiederholbar ist und jede Seltenheit vorkommt —
nicht, ob zwei Würfe voneinander unabhängig sind.

**Abhilfe:** `GearDice` mischt den Startwert erst (Xorshift über 32 Bit,
mit Masken, damit Browser und VM dasselbe rechnen). `rolls_test.dart`
zählt jetzt, wie oft ein Lauf mehrere Legendäre bringt.

**Regel:** Wer einen Würfel je Ding aus einer Formel mit Abständen sät,
prüft die **Verteilung über viele Dinge**, nicht nur ein Ding. Dieselbe
Bauart steckt in der Tagestruhe und den Tagesaufgaben (`package:habits`)
und in der Tagesgrube — dort nicht nachgemessen.

## Ein `Center` um eine `SingleChildScrollView` zentriert kurzen Inhalt

Ausrüstung und Fähigkeiten legten ihren Inhalt so:

```dart
SafeArea(child: Center(child: ConstrainedBox(
  constraints: BoxConstraints(maxWidth: 560),
  child: SingleChildScrollView(...),
)))
```

Das `Center` sollte nur die Breite auf 560 mitten halten. Es lässt aber
auch die Höhe locker, und eine `SingleChildScrollView` nimmt dann nur so
viel Höhe, wie ihr Inhalt braucht — und steht senkrecht in der Mitte.
Solange dort der ganze Katalog stand, war der Inhalt länger als der
Bildschirm, und niemand sah es. Seit dort nur Eigenes steht (#137,
#138), begann der Bildschirm mit einer Lücke von 200 Punkten.

Kein Test meldet das, es ist kein Überlauf. Gesehen hat es die Vorschau
in 390 × 844.

**Abhilfe:** `Align(alignment: Alignment.topCenter, ...)` statt
`Center`.

**Regel:** Wer einen Bildschirm in der Breite mittig hält, nimmt
`Align(topCenter)`. Und eine Vorschau wird auch mit **wenig** Inhalt
angesehen, nicht nur mit viel.

## Ein `Stack` um eine Kachel lässt sie schrumpfen

Der Ring des Mentors (`ZeigeRing`, ADR-0079) legt sich als `Stack` um
sein Ziel: das Ziel, darüber ein `Positioned` mit dem Ring. Um die
Kachel von Funkenstoß im Raster der Fähigkeiten gelegt, schrumpfte die
Kachel auf ihren Inhalt und saß klein in der Ecke ihrer Zelle, der Ring
in voller Größe darum.

Ein `Stack` reicht seinem Kind standardmäßig **lockere** Maße weiter
(`StackFit.loose`). Das Raster gibt seiner Zelle feste; die Kachel
füllte sie nur, weil sie musste. Im `Stack` durfte sie kleiner sein, und
sie war es. Kein Test meldet das, es ist kein Überlauf.

**Abhilfe:** `fit: StackFit.passthrough` — das Kind bekommt dieselben
Maße wie der `Stack` selbst.

**Regel:** Wer etwas „nur darüberlegt“, gibt dem `Stack` `passthrough`,
sonst verändert er, was darunter liegt. Gesehen hat es nur die Vorschau
in 390 × 844.

## Auf einem Tablet gilt das Hochformat aus dem Manifest nicht mehr

`android:screenOrientation="portrait"` steht im Manifest, und
`main.dart` sperrt das Hochformat zusätzlich. **Mit targetSdk 36
ignoriert Android beides auf Bildschirmen ab 600 dp kürzester Seite** —
Tablets, aufgeklappte Faltbare. Die App dreht sich mit und wird auf
1280 × 800 gestreckt. Kein Test meldet das, und im Browser sieht man es
nie.

targetSdk 36 kommt von Flutter selbst (`flutter.targetSdkVersion`) und
ist seit dem 31.08.2026 Pflicht im Play Store. Zurückdrehen geht also
nicht.

**Abhilfe:** `PhoneFrame` zeigt die App dort im Rahmen, verkleinert,
wenn sie quer nicht passt (`PhoneFrame.tabletShortestSide`).

**Regel:** Eine Sperre im Manifest ist auf großen Bildschirmen eine
Bitte. Was nur im Hochformat trägt, braucht eine eigene Antwort auf
breite Fenster.

## Ein fauler Controller entsteht im `dispose` — und die CI hat ein anderes Flutter

PR #122 lief hier mit allen 825 Tests grün und fiel nach dem Merge in
der CI mit 37 roten Tests. Die Web-Fassung wurde nicht ausgeliefert.
Die Ursache war eine Zeile in der Flamme von „Heute“:

```dart
late final AnimationController _zuenden = AnimationController(vsync: this, ...);
```

Ein `late final` mit Startwert entsteht erst beim ersten Zugriff. Ohne
Tageskette baut die Flamme aber nichts und fasst ihn nie an. Der erste
Zugriff war deshalb `_zuenden.dispose()`, und der Controller entstand
mitten im Abbau. Flutter 3.44.9 fragt dabei den `TickerMode` eines
Vorfahren ab, der schon abgebaut wird: „Looking up a deactivated
widget's ancestor is unsafe.“ Ab dann blieb der Abbau stecken, und alles
dahinter fiel mit um: ein Tooltip, der am Zeiger hing, ein Zeitgeber des
`DayWatcher`. 22 Tests trafen die Flamme, die anderen 15 ihre Reste.

**Warum es hier grün war:** Hier läuft Flutter 3.47.0, die CI
nimmt 3.44.9 (`.github/workflows/pages.yml`). In 3.47 schweigt
`createTicker` an dieser Stelle.

**Abhilfe:** Controller in `initState` anlegen, nicht faul.

**Regeln:** Ein `late final` mit Startwert gehört nur dorthin, wo er in
`initState` oder in jedem `build` berührt wird, sonst ist `dispose` der
erste Zugriff. Und **grün auf diesem Rechner heißt nicht grün in der
CI**, solange die Versionen auseinanderliegen; nach einem Merge den Lauf
ansehen (`gh run list --branch main`).

## Ein Zeitgeber ist kein Bild: `pumpAndSettle` wartet nicht auf ihn

Die Feier eines Häkchens (Errungenschaft, Aufstieg) soll warten, bis die
Münzen an der Leiste gelandet sind. Der erste Entwurf nahm dafür

```dart
unawaited(Future<void>.delayed(landung, feiern));
```

— gleich lang wie der Flug. Im Widget-Test lief das in ein Rennen:
`pumpAndSettle` hört auf, sobald kein Bild mehr ansteht, und die letzte
Animation endete wenige Millisekunden **vor** dem Zeitgeber. Die Feier
kam dann mitten im nächsten Schritt des Tests: Der nächste Tipp traf den
Schleier des Dialogs statt der Gewohnheit, und das Bild zeigte einen
Aufstieg, der zum Häkchen davor gehörte. Kein Fehler, keine Meldung,
nur ein Test, der etwas anderes prüft, als er sagt.

**Abhilfe:** an den Takt hängen, nicht an die Uhr. `AufstiegHost.fliege`
nimmt `wennGelandet` und ruft es, sobald sein Ticker das letzte Stück
ankommen sieht. Solange er läuft, steht ein Bild an, und
`pumpAndSettle` wartet mit.

**Regel:** Was nach einer Animation geschehen soll, hängt an ihrem Ende,
nicht an einer gleich langen Wartezeit daneben.

## Ein `DecoratedBox` malt sein Kind über den eigenen Rand

Der hängende Holzrahmen (`HolzRahmen`) legt sein Kind auf Pergament mit
einer dunklen Kante:

```dart
DecoratedBox(
  decoration: BoxDecoration(
    color: Palette.surface,
    border: Border.all(color: Holz.kante, width: 2),
  ),
  child: child,
)
```

Ein `DecoratedBox` rückt sein Kind **nicht** um den Rand ein — das tut
nur ein `Container`. Das Kind liegt über der Kante. Solange ein Dialog
schmaler war als der Rahmen (das Ergebnisblatt), sah man nichts. Jeder
Dialog mit einem Satz, der die Breite füllt, deckte die Kante auf seiner
Höhe zu: Der Rahmen hatte links und rechts eine Lücke, genau so hoch wie
der Text.

Kein Test kann das finden, es ist kein Überlauf. Aufgefallen ist es beim
Ansehen der Rückfrage vor der Tagesgrube, gerendert in 390 × 844 — und
es traf jeden Dialog im Rahmen, dessen Inhalt die Breite füllt.

**Abhilfe:** das Kind um die Breite der Kante einrücken
(`Holz.kantenBreite`) und dieselbe Zahl bei der Höhe abziehen, die
`HolzDialog` seinem Inhalt lässt.

**Regel:** Wer einen Rand mit `DecoratedBox` zeichnet, gibt dem Kind ein
`Padding` in derselben Breite. Und: Ein Rahmen wird mit einem **breiten**
Inhalt angesehen, nicht nur mit dem, für den er gebaut wurde.

## Flame ruft `update(0)` mitten im Bau

`ActionGame.update` zählte am Ende jedes Bildes `frame.value++`, damit
Kopfzeile und Knöpfe sich neu bauen. Flames `GameWidget` ruft `update(0)`
aber auch **aus seinem `LayoutBuilder` heraus**, sobald das Widget neu
gebaut wird:

```dart
// flame-1.38.0, game_widget.dart
if (!currentGame.paused && currentGame.isAttached) {
  currentGame.update(0);
}
```

Der Zähler weckte dann die `ValueListenableBuilder` der Kopfzeile, die
**neben** dem Spielfeld liegen, während gebaut wird: „setState() or
markNeedsBuild() called during build“. Das geschah bei jedem Neubau von
`PitScreen`, also schon immer nach einer Niederlage (`setState` für
„Nochmal“). Gemerkt hat es niemand, weil kein Test eine Niederlage in
der Grube durchspielte und der Release-Build die Prüfung nicht hat.

Aufgefallen ist es mit ADR-0069: `PitScreen` liest seitdem einen
Provider und baut sich neu, sobald ein Lauf gebucht ist.

**Abhilfe:** nur zählen, wenn Zeit vergangen ist (`if (dt > 0)`). Ohne
vergangene Zeit hat sich nichts geändert, was jemand neu zeichnen müsste.

**Regel:** Was in `Game.update` nach außen meldet (Notifier, Callback),
muss `dt == 0` aushalten. `test/erster_lauf_test.dart` geht jetzt durch
eine Niederlage.

## Über einem Spielfeld gehört jede Leiste ausdrücklich angeheftet

Im Dorf lag die Kopfzeile (Zurück, Level, „Heute“) als freies Kind in
einem `Stack` über dem `GameWidget` — und stand auf dem Handy **mitten im
Bildschirm**, nicht oben. Eigentlich richtet ein `Stack` freie Kinder oben
links aus; warum es hier die Mitte war, ist nicht geklärt. Kein Test hat
es gemerkt, weil keiner nach der **Lage** gefragt hat, nur danach, ob
der Knopf da ist.

**Abhilfe:** `Positioned(top: 0, left: 0, right: 0, child: SafeArea(...))`
statt eines freien `SafeArea`. Und ein Test, der die Lage prüft
(`village_test.dart`: „die Kopfzeile gehört nach oben“).

## Achsen getrennt prüfen bleibt an Ecken hängen

`_slide` in der Grube prüfte x und y getrennt und verwarf eine Achse, die
in eine Wand lief. An einer glatten Wand ist das Entlanggleiten — an einer
**Ecke** nicht: Ein Kreis, der schräg auf eine Kante zuläuft, wird in
beiden Achsen gestoppt oder in einer, und schieben ihn im Gedränge die
Nachbarn dagegen, kommt er nie wieder los.

Gemeldet war „Gegner bleiben an Ecken hängen". Gesehen hat man es erst
mit einer Messung: ein Held, den nichts umbringt, läuft durch gebaute
Gruben, und gezählt wird, wer ihm folgt und eine Sekunde lang nicht
vorankommt.

**Abhilfe:** erst bewegen, dann den Kreis aus jeder geschnittenen Wand
herausdrücken — entlang der Richtung vom nächsten Wandpunkt zur Mitte.
An einer Ecke zeigt sie schräg, und die Figur rutscht um die Kante. In
Teilschritten von einem halben Radius, damit nichts durch eine Ecke
tunnelt.

**Und die zweite Lehre daraus:** Ein Wegfeld in Feldern kennt keine
Körperbreite. Der Troll ist 36 Punkte breit, ein Feld 32 — das Feld
schickte ihn durch Gänge, durch die er nicht passt. Wer eine Figur
breiter als ein Feld baut, braucht ein Wegfeld, das nur Felder in
freien 2 × 2-Blöcken kennt (`FlowField.from(wide: true)`).

## Flames `GameWidget` verschluckt jede Taste

Die Grube hört auf Tasten über ein `Focus` um das Spielfeld herum
(`lib/action/pit_run_view.dart`). Das `GameWidget` darin hat einen
eigenen `Focus` mit `autofocus: true` — und dessen Handler meldet
**jede** Taste als erledigt, wenn das Spiel das Mixin `KeyboardEvents`
nicht trägt:

```dart
// flame-1.38.0, game_widget.dart
if (game is KeyboardEvents) { ... }
return KeyEventResult.handled;
```

Eine erledigte Taste steigt nicht weiter auf. Hatte das Spielfeld den
Fokus, bekam unser `Focus` darüber nichts — nicht die Plätze, nicht
Umschalt, nicht WASD. Wann das im Browser so war, ist nicht geklärt
(beim Spielen ging WASD offenbar, vermutlich nach einem Klick); im
Widget-Test war es immer so. Es gab keine Fehlermeldung, und die Knöpfe
auf dem Bildschirm gingen ja.

Aufgefallen ist es erst, als ein Test Tasten schickte: `sendKeyEvent`
gab `true` zurück (erledigt), und trotzdem war nichts gewirkt.

**Abhilfe:** `GameWidget(game: game, autofocus: false)`. Wer dem Spiel
selbst Tasten geben will, gibt ihm `KeyboardEvents` — dann aber alle,
nicht die Hälfte.

## Ein Widget, das nur bei einem Wert > 0 gebaut wird, ist ungetestet

`phone_layout_test.dart` baut jeden Bildschirm mit einem Stand voller
Inhalt — Lektionen bestanden, Gewohnheiten laufend, jedes Ausrüstungsstück
gekauft. Nur **abgehakt war nie etwas**. Der Stand hatte damit keinen
einzigen Charakterwert-Zugewinn, und die zweite Zahl in der Wertekachel

```dart
if (bonus > 0) ...<Widget>[
  const SizedBox(width: 3),
  Text('+$bonus', ...),
],
```

wurde nie gebaut. Was nicht gebaut wird, kann nicht überlaufen — dieselbe
Lücke wie damals bei der `ListView` unterhalb der Falz, nur eine Ebene
tiefer: nicht „außerhalb des Sichtbereichs", sondern „hinter einem `if`".

Aufgefallen ist es erst, als der Stand für Issue #46 zwei Tage Häkchen
bekam: Sofort lief die Wertekachel um 18 Pixel über, `224` neben `+64` in
einem Viertel der Bildschirmbreite. Der Fehler lag seit dem 12.08. im
Code und wäre auf einem echten Gerät nach etwa einer Woche Spielen
erschienen.

**Regel:** Eine Testvorlage muss jeden bedingten Zweig der Oberfläche
einmal auslösen. Wer einen Stand „mit Inhalt" baut, prüfe die `if`s im
Widgetbaum gegen ihn — jedes `if (x > 0)` ohne passenden Wert in der
Vorlage ist eine ungeprüfte Stelle.

Und die alte Regel gilt unverändert: **zwei Texte nebeneinander in einer
`Row` brauchen beide `Flexible` und `overflow`.** Das ist jetzt der dritte
Fall (`LevelCard`, `HubTile`, `_StatCell`).

## Git Bash macht aus `--base-href "/LifesGame/"` einen Windows-Pfad

Der Befehl fuer den Pages-Build sieht harmlos aus:

```bash
flutter build web --release --base-href "/LifesGame/"
```

In Git Bash unter Windows kommt beim Werkzeug an:

```
Received a --base-href value of "C:/Program Files/Git/LifesGame/"
--base-href should start and end with /
```

MSYS uebersetzt alles, was wie ein Unix-Pfad aussieht, in einen
Windows-Pfad — Anfuehrungszeichen helfen nicht, weil die Uebersetzung
nach der Shell passiert.

**Das Tueckische ist nicht die Meldung, sondern was danach steht.** Der
Build bricht ab, `build/web` bleibt aber liegen — mit dem *alten* Stand.
Wer danach `index.html` oder `manifest.json` prueft, sieht plausible
Inhalte und haelt den Build fuer gelungen. Genau das ist hier passiert:
`<base href="/">` und der alte App-Name stammten aus einem Bau von vor
Wochen.

**Abhilfe:** aus PowerShell bauen, dort gibt es die Uebersetzung nicht.

```powershell
flutter build web --release --base-href "/LifesGame/"
```

Oder in Git Bash die Uebersetzung abschalten:

```bash
MSYS_NO_PATHCONV=1 flutter build web --release --base-href "/LifesGame/"
```

**Regel daraus, die ueber diesen Fall hinausgeht:** Nach einem Build, der
gemeckert hat, `build/` loeschen statt den Inhalt zu begutachten. Ein
liegengebliebenes Verzeichnis sieht aus wie ein Ergebnis.

Die GitHub Action ist davon nicht betroffen — sie laeuft auf Ubuntu.

## Ein Standardwert im Konstruktor versteckt ein vergessenes Feld — zum zweiten Mal

> **Nachtrag 12.09.2026.** Derselbe Fehler, dieselbe Bauform, achtzehn
> Tage später. Der Eintrag weiter unten (`CombatSession.moves`) stand
> seit dem 25.08. da — geschrieben zu haben reicht offenbar nicht.

`TheoryProgress` hat einen optionalen zweiten Parameter:

```dart
const TheoryProgress(this._records, [this._openedNodeIds = const <String>{}]);
```

`submit()` baute daraus einen neuen Fortschritt und gab das zweite
Argument **nicht** weiter. Der Compiler schwieg, weil der Standardwert
einspringt. Wirkung im Spiel: Wer einen Knoten für einen Theoriepunkt
öffnete und dann seine Seite bestand, bei dem ging der Knoten wieder zu —
der Baum schloss sich hinter dem Spieler.

Kein Absturz, keine Meldung. Der bezahlte Punkt kam zurück (er wird aus
den offenen Knoten *gerechnet*, ADR-0019), die Arbeit war trotzdem weg.
Der Fehler lag seit ADR-0019 — dem 24.08. — im Code und ist durch keinen
der 129 Theorie-Tests gefallen.

**Gefunden hat ihn niemand beim Spielen**, sondern das Nachlesen beim
Anschließen der Errungenschaften: Die Bedingung „ein Gebiet ganz" musste
wissen, was offen ist, und beim Hinsehen stimmte die Rechnung nicht.

**Die Regel bleibt dieselbe wie unten**, und sie ist offenbar zu leicht zu
übersehen. Deshalb schärfer: Ein Konstruktor mit einem optionalen
Parameter, der **Zustand** trägt, ist eine Falle. Entweder `required`,
oder `copyWith` benutzen — `copyWith` kann ein Feld nicht vergessen.

Praktischer Test dafür:

```bash
grep -n "return TheoryProgress(" packages/theory/lib/src/progress.dart
```

Kommt eine Zeile ohne das zweite Argument vor, ist sie verdächtig.

## In Tests keine Ids benutzen, die zufällig gerade existieren — zum zweiten Mal

> **Nachtrag 12.09.2026.** Der Eintrag „Einen Katalogeintrag zu streichen
> ändert fremde Spielstände" (26.08.) endet mit genau dieser Regel. Sie
> wurde beim Schreiben jener Tests nicht befolgt, und die Rechnung kam
> jetzt.

Zwei Tests benutzten `heavy_attack` als Beispiel für „eine Id, die es
nicht mehr gibt":

```dart
// packages/abilities/test/chosen_abilities_test.dart
// test/persistence_test.dart
'moves': <Object?>['heavy_attack', 'steinhaut', 'sandsturm'],
```

Mit ADR-0033 ist Kraftschlag in den Katalog **zurückgekehrt**. Beide
Tests waren damit grün und bewiesen das Gegenteil dessen, was sie meinten
— sie prüften nicht mehr „Unbekanntes fällt heraus", sondern nur noch,
dass eine gültige Id gültig ist.

Aufgefallen ist es, weil sie beim Einbau umfielen. Das war Glück: Hätte
ADR-0033 den Move an dieselbe Stelle der Liste gesetzt, wäre die
Erwartung zufällig weiter erfüllt gewesen.

**Regel, jetzt zum zweiten Mal:** Wenn ein Test „irgendeine ungültige Id"
meint, gehört dort eine **erfundene** hin, keine ausgemusterte:

```dart
const fremd = 'gibt-es-nicht-und-soll-es-nie-geben';
expect(AbilityCatalog.byMoveId(fremd), isNull);
```

Die erste Zeile ist nicht überflüssig — sie hält die Annahme fest, auf
der der Rest des Tests steht.

## Einen Katalogeintrag zu streichen ändert fremde Spielstände

ADR-0022 hat `AbilityCatalog.choosable` ausgetauscht: die fünfzehn aus der
Vorlage rein, die vier aus ADR-0017 raus — Kraftschlag, Zehrung, Sammeln,
Atemzug. In `package:combat` gibt es sie weiter, nur wählbar sind sie
nicht mehr.

Wer einen davon auf einem Platz liegen hatte, behielt ihn im Spielstand.
Und dann antworteten zwei Stellen verschieden:

```dart
// lib/character/widgets/ability_slots_row.dart
Moves.byId('heavy_attack')          // Kraftschlag -- wird angezeigt

// lib/character/abilities_controller.dart
AbilityCatalog.byMoveId(...)        // null -- faellt aus dem Kampf
```

Sichtbar war: vier Plätze belegt, „Alle vier Plätze offen und belegt",
drei Knöpfe im Kampf. Keine Meldung. Gefunden hat es ein Spieler mit
einem Screenshot, nicht die Testsuite — die Tests im Package benutzten
ausgerechnet `mend` und `breath` als Beispiel-Ids und bewiesen damit
fröhlich, dass abgelöste Ids das Laden überstehen.

**Regel:** Ein Katalog, dessen Ids in Spielständen landen, ist eine
Schnittstelle nach außen. Etwas daraus zu streichen ist eine Änderung an
fremden Daten und braucht eine Entscheidung, was mit den Resten passiert
([ADR-0024](../decisions/0024-abgeloeste-faehigkeiten-fallen-beim-laden-heraus.md):
Sie fallen beim Laden heraus).

**Zweite Regel:** In Tests keine Ids als Beispiel benutzen, die zufällig
gerade existieren. Wenn der Test „irgendeine gültige Id" meint, soll er
sie aus dem Katalog nehmen — sonst dokumentiert er irgendwann das
Gegenteil dessen, was gelten soll.

## Ein Feld, das nur geschrieben und nie gelesen wird, meldet sich nie

`EnemyBlueprint.loadout` stand seit ADR-0017 in `enemy.dart`, sorgfältig
gepflegt, mit Kommentaren zur Staffelung („Nur Commons", „Bis Rare"). Die
Engine hat es **nie bekommen**: Weder `combat_controller.dart` noch eine
der beiden Simulationen gab `enemyLoadout` weiter, also griff der
Standardwert. Jeder Gegner kämpfte mit denselben vier Moves.

Nichts hat sich beschwert. Kein Compilerfehler — das Feld *wurde* ja
gesetzt. Kein Analyzer-Hinweis — es ist öffentlich, also könnte es jemand
von außen lesen. Kein Test — die Package-Tests prüften den Katalog, die
App-Tests den Bildschirm, und niemand den Weg dazwischen.

**Und der Fehler hat eine falsche Diagnose erzeugt.** In `state.md` und
ADR-0022 stand als Ursache des unschlagbaren Bergwächters: „Er trägt jetzt
Donnerkeil." Er trug ihn nicht. Die Erklärung klang plausibel, passte zu
den Zahlen und war falsch — teurer als der Fehler selbst, weil sie
schriftlich festgehalten wurde.

**Regel:** Wenn ein Katalog ein Feld bekommt, das Verhalten steuern soll,
gehört im selben Zug ein Test dazu, der das **Verhalten** prüft — nicht
den Katalogeintrag. „Der Wegelagerer spielt nur Züge, die er besitzt"
fällt um; „der Wegelagerer hat fünf Moves im Bauplan" nicht.

Praktischer Test dafür:

```bash
grep -rn "\.feldname" --include=*.dart .
```

Steht das Feld nur an der Stelle, die es setzt, liest es niemand.

## Ein Widget-Test reproduziert das Timing des Browsers nicht

„Alles freischalten" im Entwicklermodus brach in Chrome mit einer
Riverpod-Ausnahme ab:

```
setState() or markNeedsBuild() called during build
  ← LayoutBuilder._rebuildWithConstraints   (PhoneFrame)
  ← Consumer._updateTickerMode              (Dialog verschwindet)
  ← scheduleProviderRefresh
```

Ursache: `showDialog` kehrt zurück, sobald `Navigator.pop` gerufen wurde —
der Dialog wird zu dem Zeitpunkt noch abgebaut. „Alles freischalten" ändert
rund 25 Provider-Zustände auf einen Schlag; fällt das in den Abbau, will
Riverpod die Scope neu bauen, während der `LayoutBuilder` von `PhoneFrame`
noch rechnet.

Behoben mit `addPostFrameCallback` — einen Bildaufbau später ist alles ruhig.

**Der unangenehme Teil:** Ein Widget-Test, der genau diesen Weg geht —
scrollen, Knopf, Dialog, „Ja", Rahmen inklusive — ist auch **ohne** den Fix
grün. `pumpAndSettle` arbeitet Frames der Reihe nach ab; die Verschränkung
aus Route-Übergang, Ticker-Wechsel und Layout-Callback, die den Fehler
auslöst, entsteht dort nicht.

**Regel:** Bei „called during build" ist der Widget-Test kein Nachweis. Der
Fix bleibt richtig — Zustandsänderungen nach einem Dialog gehören hinter
den Frame —, aber bestätigen lässt er sich nur im Browser. Solche Fälle
gehören notiert, statt sich auf ein grünes Testfeld zu verlassen.

## Zwei Stellen, die dieselbe Frage beantworten, driften auseinander

„Ist diese Fähigkeit freigeschaltet?" wurde an **zwei** Orten beantwortet:

```dart
// lib/character/abilities_controller.dart
unlockedAbilitiesProvider   // Katalog + Zuschläge aus dem Dev-Modus
activeMovesProvider         // AbilityCatalog.isUnlocked(...) — ohne Zuschläge
```

Solange es keine Zuschläge gab, waren beide gleich. Mit ADR-0021 kam eine
Quelle dazu, und nur die eine Stelle lernte davon. Die Folge im Spiel: Eine
geschenkte Fähigkeit stand in der Auswahl, ließ sich anlegen, wurde
gespeichert — und **fehlte im Kampf**. Kein Fehler, keine Meldung, nur ein
Knopf weniger.

Gefunden hat es ein Spieler, nicht die 205 grünen Tests. Jede Seite war für
sich geprüft; den Weg von der Auswahl bis in den Kampf prüfte keiner.

**Regel:** Eine Frage, eine Stelle. Wenn ein zweiter Ort dieselbe Bedingung
auswertet, ist das kein Zufall, sondern ein Fehler mit Verzögerung — er
schlägt zu, sobald jemand eine dritte Quelle ergänzt.

Praktischer Test dafür: Nach jeder neuen Quelle für eine Bedingung
(`grep` nach der alten Prüfung) suchen, ob es noch einen zweiten Aufrufer
gibt. Und einen Test schreiben, der den **ganzen Weg** geht statt beide
Enden getrennt zu prüfen.

## Ein Standardwert im Konstruktor versteckt ein vergessenes Feld

`CombatSession.moves` hat einen leeren Standardwert:

```dart
const CombatSession({
  required this.state,
  required this.log,
  this.moves = const <Move>[],   // <-- hier
});
```

Als das Feld dazukam, bekam `build()` es mit — `restart()` nicht. Der
Compiler schwieg, weil der Standardwert einspringt. Ergebnis: Jeder Kampf,
der über die Gegnerwahl startete (die ruft `restart()`), hatte **keinen
einzigen Move-Knopf**. Keine Ausnahme, keine Meldung, nur eine leere Leiste.

Gefunden wurde es auf einem Screenshot, nicht von 189 grünen Tests.

**Regel:** Ein Feld, das zum Zustand gehört, gehört als `required` in den
Konstruktor — oder jede Konstruktionsstelle muss beim Hinzufügen
durchgegangen werden. Ein Standardwert ist bequem und macht genau diese
Sorte Auslassung unsichtbar.

> **Nachtrag 12.09.2026: Es ist wieder passiert**, mit
> `TheoryProgress._openedNodeIds`. Siehe den Eintrag ganz oben.

Praktischer Test dafür: Nach jeder Zustandsänderung, die einen neuen
Zustand *baut* statt ihn zu kopieren, prüfen, ob `copyWith` nicht die
bessere Wahl gewesen wäre. `copyWith` kann ein Feld nicht vergessen.

## Zwei Dart-Versionen formatieren denselben Code verschieden

`dart format .` hat auf diesem Rechner (Dart 3.13) drei unveränderte
Theorie-Dateien umgebrochen, die unter Dart 3.12 anders aussahen. Der
neuere Formatter setzt lange Zeichenkettenketten anders um:

```dart
// Dart 3.12
body:
    'Konzentration, Geduld und Selbstbeherrschung ...'

// Dart 3.13
body: 'Konzentration, Geduld und Selbstbeherrschung ...'
```

Beides ist „richtig formatiert". Die Folge ist trotzdem unangenehm: Wer
`dart format .` laufen lässt, bekommt fremde Dateien in seinen Commit — und
beim nächsten Mal formatiert der andere sie zurück. Das Repo pendelt.

**Regel bis zur Vereinheitlichung:** Nur die eigenen Dateien formatieren,
nicht den ganzen Baum:

```bash
dart format lib/dev test/dev_mode_test.dart
```

Und vor dem Commit `git diff --cached --stat` ansehen. Tauchen Dateien auf,
die man nicht angefasst hat, gehören sie mit `git restore --staged
--worktree <pfad>` wieder heraus.

**Dauerhafte Lösung:** dieselbe Flutter-Version auf beiden Rechnern. Frederik
hat 3.44.9 (Dart 3.12.2), hier läuft 3.47.0 (Dart 3.13.0).

## Im Widget-Test ist jede Glyphe quadratisch — Texte sind dort breiter

`phone_layout_test.dart` meldete 218 Pixel Überlauf in einer Zeile aus zwei
kurzen Texten mit `Spacer` dazwischen. Nachgerechnet passten die Sätze
bequem: rund 280 Pixel bei 358 verfügbaren.

Der Grund ist die Testschrift. Flutter rendert in Widget-Tests mit einer
Ersatzschrift, in der **jedes Zeichen so breit ist wie hoch**. Bei
`fontSize: 12` heißt das 12 Pixel je Buchstabe — „Aufstieg gibt 2 Punkte"
wird 264 statt 130 Pixel breit. Zwei solche Texte sprengen jede Zeile.

**Das ist kein falscher Alarm.** Dieselbe Zeile bricht auf einem echten
Gerät, sobald jemand die Schrift vergrößert — der Test nimmt das nur
vorweg. Die Lehre ist deshalb nicht „Test ignorieren", sondern:

```dart
Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    Flexible(child: Text(links, overflow: TextOverflow.ellipsis)),
    const SizedBox(width: 8),
    Flexible(child: Text(rechts, overflow: TextOverflow.ellipsis)),
  ],
)
```

**Regel:** Zwei Texte nebeneinander in einer `Row` brauchen beide
`Flexible` und `overflow`. `Spacer` hilft dabei nicht — er verteilt nur,
was übrig ist, und schrumpft nichts.

Nebenbei: Die Fehlermeldung nennt den Überlauf, aber nicht das Widget. Der
`debugCreator` steht im `informationCollector` der `FlutterErrorDetails` —
mit `FlutterError.onError` einsammeln, dann steht die ganze Kette da
(`Row ← Column ← Padding ← _Header ← …`). Ohne das sucht man im falschen
Bildschirmteil.

## Ein Widget, das sich über `kIsWeb` abschaltet, ist im Test unsichtbar

`PhoneFrame` zeigt die App im Browser in Handygröße und gab dafür bei
`!kIsWeb` einfach sein Kind zurück. In Widget-Tests ist `kIsWeb` **immer
falsch** — das Widget hat sich dort also selbst wegoptimiert. Ergebnis: Es
war vollständig ungetestet, obwohl es in einer Testdatei vorkam.

Aufgefallen ist es erst auf einem Screenshot: ein Überlauf von 5990 Pixeln
quer über den Bildschirm. Ursache war ein `Text` **oberhalb** von
`MaterialApp`, wo es weder `Directionality` noch einen Standard-Textstil
gibt. Alle 103 Tests waren dabei grün.

**Regel:** Plattformabfragen wie `kIsWeb` gehören in einen **Parameter mit
Standardwert**, nicht in eine feste Abfrage:

```dart
const PhoneFrame({required this.child, this.enabled = kIsWeb});
```

Dann prüft der Test `enabled: true`, und die App verhält sich unverändert.
Dieselbe Überlegung gilt für `Platform.isAndroid` und Freunde.

**Zweite Regel aus demselben Fall:** Was oberhalb von `MaterialApp` sitzt,
hat keine der Selbstverständlichkeiten darunter. `Text`, `Icon` und alles mit
Textrichtung brauchen dort ein eigenes `Directionality`.

## Netstat spricht Deutsch, `findstr "LISTENING"` nicht

`start-app.bat` sucht einen freien Port, um nicht auf einem belegten
abzustürzen. Die erste Fassung filterte die `netstat`-Ausgabe nach
`LISTENING`. Auf einem deutschen Windows steht dort **`ABHÖREN`**.

Der Filter fand deshalb nie etwas, hielt jeden Port für frei und wäre
zielsicher wieder auf dem belegten gelandet — mit demselben Absturz, den er
verhindern sollte.

**Regel:** In Skripten nicht auf übersetzte Ausgaben filtern. Die Adresse
steht in jeder Sprache gleich da:

```bat
netstat -ano | findstr ":%%P " >nul 2>nul
```

Gilt genauso für `tasklist`, `sc query` und `systeminfo`. Wo es geht,
lieber PowerShell mit Objekten (`Get-NetTCPConnection`) statt Text.

## Grüne Tests sagen nichts darüber, ob die App überhaupt startet

Alle 103 Tests waren grün, während die App im Browser eine schwarze Seite
zeigte. Kein Widerspruch, sondern eine Lücke: **Kein Test ruft `main()` auf.**
Die Widget-Tests pumpen `LifesGameApp` direkt, `main.dart` bleibt außen vor.

Alles, was vor `runApp` steht — Speicher öffnen, Orientierung festlegen,
irgendeine Initialisierung — ist damit ungeprüft. Genau dort hing die App:
`await SystemChrome.setPreferredOrientations(...)` kehrte im Desktop-Browser
nie zurück, weil es dort keine Bildschirmorientierung zu sperren gibt.
`runApp` wurde nie erreicht.

**Das Tückische war die Stille.** Kein Absturz, keine Ausnahme, nichts in der
Konsole — nur die Ladeskripte. Verraten hat es erst ein Blick ins DOM:

```js
document.querySelector('flutter-view, flt-glass-pane')  // null
document.querySelectorAll('canvas').length              // 0
```

Ist beides leer, obwohl die Seite fertig geladen ist, dann läuft nicht die
App falsch — dann läuft sie gar nicht.

**Zwei Regeln daraus:**

1. Vor `runApp` gehört nur, was nicht scheitern kann. Alles andere braucht
   `try`/`catch` oder gehört dahinter. `_openStore()` macht es richtig vor
   (ADR-0010), `_lockPortrait()` musste nachziehen.
2. Plattformaufrufe (`SystemChrome`, `path_provider`, Kanäle jeder Art) mit
   `kIsWeb` abschirmen, wenn sie im Browser sinnlos sind. „Wirkungslos" und
   „blockiert" sind im Web nicht dasselbe.

## Der Web-Server antwortet, lange bevor die App fertig gebaut ist

`flutter run -d web-server` liefert sofort eine Seite aus — HTTP 200, Titel
korrekt, alles sieht fertig aus. Die Dart-Kompilierung läuft zu dem Zeitpunkt
aber noch. Wer auf „antwortet der Server?" wartet, wartet auf das falsche
Signal und schaut dann auf eine leere Seite.

Sichtbar wird es nur in der Browser-Konsole:

```
Refused to execute script from 'http://localhost:8080/main.dart.js'
because its MIME type ('text/html') is not executable
```

Der Server schickt für `main.dart.js` die `index.html` zurück, weil das Bundle
noch nicht existiert. Kein Fehler, nur ein Zwischenzustand.

**Regel:** Auf das Bundle prüfen, nicht auf die Wurzel — und dabei **kein
`curl -I`** benutzen.

```bash
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/main.dart.js
```

Kommt `200`, ist der Build durch; vorher `404` oder die `index.html`.

Der Zusatz mit `-I` ist wichtig und hat beim zweiten Mal wieder Zeit gekostet:
Der Entwicklungsserver ist ein `package:shelf` und beantwortet **HEAD-Anfragen
falsch**. `curl -I` auf die Wurzel liefert 404, obwohl `curl` mit GET dieselbe
Adresse mit 200 und der richtigen `index.html` beantwortet — und für
`main.dart.js` meldet HEAD `text/plain`, GET dagegen `application/javascript`.
Wer den Content-Type über HEAD prüft, hält einen fertigen Build für kaputt.

Im Terminal ist das verlässlichste Signal ohnehin die Zeile
`is being served at`. Solange dort `Waiting for connection from debug service`
steht, läuft der Build noch. Der erste braucht ein bis zwei Minuten, jeder
weitere ist deutlich schneller.

## Heilung als Anteil der maximalen HP macht Kämpfe unendlich

„Sammeln" heilte 25 % der maximalen HP. Schaden dagegen ist ein Vielfaches des
**Angriffswerts**. Solange beide Größen zufällig zusammenpassten, fiel nichts
auf. Als der HP-Pool angehoben wurde (100–140 → 160–224), heilte sich jede
Seite schneller, als die andere zuschlagen konnte.

Sichtbar wurde das nicht als Absturz und nicht als Endlosschleife, sondern als
**Unsinn in den Zahlen**: Die Siegquote *sank*, wenn der Spieler stärker wurde.
Bei Tag 7 standen 80 % ohne Timing gegen 31 % mit gemischtem Timing. Mehr
Schaden trieb den Gegner nur früher unter die Heilschwelle, wo er dann festsaß.

**Zwei Ursachen, beide nötig:**

1. Die *Höhe* — behoben, indem Heilung und Schild am Angriffswert hängen
   (`healFactorOfAttack`, `shieldFactorOfAttack`). Damit sind Heilen und
   Schlagen dieselbe Einheit, und das Verhältnis überlebt jede Poolgröße.
   Gift war schon immer so gebaut.
2. Die *Häufigkeit* — die Policy heilte jede zweite Runde. Behoben durch eine
   einzige Bedingung: heilen nur, wenn kein Schild mehr steht. Da „Sammeln"
   immer auch einen Schild setzt und der zwei Runden hält, begrenzt das die
   Heilrate auf etwa jede dritte Runde — **zustandslos**, die Policy muss sich
   nichts merken.

**Regel:** Wenn eine Zahl als Anteil einer anderen definiert ist, prüfen, ob
beide dieselbe Einheit haben. `packages/combat/test/termination_test.dart`
prüft das jetzt dauerhaft — und zwar skalenfrei: Die **Summe** beider HP-Balken
muss sinken. Eine Rundenzahl taugt dafür nicht, weil ein Kampf bei großen Pools
zu Recht lange dauert.

## Ein Zufallsgenerator für Seeds und Eingaben macht Spalten unvergleichbar

Die Balance-Simulation zog Kampf-Seeds und Timing-Würfe aus **einem** `Random`.
Weil längere Kämpfe mehr Würfe verbrauchen, verschob die Timing-Spalte alle
folgenden Seeds — jede Spalte simulierte am Ende andere Kämpfe.

Gemerkt hat man es an einem unmöglichen Ergebnis (31 % Siegquote mit Timing
gegen 80 % ohne). Das war hier ein Glücksfall, weil der Widerspruch grob war.
Bei kleineren Verschiebungen sieht so ein Fehler wie ein Balance-Befund aus.

**Regel:** Ein Generator je Rolle. In `tool/balance_sim.dart` heißen sie
`seeds` und `timing`. Dann bekommt jede Spalte dieselben Kämpfe, und der
Unterschied zwischen ihnen ist tatsächlich der Unterschied, den man messen
wollte.

Zweite Lehre aus demselben Lauf: Die alte Simulation variierte **einen** Wert
und hielt die übrigen fest. Das Spiel bewegt nie einen Wert allein. Der
ursprüngliche Befund „das umkämpfte Band ist zwei Angriffspunkte breit" kam aus
genau dieser Verwechslung.

## Ein Provider, der sich über eine Ecke selbst liest

`goldProvider` rechnet Zufluss minus Besitz und liest dafür `loadoutProvider`.
Der `GearController` wollte beim Kauf wissen, wie viel Gold da ist — und las
`goldProvider`. Riverpod bricht das mit `CircularDependencyError` ab, und die
Fehlermeldung nennt nur `Provider<int>#d5f5b`, nicht die Kette.

Der Kreis ist echt und kein Riverpod-Detail: Der Controller fragt nach einer
Zahl, in die sein eigener Zustand eingeht.

**Lösung:** die Zahl *vor* dem eigenen Beitrag lesen und ihn selbst abziehen —
`goldEarnedProvider` minus `state.spentGold`. Dasselbe Ergebnis, kein Kreis.

**Regel:** Wenn ein abgeleiteter Wert den eigenen Zustand enthält, darf ein
Notifier ihn nicht lesen. Er braucht die Quelle davor.

## Lokale `DateTime`-Arithmetik verschluckt bei Zeitumstellung einen Tag

Ein Tracker rechnet ständig mit Tagen: „war gestern abgehakt?", „wie lang ist
die Kette?". Naheliegend wäre `DateTime.now().subtract(Duration(days: 1))`.
Das ist falsch. In lokaler Zeit hat der Tag der Zeitumstellung 23 oder 25
Stunden — `Duration(days: 1)` sind aber immer exakt 24. Am Umstellungstag
landet man dadurch auf demselben oder auf dem übernächsten Tag, und eine
Streak reißt ohne Grund.

Zweites Problem derselben Wurzel: Zwei Häkchen am selben Tag zu
unterschiedlichen Uhrzeiten sind als `DateTime` nicht gleich. Als Schlüssel
in einer Map taugt `DateTime` deshalb nicht.

Lösung in `packages/habits/lib/src/day.dart`: ein eigener `Day`-Typ ohne
Uhrzeit, der intern in **UTC** rechnet (dort hat jeder Tag 24 Stunden) und
nur zur Anzeige lokal bleibt. `day_test.dart` prüft das ausdrücklich am
25.10.2026.

## Riverpod 3 exportiert `Override` nicht

`overrides: <Override>[...]` in einem `ProviderContainer` sieht richtig aus
und schlägt mit „'Override' isn't a type" fehl. Der Typ existiert in
`package:riverpod`, wird aber von `flutter_riverpod` nicht re-exportiert.

Einfach die Typangabe weglassen — `overrides: [foo.overrideWithValue(x)]`
wird korrekt inferiert. Nebenwirkung: Der Fehler bricht den Compiler für den
**ganzen** Testlauf ab, nicht nur für die eine Datei. Wer plötzlich
unerklärliche „The Dart compiler exited unexpectedly" in fremden Testdateien
sieht, sucht den echten Fehler weiter oben in der Ausgabe.

## `pumpAndSettle` läuft im Kampfbildschirm in den Timeout

Der Test „Kampf führt zum Kampfbildschirm" hing 10 Sekunden und schlug dann mit
`pumpAndSettle timed out` fehl. Der Grund ist kein Bug: `GameWidget` von Flame
rendert dauerhaft weiter, es gibt also nie einen Frame, nach dem nichts mehr
ansteht. `pumpAndSettle` wartet aber genau darauf.

**Regel:** Überall dort, wo ein Flame-Widget im Baum sein kann, mit `pump()`
arbeiten — einmal für den Start der Navigation, einmal mit einer Dauer für das
Ende der Übergangsanimation:

```dart
await tester.pump();
await tester.pump(const Duration(seconds: 1));
```

`pumpAndSettle` bleibt für alles andere richtig.

## Widget-Tests laufen in einem 800x600-Fenster

Lektionstexte und lange Antwortmöglichkeiten sind höher als das Standardfenster
im Test. Was in einer `ListView` außerhalb des Sichtbereichs liegt, wird gar
nicht gebaut — `find.text(...)` findet dann nichts, und der Test schlägt fehl,
obwohl die App in Ordnung ist.

Lösung steht in `test/test_view.dart` (`useTallView`): Fenstergröße hochsetzen
und per `addTearDown` zurücksetzen. Alternative wäre `scrollUntilVisible`, das
macht die Tests aber deutlich unleserlicher.

## GridView mit childAspectRatio kann Widgets unsichtbar machen

Die vier Move-Buttons lagen zuerst in einem `GridView.count` mit
`childAspectRatio: 4.2`. Das koppelt die **Zellenhöhe an die Fensterbreite**: Auf
einem breiten Fenster werden die Zellen so hoch, dass die zweite Reihe aus dem
Sichtbereich rutscht. Weil GridView faul baut, existierten „Giftklinge" und
„Sammeln" dann gar nicht im Widget-Baum — nicht nur unsichtbar, sondern nicht
gebaut.

Auf dem Handy wäre es vermutlich nie aufgefallen. Gefunden hat es der Widget-Test,
der einfach prüft, ob alle vier Move-Namen da sind.

**Regel:** Bei fester Höhe keine `childAspectRatio`-Grids. Zeilen mit `Expanded`
sind bei jeder Breite verlässlich.

## Windows-Desktop-Builds brauchen Visual Studio

`flutter devices` listet „Windows (desktop)" auch dann, wenn der Build gar nicht
funktioniert. Dafür braucht es Visual Studio mit dem Workload „Desktop development
with C++" (mehrere GB). Ist hier nicht installiert.

Entwickelt wird deshalb gegen **Chrome** (`flutter run -d chrome`). Für Android
fehlen noch die `cmdline-tools` und die akzeptierten Lizenzen
(`flutter doctor --android-licenses`).

## PowerShell 5.1 verschluckt sich an `2>&1` bei Flutter

`flutter --version 2>&1` wirft einen `NativeCommandError` und Exit-Code 255,
obwohl der Befehl erfolgreich war. Grund: PowerShell 5.1 verpackt jede
stderr-Zeile eines nativen Programms in einen ErrorRecord — und Flutter schreibt
Fortschrittsmeldungen („Building flutter tool...") auf stderr.

Einfach **nicht umleiten**, dann läuft alles normal.

## Ein Multiplikator wirkt über jede Kampflänge gleich — anders als hier stand

> **Dieser Eintrag stand ursprünglich mit der umgekehrten Aussage hier.** Er
> bleibt stehen, weil der Denkfehler naheliegend ist und jemand sonst denselben
> Weg noch einmal geht.

Die Timed-Hit-Grenze von +50 % klang im Konzept nach einem Randbonus. In der
Simulation entschied sie den Kampf komplett: 55 % Siegquote ohne Timing gegen
100 % mit perfektem Timing, bei gleichen Werten.

**Die alte Erklärung lautete:** Bei ~7 Treffern pro Kampf spart ein
1,5-Multiplikator zwei ganze Runden — je kürzer der Kampf, desto brutaler wirke
jeder Prozentsatz. Daraus folgte der Vorschlag, die HP zu erhöhen.

**Das stimmt nicht.** Ein Kampf mit festen Werten ist ein Rennen. Ein
pauschaler Schadensmultiplikator verkürzt die eigene Zeit um denselben Anteil,
egal ob das Rennen fünf oder fünfzig Runden dauert. Was sich mit der Länge
ändert, ist der **Zufall**: Über mehr Runden mittelt sich die Streuung aus, der
Ausgang wird berechenbarer — das umkämpfte Band wird also *schmaler*, nicht
breiter. Längere Kämpfe hätten das Problem verstärkt.

**Was tatsächlich hilft:** mehrere Gegner statt eines. Dann ist zu jedem
Zeitpunkt einer knapp, und Timing entscheidet genau dort — was die gewünschte
Aussage ergibt: Gewohnheiten entscheiden, *ob* ein Kampf knapp wird, Timing
entscheidet den knappen Kampf. Begründung und Zahlen in
[ADR-0009](../decisions/0009-kampfbalance-ueber-gegnerreihe.md).

**Regel, die bleibt:** Eine Simulation, die einen Wert bewegt und die anderen
festhält, beantwortet nicht die Frage, die das Spiel stellt.

## Die VS-Code-Erweiterungen sind nicht das SDK

`dart-code.dart-code` und `dart-code.flutter` im VS-Code-Marktplatz zu installieren
fühlt sich an, als hätte man Dart und Flutter installiert. Hat man nicht — das sind
nur Editor-Werkzeuge (Syntax, Debugger, Autovervollständigung). Auf der Platte lag
danach weder `dart.exe` noch `flutter.bat`.

Prüfen statt annehmen:

```powershell
dart --version
flutter --version
```

Dart-SDK nachinstallieren: `winget install --id Google.DartSDK --exact`
Flutter gibt es nicht über winget — manueller Download von
<https://docs.flutter.dev/get-started/install/windows>.

## Nach einer SDK-Installation braucht es eine neue Shell

winget schreibt den PATH, aber bereits laufende Terminals (und laufende
Claude-Code-Sitzungen) haben den alten PATH im Speicher. `dart` wird dort weiterhin
nicht gefunden, obwohl es installiert ist. Neues Terminal öffnen — oder das Binary
direkt über seinen vollen Pfad aufrufen.

## Formatter und Lint können sich widersprechen

`dart format` bricht lange Aufrufe so um, dass die Lint-Regel
`require_trailing_commas` anschließend meckert. `dart format` erneut laufen zu
lassen behebt es **nicht** — es ist ein stabiler Zustand, den beide Werkzeuge
unterschiedlich bewerten.

Lösung: den Ausdruck kürzer machen (Zwischenvariable), statt gegen den Formatter
zu kämpfen.
