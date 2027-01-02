# Projektstand

> Diese Datei ist die Antwort auf „Wo stehen wir gerade?“ — und wird in
> jede Sitzung geladen. Deshalb bleibt sie **kurz**: oben die Übersicht,
> darunter die Einträge der letzten Tage.
>
> Am Ende jeder Arbeitssitzung einen Eintrag oben anfügen. **Einträge,
> die älter als etwa eine Woche sind, wandern wortgleich nach
> [`verlauf.md`](verlauf.md)** — dort wird nichts gekürzt, und sie wird
> nicht in jede Sitzung geladen.
>
> Wohin es geht, steht in [`ziele.md`](ziele.md) — mit Terminen und mit der
> Liste dessen, was bis zum MVP ausdrücklich **nicht** angefasst wird.

**Zuletzt aktualisiert:** 02.01.2027 · Frederik

---

## 02.01.2027, abends: die Geschichte „Das Tal ohne Morgen“, nur Konzept

Frederik will eine lebendigere Welt, ohne den Fehler des Dorfs, dass
Bereiche schwerer zu erreichen sind:
[`geschichte.md`](../vorlagen/geschichte.md).

| Was | Kurz |
|---|---|
| **Figuren** | Mentor, Wanderin, Schmied, Händler; je eine kurze Szene, kein neuer Button |
| **Orte** | Lagerfeuer, Laden, Eingang und Tal wachsen mit dem Fortschritt |
| **Dungeon** | Bosse nicht mehr auf jeder Etage, dazwischen Aufgaben |
| **Schmied** | hebt Ausrüstung gegen Gold auf das aktuelle Itemlevel |

**Nichts gebaut.** Erster Block wäre das Lagerfeuer mit der Wanderin.
Was Frederik entschieden hat und was Vorschlag ist, steht dort getrennt.

**Offen: AktivesBretts Meinung**, vor allem zum Dungeon.

---

## 02.01.2027, zuletzt: alle Bilder als WebP

Frederik fragte nach Aufräumen und WebP. Unter `assets/` liegt jetzt nur noch
WebP: 400 Bilder, 14,4 → 6,5 MB, die PNGs verlustfrei (jeder Bildpunkt
verglichen), die wenigen JPGs mit Qualität 90. **Wer ein Bild ablegt, lässt
danach `python tool/webp.py` laufen**, sonst fällt `test/webp_test.dart` um.

33 ungenutzte Bilder sind gelöscht (0,45 MB, in Git wiederherstellbar): Ork,
Soldat, die Standbilder ersetzter Gegner, die drei alten Böden,
`Sporenpilz_Angriff`, `Mentor.png` (ganze Figur), `CharacterButton`,
`Seltenheit_Rahmen_*`.

**Offen:** Cormorant ist mit 1,2 MB die größte Datei. Animationen sind bis 7230
Pixel breit; ob ältere Handys mit Grenze 4096 sie zeigen, ist nicht geprüft.
**AktivesBrett hat es nicht gesehen** — vieles Gelöschte war von dort. App 1260.

---

## 02.01.2027, zuletzt: die Theorie ist ein Bücherregal

Frederik, mit Entwurf und vier Bildern: Jeder Knoten ist ein Buch im Regal,
das aktuelle liegt auf einem Pult, Wurzeln führen hinauf
([ADR-0112](../decisions/0112-die-theorie-als-buecherregal.md)). Branch
`feat/theorie-regal`.

| Was | Wie |
|---|---|
| **Zustände** | gelesen mit Siegel, offen aufgeschlagen, goldene Kette für einen Punkt, graue Kette gesperrt, staubig „Inhalt folgt“ |
| **Bedienung** | Knopf in einer Leiste unten; ein Buch ohne Kinder bleibt im Regal stehen |
| **Weiterlesen** | ein Schild im Bogen, „+2“ zeigt die übrigen Vorschläge |
| **Namen** | 41 lange Titel haben einen kurzen fürs Schild (`TheoryNode.kurz`) |

In 390 × 844 und 360 × 640 gerendert. App 1256 (vorher 1264: die Tests der
alten Anordnung sind durch weniger neue ersetzt).

**Danach** (Frederik): kein Blau mehr in der Theorie, heller, wie im Laden.
Karten, Blätter, Knöpfe und leise Schrift sind dort aus Holz (`HolzRaum`),
auch beim Lesen und Abfragen; am Lagerfeuer bleibt die Rückfrage Stein.

Frederik hat es lokal im Browser angesehen und abgenommen, die Kurznamen
auch. Die Vorlagen sind mit Gemini erzeugt.

**Offen:** Auf 360 × 640 sieht man das oberste Brett und „Weiterlesen“ erst
nach dem Rollen. AktivesBrett hat es nicht gesehen. Ideen, nicht geplant: Orte, die mit dem
Fortschritt wachsen, und ein Händler mit Dialogen.

---

## 02.01.2027, danach: das Laufen im Dungeon, Schritt 1

Frederik: Die Laufanimationen sehen aus „wie so ein 2000 browser game“.
Geplant in drei Schritten; gebaut ist der erste, nur Darstellung.

| Was | Wie |
|---|---|
| **Füße** | die Beine laufen so schnell, wie die Figur sich bewegt (`SpriteStrip.weg`, am Fuß gemessen); höchstens 1,8-mal so schnell wie gezeichnet |
| **Zwischenbilder** | Figuren, Geschosse und Haustier liegen zwischen zwei Schritten der Welt (`ActionWorld.zwischenbild`) — für Handys mit 90 und 120 Hz |
| **Gewicht** | Neigung beim Anlaufen und Anhalten, Staub unter Held, Troll und Boss (`Laufstaub`) |
| **Ruhe** | kein Gleichschritt im Trupp, kein Zucken zur Seite beim Schlag im Laufen, kein kurzes Stillstehen bei jedem Treffer |
| **Ritter** | der gemalte Schatten ist aus den Bildern (`tool/ritter_schatten.py`), der gezeichnete breiter |

**Bleibt:** Redcap und Grimlock rutschen noch etwas, sonst strampelten sie.

**Offen:** Schritt 2, im Laufen schlagen, ohne mit stehenden Beinen zu
gleiten. Schritt 3, Laufen von vorn und hinten (neue Bilder). Nicht
gespielt, nur als Film angesehen. AktivesBrett hat es nicht gesehen — die
Ritterbilder sind seine. App 1264, action_combat 443.

---

## 02.01.2027: Schriftband, Medaillons und Stempel am Tagebuch

Frederik, mit zwei Bildern: Bei den Gewohnheiten hängt statt des blauen
Schilds ein **Schriftband** (`Schriftband`), dazu der Zurück-Knopf aus Stein,
das Level und das Plus als Bronze-Medaillons und der Stempel „ERLEDIGT“.
Geschnitten mit `tool/tagebuch.py`.

**Ohne Rückfrage entschieden:** Der Titel steht in Cormorant wie überall
(ADR-0111). Das Gold erscheint kurz **unter** dem Level statt daneben, sonst
bliebe dem Band zu wenig Platz. Bei Erledigtem rückt die Flamme über den
Stempel. Das Level ist hier immer Bronze, die Rahmen je zehn Level zeigt nur
die Startseite. In 390 × 844 und 360 × 640 gerendert. App 1259.

**Offen:** Woher die Vorlagen stammen; das Buch in höherer Auflösung.
AktivesBrett hat es nicht gesehen.

---

## 01.01.2027, zuletzt: die Gewohnheiten stehen in einem Tagebuch

Frederik, mit Entwurf und zwei Bildern (Buch, Wimpel):
[ADR-0111](../decisions/0111-gewohnheiten-als-tagebuch.md).

| Was | Wie |
|---|---|
| **Buch** | steht fest vor dem Tal der Startseite, die Einträge rollen auf der Seite (`Tagebuch`) |
| **Gebiete** | Wimpel mit Siegel, der Ring zeigt den Weg zur nächsten Stufe (`GebietWimpel`); die Tafeln vom selben Abend sind weg |
| **Eintrag** | Tinte auf Papier, Ertrag im Kasten, erledigt durchgestrichen und gestempelt |
| **Entfernen** | kein Kreuz mehr; Halten öffnet „Wann machst du das?“, dort „Entfernen“ — vorher löschte der Knopf nur den Auslöser |

App 1257. In 390 × 844 und 360 × 640 gerendert.

**Offen:** ~~Schriftband, Plus-Knopf und Level-Medaillon als Bilder~~
(02.01.2027). Das Buch in höherer Auflösung (ab 1300 Pixel
breit). Woher die Vorlagen stammen. AktivesBrett hat es nicht gesehen.

---

## 01.01.2027, abends: die vier Gebiete als Tafeln (ersetzt durch ADR-0111)

Frederik, mit einem Bild der vier Kacheln und dem Wunsch, einen der acht
Rahmen zu nehmen: Die Gebiete oben auf dem Gewohnheiten-Bildschirm liegen in
Rahmen 1 (`GebietsTafel`, geschnitten mit `tool/gebietstafel.py`). Runen und
Linie leuchten in der Farbe des Gebiets, der Grund ist darin getönt; Zeichen,
Zahl und Name sind größer, der Balken ist eine leuchtende Kapsel. Gewählt aus
einer Vorschau mit fünf Rahmen. In 390 × 844 gerendert. App 1257.

---

## 01.01.2027, danach: die Haustiere sind gemalt

Frederik, mit drei Bildern (Drache, Vogel, Katze, je vom Ei bis zur
Urform): Jedes Haustier trägt je Stufe ein eigenes Bild
(`assets/Haustier/`, geschnitten mit `tool/haustierstufen.py`). Es atmet,
springt, blinzelt und schläft wie vorher, die Lider werden darübergemalt;
Zubehör und Prägung sitzen an gemessenen Stellen (`TierStufe`). Die
gezeichneten Platzhalter sind gelöscht.

**Ohne Rückfrage entschieden:** **Die Eule heißt jetzt Vogel**, weil das
Bild keine Eule zeigt; im Code und im Spielstand bleibt `eule`, wer eine
hatte, hat jetzt den Vogel. Die Namen der Stufen bleiben (Schlüpfling,
Jung, Ausgewachsen, Prächtig, Uralt), ebenso, wann ein Tier wächst. Zum
Schlafen legt es sich nicht mehr hin, es schließt die Augen. Alle Stufen
gerendert, die Bewegung nur als Standbild. App 1256.

**Offen:** Im Dungeon kämpft nur der Drache mit, in jeder Stufe derselbe
(`DracheBild`). Das Zubehör ist noch einfach gezeichnet. Woher die Vorlagen
stammen.

---

## 01.01.2027: ein Linienrahmen für die Karten der Startseite

Frederik, mit einem Bild aus acht Rahmen
([`acht_rahmen.jpg`](../vorlagen/rahmen/acht_rahmen.jpg)): Nummer 5, die
schmale Metallschiene mit Beschlägen und türkiser Linie, liegt jetzt um
Ei-Wahl, Lagerfeuer, erste Gewohnheit und die Frage nach dem Gebiet
(`LinienKarte`). Im Code nach den Maßen der Vorlage gemalt, nicht
geschnitten. Brennt das Lagerfeuer, leuchtet die Linie orange.

**Ohne Rückfrage entschieden:** Der Kasten des Mentors bleibt, wie er war;
die türkise Linie ist eine Spur heller als in der Vorlage. In 390 × 844
gerendert. App 1251.

**Vorgeschlagen, nicht entschieden:** Nummer 2 für das Blatt eines Stücks
(Kristalle in der Farbe der Seltenheit), 6 für den Dungeon.

---

## 31.12.2026, zuletzt: ein Tal bei Nacht hinter der Startseite

Frederik, mit einem Bild von Gemini: „das als hintergrund der startseite“.
Es ersetzt den Berg (`assets/UI/Startseite_Nacht.png`). Sterne funkeln, das
Licht am Gipfel und die Kristalle atmen, das Lagerfeuer flackert mit Funken.

**Ohne Rückfrage entschieden:** Es ist jetzt **immer Nacht**. Das Licht nach
der Uhrzeit, Mond, Wolken und Schnee vom 16.11. sind weg: Sie waren auf den
alten Berg gemessen, und das Bild hat sein eigenes Licht. App 1249. In
390 × 844 gerendert, die Bewegung nur als Standbild.

`Berg.jpg` ist gelöscht.

---

## 31.12.2026, danach: gemalte Tafeln für die Gewohnheiten

Frederik, mit einem Bild von Gemini (vier Tafeln in vier Farben): Jede
Gewohnheit liegt auf „Heute“ und im Gewohnheiten-Bildschirm auf dieser Tafel
(`GewohnheitsTafel`). Das Bild ist zerlegt in Rahmen und Licht; das Licht und
der offene Ring tragen die Farbe des Gebiets, erledigt blass.

**Ohne Rückfrage entschieden:** Es gelten die Gebietsfarben aus ADR-0090,
nicht die vier des Bildes — Körper ist also orange, kein Gebiet grün oder
türkis. Die Dailies am Lagerfeuer behalten ihre Platten. In
390 × 844 gerendert.

**Danach** (Frederik, mit einem dritten Bild): „Heute“ liegt in einem rissigen
Steinrahmen mit Runen (`RunenRahmen`). Er wird aus seinen Ecken
zusammengesetzt, nicht gedehnt, egal wie viele Gewohnheiten darin stehen.
App 1250.

~~**Offen:** Ei-Karte und Lagerfeuer tragen noch die schlichte Karte darüber
und darunter.~~ Erledigt am 01.01.2027.

---

## 31.12.2026: Glaskugeln auf der Startseite

Frederik, mit einem Bild von Gemini: Die acht Kreise tragen jetzt eine
dunkle Glaskugel mit türkisem Rand (`assets/UI/Kreis_Kugel.png`, geschnitten
mit `tool/kreis_kugel.py`), und der dunkle Streifen hinter ihnen ist oben
wie unten weg (`HolzGruppe` gelöscht). Größe und Lage der Kreise sind
gleich geblieben. In 390 × 844 gerendert.

**Danach** (Frederik: „einen Glaseffekt noch besser hin?“): Das Zeichen liegt
jetzt **im** Glas. Davor eine Spiegelung und ein türkiser Schein
(`Kreis_Glanz.png`, `KugelGlanz`), darunter ein Schatten, und die Kugel ist in
der Mitte halb durchsichtig, der Hintergrund schimmert durch.

`ButtonBG.png` ist gelöscht.

---

## 31.12.2026: der Sumpftroll

AktivesBrett, mit vier GIFs von Gemini: der **Sumpftroll** (Wächter)
steht, läuft, wirft Gift und schlägt; `Sumpftroll_Idle`, `_Lauf`,
`_Wurf`, `_Schlag`, je 30 Bilder in 136 × 136, Füße bei (60, 130). Auf
ihrem Raster gepixelt (4 bis 4,4 Pixel, so gewählt, dass er in allen
gleich groß ist), weißer Saum und grauer Schwung entfernt, ohne Umriss.
**Die Giftkugel fliegt aus seiner Hand zur Pfütze**
(`Sumpftroll_Gift.png`, aus dem Wurf geschnitten) — nur im Bild, im
Bogen in der letzten Spanne der Ankündigung (`_drawGiftFlug`); die
Pfütze entsteht wie bisher am Ende. Der Wurf läuft mit der Ankündigung.
Danach ein fünftes GIF fürs **Stampfen** (Bodenstoß, `Sumpftroll_Stampfen`):
Fuß hoch, Aufprall nach 1 s mit dem Ring, danach Staub. Keine Zahl des Kampfes geändert.
`SwampTroll.png` liegt weiter im Ordner. **Woher die Vorlagen stammen:**
Gemini. Nicht gespielt, nicht am Handy.

---

## 30.12.2026: der Schlund

AktivesBrett, mit vier GIFs von Gemini: der **Schlund** (Wächter) steht,
spuckt, springt und schlägt; `Schlund_Idle`, `_Spucken`, `_Sprung`,
`_Schlag`, je 150 × 150, Füße bei (68, 145). Auf ihrem Raster gepixelt
(3,4 bis 4,1 Pixel, so gewählt, dass er in allen gleich groß ist),
**die Augen rot leuchtend nachgemalt** (AktivesBrett: „dass man die augen
bei allen animationen besser sieht“) — in der Palette gingen sie unter;
gefunden an den GIFs, verfolgt von Bild zu Bild. Danach ein fünftes GIF
fürs Laufen (`Schlund_Lauf`, 30 Bilder), der Sprung landet mit seiner Ankündigung (`Pose.sprung`).

**Der Blutball fliegt aus dem Maul** (`Schlund_Ball.png`, aus dem Spucken
geschnitten, in Flugrichtung gedreht): Dafür holt der Schlund jetzt
0,5 s aus (`ActionBalance.slaadSpitWindup`, `BossThrowStarted`), bis dahin
spuckte er sofort; der Ball startet vor ihm über seiner Mitte
(`slaadSpitMouthX/Y`) und fliegt gerade auf den Helden. **`pit_sim` nicht
gelaufen.** `CrimsonSlaad.png` liegt weiter im Ordner. **Woher die
Vorlagen stammen:** Gemini. Nicht gespielt, nicht am Handy.

---

## 30.12.2026, danach: Mauern statt Steine im Dungeon

Frederik, mit einem Bild aus acht Mauerstücken: „das hätte ich gerne als
wände im dungeon die die steine ersetzen“. Geschnitten auf ihr Raster
(102 × 94, `tool/wandstuecke.py`), je Stück zwei Felder breit.

| Was | Wie |
|---|---|
| **Vorderseite** | wo Boden vor der Wand liegt: alle Reihen, bei dünnen Mauern Deckschicht und zwei Reihen |
| **Von oben** | eine dunklere Mauerkrone mit heller Kante zum Boden; davor liegt ein Schatten |
| **Varianten** | Moos und Bewuchs an bewachsenem Boden, Schutt und Risse an zerfallenem, Runen und Nässe selten |
| **Fackeln** | aus dem Bild geschnitten statt gemalt, nur die Flamme flackert |

Nur Bild: Wege und Wände der Karte sind unverändert, auch im Tagesdungeon.
Der gerufene Fels ist weiter der alte Stein. **Ohne Rückfrage entschieden:**
Verteilung und die dunkle Krone. Gerendert auf Etage 3, 12 und 14, nicht
gespielt.

---

## 30.12.2026: das neue Design ist gebaut, auf einem eigenen Branch

Frederik: „lass das neue design umbauen. auf einem eigenen branch das wir
zur Not zurückgehen können“. Dunkler Stein und Metall statt Holz und
Pergament, in der ganzen App: [ADR-0110](../decisions/0110-stein-und-metall.md),
Branch `feat/farbwelt-nacht`. `main` ist unverändert.

| Was | Wie |
|---|---|
| **Flächen** | Karten, Dialoge, Blätter und Knöpfe aus Stein und Metall mit abgeschrägten Ecken; Gold nur für Belohnungen und den einen wichtigen Knopf |
| **Ausrüstung** | eine Karte für Rucksack, Plätze, Fähigkeiten und Siegerblatt, mit Schein in der Farbe der Seltenheit |
| **Kampf** | Leben rot, unter einem Drittel heller; Mana schwappt, verlorenes Leben läuft kurz nach |
| **Bewegung** | Lichtstreif ab Selten, Funken auf Legendärem, Licht beim Aufstieg, eine Rune bei einer neuen Fähigkeit |
| **Weg** | der gemalte Rahmen (ADR-0099) und der Windstoß über „Heute“ |

**Ohne Bestätigung gebaut:** Die sechs Fragen der
[Vorschau](https://claude.ai/artifact/WtAiU2xYMseXXAZhyp3Eri) sind nach
Claudes Vorschlag beantwortet: Rahmen weg, Laden warm, Titel als Schild,
Buch auf Papier, Leben rot, Erfahrung heller als Gold.
**AktivesBrett hat nicht zugestimmt**; der Holzrahmen im Laden war sein
Wunsch.

App 1245 (vorher 1249: Tests des Rahmens und des Windes sind weg, neue
dazu). Rund 30 Bildschirme in 390 × 844 gerendert und angesehen, der
Web-Build läuft durch.

**Danach** gab Frederik die Richtung schriftlich vor: „Mystical Dark Fantasy
Pixel Art“, im Wortlaut in
[`designphilosophie.md`](../vorlagen/designphilosophie.md). Daraufhin:

| Was | Wie |
|---|---|
| **Eigene Orte** | Gewohnheiten vor einem Steinkreis, Charakter und Einstellungen in einer Säulenhalle, Statistik und Rückblicke in einer Sternwarte, die Sammlung in einem Archiv — im Code gezeichnet, mit Nebel und Funken (`Umgebung`) |
| **Panels** | leicht durchscheinend (86 %), unten ins Violette |
| **Gold** | nicht mehr an Kreisen, Zahnrad, Dialogen und Auswahl: dort Metall und Türkis |
| **Laden und Bibliothek** | bleiben in warmer Holzoptik (Frederik); im Laden auch Schild, Zurück-Pfeil, „Kaufen“ und die Fächer (`LadenHolz`); ein Nachtfilter über dem Laden war gebaut und ist wieder weg |
| **Werte eines Stücks** | jede Spalte linksbündig, im Blatt, im Laden und bei der ersten Beute (`WerteTabelle`, Frederik) |
| **Dialogtitel** | in der Schrift der Überschriften |

### Offen

- Gemalte Bilder für diese vier Orte; die gezeichneten sind
  schlichter als Dungeon, Ausrüstung und Fähigkeiten.
- Eigene Zeichen in Pixelart statt der Systemzeichen.
- Die Bewegungen hat niemand gesehen, nur Standbilder.
- Die Namen im Code (`HolzKarte` und andere) passen nicht mehr zum Bild.

---

## 29.12.2026, danach: neuer Boden im Dungeon

Frederik, mit einem Bild aus acht Platten: „als einzelne Tiles schneiden und
dann als Boden einbauen“. Geschnitten auf ihr echtes Raster (110 × 110,
`tool/bodenplatten.py`), je Platte 2 × 2 Felder. Sie liegen in Gegenden aus
4 × 4 Platten: meist glatter Stein, manche bewachsen (Moos, Gras), manche
zerfallen (Risse, Geröll); Rune, Pfütze und Gitter selten (`Bodenbelag`).
**Gras und Moos wachsen in Büscheln über die Nachbarplatten** (`_Rand.png`),
damit keine Kante gerade ist. Nur Bild: Pfütze und Gitter tun nichts. Gilt auch im Tagesdungeon.

**Ohne Rückfrage entschieden:** Größe und Verteilung. Die alten drei Böden
(`Boden*.png`) liegen noch da, werden aber nicht mehr geladen. **Woher die
Vorlage stammt, ist offen.** Im Test gerendert, nicht am Handy.

---

## 29.12.2026: Beute im Dungeon wie in Diablo

Frederik: Funde sollen „wirken wie bei Diablo und nicht so flach auf dem Boden
sein“. Vorher eine flache Kachel mit Umriss, unter dem Dunkel der Grube.

| Was | Wie |
|---|---|
| **Fallen** | der Fund springt in einem Bogen aus dem Gegner, dreht sich einmal, kommt mit einem Ring auf und federt nach (`BeuteFlug`) |
| **Liegen** | das farbige Bild des Platzes statt des Umrisses, mit dunkler Kante für die Dicke, schwebt schräg über seinem Schatten |
| **Licht** | je seltener, desto mehr: Schein am Boden, Funken, Strahl ab Selten (80), Episch (190), Legendär (420) mit drehendem Strahlenkranz (`BeuteLicht`) |
| **Dunkel** | Funde liegen jetzt darüber und leuchten auch fern vom Helden |

**Ohne Rückfrage entschieden:** Einsammeln geht erst nach 0,65 statt 0,45 s, sonst
holte man den Fund aus der Luft. Welches Stück es ist, verrät weiter erst das
Siegerblatt. Funde liegen jetzt auch vor den Figuren. Als Standbild gerendert,
**die Bewegung hat niemand gesehen**; `pit_sim` nicht gelaufen.

---

## 28.12.2026: im Entwicklermodus zum Boss springen

AktivesBrett: „etwas im dev menü wie ich mich in einen boss raum teleportiere
und dabei den boss im raum auswählen kann“. In der Werkbank der Grube
(`GrubeWerkbank`, Knopf oben in der Leiste, nur Dev-Stand) steht jetzt „Zum Boss
springen“ mit den vier Wächtern: Der Held landet hinter dem Tor im
Wächterraum, nah am Tor und mindestens vier Felder vom Wächter, und der
gewählte wird der Wächter dieser Halle (`Level.withBoss`). Das Tor fällt im
nächsten Schritt zu, der Auftritt läuft wie im Spiel
(`EntwicklerWerkzeug.devZumWaechter`). Geht nur, solange das Tor offen ist.
action_combat 441.

---

## 28.12.2026: der Zyklop, und sein Fels fliegt

AktivesBrett, mit fünf GIFs von Gemini: der **Zyklop** (der erste Boss mit
eigenen Animationen) steht, läuft, wirft, stößt und stürmt; `Zyklop_Idle`,
`_Lauf`, `_Wurf`, `_Stoss`, `_Ansturm`, je 238 × 238, Füße bei (115, 232).
Auf ihrem Raster gepixelt (gut 2,8 Pixel), **die Feuerfarben eigens in der
Palette**, sonst wurden Auge und Glut zu Hautbeige (AktivesBrett: „das Feuer um
das Auge und das Auge besser“). Bodenstoß und Ansturm laufen mit ihrer
Ankündigung, der Nahkampf nimmt den Bodenstoß, schneller; dafür hat `Pose`
drei neue Werte (`wurf`, `stoss`, `ansturm`).

**Der Fels fliegt aus seiner Hand weiter**: aus der Wurf-Animation geschnitten
(`Zyklop_Fels.png`), im Bild nach dem Loslassen entfernt, als Geschoss gedreht
gezeichnet — auch für den Wurf des Zweikopfs. **Er fliegt aus der Hand los** (AktivesBrett: „der stein ist mit der animation nicht richtig angepasst“, danach „fliegt sehr merkwürdig“): gemessen in Bild 23, 48 Punkte vor und 52 über seiner Mitte (`ActionBalance.zyklopThrowHandX/Y`), und von dort gerade auf den Helden — in der Welt, nicht nur im Bild; steckt die Hand in einer Wand, aus der Mitte. **Dazu ein eigener Schlag** (`Zyklop_Schlag.png`, 24 Bilder: Faust mit Feuer und Funkenstern, das Weiß gelb-orange) für den Nahkampf statt des schnellen Bodenstoßes. **Dafür holt der Zyklop jetzt
aus** (`ActionBalance.zyklopThrowWindup`, 1,1 s, Ereignis `BossThrowStarted`):
Bis dahin flog der Fels sofort. Er steht dabei still und zielt beim Loslassen
neu. **Ohne Rückfrage entschieden** (die Frage stand offen), **`pit_sim` nicht
gelaufen** — der Zyklop ist damit etwas leichter. `CrushingCyclops.png` liegt
weiter im Ordner. **Woher die Vorlagen stammen:** Gemini. Nicht gespielt.

---

## 28.12.2026: das Wächterauge

AktivesBrett, mit zwei GIFs von Gemini: das **Wächterauge** schwebt (30 Bilder:
Stiele und Tentakel winden sich, das große Auge blinzelt; auch beim Fliegen)
und schießt (30: es glüht auf, eine Feuerexplosion bricht aus dem Auge);
`Waechterauge_Idle.png`, `Waechterauge_Strahl.png`, je 87 × 87, Füße bei
(39, 82). Auf ihrem Raster gepixelt (gut 3,7 Pixel), Karo und heller Saum
entfernt, die Mitte der Explosion gefüllt, ohne Umriss, gespiegelt. **Der
Strahl beginnt beim Zielen** — dafür gibt es das Ereignis `BeamCharging`; die
Explosion kommt mit dem Strahl (0,9 s). `OcularWatcher.png` liegt weiter im
Ordner. **Woher die Vorlagen stammen:** Gemini. Nicht gespielt, nicht am Handy.

---

## 28.12.2026: der Sporenpilz, und die Kamera geht oben mit

AktivesBrett, mit drei GIFs von Gemini: der **Sporenpilz** (violetter Hut mit
türkisen Flecken) steht (30 Bilder), läuft (30) und bläst Sporen (30: ausholen,
türkiser Bogen, Sporenwolke); `Sporenpilz_Idle.png`, `Sporenpilz_Lauf.png`,
`Sporenpilz_Angriff.png`, je 189 × 189, Füße bei (87, 183). Auf ihrem Raster
gepixelt (gut 3 Pixel), Karo entfernt, ohne Umriss, gespiegelt. **Er schlägt
nicht, er heilt** — der Angriff läuft, wenn er heilt; dafür trägt
`EnemyHealed` jetzt `healerId`. `FungalMyconid.png` liegt weiter im Ordner.
**Danach eine eigene Heil-Animation** (`Sporenpilz_Heilen.png`, 30 Bilder: Arme
hoch, Heilwolke, ihr Weiß minzgrün und halb durchsichtig, AktivesBrett); der
Sporen-Angriff liegt seitdem ungenutzt im Ordner. **Wer geheilt wird, leuchtet
0,35 s grün auf** (wie der weiße Treffer-Blitz, `flashColor` in
`GrubeBilder.draw`).

**Die Kamera geht oben mit** (AktivesBrett): Am oberen Rand der Grube hielt
sie fest, und der Held lief unter Leben, Mana und Karte. Jetzt bleibt er in
der Mitte, darüber ist leerer Grund (`ActionGame._cameraOffset`). Unten und
an den Seiten hält sie weiter am Rand. **Woher die Vorlagen stammen:** Gemini.
Nicht gespielt, nicht am Handy.

---

## 28.12.2026: der Kreischpilz

AktivesBrett, mit zwei GIFs von Gemini: der **Kreischpilz** steht (30 Bilder:
stummer Schrei, der Hut wiegt, Sporen steigen) und schreit (30: die Augen
glühen auf, ein Lichtblitz bricht aus ihm, Schallwellen laufen nach außen);
`Kreischpilz_Idle.png`, `Kreischpilz_Schrei.png`, je 241 × 241, weil die
Wellen weit über den Pilz reichen. Auf ihrem Raster gepixelt (gut 2,6 Pixel),
der schwarze Grund samt Schein entfernt, die dunklen Wurzeln behalten, ohne
Umriss. **Der Schrei beginnt, wenn er den Helden bemerkt** (`EnemyNoticed`
in `ActionGame`), der Blitz kommt nach 1,25 s, knapp vor dem Schrei der Welt
(1,6 s). `ShriekerMushroom.png` liegt weiter im Ordner. **Woher die Vorlagen
stammen:** Gemini. Nicht gespielt, nicht am Handy.

---

## 28.12.2026: der Grimlock

AktivesBrett, mit drei GIFs von Gemini: der **Grimlock** steht (23 Bilder),
läuft (21, ein Schritt) und schlägt (30: Keule über den Kopf, grauer Schwung
auf den Boden); `Grimlock_Idle.png`, `Grimlock_Lauf.png`, `Grimlock_Hieb.png`,
je 128 × 128, Füße bei (56, 120). Auf ihrem Raster gepixelt (gut 4,5 Pixel),
Karo und weiße Flecken entfernt, die Lücke unter dem Arm durchsichtig (auf
AktivesBretts Wunsch), ohne Umriss, gespiegelt; etwa so groß wie vorher. Der
Hieb dauert 1,25 s. `BlindedGrimlock.png` liegt weiter im Ordner. **Woher die
Vorlagen stammen:** Gemini. Nicht gespielt, nicht am Handy.

---

## 28.12.2026: der Schleim

AktivesBrett, mit zwei GIFs von Gemini: der **Schleim** wabbelt im Stehen
(20 Bilder, beim Laufen dieselben, schneller — AktivesBrett: „passt gut, wenn
der einfach so nach oben und unten hüpft“) und beißt (30: nach vorn schnellen,
Schleim spucken, flach zusammenfallen, zurück); `Schleim_Idle.png`,
`Schleim_Biss.png`, je 144 × 144, Füße bei (44, 120). Auf ihrem Raster
gepixelt (gut 4,5 Pixel), Karo und Saum entfernt, Glanzlichter lila, ohne
Umriss, gespiegelt. Im Biss springt er im Bild ein Stück nach vorn, steht im
Spiel aber still. `DeathSlime.png` liegt weiter im Ordner. **Danach der
Schleimling**, gelb mit roten Augen, ebenso aus zwei GIFs: Stehen (22 Bilder,
auch beim Laufen) und Biss (30, ohne den Schleim aus dem Maul, AktivesBrett);
`Schleimling_Idle.png`, `Schleimling_Biss.png`, je 144 × 144, Füße bei
(56, 112), kleiner als der Schleim. `OchreJelly.png` liegt weiter im Ordner. **Woher die Vorlagen stammen:** Gemini. Nicht
gespielt, nicht am Handy.

---

## 28.12.2026: der Redcap

AktivesBrett, mit drei GIFs von Gemini: der **Kobold** ist jetzt ein Redcap
mit Stehen (21 Bilder), Laufen (22) und Hieb (30, mit grau-rotem Schwung);
`Redcap_Idle.png`, `Redcap_Lauf.png`, `Redcap_Hieb.png`, je 120 × 120, Füße
bei (50, 112). Auf ihrem Raster gepixelt (gut 4,5 Pixel), Karo und weiße
Flecken entfernt, die Lücke im Mützenzipfel gefüllt, ohne Umriss,
gespiegelt; im Bild etwa so groß wie der Red Cap davor. Der Hieb dauert
0,83 s, so lang wie die Pause zwischen zwei Schlägen. `RedCap.png` liegt
weiter im Ordner. **Woher die Vorlagen stammen:** Gemini. Nicht gespielt,
nicht am Handy.

---

## 28.12.2026: Blutauge und neue Fledermaus

AktivesBrett, mit Vorlagen von Gemini: Der **Schütze** ist jetzt ein Blutauge
mit Flügeln — Fliegen (27 Bilder, auch beim Laufen) und Schuss (25, der
Feuerball kommt bei Bild 9, also gut 0,4 s nach dem Abschuss im Spiel);
`Auge_Flug.png`, `Auge_Schuss.png`, je 150 × 150. Rauch und Weißes des
Schusses entfernt, der Blitz in der Pupille rot. Die **Fledermaus** flattert (13 Bilder)
und beißt (24, ohne die rote Sichel und den Rauch des GIFs; wo die Sichel
über ihr lag, fehlen sechs Bilder); `Fledermaus_Idle.png`,
`Fledermaus_Biss.png`, je 150 × 150. Beide
gespiegelt, ohne Umriss, so groß wie vorher. `BloodshotEye.png` und
`Fledermaus.png` liegen weiter im Ordner. **Woher die Vorlagen stammen:**
Gemini. Nicht gespielt, nicht am Handy.

---

## 28.12.2026: ein neuer Troll

AktivesBrett, wie beim Goblin: drei GIFs von Gemini für den **Troll** —
Stehen (30 Bilder), Laufen langsam und schwer (17, ein Schritt mit beiden
Beinen), Hieb mit der Keule (30, Aufschlag bei Bild 18). Jede GIF hatte ein
anderes Raster (3,2 bis 3,6 Pixel); gewählt so, dass er in allen dreien
gleich groß ist (79 Bildpunkte hoch). Karo entfernt, ohne Umriss,
gespiegelt; `Troll_Idle.png`, `Troll_Lauf.png`, `Troll_Hieb.png`, je
145 × 145, Füße bei (43, 139), auf 0,8 verkleinert — im Bild etwa so groß wie
der Stone Troll davor. Der Hieb dauert 1,5 s, zwischen zwei Schlägen liegen
2 s. `StoneTroll.png` liegt weiter im Ordner. **Woher die Vorlagen stammen:**
Gemini. Nicht gespielt, nicht am Handy.

---

## 28.12.2026: der Goblin ersetzt den Ork

AktivesBrett, mit KI-Vorlagen von Gemini: aus dem Fußvolk wird ein Goblin,
mit drei Animationen — **Stehen** (30 Bilder), **Laufen** (21, ein Schritt
mit beiden Beinen), **Hieb** (20, ausholen und zustechen).

| Was | Wie |
|---|---|
| **Pixeln** | auf dem Raster der GIFs (gut 3 Pixel je Bildpunkt), dieselbe Größe wie das Standbild; Geminis **gemaltes Karo** als Hintergrund herausgenommen, heller Saum entfernt, ohne Umriss dazu |
| **Klinge** | im Hieb und im Laufen grau in fünf Stufen statt weiß und grün (AktivesBrett); im Stehen noch hell |
| **Streifen** | `Goblin_Idle.png`, `Goblin_Lauf.png`, `Goblin_Hieb.png`, je 105 × 105, gespiegelt, alle auf denselben Füßen (42, 99) |
| **Tempo** | Stehen 10, Laufen 18, Hieb 24 Bilder je Sekunde — der Hieb dauert 0,83 s, zwischen zwei Schlägen liegen 1,3 s |

Zucken und Fallen spielen das Stehen. Die Streifen des Orks liegen weiter im
Ordner. Der Hieb beginnt, wenn der Schlag schon trifft; der Stich im Bild
kommt knapp eine halbe Sekunde später. **Woher die Vorlagen stammen:**
Gemini, Bedingungen vor dem Store klären. Nicht gespielt, nicht am Handy.

## 27.12.2026: der Charakter aufgeräumt

AktivesBrett, mit zwei Screenshots: „bei character das kann alles raus“. Im
Charakter stehen nur noch Name und Titel, Errungenschaften und die Skills.

| Weg | Wo es noch steht |
|---|---|
| Kette (aktuell, Bestwert, Häkchen) | nirgends mehr; `ConsistencyCard` gelöscht |
| Wochenkarte | sonntags am Lagerfeuer |
| Werte im Kampf und je Wert mit Herkunft | die Werte des Angelegten in der Ausrüstung; die Herkunft aus dem Alltag nirgends mehr |
| die drei Planken (Ausrüstung, Laden, Fähigkeiten) | über die Kreise der Startseite |
| **Spielstand als Text sichern** | **in den Einstellungen** (Zahnrad auf der Startseite) |

**Ohne Rückfrage entschieden:** Das Sichern ist umgezogen statt gelöscht — es
ist der einzige Weg, einen Stand zu retten (ADR-0054). Sieben Tests auf die
entfernten Teile sind gelöscht. App 1216, **nicht am Handy**.

---

## 23.12.2026: die Ausrüstung wie in Diablo

AktivesBrett, mit einem Bild aus Diablo: „ohne den charakter, dadurch müssen
wir die items nur 2x zeichen … eine leichte siluette und lege darüber die
ensprechenden felder“. Die Figur mit angelegter Ausrüstung steht nicht mehr in
der Ausrüstung; dahinter steht ein dunkler Ritter (`assets/UI/Silhouette.png`,
AktivesBretts KI-Vorlage auf ihrem Raster von 8 Pixeln, 56 × 127, hart
vergrößert), darüber die acht Plätze:

| Wo | Plätze |
|---|---|
| Mitte, von oben | Helm, Rüstung, Hose, Schuhe |
| links | Waffe, Ring |
| rechts | Talisman (am Hals), Ring 2 |

Die Plätze nehmen 82 % ihrer Spalte ein, damit der Ritter dazwischen zu sehen
ist. Der Saal dahinter richtet sich nach den Füßen der Silhouette. Andere
Stellen (Mentor beim Abfragen, Ladebildschirm, Figur im Dorf) zeigen weiter
`CharacterFigure`. **Woher die Vorlage stammt, ist offen.** In 375 × 812 im
Browser angesehen, **nicht am Handy**.

---

## 23.12.2026: der Drache kämpft mit

AktivesBrett, mit zwei GIFs von Gemini (Flügelschlag, Feuerangriff): Wer als
Haustier den Drachen hat, nimmt ihn mit in den Dungeon.

| Was | Wie |
|---|---|
| **Wann** | Haustier ist der Drache **und geschlüpft** (`grubenHaustierProvider`); nicht in der Tagesgrube |
| **Laufen** | bleibt hinter dem Helden, hinter der Richtung, in die er **läuft** (nicht, wohin er schlägt); hängt er fest oder sieht ihn nicht, springt er zu ihm |
| **Angriff** | nur Feuer, von selbst: ein Gegner in 2,5 Feldern, den Drache **und** Held sehen. Der Angriff dauert so lang wie das Bild, 3 s, das Feuer trifft nach 1,6 s; danach 3 s Ruhe. Kegel 70° nach links oder rechts, 2 × Angriff des Helden, 2 s Brand |
| **Leben** | halb so viel wie der Held, Balken über dem Kopf. Ihn treffen Nahkämpfer, die näher an ihm stehen als am Helden, und Geschosse der Gegner; die Abwehr des Helden mindert. Fällt er, liegt er dunkel da und steht nach 20 s mit halbem Leben auf |
| **Bilder** | `assets/Grube/Drache_Ruhe.png` (15 Bilder) und `Drache_Feuer.png` (30), je 142 × 80, gepixelt aus Geminis GIFs, aufeinander ausgerichtet; gezeichnet von `DracheBild` |

Die Zahlen stehen in `ActionBalance` unter „Der Drache als Haustier“, die
Logik in `packages/action_combat/lib/src/pet.dart`; er ist keine Figur und
zählt nicht für „erledigt“. Seine Kills laden die Ultimate nicht, wie beim
Drachenatem der Ausrüstung.

**Danach** (AktivesBrett: „schneller“ und „in einem viel größeren Radius“):
Die Animation läuft mit 15 statt 10 Bildern je Sekunde, der Angriff dauert
damit 2 s, das Feuer trifft nach gut 1 s, danach 2 s Ruhe. Er bemerkt Gegner
in **6 Feldern um den Helden** und fliegt hin (1,5 × so schnell wie der Held),
bis sie im Feuer stehen; ohne Ziel kehrt er zurück.

**Ohne Rückfrage entschieden:** alle Zahlen oben; seine Stärke wächst nicht
mit dem Level des Haustiers; Eule und Katze bleiben zu Hause. Im Feuerbild
zoomt Geminis Kamera noch heran. **`pit_sim` nicht gelaufen** (der Bot hat
kein Haustier), **nicht gespielt, nicht am Handy.** action_combat 425.

---

## 23.12.2026, zuletzt: Items haben ein Level

Frederik: Items sollen „besser mit dem Level werden. Eben wie bei Diablo und
Path of Exile“. [ADR-0109](../decisions/0109-itemlevel.md).

| Was | Wie |
|---|---|
| **Itemlevel** | die Etage, nie höher als das Charakterlevel; +3 % je Level auf Angriffsschaden, Fähigkeitsstärke, Leben, Abwehr |
| **Laden** | wächst mit, Preis unverändert |
| **Seltenheit** | steigt auch ab Etage 30, 40 und 60 |
| **In Form** | jeder vierte Fund eine Seltenheit höher |
| **Tagesdungeon** | ein Sieg bringt ein Stück |
| **Anzeige** | „Level 12 · Qualität 108 %“, auf der Kachel eine kleine Marke |

Je Lauf fällt so viel wie vorher, Etagen bleiben einmalig (Frederik). Die
Wand rückt um zwei bis vier Etagen (`pit_sim itemlevel`, neu); die Gegner
sind nicht nachgestellt. Alte Stücke haben Level 1.

**Ohne Rückfrage entschieden:** alle Zahlen; eine Seltenheit wiegt im
Vergleich wie zehn Level. **Offen:** zufällige Eigenschaften. **AktivesBrett
hat es nicht gesehen.** App 1249, gear 166.

---

## 23.12.2026, danach: das Blatt einer Fähigkeit

Frederik, mit Liste: „Zielen“, „Schleudert“, der Satz über flache Zahlen,
„Freigeschaltet: …“ und „Auf welchen Platz?“ sind raus; Schaden steht als
nackte Zahl ohne Faktor. Dazu neu gesetzt: Bild groß im Rahmen der
Seltenheit, der Schaden als große Zahl, Mana, Abklingzeit und Weite als
Kacheln, jede Wirkung mit ihrem Zeichen (`AbilityWerte`).

**Ohne Rückfrage entschieden:** Womit eine Fähigkeit skaliert, steht neben
der großen Zahl nur als Zeichen (Tipp nennt es). Bei einer gesperrten
bleibt die Bedingung stehen. App 1245.

---

## 23.12.2026, danach: angelegte Fähigkeiten ansehen

Frederik: „Fähigkeiten, die man anklickt, soll man auch inspizieren
können, auch bei ausgerüsteten“. Ein belegter Platz öffnet jetzt das
Blatt mit allen Werten; „Tauschen“ ist dort ein Knopf, danach wackelt,
was passt. Vorher stellte der Tipp sofort auf Wählen um (Issue #138), und
jeder weitere legte nur noch an. Leere Plätze bleiben, wie sie waren.
App 1243.

---

## 23.12.2026, zum Schluss: die Statistik ohne Ladebildschirm

Frederik fragte, warum die Statistik einen hat. Er kam im Browser, wenn
ihr Code beim ersten Öffnen länger als 0,18 s brauchte. Jetzt holt die
Startseite ihn im Hintergrund, sobald der Kreis offen ist
(`LaedtVoraus`); wer schneller tippt, wartet auf der Startseite. Der
Dungeon behält seinen Ladebildschirm.

**Danach zwei Aufräumer** (Frederik): In den Einstellungen steht über dem
Schieber nicht mehr „Ton“. Im Laden ist das Zeichen „schon in der
Sammlung“ weg — es lag golden auf dem Holzrahmen und war nicht zu sehen.
App 1242.

---

## 23.12.2026, abends: das Zahnrad im Kampf

Frederik: „ein kleines zahnrad beim kämpfen oben rechts wo man nochmal in
die einstellungen kommt“. In der Leiste von Dungeon und Tagesdungeon; der
Lauf steht still, solange die Einstellungen offen sind, Ton und Seite der
Fähigkeiten gelten danach sofort. **Ohne Rückfrage entschieden:** Den
Entwicklermodus gibt es dort nicht, sonst buchte der Lauf nach einem
Wechsel in den falschen Spielstand. App 1241.

---

## 23.12.2026, zuletzt: die Horden wachsen mit der Etage

Frederik: „kriegen wir es hin, dass die Gegnerhorden in den Dungeons
gerade bei steigendem Level mehr werden?“
[ADR-0107](../decisions/0107-horden.md).

| Etage | Gegner vor dem Boss, vorher / jetzt |
|---|---|
| 1 | 20 / 20 |
| 10 | 28 / 39 |
| 20 | 28 / rund 51 |
| 30 | 37 / rund 80 |
| 40 | 42 / 105 |

Die Neuen sind Nahkämpfer und stehen in Trupps; der Einzelne ist dafür
weicher und schlägt schwächer, Beute, Kugeln und Ultimate-Ladung je
Gegner sinken im selben Maß. Siegquoten des Bots, Laufzeit und Funde
bleiben damit fast gleich (`pit_sim horde`, neu). Voll ist ein Raum ab
etwa Etage 38 (das 2,5-Fache).

**Ohne Rückfrage entschieden:** alle Zahlen; der **Tagesdungeon bleibt
ohne Horden**, weil seine sieben Sätze auf die alte Karte eingemessen
sind.

**Danach** (Frederik: „in ‚natürlicher‘ Anordnung … wie bei Path of Exile
oder Diablo“): **Gegner stehen in losen Trupps**, je Lauf neu gewürfelt,
neben der Mitte ihres Feldes und mit verschiedener Blickrichtung
([ADR-0108](../decisions/0108-gegner-in-trupps.md)); auch im Tagesdungeon.
Der ist nachgestellt (Bot, 40 Läufe, ohne Form 35 bis 70 %, in Form 98 %
und mehr): Montag und Dienstag Etage 11 statt 12, Samstag 11 statt 13,
Sonntag 12 statt 13.

**Gefunden dabei:** Der Bot schoss mit Bogen endlos in Mauerecken, bis die
Uhr ablief. Behoben; **die niedrigen Quoten mit Kurzbogen vom 13.12.
galten dem Bot, nicht dem Spiel**: Tag 14 gewinnt auf Etage 2 bis 6 jeden
Lauf, Tag 30 bis Etage 8. Ein Held von Tag 0 ist nicht neu gemessen.

**Offen:** Wie es sich anfühlt, hat niemand gespielt, und ob das Handy
mit über hundert Figuren flüssig bleibt, ist nicht gemessen (am Rechner
höchstens 2 ms je Schritt der Logik, ohne Bild). action_combat 439, App
1240.

---

## 23.12.2026, danach: Sieg und Niederlage im Dungeon

Frederik: „den Sieg / Niederlage beim Dungeon geiler machen“. In vier
Fragen geklärt: erst ein Moment, dann das Blatt; Sieg mit „Gold und
Wucht“, Niederlage „düster, dann Ansporn“; dazu „Nächste Etage“ und der
Level-Balken (keine Sterne, keine Lauf-Statistik).

| Was | Wie |
|---|---|
| **Letzter Schlag** | fällt der Boss, läuft alles 0,75 s in Zeitlupe, das Bild bebt |
| **Sieg** | „Sieg“ knallt in Gold herein, die eigene Figur samt Ausrüstung steht in drehenden Strahlen, Funken sinken — beides bleibt hinter dem Blatt |
| **Niederlage** | die Farbe weicht aus dem Dungeon, das Wort blendet in Blutrot ein; im Blatt läuft ein Balken herunter bis zu dem, was der Boss noch hatte („Noch 18 %“), ohne Boss stehen die besiegten Gegner da |
| **Blatt** | XP und Gold zählen hoch, das Level steigt mit; so hoch wie sein Inhalt, die Knöpfe bleiben beim Rollen stehen; drei Funde nebeneinander, nur im Rahmen ihrer Seltenheit, ohne Holz |
| **Weiter** | links ein Haus **zur Startseite**, daneben ein großer Knopf: „Etage 13“, „Nochmal“ oder „Weiter“; der dunkle Zwischenbildschirm danach ist weg |
| **Klang** | `Einschlag.wav` und `Niederlage.wav`, gerechnet |

**Ohne Rückfrage entschieden:** Der Tagesdungeon bekommt denselben
Moment und dieselbe Hülle. „Nächste Etage“ fehlt im Tutorial. Das Buch
nach einer Niederlage steht nur da, wenn kein Tipp in die Theorie führt.
Ein Tipp überspringt den Moment nach gut 0,7 s.

**Danach** (Frederik, lokal angesehen): Aufbau „sehr gut“, aber das
gemalte Banner hinter „Sieg“ ist wieder weg („sieht billig aus“), ebenso
das Holz um die Funde und die Wahl „Nächste Etage“ / „Zurück“. Zum
Eingang des Dungeons führt „Zurück“ des Handys.

**Gefunden dabei:** Alle Holzknöpfe der App standen seit dem 21.11. in
der Systemschrift statt in Alegreya Sans — `Holz.buttonStyle` nannte
keine. Jetzt schon.

App 1245 (vorher 1228). In 390 × 844 und 360 × 640 gerendert. **Nicht gehört; Die nächste
Etage aus einem echten Sieg heraus ist nicht durchgespielt.**
AktivesBrett hat es nicht gesehen.

---

## 23.12.2026: keine Schlüssel mehr

Frederik: „entferne überall die Schlüsselmechanik da wir die nicht mehr
nutzen“. [ADR-0106](../decisions/0106-keine-schluessel.md).

| Was | Wie |
|---|---|
| **Weg** | `GearKeys`, `earnedKeysProvider`, `availableKeysProvider`, `takeKeyLoot`, die Frage nach dem Sieg, das Zeichen im Eingang, „+1 Schlüssel“ bei Häkchen, Seite und Rückfrage, der Schlüssel in der aufgehenden Truhe, das Bild `Items/Schluessel.png` |
| **Dailies** | bringen jetzt **5 Gold** je abgeholter (in einer Rückfrage gewählt: Gold); rückwirkend für alles schon Abgeholte |
| **Alte Stände** | `keys` im Ausrüstungsstand wird beim Laden übersprungen |

**Ohne Rückfrage entschieden:** 5 Gold, so viel wie ein Häkchen. Der
Ladetipp zu Schlüsseln heißt jetzt „Jede Daily am Lagerfeuer bringt Gold,
wenn du sie abholst.“ (App und `web/index.html`).

App 1228, gear 152, habits 382, action_combat 420. `runway_sim` neu
gelaufen: Tag 60 rund 4.960 Gold, 30 Beutestücke. **`pit_sim beute`
nicht gelaufen, nicht am Handy.** AktivesBrett hat es nicht gesehen.

---

## 14.12.2026: die Waffe aus dem Laden liegt in der Hand

AktivesBrett: Ausrüstung soll im Dungeon zu sehen sein. Erster Schritt,
die Waffe: Der Ritter steht jetzt **ohne Waffe** da
(`Ritter_Idle_Ohne.png`, 28 Bilder, 15 aus Geminis GIF hin und zurück —
der Umhang weht am Ende anders als am Anfang), und die Grube legt ihm das
**Ladenbild der getragenen Waffe** in die Faust (`WaffeInDerHand`,
`lib/action/waffe_in_der_hand.dart`). Die Faust ist je Bild gemessen
(`Figure.hand`), das Bild um genau 90° gedreht (Spitze nach vorn unten,
schief gedreht wurde die Klinge zur Linie) und auf 60 % verkleinert;
Griff und Knauf liegen hinter der Figur, Parierstange und Klinge davor.
Gilt für alle Waffen ausser den Bögen, auch für Stäbe und Speer — **die
sind nicht angesehen**. **Nur im Stehen**: Laufen und Hieb tragen weiter
das gemalte Schwert, bis es sie ohne Waffe gibt. **Danach auch das Laufen**
(`Ritter_Lauf_Ohne.png`, 13 Bilder): Die Waffe liegt in der rechten Hand, die
von hinten nach vorn vor den Bauch schwingt, und dreht sich mit — quer zum Arm,
flach getragen (18° nach vorn unten bis 9° nach oben, `Faust`; tiefer sah es
unnatürlich aus).
Der Hieb trägt weiter das gemalte Schwert; der alte Lauf ist gelöscht. Das alte Stehen
(`Ritter_Idle.png`) ist gelöscht. **Danach ist der Ritter 25 % grösser**
(0,75 statt 0,6), mit und ohne Bogen, damit man die Waffe erkennt, und die
Waffe in der Hand auf 72 % statt 60 % des Ladenbilds. Die Blutsichel
zeigte mit dem Kopf nach oben und wird an ihrer Längsachse gespiegelt
(`WaffeInDerHand.gespiegelt`).

**Zuletzt ein neues Laufen** (`Ritter_Lauf_Ohne.png`, jetzt 14 Bilder, 14 je
Sekunde): Gemini hat den alten Lauf mit Schwert und Schild noch einmal ohne
beides gemalt, Bild für Bild derselbe Schritt. Das Schwert ist je Bild mit
AktivesBrett gestellt: hinten schräg nach unten, ab Bild 3 hoch bis 28° über
die Waagerechte und zurück. Wo die Hand vor dem Bauch ist, liegt der Griff
vor der Figur und nur unter den Fingern dahinter (`Faust.finger`). Das erste
Laufen ohne Waffe ist ersetzt.

**Und der Hieb** (`Ritter_Hieb_Ohne.png`, 8 Bilder aus einem neuen GIF von
Gemini: der alte Hieb ohne Schwert und Schild, der blaue Wirbel bleibt).
Das Schwert liegt je Bild in der Faust, die Winkel am alten Hieb abgemessen;
beim Ausholen liegt die ganze Waffe hinter dem Kopf (`Faust.hinten`). Der
alte Hieb mit gemaltem Schwert ist gelöscht. **Noch nicht Bild für Bild
abgestimmt.**

**15.12.: die Icons der Waffenfähigkeiten** (AktivesBrett, KI-Vorlagen): der
**Bogenschuss** des Kurzbogens trägt einen gespannten Bogen mit Pfeil, auf
64 × 64 verkleinert, ohne Umriss dazu. Der **Hieb** der Übungsklinge trägt ein
Schwert mit weißem Schwung (Vorlage schon auf 64), der **Wuchtstoss** des
Streitkolbens einen Kolben, der einschlägt, der **Doppelstich** der
Geschliffenen Klinge eine Klinge mit zwei Lichtstichen, der
**Speerstich** des Langspeers einen Speer im weißen Stoß (Schaft von Hand
gerade gezogen; `tool/item_icons.py` zeichnet ihn nicht mehr), der
**Spalter** des Zweihänders ein großes Schwert mit Einschlag, der
**Sichelhieb** der Blutsichel die Sichel mit rotem Schwung (Vorlage schon auf
64; `tool/item_icons.py` zeichnet ihn nicht mehr), der
**Sonnenhieb** der Sonnenklinge ein Sonnenschwert im Feuer, der
**Sammelschlag** des Kriegsstabs einen Feuereinschlag, der **Funkenwurf** des
Eichenstabs den Stab mit Funken, der **Sternsplitter** des Wanderstabs
Kristallsplitter aus einem Stern, der **Runenblitz** des Runenstabs einen
Blitz aus einer Runenscheibe, der **Kometenschauer** des Sternenstabs fünf
Kometen. **Damit tragen alle vierzehn Waffenfähigkeiten ein neues Bild.**

**Danach neue Ladenbilder für Schuhe** (AktivesBrett, KI-Vorlagen, ohne
Umriss dazu; auf der Figur stehen sie nicht): die **Stahlbeinlinge** als hohe
Stahlstiefel mit Kniekappen und Lederriemen, die **Schweren Schienen** als
dunkle Plattenstiefel mit Goldkanten.

**16.12.: die Sonnenklinge** (AktivesBrett, KI-Vorlage, ohne Umriss dazu): ein
silbernes Schwert mit goldenen Sonnen auf der Klinge, Sonnengriff mit rotem
Stein und Radknauf. Auf 64 × 64 nimmt je Bildpunkt die **häufigste** Farbe der
Vorlage statt des Mittels, sonst verwischte das Gold. Die Fassung auf der Figur
ist daraus neu (`tool/figur_posen.py`). **Und die Hasenläufer**: braune
Schnürstiefel mit umgeschlagenem Schaft, ebenso mit der häufigsten Farbe; der
Hase auf dem Umschlag ist von Hand nachgezeichnet, sonst blieb ein Fleck. **Und die
Windläufer**: hellblaue Stiefel mit Goldranken und vier weißen Flügeln; der
Wind daneben ist weggelassen, er zerfiel zu Krümeln. **Und die Stiefel des
Titanen**: dunkle Stahlstiefel mit goldenen Platten, Lavarissen und Krallen, auf
64 × 64 wie die übrigen Schuhe (AktivesBrett; die Gesichter auf den Platten
sind dabei kaum noch zu erkennen); die Funken daneben sind weg. **Damit tragen alle Schuhe ein neues
Bild.**
`tool/item_icons.py` zeichnet die Hasenläufer nicht mehr.

**Und der Schuppenpanzer**: ein graues Schuppenhemd mit Lederkanten,
Schulterriemen und Gürtel, von 75 auf 64 Bildpunkte verkleinert (mit dem
Mittel, so bleibt das Schuppenmuster ruhiger). Auf der Figur bleibt die
Fassung aus `tool/figur_ausruestung.py`.

**Und der Runenharnisch**: eine blaue Plattenrüstung mit Goldranken, türkisem
Stein und leuchtenden Runen, ohne die Funken daneben. Beim Verkleinern gewinnt
je Bildpunkt Blau, Gold, Silber oder Schwarz ganz, statt sich zu mischen;
Runen am Bauch und Stein sind von Hand nachgezeichnet. Auf der Figur bleibt
die bisherige Fassung. **Damit trägt jedes Stück der Ausrüstung ein neues
Bild.**

**Dazu zündet der Sammelschlag jetzt an und heißt Glutschlag** (AktivesBrett;
Id `staff_gather` und Bildname bleiben): Jeder Treffer des
Kriegsstabs brennt nach (0,25 × Angriff je Sekunde, wie die Sonnenklinge),
die 3 Mana je Treffer sind weg; Mana gibt nur noch der Wanderstab. Der
Donnerstag der Tagesgrube trägt den Stab und ist leichter geworden: ohne Form
gewinnt der Bot dort auf Stufe 12 zu 83 % statt 67 %, auf 13 wären es 38 %
(24 Läufe je Feld). **Nicht nachgestellt.**

**Und das Blatt einer Waffe zeigt das Bild ihrer Fähigkeit** (AktivesBrett):
„Kampf“ heißt dort „Fähigkeit“, darunter steht das Bild, rechts daneben
jeder Satz in seiner Zeile, nie unter dem Bild. „Kampf“ bleibt
nur, wo ein Stück keine Fähigkeit hat, sondern bloß mehr Leben bringt.

**16.12.: ein kritischer Treffer zeigt „CRIT!“** (AktivesBrett, mit eigenem
Bild): ein Comic-Stern über der goldenen Zahl (`assets/Grube/Crit.png`,
freigestellt, nicht gepixelt; `GrubeBilder.drawCrit`), so groß wie der
Treffer, mit ihr verblasst. Ändert keine Zahl des Kampfes.
**Woher die Vorlage stammt, ist offen.**

**Dazu im Blatt eines Stücks** (AktivesBrett, mit Skizze): „Grundangriff“
ist weg, der Name der Fähigkeit steht neben „Fähigkeit“ (`itemKampf`),
auch bei einer Kraft, und lässt sich auf- und zuklappen wie das Set
(`BlattKlappe`) — **offen, sobald das Blatt aufgeht**. Vom **Set** steht nur noch der Name da, ohne
Anführungszeichen, unterstrichen mit Pfeil; ein Tipp klappt auf, was es
bringt (`SetKlappe`). Die Tafel im Laden ist unverändert.

---

## 13.12.2026: ein Ritter als Held im Dungeon

AktivesBrett, mit einem Sprite-Sheet aus der KI (sechs Bilder eines
Ritters mit Schild, Schwert, rotem Umhang): „als charakter im dungeon …
mit dieser animation als idle“. Gepixelt auf dem Raster der Vorlage (4
Pixel, jedes Bild mit eigenem Versatz), am Schatten ausgerichtet, ohne
Umriss dazu; abgelegt als Streifen `assets/Grube/Ritter_Idle.png` (6 ×
100 × 100, Figur 73 × 98). **Er ersetzt den Soldaten** (`GrubeFiguren.held`),
auch im Dorf, mit 7 Bildern je Sekunde, verkleinert auf die Hälfte und
weich.

**Danach das Laufen** (`Ritter_Lauf.png`, 14 Bilder, 11 je Sekunde). Fünf
Sheets aus Gemini taugten nicht: Die Arme hingen starr, und jedes Mal stand
dasselbe Bein vorn. Gemini lieferte dann ein GIF (30 Bilder, weich wie ein
Video, ohne Pixelraster); Bild 0 bis 13 sind ein ganzer Schritt, verkleinert
mit Lanczos auf 98 hoch, alle 14 mit einer Palette aus 32 Farben. **Es ist
weicher als das Stehen** — schärfer ging nicht, nachschärfen machte es
fleckig. Beide Streifen liegen in Rahmen von 112 × 112, am Rumpf
ausgerichtet, Füsse bei (50, 107). Schlagen, Zucken und Fallen spielen das
Stehen, er kippt beim Tod nicht um. Die Streifen des Soldaten
liegen weiter in `assets/Grube/`. Die Ausrüstung zeigt sich auf ihm nicht.
Das Stehen im Browser auf Etage 20 angesehen, das Laufen nicht im Dungeon.

**Danach** (AktivesBrett): **größer** (0,6 statt 0,5) und **schneller im
Laufen** (14 statt 11 Bilder je Sekunde), dazu ein **Hieb**
(`Ritter_Hieb.png`, 8 Bilder, 18 je Sekunde) aus einem zweiten GIF von
Gemini (30 Bilder, genommen 4 bis 17: Ausholen, Schlag mit blauem Wirbel,
Ausfallschritt) — beim Grundangriff und beim Wirken einer Fähigkeit. Weil
der Ausfallschritt breiter ist, liegen alle drei Streifen jetzt in Rahmen
von 128 × 128, Füsse bei (50, 115).

**Und der Treffer kommt später** (AktivesBrett: „sonst kommt der schaden
quasi bevor man geschlagen hat“): Ein Schlag der Waffe aus der Nähe trifft
0,2 s nach dem Ausholen (`ActionBalance.heroSwingDelay`), wenn im Bild das
Schwert durchzieht; fiel das Ziel inzwischen, trifft er den Nächsten in
Reichweite. Bögen bleiben, wie sie waren. Der Schaden je Sekunde ändert
sich nicht, aber das Spiel würfelt danach in anderer Reihenfolge; vier
Tests waren darauf gebaut und sind angepasst. **`pit_sim` nicht neu
gelaufen.** action_combat 419.

**Und mit Bogen schiesst er** (`Ritter_Bogen.png`, 8 Bilder aus einem
dritten GIF von Gemini: Pfeil greifen, spannen, loslassen, der Umhang weht
nach; der fliegende Pfeil ist herausgeschnitten). Wer Kurz- oder Langbogen
trägt, bekommt diese Figur (`GrubeFiguren.heldMit`); Stehen und Laufen sind
noch die mit Schwert. Auch der Pfeil fliegt erst nach `heroSwingDelay` los,
nicht beim Spannen — zwei Tests darauf angepasst. Dazu steht er mit dem Bogen
(`Ritter_Bogen_Idle.png`, 12 Bilder, jedes zweite aus Bild 0 bis 22 eines
vierten GIFs, 6 je Sekunde) und läuft mit ihm (`Ritter_Bogen_Lauf.png`,
13 Bilder, ein Schritt aus einem fünften GIF, 13 je Sekunde). Seine Pfeile
sind ein Bild (`Pfeil.png`, KI-Vorlage auf ihrem Raster gepixelt, 80 × 14),
in Flugrichtung gedreht und auf Höhe des Bogens statt der gelben Kugel; die
Stäbe schiessen weiter Funken.

**Mit Bogen wird nur im Stehen geschossen** (AktivesBrett: „ich finde das
glaube besser“; `PitWeapon.nurImStehen`, Kurz- und Langbogen): Wer läuft,
spannt nicht, ein angefangener Schuss fällt beim ersten Schritt weg und
kostet nichts. Der Bot bleibt dafür stehen, wenn sein Pfeil träfe
(`ActionWorld.hasShotTarget`). **Gemessen** (`pit_sim`, mit Kurzbogen):
Tag 14 Stufe 1 von 100 % auf 25 %, Stufe 4 von 100 % auf 42 %; Tag 30
Stufe 7 von 92 % auf 50 %; ab Tag 60 mit anderer Waffe unverändert. Der Bot
lässt die Gegner herankommen, statt zurückzuweichen — die Zahlen sind
**sehr** vorsichtig. **Jeder Neue trägt im ersten Lauf den Kurzbogen**: ob
Stufe 1 für Menschen so gut geht, ist nicht gespielt; nicht ausgeglichen. **Woher die Vorlage stammt, ist offen.**

---

## 10.12.2026: die Glasperle als Anhänger

AktivesBretts KI-Vorlage: eine rote Glaskugel mit Messingkappen an einer
Lederschnur, auf 64 × 64 verkleinert, ohne Umriss
(`assets/Talismane/Glasperle.png`). Talismane stehen nicht auf der Figur.
**Woher die Vorlage stammt, ist offen.**

**Danach** der **Flusskiesel**: ein grauer Stein im Netz aus
Lederschnur, darauf eine goldene Spirale (mit 48 Farben verpixelt, sonst
fiel die Spirale weg; bei 64 bleibt sie ein Glimmen). **Und das Bernsteinamulett**: ein
Bernstein-Tropfen in goldener Fassung mit Ranken — es ist zugleich das
Zeichen eines leeren Talisman-Platzes. **Zuletzt das Silberamulett**:
ein blauer Stein in einer gezackten Silberfassung an einer Silberkette.
**Und das Runenamulett**: türkise und goldene Runen auf dunklem Stein in
einer Bronzefassung — **nicht verkleinert**, sondern in der Auflösung der
Vorlage, die Schnur oben abgeschnitten; verkleinert liefen die Runen zu
Flecken. Es ist damit größer als die übrigen vier. **Ebenso der
Echostein**: ein blauer Stein mit Ringen und türkisem Schimmer in einer
Bronzefassung. **Und die Phönixfeder**: eine Feder von Rot nach Gold
unter einer goldenen Fassung mit rotem Stein. **Und der Drachenzahn**:
ein heller Zahn unter einem Goldring mit rotem Stein. **Zuletzt das Herz
des Titanen**: ein glühendes Herz in einer Fassung mit goldenen Dornen an
einer Goldkette — die Vorlage hatte grobe Pixel und ein eingemaltes Karo,
von AktivesBrett danach nachgebessert; kleiner als die übrigen. **Und
das Amulett der Irrlichter**: drei Geisterflammen in Türkis, Grün und
Violett in einer Silberfassung (Vorlage auf einem Raster von 12,8
Bildpunkten, eingemaltes Karo entfernt).

**Dazu der Schlichte Ring**: ein grauer Metallreif, schräg von oben, auf
64 × 64, ohne Umriss (`assets/Ringe/SchlichterRing.png`). Er ist zugleich
das Zeichen eines leeren Ringplatzes. **Ebenso der Kupferring**, mit grünen
Patina-Flecken. **Und der Siegelring**: ein goldener Reif mit
blauer Siegelplatte, darauf ein goldenes Wappen um einen roten Stein. **Und
der Seelenring**: ein dunkler Reif mit türkisem Kristall und kleinen
türkisen Steinen an den Seiten. **Und der Aderring**: ein dunkelroter Reif mit
rotem Kristall und roten Adern. **Und der Sternenring**: ein dunkelblauer
Reif, vorn ein goldener Stern um einen blauen Kristall. **Und der Ring der
Glut**: ein dunkler Reif mit Glutmustern um einen glühenden Kristall. **Und
der Frostreif**: ein Eisreif mit Schneeflocke um einen Eiskristall;
`tool/pixel/frostreif.px.js` schreibt ihn nicht mehr. **Und der Ring des Erzdämons**:
ein dunkler Dornenreif um einen glühenden Stein, mit roten Augen an den
Seiten.

**Dazu die Festen Stiefel**: braune Lederstiefel mit umgeschlagenem Schaft
und einer Schnalle, ohne Umriss (`assets/Schuhe/FesteStiefel.png`). Sie
sind zugleich das Zeichen eines leeren Schuhplatzes; auf der Figur stehen
sie weiter nicht.

**Die Wächterhose, neu im Set „Ruhiger Stand“** (AktivesBrett, mit
KI-Vorlage): eine geflickte Lederhose mit Gürtel, **gewöhnlich**, 80 Gold,
+8 Leben und +1 Abwehr (`gear-waechterhose`). Sie ist die erste Hose, die es
von Anfang an gibt, und das Zeichen eines leeren Hosenplatzes. **Das Set hat
damit fünf Teile**, die volle Stufe braucht alle fünf; wer es mit vier voll
hatte, verliert sie bis zur Hose. Der Laden und die Beute können jetzt auch
auf dem Hosenplatz Gewöhnliches würfeln. Auf der Figur ist sie nicht zu
sehen. **Ohne Rückfrage entschieden:** Seltenheit, Preis und Werte;
`runway_sim` und `pit_sim` sind nicht neu gelaufen.

**Und der Kettenpanzer**: ein Kettenhemd mit Lederkanten, Schultergurten
und Gürtel, das Muster auf dem Raster der Vorlage abgenommen. Auf der
Figur bleibt die gezeichnete Fassung aus `tool/figur_ausruestung.py`. **Und
der Turnierhelm**: ein Visierhelm mit goldenem Kreuz, Luftlöchern und
Federbusch; auf der Figur bleibt der gezeichnete. **Und der Kurzbogen**: ein
Holzbogen mit Griffwicklung und Metallkappen, die Sehne durchgehend; auf
der Figur aus dem Ladenbild neu (`tool/figur_posen.py`). Damit trägt das
ganze Set neue Bilder.

**Und die Lederkappe**: eine genähte Lederkappe mit Ohrenklappen und
Riemen. Auf der Figur bleibt die gezeichnete Fassung. **Und der Visierhelm**:
ein geschlossener Stahlhelm mit Sehschlitz, Luftlöchern, Niete und
Lederriemen. **Und die Falkenhaube**: eine Lederhaube mit goldenem Abzeichen
und Federflügeln; `tool/item_icons.py` schreibt sie nicht mehr.

**Das Drachenset** (AktivesBrett: „die drachen sachen noch zu einem set“,
in einer Rückfrage gewählt): das zweite verdiente Set, **drei Teile** —
Drachenschuppenpanzer, Drachenhelm, Drachenschuppenstiefel. Der Drachenzahn
bleibt frei, Ring und Talisman gehören weiter zu keinem Set.

| Stufe | Kraft |
|---|---|
| zwei Teile | **Drachenglut**: wen der Held trifft, brennt 2 s lang (0,15 × Angriff je Sekunde) |
| drei Teile | **Drachenatem**: dazu alle 6 s Feuer in einen Kegel von 70° auf den nächsten Gegner, 2 × Angriff und 3 s Brand |

Es wirkt wie das Vampirset **auf den Helden**; die Regel „jede Art genau
einmal“ gilt deshalb nur noch für die drei Arten von Fähigkeiten.
**Gemessen** (`pit_sim ausruestung` auf Stufe 7 und 9 statt 11 und 13, 12
Läufe je Feld, Tag 30, Bogen): auf Stufe 9 ohne Kraft 17 %, Glut 25 %,
Atem 83 %; das volle Vampirset 100 %. **Die Tabelle steht auf 11 und 13**,
dort gewinnt der Bot inzwischen mit keiner Kraft mehr — nicht umgestellt.
Im Bild: drei Flammenzungen und ein Glutring. **Nicht gespielt, nicht
angesehen.** App 1227, action_combat 419, gear 157. **Dazu ein neues Bild für den
Drachenhelm**: rote Schuppen, goldenes Stirnband mit glühendem Stein,
Hörner; auf der Figur bleibt der gezeichnete. **Und der
Drachenschuppenpanzer**: roter Schuppenpanzer mit Hörnern an den
Schultern, Goldranken und glühendem Stein; auf der Figur bleibt die
Fassung aus `tool/figur_ausruestung.py`.

**Die Drachenschuppenhose, das vierte Teil des Drachensets** (AktivesBrett,
mit KI-Vorlage): episch, 880 Gold, +30 Leben und +3 Abwehr
(`gear-drachenschuppenhose`). Der Drachenatem braucht damit alle vier
Teile. **Ohne Rückfrage entschieden:** Preis und Werte — über der
Vampirhose, weil innerhalb einer Seltenheit teurer auch besser sein muss.
Auf der Figur ist sie nicht zu sehen. **Und die Drachenschuppenstiefel**: rote
Schuppenstiefel mit goldenen Stulpen, glühenden Steinen und Spornen.
Damit trägt das ganze Drachenset neue Bilder. **Und die Übungsklinge**: ein
schlichtes Stahlschwert mit Parierstange, Lederwicklung und rundem Knauf;
die Fassung auf der Figur ist daraus neu (`tool/figur_posen.py`). **Und die Eisenhaube**: ein Spangenhelm mit
Nietenband, Nasenschutz, Wangenklappe und Lederfutter — zugleich das Zeichen
eines leeren Helmplatzes; auf der Figur bleibt die gezeichnete Fassung. **Und der Plattenharnisch**: Stahlplatten mit
großen Schulterstücken, blauem Stein, Lederriemen und Gürtel; auf der Figur
bleibt die Fassung aus `tool/figur_ausruestung.py`. **Und der Schienbeinschutz**: Stiefel mit
Stahlschienen bis zum Knie, Lederschnürung und Fußplatten; auf der Figur
stehen sie nicht.

**Die Plattenhose, neu im Set „Eiserner Wille“** (AktivesBrett, mit
KI-Vorlage): Stahlplatten über Leder, Gürtel mit Schnalle,
**gewöhnlich**, 150 Gold, +12 Leben und +2 Abwehr (`gear-plattenhose`).
**Das Set hat damit fünf Teile**; wer es mit vier voll hatte, verliert die
volle Stufe bis zur Hose. Gewöhnlich, obwohl sie nach mehr aussieht: Die
drei offenen Sets dürfen sich im Preis um höchstens 15 % unterscheiden
(`set_catalog_test.dart`), mehr als etwa 180 Gold ging nicht. Auf der
Figur ist sie nicht zu sehen. **Ohne Rückfrage entschieden:** Seltenheit,
Preis und Werte; `runway_sim` und `pit_sim` sind nicht neu gelaufen. **Und die
Schuppenhaube**: eine Haube aus Schuppengeflecht mit goldenem Stirnband
und blauem Stein; auf der Figur bleibt die gezeichnete Fassung. **Und das
Gesteppte Wams**: dunkelblauer Steppstoff mit Schulterplatten, Schnürung
und Gürtel; auf der Figur bleibt die Fassung aus `tool/figur_ausruestung.py`.

**Die Gesteppte Hose, neu im Set „Sturmruf“** (AktivesBrett, mit
KI-Vorlage): Steppstoff mit Lederflicken und Gürtel, passend zum
Gesteppten Wams, **gewöhnlich**, 120 Gold, +10 Leben und +1 Abwehr
(`gear-gesteppte-hose`). Damit hat jedes offene Set eine Hose und fünf
Teile; wer den Sturmruf mit vier voll hatte, verliert die volle Stufe bis
zur Hose. **Ohne Rückfrage entschieden:** Preis und Werte zwischen
Wächterhose und Plattenhose; `runway_sim` und `pit_sim` sind nicht neu
gelaufen. **Und die Genagelten Stiefel**: Stiefel aus
Steppstoff mit Lederriemen, Schnallen und genieteten Kappen; auf der Figur
stehen sie nicht.

**Und der Sternenstab**: ein dunkler Stab mit goldener Wicklung, oben eine
goldene Sonne um einen glühenden roten Kern, Funken daneben, unten ein
Sternknauf (von AktivesBrett nachgebessert); die Fassung auf der Figur ist
daraus neu (`tool/figur_posen.py`). **Und der Titanenpanzer**: dunkle
Stahlplatten mit Bronzekanten, ein Gesicht auf der Brust, große
Schulterstücke und ein Ledergürtel; auf der Figur bleibt die Fassung aus
`tool/figur_ausruestung.py`.

**Und der Taktring** — das erste Bild aus der **eigenen KI**: ComfyUI mit
SDXL und `pixel-art-xl`, die neun fertigen Ringe gleichzeitig als
Stilvorlage über IP-Adapter, die Form des Seelenrings als Vorlage (img2img,
sonst lag der Ring falsch herum); ein Silberreif mit Bronze-Einlagen und
blauem Stein, auf 64 × 64 mit 20 Farben, ohne Umriss. Das Werkzeug dafür
liegt bei AktivesBrett (`ComfyUI/werkzeug/erzeugen_stil.py`), nicht im
Repo. Damit trägt jeder Ring ein neues Bild. **Und der Flickenmantel**: ein
Mantel aus grünen und braunen Flicken mit sichtbaren Nähten,
Lederschultern, Gürtel und grünem Stein am Kragen; auf der Figur bleibt die
Fassung aus `tool/figur_ausruestung.py`. **Und der Runenstab**: ein dunkler
Schaft mit blauen und orangen Runen, violetter Wicklung und goldenem Knauf,
oben eine goldene Krone um Eiskristall und Feuer (die Funken der Vorlage
weggelassen, sonst passte er nicht 1:1); die Fassung auf der Figur ist
daraus neu (`tool/figur_posen.py`). **Und die Runenkrone**: eine goldene
Krone mit Zacken und violetten Steinen über einem dunklen Stirnband mit
violetten Runen; auf der Figur bleibt die gezeichnete Fassung. **Und die
Krone des Hochwächters**: ein Diadem mit silbernen Flügeln und blauen
Tropfen um einen großen blauen Stein in goldener Fassung; auf der Figur
bleibt die gezeichnete Fassung. Damit trägt jeder Helm ein neues Bild.

---

## 10.12.2026: im Dev-Menü alle Items

AktivesBrett: „einen knopf welcher mir alle items frei schaltet, also
wirklich alle“. Den Knopf gab es schon („Alles schenken“ unter
Ausrüstung) — er heißt jetzt **„Alle Items freischalten (65)“**.

**Gefunden dabei:** Ein Geschenk bekam immer die Uid `dev-<id>`. Wurde es
verkauft, blieb die Uid belegt, und das Stück kam nie wieder. Jetzt nimmt
`GearController.grant` die nächste freie (`dev-<id>-2` …).
`test/dev_alle_items_test.dart`.

**Danach** (AktivesBrett: „das hat nich funktioniert“): Die Stücke kamen
an, aber ein frischer Stand steckt im Tutorial, und dort steht der Kreis
zur Ausrüstung erst im Rundgang. **Neu: „Tutorial überspringen“** — ein
Zuschlag im Dev-Stand (`DebugGrants.tutorialUebersprungen`), dann gilt
`ErsterStart.allesOffen`. „Alle Items freischalten“ springt gleich mit.
App 1227.

---

## 01.12.2026: der Seltenheitsrahmen ist ein Bild, die Ausrüstung aufgeräumt

AktivesBrett wollte die Umrandung der Stücke selbst malen. Die Vorlagen
liegen in [`docs/vorlagen/rahmen/`](../vorlagen/rahmen/): der Holzrahmen
(`item_rahmen.png`) und der Seltenheitsrahmen (`seltenheit_rahmen.png`),
beide 64 × 76, deckungsgleich.

| Was | Wie |
|---|---|
| **Seltenheitsrahmen** | AktivesBretts Fassung mit Holzecken und goldenen Nieten; `tool/seltenheit_rahmen.py` teilt sie in Graues (`assets/UI/Seltenheit_Rahmen_Grau.png`, in der Farbe der Seltenheit eingefärbt) und Festes (`…_Fest.png`, bleibt) |
| **Wo** | überall, wo ein Stein sitzt (`FaehigkeitFeld`): Rucksack, Plätze, Siegerblatt, Fähigkeiten; leere Plätze und die Ultimate bleiben gemalt |
| **Größe** | in neun Stücken über das Feld gelegt, Ecken und Stein bleiben; ein Bildpunkt sind 1,25 Punkte („nh ticken größer“), der Rahmen sitzt innen am Holz |
| **Werte unter der Figur** | alle sieben immer, auch bei null |
| **Weg** | das Aufräumen je Seltenheit (Besen, `sellJunkWithConfirm`, `GearController.sellJunk`) und der Knopf zum Laden unter dem Rucksack |
| **Lederwams** | neues Ladenbild (Weste mit Schnürung und zwei Gürteln, KI-Vorlage, ohne Umriss verpixelt); die Fassung auf der Figur ist daraus neu (`figur_ausruestung.py`, nur dieses Stück) — ohne Ärmel. Es ist zugleich das Zeichen eines leeren Rüstungsplatzes |

**Der Holzrahmen ist noch gemalt** — die Vorlage dafür liegt bereit.
**Der Stein ist kleiner als der gemalte vorher** (etwa 11 statt 16
Punkte). App-Tests grün. **Nicht am Handy, Frederik hat es nicht
gesehen.**

---

## 10.12.2026: eine Höhle hinter dem Dungeon

Frederik, mit einem Bild von Gemini (ein Schlund mit Zähnen, roten
Augen, Fackeln, Knochen am Boden): „als Hintergrund für den Dungeon
Screen“. Auf ein Raster von 4 Pixeln gelegt (189 × 336,
`assets/UI/Dungeon_Hintergrund.png`), hart vergrößert über
`PixelHintergrund`; die Seite ist durchsichtig, das Bild liegt auch
hinter dem Schild. In 390 × 844 gerendert.

**Danach** (Frederik: „das ovale kann weg“): Der gezeichnete Schlund
(`EingangsGlut`) malt kein Loch mehr, auch den zweiten Ring ab Etage 31
nicht; Schein und Glut in der Farbe der Etage bleiben. **Nicht am Handy.**

**Licht und Flecken in der Grube** (Frederik: „mach 1 und 2“): Die Grube
ist abgedunkelt (72 %), hell nur um den Helden (Radius 200) und unter
Fackeln an den Wänden (170, jede elfte Wand mit Boden davor); gefallene
Gegner lassen einen Fleck in der Farbe ihrer Art, der nach 28 s verblasst
(`lib/action/grube_licht.dart`). Nur Bild; Ankündigungen, Geschosse und
Beute liegen über dem Dunkel. Frederik: „die farben finde ich richtig
gut“, die Kreise danach größer.

**Der Eingang lebt** (Frederik: „mach 1 und 3“, aus sechs Vorschlägen):

| Was | Wie |
|---|---|
| **Bild** | die zwei gemalten Feuerschalen flackern mit Funken und warmem Schein, die roten Augen glimmen, leuchten alle 8 s auf und blinzeln, Nebel zieht über den Boden (`SchlundLeben`, eigene Ebene, 20 Bilder je Sekunde, Lage im Bild gemessen) |
| **„Hinab“** | erst der Sprung: das Bild fährt in 0,85 s ins Maul, wird schwarz und bebt, mit Vibration; dann lädt die Grube; zurück öffnet sich das Dunkel (`SchlundSturz`) |
| **Ohne Bewegung** | in Tests und bei abgeschalteter Bewegung still, „Hinab“ geht sofort |

App 1232. Frederik hat Bild und Sprung lokal im Browser gesehen: „sehr
geil“. **Nicht am Handy.**

---

## 30.11.2026, abends: zwei Ringe, Werte unter der Figur

AktivesBrett, mit zwei Bildern (eine Kachel aus dem Rucksack, eine
Wertetafel): die Plätze oben „so wie bei den items unten“, „noch einen
slot für ringe“, und unter dem Angelegten die Werte, darunter das Set.
[ADR-0105](../decisions/0105-zwei-ringe.md).

| Was | Wie |
|---|---|
| **Plätze** | im Holzrahmen wie im Rucksack (`EquipmentSlotTile` über `FaehigkeitFeld`): Innenrahmen und Stein in der Farbe der Seltenheit, Name darunter; leer ein Umriss auf dunklem Grund |
| **Zweiter Ring** | rechts unter dem ersten, rechts und links je vier Plätze; im Spielstand `equipped.ring2`, kein neuer `GearSlot` |
| **Werte** | unter der Figur eine Karte mit allem, was das Angelegte bringt: Angriffsschaden, Fähigkeitsstärke, Leben, Abwehr immer, Mana, Regeneration, Abklingzeit, wenn da (`GetrageneWerte`, `CopyText.summe`) |
| **Set** | darunter, wie bisher (`SetCard`) |

App 1223, gear 156. In 390 Breite gerendert. **Nicht am Handy;
`pit_sim` mit zwei Ringen nicht gelaufen.**

---

## 30.11.2026, danach: ein Platz für Hosen, der Laden würfelt

AktivesBrett, mit einer Vorlage für eine Hose: „bei Ausrüstung einen
neuen Slot ‚Hosen‘ … das soll dann die Vampirhose sein“. Auf Rückfrage:
nur der Platz, die anderen Sets bleiben, der Laden wird zufällig, das
Vampirset hat fünf Teile.
[ADR-0104](../decisions/0104-hosen-und-ein-gewuerfelter-laden.md).

| Was | Wie |
|---|---|
| **Hose** | siebter Platz (`GearSlot.hose`), in der Ausrüstung links zwischen Rüstung und Schuhen; bisher nur die **Vampirhose** (episch, Lebensraub 3 %, 820 Gold, `assets/Hosen/Vampirhose.png`) |
| **Vampirset** | fünf Teile (`GearSet.size`); der Blutpakt erst mit allen fünf |
| **Laden** | neun Angebote auf gewürfelten Plätzen, nicht mehr eins je Platz (`DailyShop.anzahl`) |
| **Würfel** | hat ein Platz die Seltenheit nicht, kommt sie von einem anderen Platz (`GearRolls.pick`); die Hose fällt so nie vor Etage zehn |

**Offen:** Wer das Vampirset mit vier voll hatte, verliert den Blutpakt
bis zur Hose. Die Hose ist auf der Figur nicht zu sehen. `runway_sim` und
`pit_sim beute` sind nicht neu gelaufen. **Frederik hat es nicht gesehen.**

App, gear 148 und action_combat 415 grün.

**Danach:** **Die Schattenstiefel heißen jetzt Vampirstiefel** und tragen
AktivesBretts KI-Vorlage als Ladenbild: schwarze Stiefel mit Stacheln,
roten Kanten und rotem Stein (Id `gear-schattenstiefel` und Dateiname
bleiben). Auf der Figur steht weiter die gezeichnete Fassung.

**Und** (AktivesBrett: „die items wie die Fähigkeiten so groß … nur 3
nebeneinander … den rahmen und alles“): **Der Rucksack sieht aus wie das
Raster der Fähigkeiten** — drei nebeneinander, jedes Stück im Holzrahmen
(`FaehigkeitFeld`), Innenrahmen und Stein in der Farbe der Seltenheit,
das Bild so groß wie dort; Pfeil unten links, Schloss oben links. Das
Siegerblatt nimmt dieselbe Kachel, in fester Größe (84 × 100 statt
64 × 82), weil ein Dialog vorab misst (`FaehigkeitFeld.groesse`).
App 1217 grün. **Nicht im Browser angesehen.**

**Klingenwirbel** trägt einen blutroten Strudel mit kreisenden Klingen
(KI-Vorlage, verpixelt; das Weiß zwischen den Ringen ist durchsichtig).
**Der Kurzbogen** trägt einen schlichten Holzbogen mit Griffwicklung und
Metallkappen; die Fassung auf der Figur ist daraus neu erzeugt
(`tool/figur_ausruestung.py`, nur dieses Stück). **Der Eichenstab**
trägt einen Holzstab, dessen Äste einen Bernstein-Kristall halten (auf
der Figur weiter der Kriegsstab). Die übrigen Stäbe tragen weiter den
Zauberstab aus `tool/pixel/zauberstab.px.js`.

**Die Figur steht je Waffe in einer Pose** (AktivesBrett, mit drei
KI-Bildern, abgenommen): Schwert-Pose (Arm gestreckt, der andere hängt),
Bogen- und Stab-Pose (die andere Hand vor der Brust); ohne Waffe wie
bisher. Zuordnung: Stäbe **und der Langspeer** wie der Stab, Bögen wie
der Bogen, alle anderen wie das Schwert (`CharacterFigure.poseFor`, nach
dem Ordner des Ladenbilds; `FigurPose`). Kopf und Beine stammen aus
`Charakter.png`, damit Helme, Rüstungen und Schuhe weiter passen.

| Was | Wie |
|---|---|
| **Waffen auf der Figur** | alle 14 neu aus ihrem Ladenbild: gedreht und verkleinert in die Faust der Pose (`tool/figur_posen.py`); die Stäbe tragen jetzt jeder ihr eigenes Bild statt des Kriegsstabs |
| **Hände** | je Pose ein Bild, das **über** Waffe und Rüstung liegt (`Charakter_<Pose>_Hand.png`) — die Finger umschließen den Griff, die Hand vor der Brust liegt auf der Rüstung |
| **Alte Wege** | `figur_ausruestung.py`, `item_icons.py` und `blutsichel.px.js` schreiben keine Waffen auf der Figur mehr |

**Neue Ladenbilder für den Streitkolben** (Kolben mit gezacktem
Eisenkopf, Lederwicklung) **und die Geschliffene Klinge** (Langschwert
mit Parierstange und Goldring): KI-Vorlagen, von Claude auf 64 × 64
verpixelt, von AktivesBrett danach von Hand nachgebessert. Die Fassungen
auf der Figur sind daraus neu erzeugt (`tool/figur_posen.py`). Damit ist
der klobige Streitkolben weg.
**Der Langspeer** trägt ebenso ein neues Bild (Holzschaft mit
Lederwicklung, Eisenspitze), verpixelt **ohne eigenen Umriss** —
AktivesBrett: „mach so wie das bild ist“.
**Der Wanderstab** trägt einen knorrigen Ast, dessen Krone einen blauen
Kristall hält, mit Wicklung und Eisenring (ebenso ohne Umriss, auf der
Figur neu erzeugt). **Der Kriegsstab** trägt einen dunklen Stab mit
Stachelkrone um rote Steine, Spitze, roter Wicklung mit Bändern und
eisernem Fuß. **Der Zweihänder** trägt ein breites Schwert mit goldener
Parierstange um einen roten Stein; die schwarze Kante der Vorlage ist vor
dem Verkleinern entfernt.

**Hinter der Ausrüstung liegt eine Schmiede bei Nacht** — Esse,
Amboss, Waffenständer, Kronleuchter (AktivesBretts KI-Bild auf einem
Raster von 4 Pixeln, 189 × 336, hart vergrößert,
`assets/UI/Ausruestung_Hintergrund.png`). Eine Stelle für solche Bilder:
`PixelHintergrund` (`lib/ui/pixel_hintergrund.dart`), auch für die
Ruinen der Fähigkeiten.

**Die Schmiede ist schon wieder weg** (AktivesBrett, am selben Abend):
Hinter der Ausrüstung liegt jetzt ein **Saal bei Nacht** — Bogenfenster
mit Burg und Mond, Banner, Fackeln, Kristallkugel, in der Mitte ein
Podest mit leuchtenden Runen (KI-Bild, 248 × 396, dieselbe Datei).
**Die Figur steht auf dem Podest**: Das Bild richtet sich nach ihren
Füßen und wird dafür so weit vergrößert, dass es trotzdem den Bildschirm
füllt (`PodestHintergrund`, `lib/gear/widgets/podest_hintergrund.dart`).
Gemessen wird nach dem Bild, so, als wäre nicht gerollt — rollt man den
Rucksack hoch, geht die Figur vom Podest. In 390 × 844 und 360 × 640
gerendert. App 1223. **Nicht am Handy.**

**Offen:** Die Waffen sind Platzhalter aus den Ladenbildern. Die Rüstungen sind für die alte Haltung
gemacht — der gestreckte Arm steht ohne Ärmel heraus. **Nicht am Handy,
Frederik hat es nicht gesehen.**

**Versucht: Icons lokal erzeugen** (ComfyUI auf AktivesBretts Rechner,
nicht im Repo). SDXL mit `pixel-art-xl` blieb weit hinter Gemini; mit
**FLUX.1 [schnell]** (fp8, Apache 2.0, 17 GB) kamen Stiefel und Schwert
brauchbar, Bögen schlecht. AktivesBrett bleibt vorerst bei Gemini. Die
Skripte liegen in `ComfyUI/werkzeug/` (`flux_icon.py`, `icon.py`).
Alle Stücke stehen jetzt als Liste in
[`docs/vorlagen/gegenstaende.md`](../vorlagen/gegenstaende.md), erzeugt
aus dem Katalog.

---

## 30.11.2026: Blutsichel und Vampirhelm aus KI-Vorlagen

AktivesBrett, mit zwei Bildern: die **Blutsichel** (rote Klinge mit
Blutspritzern, schwarzer Schaft mit roten Steinen, Fledermausflügel) und
ein Helm, den er **Vampirhelm** nennt — **die Fledermaushaube heißt jetzt
so** (Id `gear-fledermaushaube` und Dateiname bleiben). Beide auf 64 × 64
verpixelt (häufigste Farbe je Block). **Danach auch der Nachtmantel: er
heißt jetzt Vampirharnisch** und trägt einen schwarzen Harnisch mit
Stacheln und rotem Stein (Id `gear-nachtmantel` und Dateiname bleiben;
ohne Farbreduktion verpixelt, sonst verblasste der Stein).

**Nur die Ladenbilder sind neu.** Auf der Figur tragen beide weiter die
gezeichneten Fassungen aus `tool/pixel/` (`Charakter_Blutsichel.png`,
`Charakter_Fledermaushaube.png`, `Charakter_Nachtmantel.png`); in
`blutsichel.px.js`, `fledermaushaube.px.js` und `nachtmantel.px.js` steht, dass sie die Ladenbilder nicht mehr
schreiben dürfen. Auf dunklem Grund ist der schwarze Schaft der Sichel
kaum zu sehen. **Woher die Vorlagen stammen, ist offen.**

---

## 29.11.2026, danach: Fähigkeiten so groß wie unten, Rahmen in der Seltenheit

AktivesBrett, mit Screenshot: „die Fähigkeiten oben genau so groß machst
wie sie unten sind damit man die icons gut erkennt, auch die Ultimative
Fähigkeit und mach bitte den Rahmen dicker, damit man gut erkennt welche
Seltenheit eine Fähigkeit hat“.

| Was | Wie |
|---|---|
| **Plätze oben** | so breit und hoch wie eine Kachel im Raster, das Bild füllt den Platz; Name in 9 Punkten darunter |
| **Ultimate** | eine Kachel derselben Größe, links unter dem Platz der Waffe, mit dem goldenen Doppelrand |
| **Rahmen** | 3 statt 1 Punkt, in der Rahmenfarbe der Seltenheit (`RarityBadge.rahmenOfStufe`) — im Raster und auf den Plätzen |
| **Maße** | an einer Stelle (`FaehigkeitRahmen`: Seitenverhältnis, Spalten, Abstand, Breite) |

**Ohne Rückfrage entschieden:** Eine angelegte Fähigkeit im Raster trägt
jetzt auch den Rahmen ihrer Seltenheit statt des Akzents — dass sie
angelegt ist, sagt der Haken unten rechts. Die Waffe hat im Katalog keine
Seltenheit und trägt auf ihrem Platz den Akzent, ein leerer Platz einen
dunklen Rand.

In 390 × 844 im Test gerendert und angesehen. **Nicht am Handy.**

**Danach** (AktivesBrett: „pack bitte die Fähigkeit der Waffe raus, die
hat dort glaube ich nix zu suchen“): **Der Platz der Waffe steht nicht
mehr bei den Fähigkeiten.** Oben stehen die drei wählbaren Plätze, rechts
daneben als vierte Kachel die Ultimate (`AbilitySlotsRow.ende`). Der
Grundangriff kommt weiter mit der Waffe in den Kampf, nur zu sehen ist er
hier nicht mehr; die Zählung der Plätze bleibt (der erste ist Platz 2).
Vier Tests zum Waffenplatz sind durch einen ersetzt, der prüft, dass er
fehlt.

**Und** (AktivesBrett, mit einem KI-Bild): **Hinter den Fähigkeiten liegen
Ruinen bei Nacht** — Steinboden, Fackeln, Banner, Runensteine, oben ein
leuchtender Kristall vor Burg und Mond (`FaehigkeitenHintergrund`,
`assets/UI/Faehigkeiten_Hintergrund.png`). Das Bild ist auf ein Raster
von 4 Pixeln gelegt (248 × 396, je Bildpunkt die häufigste Farbe der
Blockmitte) und wird **hart vergrößert**, damit es scharf bleibt; es
füllt den Bildschirm, am Handy fallen die Ränder links und rechts zum
Teil weg. **Ein erster Versuch auf dem groben Raster der KI (etwa 10
Pixel, 96 Bildpunkte breit) war zu klotzig** — die feinen Teile der
Vorlage sind kleiner gezeichnet. **Welche KI, ist offen**
(`assets/UI/HERKUNFT.md`).

**Zuletzt** (AktivesBrett, mit Skizze): **Jede Fähigkeit steht im
Holzrahmen der App** (`FaehigkeitFeld`, `GehrungsMaler` mit 9 statt 12
Punkten Holz): innen Pergament mit dem Bild, direkt am Innenrand ein
Rahmen in der Farbe der Seltenheit, oben rechts daran ein kleiner
Edelstein in derselben Farbe; die Ultimate trägt Gold und einen Stern.
Eine Stelle für Plätze, Ultimate und Raster; `UltimateRand` steht hier
nicht mehr, nur noch im Blatt.

**Danach** (AktivesBrett, im Browser angesehen): **drei statt vier
nebeneinander**, damit die Bilder größer werden (`FaehigkeitRahmen`:
3 Spalten, Abstand 6, Seitenverhältnis 0,85); **der Name steht mit im
Rahmen** unter dem Bild, dunkel auf Pergament, 11 Punkte; **die Ultimate
steht mittig unter den drei Plätzen** (`AbilitySlotsRow.ende`) und trägt
**einen Rahmen aus Gold** statt Holz (`_GoldRahmen`) mit goldenen Steinen
in den Ecken — auch leer und gesperrt. Ein Glanz mit kreisenden Strahlen
dahinter war gebaut und ist wieder weg (AktivesBrett: „mach die animation
weg“).

---

## 29.11.2026: der Entwicklermodus in den Einstellungen

AktivesBrett: den Dev-Modus „in die Einstellungen packen sodass man ihn zu
jeder Zeit erreichen kann auch in der APK“. In einer Rückfrage gewählt:
**nur in der Tester-APK**, nicht im Store.

| Was | Wie |
|---|---|
| **Einstellungen** | eine dritte Karte „Entwicklermodus“ mit dem Knopf dorthin, darauf der geladene Stand — nur, wo `devModeAvailable` gilt |
| **Tester-APK** | `flutter build apk --release --dart-define=ENTWICKLERFASSUNG=true --dart-define-from-file=feedback.json` (ADR-0038) |
| **Store-Fassung** | unverändert ohne Entwicklermodus |

**Achtung:** Die Entwicklerfassung hat einen **eigenen Speicher**
(Präfix `lifes_game_entwickler.`). Über die normale APK installiert,
sieht sie den echten Spielstand nicht — er ist nicht weg, die normale APK
liest ihn wieder.

App-Tests: `einstellungen_test.dart` 7 (vorher 6).

---

## 22.11.2026: die Fächer im Laden tragen den Holzrahmen

AktivesBrett, mit Screenshot: „im shop bitte den Holz rahmen wie den den
wir überall haben rein packen und den farbigen rahmen um die items …
ein klein wenig dicker“.

| Was | Wie |
|---|---|
| **Rahmen** | jedes Fach liegt im Holzrahmen der App (`GehrungsMaler`), innen dunkel; das ausgeschnittene Fach `Laden_Fach.png` ist gelöscht |
| **Seltenheit** | der Rand ums Stück ist im Laden 3 statt 2 Punkte dick und nicht mehr halb durchsichtig (`LadenFach.seltenheitsRand`) |
| **Preis** | steht unter dem Stück im Inneren, nicht mehr auf einer Planke |

**Ohne Rückfrage entschieden:** Nur der Laden bekommt den dickeren Rand;
Rucksack, Blatt und Siegerblatt bleiben bei 2.

**Danach** (AktivesBrett: „noch eine reihe items … sodass wir dann
insgesamt 9 items haben“): **Der Laden hat neun Angebote** — die sechs
je Platz wie bisher (gleiche Uids, Gekauftes bleibt gekauft), dazu drei
auf gewürfelten Plätzen (`DailyShop.extras`, Uid `laden-<tag>-extra<n>`),
die möglichst kein Stück doppelt zeigen. Das Angebot des Mentors ersetzt
nur das eine je Platz. Unter 420 Punkten Tresen rollt der Laden, statt
die Fächer zu quetschen.

**Ohne Rückfrage entschieden:** Mehr Angebote sind mehr Auswahl, kein
Gold mehr; `runway_sim` ist nicht neu gelaufen.

App 1219, gear 146 (vorher 144). In 390 × 844 im Browser angesehen.

**Und** (AktivesBrett, mit eigenem Bild „Neu laden.jpg“): **Das Ladenbild
ist jetzt eins mit Tresen** (432 × 608) — größere, leere Tafel, Platte,
darunter das dunkle Innere. Die Fächer stehen **ganz unten** darin; das
Bild rutscht nach oben, wenn sie Platz brauchen, aber nie so weit, dass
das Schild in die Tafel hängt — dann rollt der Laden (360 × 640).
**Die Tafel nach seiner Skizze**: Bild oben links in der Ecke, daneben
nur Name und Qualität, die Werte darunter über die ganze Breite,
„Kaufen“ klein und mittig als Holzplanke. Seltenheit und Platz stehen
nicht mehr da; „Noch 160 Gold“ bleibt.

**Frederik hat es nicht gesehen.**

**Zuletzt:** Funkenstoß trägt einen neuen Feuerball — AktivesBretts
Vorlage, mit `tool/sprite_verpixeln.py --ohne-umriss` auf 64 × 64
gebracht (`assets/Faehigkeiten/Funkenstoss.png`), ebenso **Rankenpeitsche**
(eine Ranke mit leuchtendem Schlag) und **Doppelschuss**, der
Grundangriff des Langbogens (Bogen mit zwei Pfeilen, von AktivesBrett
danach von Hand nachgebessert) und **Kettenblitz** (ein verästelter
Blitz; `tool/faehigkeit_icons.py` zeichnet ihn nicht mehr) und
**Atemzug** (ein Gesicht, das grüne Wirbel ausatmet) und **Aurastrom**
(ein blauer Strom mit Tropfen) und **Ruhepuls** (Herzschlag-Linie mit
Herz, enger Ausschnitt, von AktivesBrett nachgebessert;
`tool/faehigkeit_icons.py` zeichnet ihn nicht mehr) und **Fanghaken**
(Wurfhaken am Seil mit Speed-Linien, nachgebessert; auf dunklem Grund
im Kampf schwächer zu sehen) und **Wurzelgriff** (verschlungene
Dornenwurzeln, ebenso eher dunkel). **Zinseszins heißt jetzt
Klingenrausch** und trägt gekreuzte Klingen mit Glutkanten (nachgebessert;
die Id `zinseszins` bleibt, die Werte-Zeile heißt „Steigerung“;
`tool/faehigkeit_icons.py` zeichnet ihn nicht mehr). **Blütentau**
trägt eine grüne Blüte mit Tautropfen (nachgebessert), **Frostnebel**
Eiskristalle über einer Nebelwolke, **Schnappfalle** ein Tellereisen mit
Kette (dunkel, im Kampf schwächer zu sehen), **Glückstrank** eine
Flasche mit Regenbogen-Wirbel (nachgebessert), **Parade** einen
Rundschild, an dem ein Schlag in Funken zerspringt, **Rammbock** einen
Rammbock mit Widderkopf im Feuerkranz (nachgebessert; beide zeichnet
`tool/faehigkeit_icons.py` nicht mehr), **Prisma-Barriere** einen
Kristallschild in Blau und Violett mit Splittern (nachgebessert),
**Rückenwind** einen türkisen Windstoß mit Wirbeln (nachgebessert),
**Sammeln** zwei Hände, die ein Herz in einem grünen Wirbel halten
(nachgebessert), **Schattenschritt** eine Gestalt in Kapuze, die
violett verwischt davonstürzt (nachgebessert; auf dunklem Grund im Kampf
schwächer zu sehen; `tool/faehigkeit_icons.py` zeichnet ihn nicht mehr), **Wiederkehr** einen Bumerang in einem
blauen Wirbel (nachgebessert), **Zehrung** einen blutroten Schlag mit
Spritzern und Schwaden, **Donnerkeil** einen gelben Blitz als Pfeil mit
türkisen Ausläufern (nachgebessert; flach, füllt nur ein Drittel der
Höhe), **Eisball** eine Eiskugel mit Wirbel und Schweif (nachgebessert),
**Falke** einen herabstoßenden Falken mit Windlinien (statt des
umgefärbten Platzhalters), **Giftmoor** einen grünen Giftsumpf mit
Schwaden in einem Erdrand. **Glutspur heißt jetzt Feuerdash** und trägt
einen Feuerball (das Bild heißt `Feuerdash.png`, die Id `glutspur`
bleibt). **Kampfrausch** trägt einen brüllenden Krieger in einer
Explosion (`tool/faehigkeit_icons.py` zeichnet ihn nicht mehr),
**Kraftschlag** eine Panzerfaust mit Feuerbogen (nachgebessert).
**Kriegsschrei heißt jetzt Schreckstarre** und trägt einen Totenkopf in
einem Kranz aus Kristallen (nachgebessert; das Bild heißt
`Schreckstarre.png`, die Id `kriegsschrei` bleibt;
`tool/faehigkeit_icons.py` zeichnet es nicht mehr). **Sandsturm** trägt
einen Sandwirbel (auf Pergament fallen die äußeren Bögen fast weg),
**Seelenraub** eine blaue Energiekugel mit grünen Ranken und violetten
Schweifen, **Steinschlag** einen Felsbrocken, der in die Erde schlägt
(nachgebessert), **Spiegelbild** einen Spiegel, aus dem eine Gestalt
mit Klinge tritt (nachgebessert; nutzt die volle Breite von 64;
`tool/faehigkeit_icons.py` zeichnet es nicht mehr), **Vulkanbruch** einen
ausbrechenden Vulkan mit Lavaströmen (auf dunklem Grund gehen Rauch und
Flanken fast unter). **Zeitdehnung heißt jetzt Zeitblase** (die Id
`zeitdehnung` und der Dateiname `Zeitdehnung.png` bleiben) und trägt eine
Uhr in einer leuchtenden Blase mit Zahnrädern. **Zweiter Atem** trägt
einen Krieger mit Schild, der grün ausatmet (das Gesicht geht bei 64
fast verloren; `tool/faehigkeit_icons.py` zeichnet ihn nicht mehr).
**Sternenfall** trägt einen Sternenregen mit Einschlag; die vier Sterne
sind nach dem Verpixeln von Hand als Pixelsterne nachgezeichnet, sonst
liefen ihre Zacken bei 64 zu Klecksen zusammen. **Fleischfressende
Pflanze** trägt eine Pflanze mit aufgerissenem Maul, Zähnen und
dornigen Ranken, **Rückspulen** einen blauen Bogenpfeil mit
Doppelpfeilen und Funken (`tool/faehigkeit_icons.py` zeichnet ihn nicht
mehr), **Wassergrube** einen Wasserstrudel mit dunklem Kern,
**Steinhaut** einen Krieger in Steinrüstung mit Moos und glühenden Rissen
(mit 48 statt 24 Farben verpixelt, sonst wurde er einheitlich braun; auf
dunklem Grund eher schwach), **Bestform** ein Wappen mit Krone, Schild,
Schwert und Flammenflügeln (`tool/faehigkeit_icons.py` zeichnet es nicht
mehr; **dasselbe Bild steht als Platzhalter-Abbildung** auf der Seite „Ein
Muskel passt sich an“ und zeigt dort jetzt das Wappen). Beim Verpixeln zählt seitdem nur
Weiß als Hintergrund, das mit dem Bildrand zusammenhängt — sonst bekam
der helle Nebel Löcher. Bei Vorlagen,
die schon Pixel-Art sind, nimmt das Verpixeln je Block die **häufigste**
Farbe statt des Mittels — sonst werden Gold und Blau blass; das Verfahren
liegt bisher nur als Probe, nicht in `sprite_verpixeln.py`. **Woher die Vorlagen stammen, ist
offen**; vor dem Store klären. Dazu füllt das Bild jeder Kachel im
Fähigkeiten-Raster jetzt den ganzen Platz über dem Namen, statt fest
36 Punkte (AktivesBrett: „die Fähigkeiten-Icons sind sehr klein“).

---

## 21.11.2026: der Laden ist ein Laden

AktivesBrett schickte ein Bild (ein Laden mit Händler, Tafel und Tresen)
und eine Skizze: „mach den Shop bitte so … kannst einfach das Bild so
benutzen, musst nur die einzelnen Elemente anpassen“.

| Was | Wie |
|---|---|
| **Bild** | `assets/UI/Laden.jpg` (494 × 648), aus seinem Bild: Tafel und Fächer leer gemalt, die eingemalten Gegenstände und der englische Text weg, die App-Knöpfe oben rechts weggerechnet, die Leiste unten (Gold, BUY, LEAVE) abgeschnitten |
| **Tafel** | oben links: Bild, Name in der Farbe der Seltenheit, Wurf, Werte gegen das Getragene, Kampf, „Kaufen“ — oder warum nicht; feste Größe, rollt innen |
| **Fächer** | sechs im Tresen: Stück und Name im Inneren, Preis auf der Planke; was auf der Tafel steht, trägt weiße Winkel |
| **Lage** | alle Rechtecke an einer Stelle (`LadenBild`) |
| **Weg** | `ShopItemCell`, `ShopItemTile`; PR #241 (das Blatt im Laden) ist damit überholt |

**Ohne Rückfrage entschieden:** „Kaufen“ steht ohne Preis auf der Tafel,
der Preis steht auf der Planke des Fachs. Die Seltenheit hat eine dritte
Farbspalte für dunklen Grund (`RarityBadge.colorOnDarkOf`). Unter dem
Bild ist der Grund in der Farbe des Tresens.

**Danach** (AktivesBrett, mit einem zweiten Bild): **Das Bild beginnt
ganz oben**, das Schild „Laden“ hängt in seinen Dachbalken über der Tafel,
daneben Zurück-Pfeil und Gold (`extendBodyBehindAppBar`). Das neue Bild
(432 × 530) hatte Schild, Pfeil, Sprechblase und Gold eingemalt — sie sind
weggerechnet und liegen unter den echten. Die Preise richten ihre Größe
nach der Planke.

**Und** (AktivesBrett: „die Items sind nicht symmetrisch, mach die
Boxen etwas größer und mehr nach unten“): Die Fächer sind nicht mehr Teil
des Bildes — im gemalten Tresen war die rechte Spalte schmaler. Das Bild
endet an der Tresenkante (432 × 312); darunter baut die App den Tresen
selbst: zwei Pfosten aus dem Bild, dunkle Rückwand, sechs **gleich große**
Fächer aus einem ausgeschnittenen Fach (`Laden_Fach.png`, gedehnt nur im
dunklen Inneren), so groß wie Platz ist und **mittig im Tresen**.

App 1221. In 390 × 844 gerendert.

### Offen

- ~~Woher das Bild stammt~~ — **mit Gemini erzeugt** (AktivesBrett,
  22.11.), steht in `assets/UI/HERKUNFT.md`. **Vor dem Store** prüfen,
  ob Geminis Bedingungen die kommerzielle Nutzung erlauben.
- Oben, wo Schild, Pfeil und Gold eingemalt waren, ist das Bild verwischt — verdeckt von den echten.
- Das Bild ist nicht im Pixelstil der übrigen App gemalt.
- **Frederik hat es nicht gesehen.**

---

## 21.11.2026: Alegreya Sans für die ganze App

Frederik: „eine neue Schriftart ausprobieren bei den Gewohnheiten,
Item-Beschreibungen etc. Eigentlich überall außer bei Theorie und den
Titeln“. Drei Kandidaten neben Roboto gerendert (Gewohnheiten und das
Blatt eines Stücks): Alegreya Sans, Pixelify Sans, Nunito. Gewählt:
**Alegreya Sans**. Pixelify fiel durch, weil seine 5 wie ein S aussieht.

| Was | Wie |
|---|---|
| **Wo** | im Theme (`fontFamily`), also jedes `Text` ohne eigene Schrift |
| **Ausgenommen** | das Lernbuch (`BuchStil`: Lora, Cormorant) und die Titel auf dem Schild (`MenueLeiste`) — sie nennen ihre Schrift selbst |
| **Maler** | die Schadenszahlen der Grube und die Schilder im Dorf malen mit eigenem `TextPainter` und nennen sie über `Schrift.app` |
| **Dateien** | Regular, Italic, Medium, Bold lokal unter `assets/fonts/`, Lizenz `OFL-AlegreyaSans.txt` |

**Ohne Rückfrage entschieden:** „außer Theorie“ heißt der Buchtext. Der
Talentbaum und der Mentor beim Abfragen tragen die neue Schrift, wie
jeder andere Bildschirm.

App 1219 (vorher 1217). Startseite, Gewohnheiten, Laden, Charakter und
Talentbaum in 390 × 844 mit echter Schrift gerendert. **Nicht am Handy.**

### Offen

- ~~Kleine Zahlen sind kleiner geworden~~ — behoben, siehe unten.

**Danach** (Frederik: „mach die kleinen Zahlen etwas größer“): Der Grund
war nicht die Größe, sondern die Ziffern. Alegreya Sans setzt von sich
aus **Mediävalziffern**, so hoch wie ein „x“, die 3, 5 und 9 hängen
unter die Linie. Jetzt stehen überall **Ziffern in Versalhöhe**
(`lnum`, `Schrift.ziffern`), gesetzt im Theme auf jedem Stil — rund
40 % höher, ohne eine Schriftgröße zu ändern. Wo ein Stil selbst
`fontFeatures` setzt (Timer, Zähler), steht `Schrift.tabelle`. Dazu
Preis und Qualität im Laden 12 statt 10, „35 / 125“ im Charakter 13
statt 11, und die Zahl im Level-Ring füllt ihn wieder (die hohen Ober-
und Unterlängen der Schrift ließen die `FittedBox` sie schrumpfen).
- **AktivesBrett hat es nicht gesehen.**

## 20.11.2026: die Titel hängen als Holzschild an Ketten

Frederik: „Von oben hängt ein Holzschild mit Ketten wie in einer alten
Bar das Namensschild … Das Schild muss sich an die Länge des Wortes
anpassen und ein angenehmes Padding haben“. Vorher in einer Fragerunde
geklärt, danach zwei Standbilder abgenommen.

| Was | Wie |
|---|---|
| **Schild** | Holz wie die Kartenrahmen, auf Gehrung, zwei Messingösen; gemalt auf dem Raster, nicht gedehnt (`SchildLeiste`) |
| **Ketten** | zwei Eisenketten vom oberen Rand, Glieder abwechselnd von vorn und von der Seite |
| **Schrift** | Cormorant Garamond, **hell wie auf den Holzknöpfen** mit dunklem Rand — erst dunkel eingebrannt, Frederik wollte sie weiß |
| **Breite** | Wort plus 24 Punkte je Seite; reicht der Platz zwischen den Knöpfen nicht, wird die Schrift kleiner |
| **Inhalt** | beginnt unter dem Schild — die Leiste ist 80 statt 56 hoch; **sie ist durchsichtig**, ein Hintergrund liegt auch hinter dem Schild |
| **Bewegung** | schwingt beim Öffnen zweieinhalb Mal gedämpft ein, nicht bei abgeschalteter Bewegung |
| **Wo** | alle 17 Bildschirme mit Titel; das Lesebuch hat keinen und behält seinen Pfeil |

Die Pergamentleiste vom 19.11. ist weg. **Die Anschlagtafel hinter den
Gewohnheiten auch** (Frederik: „wir setzen da ein Bild ein wie bei
Theorie … aber erstmal kann der Hintergrund weg“); auf „Heute“ bleibt sie.

**Ohne Rückfrage entschieden:** Die Knöpfe rechts (Level, Gold,
Sammlung, Info) bleiben, wie sie waren — Frederik: „lass es erstmal wie
es ist“. Lagerfeuer und Dungeon behalten ihren Grund (Nachthimmel, Fels).

App 1217 (vorher 1211). Gewohnheiten, Theorie, Laden, Charakter,
Lagerfeuer, Dungeon, Sammlung, Fähigkeiten und ein langer Titel in 360
Breite gerendert. **Das Schwingen hat niemand gesehen**, nur Standbilder.

### Offen

- **Was rechts steht, ist auf Pergament abgestimmt** und auf dem dunklen
  Grund teils blass: das Gold im Laden, „0 %“ an der Sammlung.
- Ein Bild als Hintergrund für Gewohnheiten.
- Die Ketten sind kurz (22 Punkte), weil die App im Vollbild läuft.
- **AktivesBrett hat es nicht gesehen.**

## 19.11.2026, danach: der Gewohnheiten-Bildschirm

Frederik und AktivesBrett hatten eine Liste („Hintergrund ändern und
Menüleiste designen, neue Schriftart · Erklärkarte für die Gebiete ·
Zettel-Optik · Vorlage löschen und bearbeiten · Tage erkennbar · am
Anfang alle nicht angewählt + Haken“). Claude hat sie ausgelegt,
Frederik: „mach alles so wie ich gesagt hab. die tage können als text da
stehen“.

| Was | Wie |
|---|---|
| **Menüleiste, jedes Menü** | Pergament wie bisher, unten ein gemalter Holzbalken, der Titel in **Cormorant Garamond** — über das Theme (`MenueLeiste`) |
| **Hintergrund** | Gewohnheiten liegen auf den Brettern der Anschlagtafel (`TafelBretter`) |
| **Zettel** | jede Gewohnheit ein Zettel wie auf „Heute“: Reißzwecke, Risskante, leicht schief; erledigt dunkler, **ohne Stempel** (oben rechts steht das Kreuz) |
| **Gebiete** | ein Tipp öffnet eine Karte: Beispiele, welcher Kampfwert steigt, Erfahrung bis zur nächsten Stufe (`GebietErklaerung`) |
| **Tage** | immer unter dem Namen, mit Kalender: „Täglich“ oder „Mo Mi Fr“, auch erledigt |
| **Anlegen, Tage** | am Anfang keiner gewählt, gewählte mit grünem Haken, „Weiter“ erst ab einem Tag — auch bei Vorlagen |
| **Deine** | eigene pausierte lassen sich umbenennen und löschen |

**Löschen nimmt nichts zurück** (`HabitTracker.archiveCustom`): Die
Gewohnheit verschwindet aus jeder Liste und gibt ihren Platz frei, ihre
Häkchen zählen weiter — sonst fiele das Level. Sie bleibt im Spielstand
(`archived`).

**Ohne Rückfrage entschieden:** Schrift nur für Titel, nicht für den
Fließtext; der Hintergrund ist die Tafel, kein neues Bild; die übrigen
Bereiche bekommen bisher nur die Menüleiste, keinen eigenen
Hintergrund.

App 1211 (vorher 1210), habits 381 (vorher 377). Gewohnheiten, Gebietskarte,
Laden, „Deine“ und der Schritt „Tage“ in 390 × 844 gerendert.

### Offen

- **Eigene Hintergründe für die anderen Bereiche** — „in jedem Menü“ ist
  bisher nur die Leiste.
- Bearbeiten heißt nur umbenennen; Gebiet, Schwierigkeit und Ziel bleiben
  fest (ADR-0028).
- **AktivesBrett hat es nicht gesehen.**

## 19.11.2026: die Startseite steht still

Frederik: „der startscreen an sich [sollte] nicht scrollbar sein. jedoch
sollte es die möglichkeit geben bei den gewohnheiten zu scrollen falls
noch mehr kommen.“

Die Seite rollt nicht mehr; „Heute“ nimmt, was zwischen Ei, Lagerfeuer
und den Leisten übrig bleibt, und **nur die Zettel rollen in der Tafel**
(`TodayCard.listeKey`). Die erste Frage rollt ebenso in sich, falls die
Tastatur sie eng macht.

**Ohne Rückfrage entschieden:** Ist die Mitte niedriger als 480 Punkte
(`HomeScreen._engUnter`, etwa 360 × 640 mit Ei-Wahl und Lagerfeuer),
rollt **doch die ganze Seite**, und „Heute“ ist höchstens 280 hoch —
sonst drückten Ei und Feuer die Tafel auf null.

App 1209 (vorher 1207). 390 × 844 mit drei und fünf Gewohnheiten und
360 × 640 gerendert und angesehen.

**Danach** (Frederik: „Sobald was abgehakt ist wird es nach unten
geschoben unabhängig davon ob es an etwas hängt“): Erledigtes rutscht
sofort nach unten, auch aus einem Stapel — auf der Startseite und im
Gewohnheiten-Bildschirm (`HabitStacks.order`). **Das nimmt einen Teil
von ADR-0065 zurück**: Dort blieb ein Stapel zusammen, bis jedes Glied
erledigt war. Eingerückt bleibt, wessen Anker in derselben Hälfte steht;
die offene Folge eines abgehakten Ankers steht ohne Einrückung oben und
ist „jetzt dran“. habits 377 (vorher 375).

**Ketten zwischen gekoppelten Gewohnheiten — versucht und
zurückgenommen.** Erst ein Ketten-Zeichen statt der Einrückung, dann
zwei Ketten mit Ösen wie an Schildern, dann in Messing. Frederik: „das
sieht wirklich schrecklich aus … da muss ich mir vorher nochmal was
überlegen“. Alles ist per `git revert` wieder heraus; Gekoppeltes steht
wie vorher eingerückt.

**Die Kreise gleich groß** (Frederik: „wirklich alle gleich groß mit
gleichen Abständen?“). Gemessen: oben 78, unten 70; oben eng mit viel
Rand, unten weit mit wenig Rand; die Figuren nahmen 62 bis 66 % ihres
Kreises ein. Jetzt sind alle acht 74 Punkte, beide Leisten verteilen
gleich (`spaceEvenly`), und jede Figur nimmt **genau 61 %** ein — dafür
steht je Bild, wie viel es füllt (`BereichZeichen.anteil`, ein Test
misst nach). 61 % ist das Größte, bei dem die Silhouette des
Charakters auf dem Pergament bleibt; die Figuren sind damit etwas
kleiner als vorher. In 390 und 360 Punkten Breite gemessen: oben und
unten stehen die Kreise deckungsgleich. App 1210.

### Offen

- Dass die Tafel rollt, zeigt nur der angeschnittene letzte Zettel.
- **Wie gekoppelte Gewohnheiten aussehen sollen** — Frederik überlegt.
- Woran eine offene Folge hängt, sieht man nicht mehr, sobald ihr Anker
  abgehakt ist.
- **AktivesBrett hat es nicht gesehen.**
- Die Ei-Wahl nimmt viel Platz, solange es kein Tier gibt.

## 17.11.2026: Sprites aus der KI, erster Versuch

AktivesBrett, nach einem Vorschlag aus seinem Freundeskreis: eigene
Sprites mit einer KI erzeugen statt zeichnen. Geplant in sechs Etappen;
fertig sind die ersten drei.

| Etappe | Stand |
|---|---|
| **1. ComfyUI** | lokal bei AktivesBrett, **nicht im Repo**: SDXL Base 1.0 (OpenRAIL++) und die LoRA `nerijs/pixel-art-xl` (CreativeML OpenRAIL-M) — beide erlauben kommerzielle Nutzung; RTX 3060, etwa 20 s je Bild |
| **2. Prompt** | 16 Bilder eines Waldläufers mit Bogen; Sprite-Bögen kommen mit „game sprite“ und lassen sich im Negativ-Prompt verbieten. Gewählt: **A4**, schräg von vorn — **ins Profil dreht sich keiner** |
| **3. Verpixeln** | `tool/sprite_verpixeln.py`: freistellen, 64 × 64, 24 Farben, Umriss — abgenommen an A4 |

**Nichts davon ist im Spiel.** Was dort hinkommt, entscheiden beide.

### Offen

- **Etappe 4**: IP-Adapter und ControlNet mit Pose-Vorlage, damit dieselbe
  Figur in festen Posen und im Profil kommt — braucht einige GB Download.
- Der Bogen nimmt viel Breite: Der Körper ist nur gut 40 Bildpunkte hoch.
- **Frederik hat es nicht gesehen.**

## 16.11.2026, danach: das Lagerfeuer brennt, der Wind geht über „Heute“

Frederik, weiter mit „mach mal geiler“: „Gerne Lagerfeuer und Heute, es
darf aber nicht so viel Leistung ziehen“.

| Was | Wie |
|---|---|
| **Lagerfeuer-Karte** | das kleine Feuer flackert, Funken steigen, ein warmer Schein liegt über der Karte und atmet mit; glimmt es nur, atmet die Glut (`KartenFeuer`) |
| **„Heute“** | alle 6 bis 13 s geht ein Windstoß über die Tafel: die Zettel flattern nacheinander an der Reißzwecke, von oben nach unten, und hängen nach 1,5 s wieder still (`TafelWind`) |
| **Leistung** | Feuer höchstens 12 Bilder je Sekunde in eigener Ebene, ohne Neubau; der Wind läuft nur im Stoß und dreht fertige Ebenen — Text und Bretter werden nicht neu gemalt; ein Test zählt, dass der Nachbar nicht mitmalt |

**Ohne Rückfrage entschieden:** wie stark und wie oft der Wind weht
(`TafelWind.ausschlag`, `pauseMin`/`pauseMax`); wer am Gerät Bewegung
abgeschaltet hat, sieht beides still.

App 1207 (vorher 1199). Startseite und Karte gerendert und angesehen; das
Flattern nur als Standbild.

### Offen

- Ob der Wind am Handy zu viel oder zu wenig ist.
- **AktivesBrett hat es nicht gesehen.**

## 16.11.2026: der Berg lebt

Frederik: „mach mal geiler“ — gemeint war die Startseite. Sie war sauber,
aber starr. Jetzt bewegt sich der Hintergrund (`BergHimmel`).

| Was | Wie |
|---|---|
| **Licht** | folgt der Uhr des Geräts: Morgenrot, klarer Tag wie bisher, Abendglut, nachts dunkelblau |
| **Nacht** | Sterne funkeln über dem Grat, rechts vom Gipfel eine Mondsichel |
| **Wolken** | acht grobe Pixelwolken ziehen nach links, in der Farbe der Tageszeit |
| **Schnee** | ein paar Flocken am Gipfel, weiter unten tauen sie weg |

Nur Darstellung, hinter Karten und Leisten; eigene Ebene, höchstens 20
Bilder je Sekunde. Vier Tageszeiten in 390 × 844 gerendert.

**Ohne Rückfrage entschieden:** was „geiler“ heißt. Die Uhrzeit färbt
nur; es schneit zu jeder Jahreszeit.

App 1199 (vorher 1195). **Die Bewegung hat niemand gesehen**, nur
Standbilder; wie viel sie am Handy kostet, ist nicht gemessen.

### Offen

- Nachts kann eine Wolke quer vor dem Mond stehen; er sitzt knapp neben
  dem Level-Ring.
- Sichtbar ist es vor allem im Streifen zwischen oberer Leiste und
  „Heute“. Statusleiste und die dunkle Lagerfeuer-Karte wirken daneben
  am leblosesten — der nächste Block, wenn es gefällt.
- **AktivesBrett hat es nicht gesehen.**

## 13.11.2026: Beute bleibt einen Augenblick liegen

AktivesBrett: Ein Fund im Dungeon wurde sofort in den Helden gesaugt,
„man erkennt garnicht“, was es ist und welche Seltenheit. Jetzt liegt
jeder Fund 0,45 s, bevor er gleitet oder sich einsammeln lässt
(`ActionBalance.itemPickupDelay`), auch wenn der Held danebensteht. Die
Beute des Bosses kommt weiter sofort, mit ihm endet der Lauf.

action_combat 415 (vorher 414). **Nicht gespielt, nicht am Handy.**
## 13.11.2026, danach: 1 Mana, Angelegtes bleibt, das Blatt eines Stücks neu

AktivesBrett: „1 mana pro sekunde … 2 ist immernoch viel zu viel“,
Angelegtes darf nie mitverkauft werden, und das Blatt eines Stücks soll
verständlich werden. In vier Fragen geklärt, alle wie empfohlen.

| Was | Wie |
|---|---|
| **Mana** | 1 je Sekunde auf Level 1, 1,25 ab Level 41 (`manaRegenBase` 0,5, `manaRegenPerEnergy` 0,0625) |
| **Verkauf** | `Loadout.sellAll` und `canSell` lassen Getragenes liegen; im Blatt hat es keinen Knopf. Die Sammelverkäufe ließen es schon vorher liegen — einzeln über das Blatt ging es |
| **Weg** | Beschreibung, Preis, „Im Besitz“, der Kasten mit dem Vergleich, „Wurf 85 bis 115 %“, „Seltenheit ×1,15“ |
| **Namen** | überall Angriffsschaden, Fähigkeitsstärke, Leben, Abwehr — auch im Charakter und beim Häkchen („+1 Angriffsschaden“); Sets sagen „Mana günstiger“ |
| **Neu im Blatt** | „Qualität 107 %“ beim Namen; Fähigkeitsstärke, Manaregeneration und kürzere Abklingzeit standen bis dahin gar nicht da |
| **Kampf** | in Sätzen: „Trifft 2-mal pro Schlag, jeder Treffer mit 60 % deines Angriffsschadens. Rund 2 Schläge pro Sekunde.“, dazu „Ungewöhnlich: +15 % Schaden im Kampf“ |
| **Verkauf** | ganz unten |
| **Dropchancen** | ein Knopf im Eingang (◇ %): je Seltenheit für Gegner und Boss auf der nächsten Etage, dazu wie oft etwas fällt (`GearRolls.chancesFor`) |

**Gemessen** (`pit_sim`, gegen 2 je Sekunde): ohne Form gleich; mit Form
noch einmal etwa eine Stufe härter an der Kante (Tag 30+F: Stufe 9 von
50 % auf 17 %; T60+G+F: 27 auf 8 %, 28 von 50 % auf 0 %).

**Danach** (AktivesBrett, mit Skizze): Ein Exemplar, das nicht angelegt
ist, zeigt neben jedem Wert den Unterschied zum Getragenen, grün besser,
rot schlechter (`StatLine.diffZahl`).

**Ohne Rückfrage entschieden:**
Die Seltenheit der Waffe heißt „Schaden“, weil sie Angriffsschaden
**und** Fähigkeitsstärke vervielfacht. Ein Ring mit +1 Manaregeneration
verdoppelt sie jetzt auf Level 1.

App 1195 (vorher 1191), gear 144 (vorher 141), action_combat 414 (zwei
Tests warten jetzt zwei Sekunden aufs Mana). Blatt und Dialog in 390 × 844
gerendert. **Gesehen dabei:** In der Testvorschau ist jeder `HolzDialog`
bildschirmhoch, auch ein leerer — nicht geprüft, ob das am Handy so ist.

### Offen

- Ob 1 Mana je Sekunde zu wenig ist — der Bot spielt dumm.
- **Frederik hat es nicht gesehen.**

## 13.11.2026: weniger Mana, und ein Einstellungsmenü

AktivesBrett: „beim Kampf ist die Mana Regeneration viel zu stark“, dazu
die Fähigkeiten wahlweise links und die Lautstärke einstellbar. In einer
Fragerunde: **2 Mana je Sekunde**, das Zahnrad **nur auf der Startseite**.

| Was | Wie |
|---|---|
| **Mana** | 2 je Sekunde auf Level 1, 2,5 ab Level 41 (vorher 6 bis 7); Manaregeneration der Ausrüstung legt weiter drauf (`manaRegenBase` 1, `manaRegenPerEnergy` 0,125) |
| **Zahnrad** | links über „Heute“, von Anfang an da, auch im Tutorial |
| **Ton** | ein Regler 0–100 %, gilt sofort für jeden Klang; beim Loslassen klingt eine Probe |
| **Fähigkeiten** | rechts oder links — links liegt alles gespiegelt, die Ultimate unten links |

**Gemessen** (`pit_sim`): ohne Tagesform unverändert; mit Form etwa eine
Stufe härter an der Kante (Tag 30+F: Stufe 9 von 75 % auf 50 %, 10 von
58 % auf 0 %; Tag 60+G+F: 28 von 67 % auf 50 %).

**Ohne Rückfrage entschieden:** Die Einstellungen gehören dem **Gerät**,
nicht dem Spielstand — eigener Schlüssel in `shared_preferences`, sie
reisen beim Sichern als Text nicht mit und gehen beim Einfügen nicht
verloren.

App 1191 (vorher 1186). Startseite und Einstellungen in 390 × 844
gerendert.

### Offen

- Ob 2 Mana je Sekunde sich am Handy gut anfühlt — der Bot spielt dumm.
- **Frederik hat es nicht gesehen.**
## 13.11.2026: eine neue Goldmünze

AktivesBrett: das Geld-Icon „wie eine geile Goldmünze ohne die 1“. Mit pxl
gezeichnet (`tool/pixel/goldmuenze.px.js`): dicker, gerändelter Rand,
vertiefte Fläche mit einer leise geprägten Krone, Glanzbogen und Funke
oben links. Ein zweiter Entwurf mit kräftiger Krone war verworfen.
Ersetzt `assets/Items/Gold.png` und steht damit überall, wo `GoldIcon`
steht. **Nicht in der laufenden App angesehen, nicht am Handy** — bei 18
Punkten bleibt von der Krone wenig.

**Danach:** Der Knopf „mehrere verkaufen“ (Rucksack, Siegerblatt) trägt statt
Haken und Strichen einen **braunen Lederbeutel voller Münzen**, unten
flach, oben zugeschnürt, davor die neue Münze
(`tool/pixel/mehrere_verkaufen.px.js`, `assets/UI/Verkaufen.png`); ein
erster Entwurf in Türkis und rund war verworfen. Im Knopf in 24 Punkten
gerendert.

## 12.11.2026: die Theorie als Seite aus einem Lernbuch

Frederik: die Buchseite soll „wie eine echte Seite aus einem Lernbuch
aussehen“ — nur die Optik, Papier, Stapel, Einband, Eselsohr und
Blättern bleiben.

| Was | Wie |
|---|---|
| **Schrift** | Lora 17 für den Text, Cormorant Garamond für Überschriften, Sepia, Zeilenhöhe 1,55, **Blocksatz mit Trennung** |
| **Kolumnentitel** | „KAPITEL 1 · KRAFT & MUSKULATUR“, klein, gesperrt, mit Linie — ein Abschnitt ist ein Kapitel |
| **Initiale** | der erste Buchstabe jedes Kapitels über drei Zeilen in der Farbe des Gebiets; der große erste Satz ist weg |
| **Betonung** | `*kursiv*` für Betonung, `**fett**` nur für Fachbegriffe, in Tinte statt in Farbe |
| **Kästen** | „Merke“, „Definition“ (mit Begriff), „Beispiel“ — dunkleres Papier, Rahmen, Balken links |
| **Abbildung, Zier** | Bild im Pixelstil mit „Abb. 1: …“, am Ende jedes Kapitels ein ❦ |
| **Seitenzahl** | „— 1 —“ unten auf dem Blatt; „1 / 3“ unter dem Buch ist weg |
| **Papier** | Bundschatten statt hellem Streifen, vergilbte Ränder, innen schmaler als außen; das Eselsohr zeigt Papier statt Einband |

Die Zeichen fürs Schreiben stehen in `lesetext.dart`. **„Ein Muskel passt
sich an“ ist die Probe**: Definition „Progressive Überlastung“, ein
Beispiel und eine Abbildung.

**Ohne Rückfrage entschieden:**

- **Akzent ist die Farbe des Gebiets** (ADR-0090), nicht überall Rostrot —
  unter Körper ist es das Rostrot.
- **Die Zusammenfassung steht nicht mehr auf Seite 1**; ihr Platz ist der
  Kolumnentitel.
- **Silbentrennung selbst gerechnet**: Flutter bricht am weichen Strich
  um, zeichnet ihn aber nicht. `hyphenatorx` hätte 14 MB Quelltext
  mitgebracht; die deutschen TeX-Muster sind ein 270-KB-Asset.
- Schriften lokal, nicht über Google Fonts: Die App bleibt offline.
  Cormorant ist 1,2 MB groß.

App 1186 (vorher 1180), theory 223 (vorher 219). Zwei Kapitel in
390 × 844 gerendert und angesehen, mit echten Schriften und Trennung.

### Offen

- **Gegenlesen:** Definition, Beispiel und Bildunterschrift auf „Ein Muskel
  passt sich an“ sind Claudes Text.
- **Die Abbildung ist ein Platzhalter** (`Bestform.png`); ein eigenes Bild
  wäre ein Auftrag für `/lifesgame-pixel`.
- Die übrigen Seiten tragen ihre Betonungen weiter fett — kursiv wird
  erst, wer sie anfasst.
- **AktivesBrett hat es nicht gesehen** — die Buchseite vom 23.10. war seine.

## 11.11.2026: ein gelber Punkt für Neues

Frederik: „Immer wo es etwas Neues gibt wird ein gelber Punkt angezeigt
(z.B. Rückfrage offen bei Theorie, neue Fähigkeiten oder Items etc)“. In
einer Fragerunde entschieden: [ADR-0103](../decisions/0103-gelber-punkt-fuer-neues.md).

| Ort | Punkt, wenn |
|---|---|
| Theorie | die Rückfrage offen ist oder ein Talentpunkt frei |
| Kampf | der Tagesdungeon heute offen ist |
| Fähigkeiten | eine Fähigkeit neu ist |
| Laden | jeden Tag, bis man reinschaut |
| Ausrüstung | ein neues Stück im Rucksack liegt |
| Lagerfeuer | dort etwas wartet |

Am Kreis geht er beim Öffnen weg; innen tragen neue Fähigkeiten und
Stücke einen kleinen Punkt, bis sie angetippt sind. Der Spielstand merkt
sich, was gesehen ist (`SaveData.neu`); **ein alter Stand hat alles
schon gesehen**.

**Ohne Rückfrage entschieden:** im Tutorial kein Punkt; ein freier
Fähigkeitsplatz trägt keinen.

App 1173 (vorher 1166). Startseite in 390 × 844 gerendert.

### Offen

- Ob Laden und Kampf mit einem Punkt fast jeden Tag zu viel sind.
- **AktivesBrett hat ADR-0103 nicht gesehen.**

## 11.11.2026: die Rückfrage kommt als Dialog, das Fragezeichen steht fest

Frederik: „Rückfrage öffnet sich mittig wenn man Theorie öffnet –
verschwindet dann komplett“ und „Fragezeichen rechts immer an gleicher
Stelle“.

| Was | Wie |
|---|---|
| **Rückfrage** | offen kommt sie beim Betreten der Theorie als Dialog in die Mitte; nach der Antwort bleibt die Auflösung, ein Tipp schließt, **oben steht danach nichts mehr**; unbeantwortet weggetippt, öffnet eine Zeile sie wieder (`ReviewSection.alsDialog`) |
| **Lagerfeuer** | dort bleibt sie die Karte, die aufklappt |
| **Fragezeichen** | immer am rechten Rand — es wanderte mit der Länge des Gebietsnamens (420, 441, 549), weil `Spacer` neben zwei `Flexible` den Rest nicht ganz verteilt |

**Ohne Rückfrage entschieden:** Im Tutorial springt der Dialog nicht von
selbst auf — fällig ist die Rückfrage schon am Tag der ersten Seite, und
der Mentor führt dann woandershin. Dort steht nur die Zeile.

App 1166 (vorher 1165). Dialog und Baum in 390 × 844 gerendert.

## 11.11.2026: die Tagestruhe kommt von selbst

Frederik: „Tagestruhe kommt automatisch wenn man alles abgehakt hat mit
Seltenheit wie bei DuoLingo oder Clash Royale durch Tippen.“ Vier Fragen,
alle wie empfohlen: [ADR-0102](../decisions/0102-die-tagestruhe-kommt-von-selbst.md).

| Was | Wie |
|---|---|
| **Wann** | nach dem letzten Häkchen, nach Flamme und Konfetti, vor Errungenschaften und „Morgen zuerst“ — ab Level 3, nicht im Tutorial |
| **Tippen** | drei Mal: wackelt, leuchtet, klingt höher; drei Punkte darunter zählen mit |
| **Aufgehen** | Strahlen und Funken in der Farbe der Seltenheit, ihr Name darunter, das Gold zählt hoch, das Eis springt heraus |
| **Seltenheit** | Gewöhnlich, Selten, Episch, Legendär — Gewicht und Gold wie vorher |
| **Weggetippt** | gebucht wird erst beim dritten Tipp; sonst wartet sie am Feuer und geht dort genauso auf |

Vier Momente in 390 × 844 gerendert und angesehen. App 1165 (vorher
1159), habits 375 unverändert.

### Offen

- Die Klänge sind Platzhalter; das Gold fliegt nicht zur Leiste.
- **AktivesBrett hat ADR-0102 nicht gesehen.**

## 11.11.2026: das Level steht ganz rechts

Frederik: „Level nach rechts beim Startscreen“. Der Ring stand nicht am
Rand, weil rechts daneben das Gold seinen Platz frei hielt, auch wenn es
nicht zu sehen war. Auf der Startseite erscheint das Gold jetzt kurz
**links** neben dem Ring; in der Titelzeile der Gewohnheiten bleibt die
Reihenfolge (`StatusLeiste.klein`). In 390 × 844 gerendert und
abgenommen. App-Tests unverändert.

## Übersicht: was steht

**Phase:** Testlauf (Ziel 7, 21.09.–20.10.2026). Alle Bauziele 1–6 und 8
sind erreicht; seit Teststart wurde trotzdem stark weitergebaut (siehe
„Offen“). **Als Nächstes: Ziel 9, der Play Store am 20.11.** — die Frist,
die zählt, ist der 26.10. (zwölf Tester im geschlossenen Test).

| Bereich | Stand | Wo nachlesen |
|---|---|---|
| **Gewohnheiten** | **oben die vier Gebiete, auf der Kachel nur Ertrag und Kette**, **neue über einen grünen Plus-Knopf, eine Frage nach der anderen**, **Skills je Gebiet, die nur wachsen — die Erfahrung fliegt zum Level und zum Gebiet**, **ein Häkchen, das aufspringt, klingt und Münzen wirft**, **das erste des Tages lässt die Flamme groß in der Mitte einen Tag höher ticken**, **das Lagerfeuer am Abend mit Truhe, Aufgaben, Rückfrage und „Morgen zuerst“**, Vorlagen und eigene, **Wochenplan je Gewohnheit**, **Koppeln zu Stapeln**, Streaks, **die fallen statt zu reißen**, **Tageskette**, Streak-Eis, Tagesform, Tagestruhe, **Tagesaufgaben**, Wochenrückblick, Auslöser „Wann machst du das?“, **Belohnung danach**, **Zeitziele als Timer**, Startvorlage | ADR-0028, -0036, -0043, -0044, -0052, -0055, -0064, -0065, -0066, -0067, -0085, -0089, -0092 |
| **Startseite** | **vor dem Berg**, acht Kreise **ohne Namen** in zwei Holzrahmen, **die nach und nach erscheinen**, **ein Mentor, der durch den ersten Start führt**, Level-Abzeichen und Gold in einer Zeile, „Heute“ zum Abhaken, **darunter das Lagerfeuer**, **am Anfang die Frage nach der ersten Gewohnheit** | ADR-0049, -0053, -0057, -0058, -0068, -0076, -0079, -0087 |
| **Wissensbaum** | **jede Seite eine Spielrunde wie bei Duolingo**, **gelesen wird in einem Buch, das sich umblättern lässt**, vier Wurzeln, Zwischenebenen, 63 Knoten, 15 angekündigte Überschriften, ein Punkt je Knoten, **ein Startpunkt, einer je Aufstieg**, **das Handbuch als fünf Knoten unter Gewohnheiten**, **direkt zur nächsten Seite**, Rückfrage des Tages, **falsche Antworten kommen noch einmal**, **Ring und Zähler an jedem Knoten, Gebietsbalken, „Weiterlesen“** | ADR-0019, -0045, -0050, -0051, -0055, -0056, -0061, -0070, -0078 |
| **Kampf** | die Grube: Echtzeit, 30 Stufen, **nur ein Sieg zahlt, eine Niederlage nimmt zurück und zeigt drei Wege**, gesteckte Räume, **elf Gegnerarten in gewürfelter Besetzung**, **vier Wächter, je Lauf gewürfelt**, Tor und Auftritt, Uhr, Beute je Gegner, **zwei Zeichen im ersten Lauf**, **die Tagesgrube: eine für alle, ein Versuch am Tag** | ADR-0039, -0041, -0046, -0062, -0063, -0069, -0072 |
| **Level** | **eine Roadmap auf dem Level-Ring**, die Feier nennt das nächste Ziel; Lagerfeuer, Tagesdungeon, Haustier, Statistik und Sammlung **warten auf ein Level** | ADR-0098 |
| **Stärke** | Level und Seltenheit vervielfachen, Gewohnheiten addieren, **das Gebiet bestimmt den Kampfwert** | ADR-0042, -0088 |
| **Ausrüstung** | Exemplare mit Würfen, Tagesladen, Beute mit Schlüsseln, Sets, Legendäre, Verkauf zu einem Viertel, **eigener Bereich mit allen 60 Stücken**, **Rahmen und Name in der Farbe der Seltenheit**, **Kräfte auf jeder Seltenheit, das Vampirset** | ADR-0029–0031, -0034, -0047, -0048, -0057, -0077 |
| **Fähigkeiten** | 39 Fähigkeiten und 8 Waffenzüge in der Grube, **vier Ultimates auf eigenem Platz ab Level 15**, **drei Passive ohne Knopf**, neunundzwanzig Arten von Wirkung, eigener Bereich mit allen Werten | ADR-0022, -0049, -0073, -0074 |
| **Errungenschaften** | 22 Meilensteine, 8 Entdeckungen, 13 Titel — **in der Sammlung**, mit Ausrüstung, Fähigkeiten, Gegnern (in Stufen), Titeln und Seiten | ADR-0033, -0073, -0074, -0080 |
| **Speicher** | lokal im Browser, **als Text sicherbar** | ADR-0010, -0054 |
| **Haustier** | drei Eier, wächst an Tagen mit Häkchen, Zubehör für Gold — **in jeder Fassung** | ADR-0086, [`haustier.md`](../vorlagen/haustier.md) |
| **Statistik** | Woche, Monat, Jahr, Gesamt mit Blättern; Raster, Balken, Kurve, Wochentage, je Gewohnheit, Rekorde, Jahresrückblick — **nur Gewohnheiten** | ADR-0087 |
| **Prototyp** | das Dorf, nur im Entwicklermodus | — |

**Tests:** App 1260, dazu die acht Packages (theory 223, habits 381, gear
144, action_combat 443, progression 58, abilities 43, identity 25,
achievements 25) und der Prototyp `haustier` (21). **In der CI laufen nur die App-Tests** — der Umbau,
der alle prüft, wartet auf den `workflow`-Scope (`verlauf.md`, 27.09.).

## Offen, gesammelt

**Die Richtung** (09.10., [ADR-0071](../decisions/0071-das-naechste-level.md)):
~~Tagesgrube~~ (gebaut am 11.10., ADR-0072), ~~Lagerfeuer~~ (gebaut am
18.10., ADR-0076), Schatten,
Saisons, Seilschaft — nach und nach, jede mit eigener Konzeptrunde. Die
Fragen dafür stehen in der Vorlage
[`das-naechste-level.md`](../vorlagen/das-naechste-level.md).

**Fähigkeiten** (14.10., [ADR-0073](../decisions/0073-ultimate-mana-und-neue-arten.md)):
Ultimate, neue Arten und Frederiks zehn und zwei **gebaut am 15.10.**
(PR #117, gemergt am 15.10.). Offen: **Mana als
Bremse ist gemessen, nicht gestellt**, und AktivesBrett fehlt in
[`faehigkeiten-2.md`](../vorlagen/faehigkeiten-2.md).

**Braucht euch beide:**

- **Zehn Fähigkeiten und zwei Ultimates von AktivesBrett** in die
  Vorlage (ADR-0073).

- ~~**Was der Testlauf misst.**~~ Entschieden am 27.09. (Frederik):
  **weiterbauen**. Der Testlauf ist damit ein Entwicklungsmonat; ob
  Ziel 7 neu formuliert wird, steht in `ziele.md` noch aus.
- **Das Dorf** statt der Kreise? Frederik lehnt es ab (Issue #88) und
  will stattdessen das **Haus** ausbauen (Möbel, Haustiere). Braucht
  AktivesBrett und einen ADR.
- **Die fünf Ideen** aus ADR-0071 hat AktivesBrett nicht gesehen —
  und nicht, dass für die Tagesgrube die Dailies gestrichen sind
  (ADR-0072).
- **Die Messlatte der Tagesgrube** (zehn Fremde, nach zwei Wochen teilen
  noch drei) ist Claudes Vorschlag. Als Ziel in `ziele.md` braucht sie
  einen Termin und eine Bestätigung.

**Vor einer Veröffentlichung** (Durchsicht vom 02.10.). **Entschieden
am 02.10. (Frederik): Ziel ist eine Android- und iOS-App, aber erst
später — zuerst wird das Konzept weiter ausgebaut.** ~~Store bleibt auf
der Sperrliste in `ziele.md`.~~ **Seit dem 19.10. Ziel 9: am 20.11. im
Play Store** ([`play-store.md`](../vorlagen/play-store.md)). Offen bis dahin: Datenverlust, Erinnerung und Android-App, ~~der lange Weg
zum ersten Kampf~~ (gebaut, ADR-0068), ~~nur tägliche Gewohnheiten~~ (gebaut, ADR-0064),
Lizenzen der Assets, Fremde als Tester (mit der Tagesgrube ohne Store
möglich, ADR-0071). Die ganze Liste steht in `verlauf.md`, Eintrag
vom 02.10.

**Inhalt und Balance:**

- Gegenlesen: neun Einführungen und zwanzig Themen im Wissensbaum
  (Kraft, Ausdauer, Psychologie, Philosophie) — mit Gesundheitsaussagen.
  **Dass es nötig ist, zeigte der 18.10.**: Auf „Wie nah ans Versagen“
  stand das Gegenteil des Richtigen (Eintrag vom 18.10.).
  Dazu die Einführung „Gewohnheiten“, am 07.10. umgeschrieben.
- **Der erste Lauf ist härter als gedacht**: Stufe 1 auf Level 1 steht
  für den Bot bei 67 %, nicht bei 93 % (Eintrag vom 07.10.).
- Wie viel XP und Gold Theorie künftig bringt (ADR-0037, Punkt 1);
  welches Gebiet als Nächstes befüllt wird.
- Ob vier bis fünf Beutestücke am Tag das Inventar fluten;
  `runway_sim` zählt den Laden noch als Katalogsumme.
- Ob die Uhr in der Grube beim ersten Erkunden reicht.
- ~~Der Weg zum ersten Kampf ist lang~~ — seit ADR-0068 geht es nach
  dem ersten Häkchen in die Grube. Ob Stufe 1 am ersten Tag für einen
  Menschen so leicht ist wie für den Bot, ist nicht gespielt.
- **Ohne Dailies fehlt rund ein Viertel des Goldes** (ADR-0072): an
  Tag 60 Level 29 statt 33 und 4.286 Gold statt 5.759. Nicht
  ausgeglichen.
- **Wie schwer die Tagesgrube für Menschen ist**, weiß niemand. Der Bot
  gewinnt ohne Form je nach Wochentag 20 % bis 78 %, in Form immer.

**Oberfläche, nicht am Handy geprüft:**

- Kopieren und Einfügen des Spielstands im Handy-Browser — und damit
  auch das Teilen der Tagesgrube, das denselben Weg nimmt.
- Ob der kontrastreichere Boden die dunkle Fledermaus schluckt.
- **Die fünf Klänge der Grube hat niemand gehört** (13.10.): gerechnet,
  nicht aufgenommen, und ob sie im Handy-Browser ohne Verzögerung
  kommen, ist offen.
- Drei Reihen „Inhalt folgt“ im Baum: Versprechen oder Baustelle?

**Kleinere Lücken:**

- Der Gewohnheiten-Bildschirm zeigt die Werte im Alltagsmaßstab, der
  Charakter im Kampfmaßstab.
- Die Waffenzüge stehen nicht im Fähigkeiten-Katalog.
- „Gefestigte“ Seiten im Baum sind nicht zu sehen.
- Ring und Talisman zeigen sich nicht auf der Figur, von den Schuhen nur
  die Schattenstiefel.
- Quelle und Urheber der Asset-Pakete fehlen in den HERKUNFT-Dateien.
- `world.dart` (1.936 Zeilen), `tracker.dart` (1.858) und
  `action_game.dart` (1.222) liegen über der 800-Zeilen-Grenze.

**Bewusst zurückgestellt** (Frederik, 27.09.): die tägliche Erinnerung
(APK oder Web-Push) und die Identität im Wochenrückblick.

---

## 12.11.2026: die Feedback-Blase weicht aus

AktivesBrett: Die Blase oben rechts soll nichts verdecken, „wenn er etwas
verdecken sollte dann ist er eben weiter links“. Sie lag in vielen
Titelzeilen über einem Knopf (Sammlung, Gold, Talentpunkte).

Jetzt fragt die Hülle alle 0,4 s, was unter der Blase läge
(`BlasenPlatz` in `feedback_knopf.dart`): Text, ein Zeichen, ein Bild
oder ein Knopf bis 160 Punkte zählt, ein Hintergrund nicht. Ist etwas
darunter, rückt sie 40 Punkte nach links, höchstens bis zur Mitte, dann
eine Reihe tiefer; ist nirgends Platz, bleibt sie in der Ecke.

Gerendert in 390 × 844: Start, Gewohnheiten, Charakter, Eingang bleiben
in der Ecke; Talentbaum, Laden und Sammlung rücken nach links,
Fähigkeiten und Ausrüstung eine Reihe tiefer. App 1162 (vorher 1159).
**Nicht am Handy**, keine neue APK.

### Offen

- Was keinen Tipp annimmt (`IgnorePointer`, etwa der Kasten des
  Mentors), sieht sie nicht und kann es noch verdecken.

## 11.11.2026, ganz zuletzt: das eigene Startsymbol

AktivesBrett schickte seine Vorlage (Wappen mit „LG“, darunter „LIFES
GAME“) und wollte es „gemütlicher … mit mehr Liebe und mehr Details“.
Mit pxl gezeichnet (`tool/pixel/app_icon.px.js`): Holzrahmen,
Abendhimmel mit Mond und Sternen, der Berg der Startseite, zwei Tannen,
das rote Wappen mit Goldrand, „LIFES GAME“ cremefarben auf einem
Holzschild, Gras mit Blumen. Ein Stern an der Spitze war verworfen.

**Am Samsung schnitt die Form die Ecken ab**: Ein adaptives Symbol zeigt nur die
Mitte, und sicher ist laut Google nur ein Kreis von 66 dp. Jetzt liegt es in
**zwei Ebenen** (`app_icon_hinten`, `app_icon_vorn`): Himmel, Berg und Wiese
laufen bis an jeden Rand, Wappen und Schild stehen etwas kleiner in der
Mitte (88 %). Die Form des Launchers ist damit der Rahmen. `app_icon.js
--vorschau` zeigt Squircle und Kreis. Build 5.

`tool/pixel/app_icon.js` legt es ab: Android klassisch und **adaptiv**
(ab Android 8 schneidet der Launcher es in seine Form), Web samt „maskable“, Favicon und 512 × 512 für den Store in
`docs/store/`. Damit ist das Flutter-Logo weg.
**Nicht am Handy geprüft**; ob der Kreis eines Launchers die Ecken des
Schilds schneidet, zeigt nur das Gerät.

## 11.11.2026, zuletzt: Vollbild am Handy

AktivesBrett: „ich will das game in full screen auf dem Handy haben“.
Statusleiste und Navigationsleiste sind weg (`SystemUiMode.immersiveSticky`
in `main.dart`); ein Wisch vom Rand holt sie kurz zurück. Build 3.
**Nicht am Handy geprüft.**

## 11.11.2026, danach: Feedback an Discord

AktivesBrett: eine Feedback-Funktion für die Testphase, „am besten
irgendwie bei uns auf dem Discord“. In einer Fragerunde entschieden:
[ADR-0101](../decisions/0101-feedback-an-discord.md).

| Was | Wie |
|---|---|
| **Einstieg** | eine kleine Sprechblase oben rechts, schwebend über **jeder** Seite, auch im Dungeon und im Tutorial |
| **Ablauf** | Tipp → Bild des Screens (ohne die Blase) → Blatt: 🐞 Bug / 💡 Idee / 🤔 Unklar/nervt, „Was ist passiert?“, Vorschau mit X, Hinweis, „Senden“ erst mit Kategorie und Text |
| **Danach** | Blatt zu, „Danke, ist angekommen 🙌“; bei Fehler bleibt es offen samt Text |
| **Mit** | App-Version und Build, Gerät, Android-Version, Screen, Spielername, Level, Zeit |
| **Wohin** | Discord-Webhook, Embed plus Bild; URL aus `feedback.json` (gitignored) |

Drei neue Pakete: `http`, `device_info_plus`, `package_info_plus`. Die
Release-APK bekommt `INTERNET`. App 1159 (vorher 1150), Startseite und
Blatt in 390 × 844 gerendert. **Nicht am Handy, nicht an Discord gesendet**
— dafür fehlt noch die Webhook-URL.

### Offen

- ~~Webhook anlegen~~ — liegt bei AktivesBrett als `feedback.json`; ein Feedback aus der APK ist im Discord angekommen (11.11.). **Frederik braucht die Datei auch**, das Repo hat sie nicht.
- **Die Web-Fassung bleibt ohne** (AktivesBrett, 11.11.): Dort läge die URL offen in der Seite; der Knopf meldet „nicht eingerichtet“.
- Datenschutzerklärung für den Store: Gerät, Name, Level und Screenshot
  gehen an Discord.

## 11.11.2026: Kreise und Zeichen fast bis an den Rand

AktivesBrett: „die bilder in den icons noch größer … ohne dabei die kästen
wo sie drinn sind auch zu vergrößern … fast bis an den Rand … die bilder
darin zu zentrieren“.

| Was | Wie |
|---|---|
| **Kreise** | oben 78 statt 72, unten 70 statt 64 — genau um den Innenabstand der Holzleisten, die **gleich hoch bleiben** (`_leisteInnen` 5/2 → 1/0) |
| **Zeichen** | bis 80 % des Kreises statt 64 %, höchstens bis 0,85 der halben Breite (vorher 0,78; das Pergament endet bei 0,875) |
| **Mitte** | Statistik, Laden, Fähigkeiten, Ausrüstung und Charakter waren um 1 bis 4 Bildpunkte versetzt und sind jetzt mittig (`tool/pixel/mittig.js`); die Reichweiten neu gemessen |

App-Tests grün. Startseite in 390 × 844 gerendert und angesehen (Ersatzschrift).
**Nicht am Handy.**

## 10.11.2026, danach: das Charakter-Zeichen

AktivesBrett schickte ein Profilbild als Vorbild, dann: „nicht den
charakter so zeichnen, einfach nur die silhouette“. Kopf und Schultern als
**goldene Silhouette** mit rundem Glanz oben links
(`tool/pixel/kreis_charakter.px.js`), statt des Helms aus Raven. **Damit
ist kein Kreis der Startseite mehr fremd**; `tool/kreis_zeichen.py` ist
gelöscht. Abgenommen. **Nicht in der laufenden App, nicht am Handy.**

## 10.11.2026: das Ausrüstungs-Zeichen, die Kreise ohne Namen

AktivesBrett: „mach als nächstes ausrüstung neu“, gewählt aus vier
Vorschlägen: ein **Plattenharnisch** von vorn mit Goldwappen und rotem
Stein, Gürtel, Schurz und Schultern aus drei abfallenden Lagen
(`tool/pixel/kreis_ausruestung.px.js`). Die ersten Schultern („wie
Turbinen“) waren verworfen. Er ersetzt den Rucksack;
`tool/kreis_zeichen.py` zeichnet nur noch den Helm.

Danach: „mach den Text bei den icons weg und mach die bitte größer“. Die
acht Kreise der Startseite tragen **keinen Namen mehr**, nur der Vorleser
hört ihn; dafür sind sie größer — oben 72 statt 56, unten 64 statt 50.
**Das nimmt den Entscheid vom 24.10. zurück** (Namen wieder ein, wegen der
Intuitivität); ob Neue die Kreise ohne Wort erkennen, ist nicht geprüft.
Im Browser werden die großen Kreise jetzt auch bei einfacher Dichte hart
gezeichnet. App-Tests grün (ein Test prüft jetzt, dass kein Name mehr
unter dem Kreis steht). **Nicht gerendert, nicht am Handy.**

## 08.11.2026, zuletzt: das Fähigkeiten-Zeichen

AktivesBrett: „mach bitte ein neues icon woran man sofort erkennt das es
sich dabei um fähigkeiten handelt“ — nach seinem Vorbild „ein schräges
Buch mit Feuer drauf“. Ein blaues Zauberbuch mit goldenem Rücken samt
zwei Bünden, Goldrahmen im Deckel, Eckbeschlägen, Lesezeichen und dickem
Seitenblock; in der Mitte ein Goldsiegel mit Flamme, von Ranken gehalten
(`tool/pixel/kreis_faehigkeiten.px.js`). Runenstein und Hand mit Feuerball
waren verworfen. `tool/kreis_zeichen.py` zeichnet den Kreis nicht mehr.
Abgenommen. **Nicht in der laufenden App, nicht am Handy.**

## 10.11.2026: Play-Store-Vorbereitung beginnt

Ziel 9 wird jetzt abgearbeitet ([`play-store.md`](../vorlagen/play-store.md)).
Der geschlossene Test mit zwölf Testern ist der erste Schritt; ein neues
Datum steht noch aus (frühestens Mitte Dezember öffentlich).

| Was | Wie |
|---|---|
| **Konto** | Zahlung, Identität und Händlerstatus erledigt (Frederik) |
| **Startsymbol** | ~~Frederiks Bild (ChatGPT)~~ — am 12.11. verworfen, es gilt AktivesBretts Zeichnung mit pxl (Eintrag vom 11.11.) |
| **Impressum, Datenschutz** | `web/impressum.html`, `web/datenschutz.html` — mit Adresse und E-Mail, Gegenlesen steht aus |
| **Info-Blatt** | Zeichen oben im Charakter: Datenschutz, Gesundheit, Lizenzen (`info_blatt.dart`) |

**Regel von Frederik:** Das Prüfen am Handy läuft bei jeder Änderung und
wird nicht mehr in `state.md` vermerkt.

App 1154 (vorher 1150 laut Kopf, `test/info_blatt_test.dart` bringt 4).
**Danach am selben Tag:** `cmdline-tools` installiert, Upload-Schlüssel
erzeugt, der Release-Build (`.aab`, 58,7 MB) ist damit signiert.
**Offen:** Tester, App-Name, Play-Console-Eintrag, Erinnerung ja oder nein.

## 08.11.2026, danach: das Laden-Zeichen

Ein praller Lederbeutel voller Gold mit goldener Kordel, davor eine
stehende Münze mit Krone und ein Stapel (`tool/pixel/kreis_laden.px.js`).
Gefragt, ob ein Einkaufswagen oder ein Ladenstand besser wäre:
**der Beutel bleibt** — der Wagen passt nicht ins Fantasy-Bild, der Stand
war bis zum 28.10. schon da. `tool/kreis_zeichen.py` zeichnet den Laden
nicht mehr. Abgenommen. **Nicht in der laufenden App, nicht am Handy.**

## 08.11.2026: das Statistik-Zeichen

AktivesBrett: „Fangen wir erstmal mit dem Statistik icon an … mit einem
Wiedererkennungswert von anderen Spielen“. Nach einem Sechseck wie die
Werte-Übersicht in Sportspielen gewählt: **drei Balken, die steigen, und ein
goldener Pfeil darüber** (`tool/pixel/kreis_statistik.px.js`). Die Spitze ist
ein rechter Winkel, Pixel für Pixel gesetzt und spiegelgleich zur Diagonale,
auf der das letzte Stück des Schafts liegt. `tool/kreis_zeichen.py` zeichnet
den Kreis nicht mehr; die Reichweite stieg auf 1,18. Abgenommen. **Nicht in
der laufenden App, nicht am Handy.**

## 08.11.2026: Angriffsschaden und Fähigkeitsstärke

Frederik, Level 30: „Jetzt hab ich zwar massig Mana aber keinen
Schaden.“ Gewünscht: wie das Item-System von LoL. Vorlage
[`skalierung.md`](../vorlagen/skalierung.md) durchgesprochen und
abgenommen, gebaut **vor dem Teststart**:
[ADR-0100](../decisions/0100-angriffsschaden-und-faehigkeitsstaerke.md).

| Was | Wie |
|---|---|
| **Geist** | steigert die Fähigkeitsstärke (13 bis 20, wie der Angriff), nicht mehr Mana |
| **Fähigkeiten** | 13 physisch, 14 Magie, Zehrung/Glutspur/Steinschlag gemischt; Heilung und Schutz wachsen mit der Fähigkeitsstärke |
| **Mana und Tempo** | aus dem Level und der Ausrüstung |
| **Ausrüstung** | Fähigkeitsstärke, Manaregeneration, Abklingzeit (nur die teuersten Ringe); Energie heißt Mana |
| **Zauberwaffen** | ein Stab schlägt mit dem Geist; vier neue, einer je Seltenheit — **Bilder sind umgefärbte Platzhalter** |
| **Anzeige** | Charakter mit vier Werten, das Blatt sagt „Skaliert mit“ |

Gemessen (`pit_sim skalierung`, Tag 30, Stufe 24): Körper mit Klinge
75 %, Geist mit Stab und Magie 83 %. **Ohne die Stäbe lag Geist immer
hinten** — den Lauf entscheidet der Grundangriff.

### Offen

- ~~Eigene Bilder für die vier Stäbe~~ — die Stäbe tragen den **Zauberstab** (`tool/pixel/zauberstab.px.js`), nur der Kristall hat je Seltenheit eine andere Farbe. **Offen:** ihre vier Züge (Fähigkeitsbilder) und die Figur tragen noch umgefärbte Platzhalter des Kriegsstabs.
- Alte Stände: Wer Körper hat und Magie trägt, wird schwächer.
- Ob die Grenzen der Heilung (0,75 bis 1,5) passen, ist nicht gespielt.
- **AktivesBrett hat ADR-0100 nicht gesehen** — seine zwölf Fähigkeiten sind eingeteilt, ohne dass er gefragt wurde.
- Nicht am Handy.

## 08.11.2026: Tutorial-Feinschliff vor dem Hochladen

Frederik: „ich will das Tutorial heute perfekt haben das wir danach
hochladen können“. **Ziel 9 hält den 20.11. nicht mehr**: Das Konto
steht, der geschlossene Test läuft noch nicht — vierzehn Tage Test plus
Googles Prüfungen ergeben frühestens Anfang Dezember. Ein neues Datum
steht noch nicht in `ziele.md`. Erst Tutorial, dann Store-Technik.

Das ganze Tutorial Screen für Screen gerendert, Übergänge als
Zwischenbilder alle 50 ms.

| Was | Wie |
|---|---|
| **Nichts verschiebt sich** | jedes Element hat seinen Platz vom ersten Bild an und blendet nur ein — Mentor, Leisten, Kreise, Zeilen; die Leisten reservieren ihren Platz, auch unsichtbar; der erste Screen steht von oben statt mittig, sonst sprang der Mentor um 70 Punkte |
| **Der Satz wechselt, der Kasten bleibt** | bis dahin verschwand der ganze Kasten des Mentors kurz |
| **Das Licht folgt seinem Ziel** | wandert mit (die Fähigkeiten nach der ersten Seite standen im Dunkeln), kommt erst, wenn das Ziel steht, ist nie heller als das Ziel sichtbar; der Schleier flackert zwischen zwei Schritten nicht mehr |
| **Raster** | bei Kacheln läuft das Licht nicht mehr auf die Nachbarn (`eng`); in der Platzreihe der Fähigkeiten liegt nur der eine Platz im Licht |
| **Dungeon** | der Eingang baut sich der Reihe nach auf, im Tutorial ohne Schlüssel und Blitz; nach dem ersten Sieg keine Schlüsselfrage; der Mentor sagt nur „Deine erste Beute! Leg sie an.“ |
| **Laden** | der Punkt sitzt auf „Kaufen“, das Angebot bleibt im Licht |
| **Zurück** | nach dem Kauf und nach dem Sperren: „Zurück zur Startseite!“, der Pfeil trägt den Punkt |
| **Ins Bild** | was der Mentor zeigt, rollt in einer Liste ins Bild — „Sperren“ stand halb unter dem Rand |
| **Lagerfeuer** | erst nach dem Tutorial (Frederik) |

App 1146 (vorher 1145). **Nicht am Handy.**

### Offen

- **Neues Datum für Ziel 9.**
- Die Hand des Geister-Steuerkreuzes wandert im ersten Lauf kurz über den Helden.
- Im Beute-Dialog bricht „an.“ allein in die zweite Zeile.
- Das Blatt eines Stücks deckt den Mentor halb zu — so gelassen (Frederik).
- **AktivesBrett hat es nicht gesehen.**

## 07.11.2026: der Ladebildschirm (#135)

Issue #135 (AktivesBrett): „Ein Bild das sich bewegt und eine Progress
bar“. Frederik dazu: Beim Start der Web-Fassung steht ein **weißer
Bildschirm**, und im Dungeon laufen erst **Vierecke**, bevor die Bilder
kommen.

| Was | Wie |
|---|---|
| **Web-Start** | Lederfarbe ab dem ersten Moment; die Figur mit Startausrüstung läuft über einen ziehenden Boden, Holzbalken, ein Tipp (`web/index.html`). Der Balken springt an drei echten Stufen (App geladen, Engine bereit, App läuft, `web/flutter_bootstrap.js`) und kriecht dazwischen; beim ersten Bild der App blendet er aus |
| **Dungeon** | die gut 30 Bilder wurden **nach** dem Start des Laufs **nacheinander** geladen, Uhr und Gegner liefen schon. Jetzt gleichzeitig und **vorher** (`grubeVorladen`); dauert es länger als 0,18 s, steht der Ladebildschirm mit der eigenen Ausrüstung da, der Balken zählt die Bilder |
| **Tipps** | 14 Sätze in `LadeTipps`, dieselben in `index.html` — ein Test hält beide gleich |

**Ohne Rückfrage entschieden:** Auf der Web-Seite trägt die Figur
Lederkappe, Lederwams und Übungsklinge — der Spielstand ist dort noch
nicht gelesen, nackt sah sie wie ein Fehler aus. Die Figur „läuft“ durch
Wippen und Neigen, echte Laufbilder gibt es nicht. Fehlt ein Bild oder
dauert es über 15 s, beginnt der Lauf trotzdem (mit Würfeln).

App 1135 (vorher 1129). Beide Bildschirme in 390 × 844 bzw. im
Headless-Chrome angesehen; der Release-Build startet im Browser und der
Ladebildschirm verschwindet. **Nicht am Handy.**

### Offen

- ~~Android zeigt beim Start das Systembild mit dem Flutter-Logo~~ — das Startsymbol steht seit dem 11.11.; ob das Startbild es zeigt, ist nicht geprüft.
- **AktivesBrett hat es nicht gesehen.**

## 07.11.2026, danach: der Rundgang am Ende des Tutorials

Frederik: „Vielleicht schickt man die User aber wenigstens nochmal zum
Shop und dann zum Laden dann vielleicht noch zum Abschluss de Tutorials
zu den Fähigkeiten dann haben wir alles einmal gezeigt“. In einer
Fragerunde gewählt, Vorschlag abgenommen („Ja find ich super“).

Nach der zweiten Gewohnheit (Schritt „Gebiete“) geht es dreimal weiter,
je mit einer kleinen Aufgabe:

| Station | Mentor | Aufgabe |
|---|---|---|
| **Laden** | „Gönn dir was im Laden!“ — dort „Das hier ist für dich.“ | etwas kaufen; **ein Angebot für höchstens 70 ist garantiert** (`DailyShop.mitMentorAngebot`), vorgewählt und mit Punkt. Reicht das Gold nicht: „Hak noch etwas ab, dann reicht dein Gold.“ |
| **Ausrüstung** | „Sperr dein Lieblingsstück.“ — dort „Tipp ein Stück an und sperr es.“ | ein Stück sperren; der Punkt sitzt auf dem ersten angelegten, im Blatt auf „Sperren“ |
| **Fähigkeiten** | „Ein Geschenk für dich! Probier es aus.“ — dort „Tausch Funkenstoß gegen dein Geschenk.“ | **Sammeln** anlegen; mit ihr ist das Tutorial vorbei, erst dann kommen die Schlösser |

**Das Geschenk** kommt über eine neue Errungenschaft **„Beim Händler“**
(ein Stück im Laden kaufen, `AchievementStats.boughtCount`). Sammeln
hing bis dahin an „Voll ausgerüstet“.

**Ohne Rückfrage entschieden:**

- **Wer schon zwei Etagen geschafft hat, macht keinen Rundgang**
  (`ErsterStart.rundgangVorbeiAb`) — sonst landeten bestehende Stände
  plötzlich im Laden.
- Das Sperren gilt auch als erledigt, wenn das Geschenk schon liegt:
  Ein Schloss lässt sich wieder öffnen, und die Zahl darf nur wachsen.
- Die gesperrten Plätze bei den Fähigkeiten (6, 10, Ultimate 15) bleiben
  im Tutorial stehen — Frederik: „das passt so“.

**Folgen für Stände:** Wer Sammeln über „Voll ausgerüstet“ hatte, aber
nie im Laden gekauft hat, verliert sie bis zum ersten Kauf. Die
Errungenschaften bringen 30 Erfahrung, 10 Gold und 5 Ruhm mehr.

App 1139 (vorher 1134), gear 140 (vorher 137). Startseite, Laden,
Ausrüstung und Fähigkeiten in 390 × 844 gerendert, Frederik hat sie
abgenommen. **Nicht am Handy.**

## 07.11.2026: Tutorial, der Einstieg in die Theorie

Weiter Screen für Screen. Frederik zum Einstieg nach dem Talentpunkt:
Mentor tiefer, die Frage sagt zu wenig, Namen in die Mitte, Pfeil und
gelber Punkt weg, „dafür einen Scheinwerfer“.

| Was | Wie |
|---|---|
| **Mentor** | direkt über der Wahl, beide mittig — wie auf der Startseite (ADR-0096) |
| **Frage** | „Was interessiert dich am meisten?“ statt „Womit fängst du an?“ |
| **Namen** | was man davon hat (`EinstiegNamen`): Deinen Kopf verstehen, Stärker und fitter werden, Die Welt verstehen, Besser mit Menschen — **nur im Einstieg**, sonst heißen die Gebiete weiter wie die Wurzeln |
| **Zeilen** | Name in der Mitte, kein Pfeil; Zeichen links, Preis rechts |
| **Licht** | kein gelber Punkt; ein warmer Schein unter der Wahl (`ScheinwerferLicht`), und **der Rand des Schleiers läuft überall weich aus** |
| **Buch** | **nur noch das Eselsohr rechts unten** — links liegt der Rücken, dort knickt keine Ecke um; zurück per Wisch |
| **Abfrage** | der Mentor **immer als Kopf im Kreis**, nicht mehr ganz beim Fragen; die eigene Figur ebenso (`CharacterKopf`, samt Helm) — damit ist auch die nackte Figur weg |
| **Aufstieg** | ohne „Im Kampf 4 % stärker“; der Talentpunkt mit dem Sechseck der Theorie; „+1 Fähigkeitsplatz“; Knopf mittig, „Weiter geht's“; **im Tutorial keine Vorschläge** für die nächste Seite |
| **Funkenstoß** | **im Tutorial von selbst angelegt**, die Feier sagt „Funkenstoß ist angelegt“; danach zeigt der Mentor auf der Startseite auf den Kreis: „Hier liegen deine Fähigkeiten.“ — ein Tipp, und es geht in den Dungeon. Danach fragt die Feier wieder |
| **Schlösser** | **bis zum Ende des Tutorials nichts mit Schloss** — Ei, Lagerfeuer, Statistik, Sammlung, Tagesdungeon kamen sonst mitten im Weg herein; die Statistik steht erst da, wenn sie offen ist |

**Ohne Rückfrage entschieden:** „Die Welt verstehen“ statt „Verstehen,
wie die Welt tickt“ — brach am Handy um. Der weiche Rand gilt für alle
Ziele im Tutorial; gerendert ist nur der Einstieg.

App 1134 (vorher 1129).
In 390 × 844 gerendert, Frederik hat ihn abgenommen. **Nicht am Handy.**

### Offen

- Der Weg ab dem Dungeon-Eingang.
- ~~**Ende des Tutorials** ist der Schritt „Gebiete“~~ — seit dem Rundgang (unten) ist es das angelegte Geschenk.
- `assets/Mentor/Mentor.png`, die ganze Figur, wird nirgends mehr gebraucht.

## 06.11.2026, ganz zuletzt: Grube und Statistik kommen erst beim Öffnen

Frederik: „mach das mit deferred laden“. Grube, Tagesgrube, Statistik,
Prototyp und Dorf werden per `deferred as` erst beim ersten Öffnen
geladen (`oeffneGeladen`, `lib/ui/spaeter_laden.dart`); scheitert es im
Browser ohne Netz, bleibt man stehen und sieht eine kurze Meldung.

| Release-Build Web | vorher | jetzt |
|---|---|---|
| `main.dart.js` | 3.957 KB (gzip 1.202 KB) | 3.627 KB (gzip 1.094 KB) |
| nachgeladen | — | 8 Teile, zusammen 354 KB |

**Ehrlich eingeordnet:** Das Startpaket ist rund 9 % kleiner. Den
größten Teil des Starts lädt ohnehin CanvasKit (die Grafik-Engine, mehrere
MB), daran ändert das nichts. Am Handy nicht gemessen.

Sechs Tests pumpten nach „Hinab“ einen Takt zu wenig
(`test/nachladen.dart`, `gotchas.md`). App 1129, unverändert.

## 06.11.2026, zuletzt: die Grube baut weniger neu

Frederik: „Wie könnten wir die App Performance mäßig optimieren“, danach:
„fang mit der Grube an“.

| Was | vorher | jetzt |
|---|---|---|
| Kopfzeile, Karte, Fähigkeitsknöpfe | in **jedem** Bild neu gebaut (60 oder 120 je Sekunde) | höchstens **30-mal** je Sekunde (`ActionGame.anzeige`), nach einem Tipp sofort (`meldeAnzeige`, `wirke`) |
| Karte oben links | baute sich **doppelt** (eigener Takt in der Kopfzeile) und malte jedes Feld einzeln | ein Takt; der Boden ist ein **fertiges Bild**, neu nur bei neuen Feldern (`MinimapFog.bodenBild`) |

Spielfeld, Erfahrungsbalken, Aufstieg, Wächtername und die Zeichen des
ersten Laufs laufen weiter in jedem Bild — sie sind Bewegung.

**Nicht gemessen**, weder am Rechner noch am Handy: Ob es spürbar ist,
zeigt erst `flutter run --profile` mit dem Overlay. Ob 30 Bilder je
Sekunde für Abklingzeit und Glanz der Knöpfe ruckeln, ebenso.

**Danach** (Frederik: „reicht nicht auch 2 Steine als Wand“): Steine
bekommt nur der Rand, zwei Felder breit; tiefer Fels ist eine dunkle
Fläche je Zeile (`FelsTiefe`). Rund ein Viertel aller Felder einer Grube.
Nur Darstellung. Frederik hat es lokal angesehen: „sieht gut aus“.

**Und** (Frederik: „warum laggt das tutorial so und die bücher
animation?“): Was ohne Ende läuft — Haustier, `Pulsieren`, gelber
Punkt, Dreieck des Mentors, Schleier —, malte ohne eigene Ebene die
ganze Seite in jedem Bild neu; im Buch malte jedes geschriebene Wort
das Papier mit seinen Fasern neu (`gotchas.md`). Jetzt je eine
`RepaintBoundary`, Papier und Text getrennt. **Lokal im Debug-Build
nicht wieder angesehen**; der Debug-Build im Browser ist ohnehin
deutlich langsamer als die ausgelieferte Fassung.

App 1129 (vorher 1120).

### Offen

- Grube und Statistik verzögert laden (`deferred as`) für den Web-Start.

## 06.11.2026, danach: Tutorial bis zum ersten Buch, der Reihe nach

Weiter Screen für Screen, jeder im Browser angesehen und abgenommen.

| Was | Wie |
|---|---|
| **Screen 2** | wie Screen 1: bis zum ersten Häkchen nur Mentor und „Heute“; der Zettel **pulsiert** golden (`Pulsieren`) |
| **„Heute“** | **ohne Schild**, überall: Doppelhaken, „0 / 1“ und die kleine Flamme der Tageskette sind weg; zu den Gewohnheiten führt ihr Kreis |
| **Gold** | nur, wo es gebraucht wird: auf Startseite und Gewohnheiten **nur kurz beim Abhaken** (`KurzesGold`), im Charakter gar nicht; Laden, Haustier, Verkauf, Dungeon bleiben |
| **Flammenfeier** | 5 statt 2,6 Sekunden |
| **Nach dem ersten Häkchen** | neuer Schritt: „Hier findest du alle Gewohnheiten, auch neue.“ — ein Dreieck ▼, **ein Tipp irgendwohin führt weiter** (`WeiterTipp`) |
| **Bis zur ersten Seite** | nur Gewohnheiten, Theorie und „Heute“ (`ErsterStart.zeigtWenig`); Level, Gold, Ei, Feuer, Laden, Statistik warten |
| **Theorie, erstes Öffnen** | der **Talentpunkt** groß in der Mitte, der Mentor: „Talentpunkte öffnen Seiten. Jedes Level bringt einen.“ — ein Tipp schickt ihn nach oben rechts, dann kommen die Bücher |
| **Der Reihe nach** | jeder Tutorial-Screen baut sich auf: Mentor, dann eins nach dem anderen, zuletzt Licht und Punkt (`DerReiheNach`); die Startseite steht auf einer **Bühne** (`Buehne`), damit nichts hinter Flamme und Errungenschaft entsteht |

**Ohne Rückfrage entschieden:** Die Hinweise (Gewohnheiten, Talentpunkt)
gelten **nur für die Sitzung** — wer vor der ersten Seite neu startet,
tippt sie noch einmal weg; der Spielstand bleibt, wie er ist. Gold fliegt
nicht zum Laden, sondern erscheint kurz: Den Kreis gibt es am Anfang
nicht. Den Kampf sieht im Theorie-Schritt, wer schon unten war.

**Beim Bauen gefunden:** Erschien nach dem ersten Häkchen das Ei vor
„Heute“, baute sich die Tafel neu, und der Stempel schlug nicht auf
(`gotchas.md`) — jetzt mit festem Schlüssel. Und der große Talentpunkt
stand über dem `Scaffold` ohne Textstil, also gelb unterstrichen.

App 1120 (vorher 1113). Die Regel „der Reihe nach“ steht in `CLAUDE.md`.
**Nicht am Handy.**

### Offen

- Die erste Seite und alles danach.
- Ob der Takt (0,32 s Mentor, 130 ms Abstand) am Handy richtig ist.
- **AktivesBrett hat es nicht gesehen.**

## 06.11.2026: Tutorial, Screen 1 — nur Mentor und Wahl

Frederik will das Tutorial „Screen für Screen“ durchgehen. Screen 1:
„Nur den Mentor und die Auswahl der Gewohnheiten anzeigen“, der Haken
beim Eigenen sei „buggy“, und die vier Zeichen darunter stünden „ohne
Aussage“.

| Was | Wie |
|---|---|
| **Am Anfang** | nur Mentor und Wahl vor dem Berg; obere Leiste, Level und Gold fahren mit der ersten Gewohnheit von oben herein (`EinblendLeiste(vonOben:)`) |
| **Etwas Eigenes** | die Vorschläge klappen weg; Feld mit „z. B. Gitarre üben“ statt „Wie heißt sie?“, darunter die Planke „Weiter“ — der Haken ist weg |
| **Das Gebiet** | eine eigene Frage: „Wobei hilft dir „Gitarre üben“?“, vier gleich hohe Kacheln mit Beispielen (Körper: Sport, Schlaf, Essen …); **ein Tipp legt an** |
| **Lange Namen** | die Frage bricht auf höchstens drei Zeilen um; am Handy mit 57 Zeichen geprüft |

**Ohne Rückfrage entschieden:** ein Pfeil zurück beim Namen (zu den
Vorschlägen) und bei der Frage (zum Namen); was im Feld steht, bleibt.
Die Beispiele sagen nicht, was ein Gebiet im Kampf bringt — das erklärt
der Mentor wie bisher am Ende.

App 1113 (vorher 1108); vier Tests der Startseite gingen von einem
leeren Stand mit Leiste aus und haben jetzt eine Gewohnheit. In
390 × 844 gerendert und im Browser angesehen, Frederik hat ihn
abgenommen. **Nicht am Handy.**

### Offen

- Screen 2 und folgende.
- **AktivesBrett hat es nicht gesehen.**

## 05.11.2026, zuletzt: der Frostreif

AktivesBrett schickte ein Foto: ein Ring aus geschliffenem Eis mit blauem
Diamanten. Neu mit pxl (`tool/pixel/frostreif.px.js`): breiter Reif mit
Sternfacetten und körnigem Rand, sichtbare Innenwand, ein in den Reif
eingelassener Brillant mit schmalem Silberrand, darum Schneeflocken, Splitter
und ein Hauch aus einzelnen Pixeln. Ringe zeigen sich nicht auf der Figur.
Das Bild ist abgenommen. **Nicht in der laufenden App, nicht am Handy.**

## 05.11.2026, danach: die Sichel auf der Figur ist das Ladenbild

AktivesBrett: „als item sieht die richtig geil aus aber live an dem charakter
ist die noch ziemlich arsch“ und „der griff ist doch da kürzer und die klinge
runder und länger“. Die Fassung auf der Figur rechnet jetzt alle Punkte aus dem
Ladenbild (`tool/pixel/blutsichel.px.js`, `hin` und `zurueck`), verkleinert und
um 22° aufgerichtet, sonst bliebe neben dem Arm kein Platz. Auf der Figur mit dem
Vampirset angesehen. **Nicht in der laufenden App, nicht am Handy.**

## 05.11.2026: die Schattenstiefel auf der Figur

AktivesBrett: „schuhe sind ausgerüstet aber sie haben keinen optische
veränderung“. Schuhe liegen jetzt als Platz auf der Figur, über der Rüstung und
unter der Waffe; `tool/pixel/schattenstiefel.px.js` zeichnet die Fassung von
vorn. Auf der Figur mit dem Vampirset angesehen. **Nicht in der laufenden App,
nicht am Handy.**

### Offen

- **Die übrigen neun Schuhe haben kein Bild auf der Figur**, die Füsse bleiben
  dort frei; `character_figure_test.dart` nimmt Schuhe deshalb aus.

## 05.11.2026, danach: gesperrt, aber zu sehen

Frederik am 04.11.: „wenn man die Sachen schon sieht, aber sie halt mit so
einem Schloss gesperrt sind“. Was nach ADR-0098 auf ein Level wartet, steht
jetzt grau mit Schloss und Level da, sobald nur noch das Level fehlt;
ein Tipp öffnet die Level-Roadmap.

| Was | Schloss bis |
|---|---|
| Lagerfeuer auf der Startseite | 3 |
| Tagesdungeon im Eingang | 4 |
| Ei auf der Startseite (mit der ersten Gewohnheit) | 5 |
| Kreis Statistik (mit dem ersten Häkchen) | 7 |
| Knopf zur Sammlung | 10 |

Neu: `GesperrtBisLevel`, `ErsterStart.istGesperrt` und `bereichGesperrt`.
Die `zeigt…`-Felder bleiben, was **offen** ist — der Streifen der Dailies
und die Frage nach dem geschafften Tag hören weiter darauf. App 1108
(vorher 1106). Startseite in 390 × 844 gerendert und angesehen, Frederik
hat sie abgenommen. **Nicht am Handy.**

### Offen

- Beim Knopf zur Sammlung verdeckt das Schloss das Zeichen fast ganz.
- **AktivesBrett hat es nicht gesehen.**

## 05.11.2026: die Tastatur schiebt nicht mehr alles hoch

Frederik: „irgendwie sind alle texteingabefelder buggy aufm handy weil durch
das hochsliden der tastatur alles hochslidet und man nicht sieht was man
eingibt“ — Haustiername, eigene Gewohnheit und so weiter.

**Doppelt geschoben:** Chrome auf Android schiebt die ganze Seite hoch, um das
Feld zu zeigen, und Flutter rückt den Inhalt zusätzlich um die Höhe der
Tastatur nach oben. Jetzt wird die Seite kleiner statt verschoben
(`interactive-widget=resizes-content`, `web/index.html`), und nur Flutter
rückt. Flutter ersetzt das Viewport-Tag beim Start; ein kleines Skript hängt
den Wert an Flutters Tag an. Im Release-Build per Chrome geprüft, dass der
Wert am Ende dasteht. **Nicht am Handy** — nur dort zeigt sich, ob es hilft.

### Offen

- Safari auf dem iPhone kennt den Wert nicht; dort ändert sich nichts.
- Die Android-App betrifft es nicht, nur die Web-Fassung.

## 04.11.2026, zuletzt: eigene Sprites, und der Rahmen auf Gehrung

Frederik: „Ich würde gerne alle externen Sprites ersetzen durch eigene“ —
mit einer Liste zum Abhaken: [`eigene-sprites.md`](../vorlagen/eigene-sprites.md)
(139 fremde Bilder in zwölf Bereichen). Gezeichnet wird mit **pxl**
([claude-pxl](https://github.com/crsolver/claude-pxl), MIT), installiert auf
Frederiks Rechner unter `~/.claude/skills/pxl-pixel-art`; die Quellen liegen
unter `tool/pixel/`.

| Was | Wie | PR |
|---|---|---|
| **Kreis Gewohnheiten** | Quest-Rolle mit Haken | #189, gemergt |
| **Langbogen** | Wurzelbogen aus verwachsenem Holz, Geisterknospe; Quelle mit Schuss-Animation (20 Bilder), im Spiel nur das stehende Bild | #190 |
| **Buch der Theorie** | Foliant mit dem Talentbaum (war Frederiks Zeichnung) | #190 |
| **Kreis Kampf** | eigene Schwerter, breit, kühler Stahl | #190 |
| **Der Rahmen** | **gemalt auf Gehrung statt gedehnt**, vier Arten: Holz, Ranken, Eisen, Messing ([ADR-0099](../decisions/0099-rahmen-auf-gehrung.md)) | #190 |
| **Planke, Knopf, Seil, Balken** | ebenfalls gemalt, „aus einem Guss“ — `assets/UI/Holz/` ist gelöscht, vom UI-Paket ist nichts mehr im Spiel | #190 |

**Neue Regeln, von Frederik:** Jedes Bild hat 64 × 64 Pixel. Und: **erst
zeigen, auf sein Okay warten, dann einbauen.**

App 1106 (vorher 1090). Startseite, Theorie, Charakter, Dungeon-Eingang
und Aufstiegsfeier in 390 × 844 gerendert und angesehen. **Nicht am Handy.**

### Offen

- Die Figur trägt den alten Langbogen; `Langbogen.png` und
  `CharacterButton.png` liegen ungenutzt.
- Herkunft klären: Grundfigur, Gold, ButtonBG, Berg, Bibliothek, Mentor.
- **AktivesBrett hat ADR-0099 und die Liste nicht gesehen.** pxl hat er
  schon: Er hat parallel das Vampirset neu gezeichnet (#191–#194, unten).

## 04.11.2026, zum Schluss: die Blutsichel

Neu mit pxl (`tool/pixel/blutsichel.px.js`), dunkler Stahl, Ausrichtung wie bisher: Griff unten
links, die Klinge biegt sich nach rechts. Glühende Schneide, Runen, Dornen, Flügelhaut
darunter, Parierstange aus zwei Flügeln um einen Stein, Blut, das an der Schneide herabläuft.
Auf der Figur steht sie höher als bisher, sonst verschwand der Griff im Mantel.
Damit ist das ganze Vampirset neu. Nicht in der laufenden App, nicht am Handy.

## 04.11.2026, ganz zuletzt: die Schattenstiefel

Neu mit pxl (`tool/pixel/schattenstiefel.px.js`), passend zu Haube und Mantel:
ein Paar in der Ausrichtung der Festen Stiefel, mit Flügelplatte um einen Stein,
zwei Spitzen am offenen Kragen, Kralle an der Kappe und Sporn. Schuhe zeigen sich nicht auf
der Figur, es gibt also nur das Ladenbild. Nicht in der laufenden App, nicht am
Handy.

## 04.11.2026, zuletzt: der Nachtmantel passt zur Haube

AktivesBrett: „mach mal die rüstung, also den brustteil, passend“. Neu mit pxl
(`tool/pixel/nachtmantel.px.js`): vorn ein Harnisch mit Stirnband-Linie und
Fledermaus um einen Stein, hinten Flügel als Mantel, Krallen auf den Schultern.
Eigene Fassung auf der Figur statt des umgefärbten Lederwamses;
`tool/item_icons.py` zeichnet ihn nicht mehr. Nicht in der laufenden App, nicht
am Handy.

## 04.11.2026, danach: die Fledermaushaube ist eine Fledermaus

AktivesBrett: „schau dir mal bitte die vampierrüstung im spiel an. Kannst du
den Helm einfach mal neu machen, sodass er geil wird“. Neu gezeichnet mit pxl
(`tool/pixel/fledermaushaube.px.js`), die Hälfte gespiegelt: hohe Ohren,
Flügel an den Wangen, Stirnband mit Grat, glühende Augen, Fangzähne. Farben
aus Nachtmantel und Blutsichel.

**Ohne Rückfrage entschieden:** Die Figur trägt eine eigene kleine Fassung mit
freiem Gesicht statt der umgefärbten Lederkappe, sonst sähen Laden und Figur
verschieden aus. `tool/item_icons.py` zeichnet die Haube nicht mehr, sonst
überschriebe es sie.

pxl vergrößert nur seine Vorschau; dafür gibt es `tool/pixel/vergroessern.js`.
Bilder angesehen, auch auf der Figur mit Nachtmantel. **Nicht in der laufenden
App, nicht am Handy.** Frederik hat sie nicht gesehen.

## 04.11.2026: die Level-Roadmap

Frederik: „so eine Art Level Roadmap … Das man sieht was z.B. beim nächsten
Levelup passiert und bestimmte Bereiche auch erst mit einem bestimmten Level
freigeschalten werden. z.B. Haustiere erst ab Level 5“. In einer Fragerunde,
viermal wie empfohlen: [ADR-0098](../decisions/0098-level-roadmap.md).

| Level | geht auf | ein fleißiger Spieler, etwa |
|---|---|---|
| 3 | Lagerfeuer (Truhe, Dailies, „Morgen zuerst“) | Tag 2 |
| 4 | Tagesdungeon | Tag 3 |
| 5 | Haustier | Tag 4 |
| 7 | Statistik | Tag 6 |
| 10 | Sammlung samt Errungenschaften | Tag 11 |

| Was | Wie |
|---|---|
| **Roadmap** | ein Tipp auf den Level-Ring: Erfahrung bis zum nächsten Level, „+1 Talentpunkt, +4 % Kraft je Level“, darunter die Meilensteine — erreicht mit Haken, der nächste golden, spätere mit Schloss |
| **Feier** | nennt, was aufgeht („Haustier ist offen“, neuer Rahmen, Ultimate), darunter blass das nächste Ziel |
| **Mentor-Weg** | unverändert an Taten |
| **Alte Stände** | behalten Ei, Lagerfeuer und Tagesdungeon, wenn sie sie schon benutzt haben |

**Ohne Rückfrage entschieden:** Statistik und Sammlung werden **nicht**
behalten — sie halten nichts, was jemand besitzt, und es gibt keine Spur,
dass jemand sie geöffnet hat. Die Frage „Morgen zuerst“ nach dem
geschafften Tag gehört zum Feuer und wartet mit ihm. Der Tooltip am Ring ist
weg, sein Satz steht oben in der Roadmap.

App 1090 (vorher 1079), progression 58 (vorher 52). Elf Tests gingen von
Level 1 mit Feuer, Tagesdungeon oder Sammlung aus und stehen jetzt höher.
Roadmap und Feier in 390 × 844 gerendert und angesehen. **Nicht am Handy.**

### Offen

- **Tester unter Level 7 oder 10 verlieren Statistik bzw. Sammlung**, bis sie
  dort sind — und Errungenschaften sind bis Level 10 nicht anzusehen.
- Die Truhe der ersten ein, zwei Tage fällt weg; `runway_sim` zählt es nicht.
- **Nach Level 15 hat die Roadmap nur Rahmen** — eigene Runde.
- **AktivesBrett hat ADR-0098 nicht gesehen.**

## 03.11.2026, zuletzt: der Mentor hat ein Gesicht

Frederik schickte die Figur: ein alter Zauberer mit Kapuze, weißem Bart und
Stab, Pixelart mit durchsichtigem Grund. Sie ersetzt den Platzhalter-Kopf.

| Wo | Was |
|---|---|
| **Kreis neben jedem Satz** | sein Kopf (`assets/Mentor/Mentor_Kopf.png`, 256 × 256, aus dem Bild geschnitten) |
| **Wo er abfragt** | über der Frage steht er ganz (`assets/Mentor/Mentor.png`, auf 477 × 520 verkleinert) |

Startseite und Abfrage in 390 × 844 gerendert und angesehen. **Nicht am
Handy.** Die Herkunft: Frederiks Datei vom 03.11.

## 03.11.2026, spät: die Theorie in der Bibliothek

Frederik, mit einem Bild (Bibliothek in Pixelart): Hintergrund für die
Theorie, ein richtiges Buch, danach fragt der Mentor ab. Drei Rückfragen,
alle wie empfohlen: [ADR-0097](../decisions/0097-theorie-in-der-bibliothek.md).

| Was | Wie |
|---|---|
| **Hintergrund** | die Bibliothek hinter Baum, Buch, Fragen und Ergebnis (`assets/UI/Bibliothek.jpg`, aus Frederiks Bild auf 880 × 880 verkleinert) |
| **Buch** | klappt auf, beim Zurück und nach der letzten Seite zu; Deckel mit Titel und Zeichen |
| **Blättern** | kein „Weiter“, keine Striche: Eselsohr unten in der Richtung, darunter „1 / 3“ mit Wisch-Zeichen |
| **Rand** | links die Kanten des Gelesenen, rechts die des Restes |
| **Abfragen** | der Mentor oben mit der Frage, Antworten als Holzknöpfe; ein Tipp wählt, „Antworten“ zählt; die eigene Figur sagt es, der Mentor antwortet mit Urteil, richtiger Antwort und Erklärung |
| **Rätsel** | stellt der Mentor vor dem Buch, dann „Buch öffnen“ |
| **Oben** | kein Balken, keine Kopfzeile, nur der Zurück-Pfeil |

**Ohne Rückfrage entschieden:** Der Mentor nennt bei „Nicht ganz.“ die
richtige Antwort. Das Eselsohr links erscheint ab Seite 2. Die Ergebnisseite
liegt in einer Holzkarte. `RundenBalken`, `AntwortLeiste` und `QuestionCard`
sind gelöscht.

App 1079 (vorher 1077). Baum, Buch zu, halb offen, offen, mitten im
Umblättern, Rätsel, gewählt, falsch, richtig, zweite Runde und Ergebnis in
390 × 844 gerendert und angesehen. **Nicht am Handy, nicht gehört.** Baut auf
PR #184 auf.

### Offen

- Ob zwei Tipps je Antwort auf Dauer stören.
- **AktivesBrett hat ADR-0097 nicht gesehen** — die Buchseite vom 23.10. war seine.

## 03.11.2026, abends: Tutorialscreen 1 (#183)

Frederik, Issue #183 mit Skizze. Zwei Rückfragen, beide wie empfohlen:
[ADR-0096](../decisions/0096-mentor-oben-gebiete-am-ende.md).

| Was | Wie |
|---|---|
| **Mentor** | **immer oben**, im Fluss statt schwebend — auf allen vier Orten; auf der Startseite direkt über der Karte, beide mittig |
| **Erste Karte** | keine Überschrift, „Freund anrufen“ weg, keine Kampfwert-Zeichen, Plus grün |
| **„Etwas Eigenes“** | eine Zeile wie die Vorschläge; ein Tipp öffnet das Feld, der Haken zum Anlegen ist ein grüner Kreis |
| **„Ich habe schon einen Stand“** | weg; eingefügt wird im Charakter (ab Level 2) |
| **Animation** | erst der Mentor, dann fliegen die Zeilen nacheinander von unten herein |
| **Gebiete** | neuer letzter Schritt nach dem ersten Sieg: „Gewohnheiten füllen ihr Gebiet, jedes stärkt im Kampf. Leg eine zweite an!“, Gewohnheiten im Licht — bis zwei Gewohnheiten liefen |

**Ohne Rückfrage entschieden:** Die Zeilen fliegen von unten, nicht von der
Seite — von rechts ragten sie über den Rand der Karte. Der Kasten liegt als
**Begleiter** im Licht: Er zieht allein keinen Schleier auf. Wer schon zwei
Gewohnheiten hat, hört den letzten Satz nicht.

App 1077 (vorher 1074). Leerer Start (mitten im Hereinfliegen und fertig),
„Etwas Eigenes“ offen, der Gebiete-Schritt und der Baum in 390 × 844
gerendert und angesehen. **Nicht am Handy.**

### Offen

- Wer umzieht, braucht jetzt Level 2, um einen Stand einzufügen.
- Ob der Gebiete-Satz zwölf Wörter lang sein darf (ADR-0095 sagt ein paar).
- **AktivesBrett hat ADR-0096 nicht gesehen.**

## 03.11.2026: Konzept „Zufriedenheit“, noch nicht gebaut

Frederik: „Zufriedenheit fehlt: Statistiken überarbeiten,
Wochenrückblick am Montag … wieviel Minuten/Stunden man was gemacht hat
… lass das aber erst konzipieren“. In zwei Fragerunden entschieden:
[`zufriedenheit.md`](../vorlagen/zufriedenheit.md).

| Frage | Entschieden |
|---|---|
| Woher die Minuten? | **jede Gewohnheit bekommt eine geschätzte Dauer**, die keine Zahl im Spiel erzeugt |
| Vergleich mit sinnlosen Tätigkeiten? | **in Einheiten** („so lang wie 4 Folgen einer Serie“), keine Statistik über andere |
| Prozent gegen andere? | **bis zum Server keine**, stattdessen Aussagen aus Studien — gegen Claudes Empfehlung (warten) |
| Kampf gegen dich vor 7 Tagen? | **später**, eigene Runde |
| Wochenrückblick? | **montags beim ersten Öffnen** von selbst |
| Statistik? | **weniger, aber klarer**, dazu Belege aus Studien |

**Die Quellen in der Vorlage sind aus dem Gedächtnis** und vor dem Bau
nachzuschlagen. Offen: welche drei Zahlen oben in der Statistik stehen
und ob das Level ab jetzt täglich mitgeschrieben wird. **AktivesBrett
hat es nicht gesehen.**

## 03.11.2026: drei Vorschläge, eine Zeile je Vorschlag

Frederik: „bei dem Tutorial gerne nur 3 Gewohnheiten vorschlagen und die
eigene. In der Mitte des Screens und eine Gewohnheit in einer Zeile …
Das soll bei der Theorie dann genauso sein, dass einem 3 Lektionen
vorgeschlagen werden + die Möglichkeit den Baum selber zu erkunden“.
Gebaut ohne Fragerunde.

| Was | Wie |
|---|---|
| **Erste Gewohnheit** | drei Zeilen statt sechs Chips: Zwei Minuten lesen (Geist), Spazieren gehen (Körper), Freund anrufen (Gesellschaft); darunter „Etwas Eigenes“ als vierte Zeile; 18 statt 12 Punkte |
| **Lage** | die Karte steht mittig auf der Startseite, solange sie fragt |
| **Theorie** | solange die erste Seite fehlt, statt des Baums „Womit fängst du an?“: drei Seiten groß untereinander, darunter „Baum selbst erkunden“ |
| **Licht** | die ganze Wahl liegt im Scheinwerfer, der gelbe Punkt oben rechts |

**Ohne Rückfrage entschieden:**

- **Drei Gebiete bei den Gewohnheiten**, damit die Wahl auch eine
  zwischen Kampfwerten ist. Bett machen, Liegestütze, Wasser und
  Aufräumen sind weg.
- **Am Anfang kämen in der Theorie nur zwei Vorschläge** (Grundlagen und
  ein neues Gebiet). Für den Einstieg füllt `vorschlaege(auffuellen:)`
  mit weiteren unberührten Gebieten auf drei auf; sonst bleibt alles,
  wie es war. Alle drei kosten den einen Startpunkt.
- **„Baum selbst erkunden“ gilt für diesen Besuch.** Wer zurückkommt und
  noch nichts gelesen hat, sieht die Wahl wieder.

**Beim Bauen gefunden — ein Fehler aus ADR-0095:** Fiel ein Ziel des
Scheinwerfers aus dem Baum, wollte der Schleier es beim Malen noch
ausmessen („inactive element“), weil es sich erst in `dispose`
abmeldete. Jetzt meldet es sich in `deactivate` ab.

App 1074 (vorher 1072), theory 219 (vorher 218). Startseite und
Theorie in 390 × 844 gerendert und angesehen. **Nicht am Handy.**

### Offen

- Ob drei Gebiete als Seiten am Anfang (Geist, Körper, Wissenschaft)
  „Lektionen“ genug sind — es sind die Einführungen der Wurzeln.
- **AktivesBrett hat es nicht gesehen.**

## 02.11.2026, danach: das Tutorial zeigt, statt zu erklären

Frederik: „Tutorial weiterausarbeiten (weniger anzeigen, mehr Visualisieren wo
was hingeht) … ein gelber Punkt … Spotlight Effekt“. In einer Fragerunde
entschieden, viermal wie empfohlen:
[ADR-0095](../decisions/0095-tutorial-zeigt-statt-erklaert.md).

| Was | Wie |
|---|---|
| **Scheinwerfer** | dunkler Schleier, nur das Ziel liegt im Licht; **sperrt nichts** |
| **Gelber Punkt** | pulsiert oben rechts am Ziel, an allen vier Orten; der Goldring ist weg |
| **Mentor** | ein paar Wörter: „Geschafft? Hak es ab!“, „Lies deine erste Seite.“, „Ab in den Dungeon!“ |
| **Untere Leiste** | fehlt, bis ihr erster Kreis kommt, dann fährt sie von unten herein |

**Ohne Rückfrage entschieden:** Bei den Fähigkeiten liegt auch die Reihe der
Plätze im Licht, ohne eigenen Punkt — der Mentor sagt „auf den freien Platz“,
und der lag sonst im Dunkeln. Gesehen beim Rendern. Die Kopfzeile eines
Bildschirms bleibt hell. Im Debug-Build steht der Knopf des Entwicklermodus
allein unten rechts, solange die Leiste fehlt.

Neu: `lib/mentor/scheinwerfer.dart`, `test/scheinwerfer_test.dart` (6). App
1072 (vorher 1066). Startseite in vier Schritten, Baum, Fähigkeiten und
Eingang in 390 × 844 gerendert und angesehen. **Baut auf #179 auf. Nicht am
Handy.**

### Offen

- Ob der Schleier zu dunkel ist (62 %) — eine Zahl, `Scheinwerfer.dunkel`.
- Ob die Leiste beim Hereinfahren „Heute“ zu sehr nach oben schiebt.
- **AktivesBrett hat ADR-0095 nicht gesehen.**

## 02.11.2026: Dungeon, Etage, Boss, Talentpunkte, Dailies

Frederik: „ich würde gerne manche Bereiche umbennenn sowie der Spieler sie aus
anderen Spielen kennt“. Aus Claudes Liste gewählt: die fünf obersten, „mit
Talentpunkten statt Skillpunkten“.
[ADR-0094](../decisions/0094-namen-aus-anderen-spielen.md).

| vorher | jetzt |
|---|---|
| Grube / Tagesgrube | **Dungeon / Tagesdungeon** |
| Ebene, Stufe, Sprosse | **Etage** |
| Wächter | **Boss** |
| Theoriepunkte, Skillbaum | **Talentpunkte, Talentbaum** |
| Tagesaufgaben | **Dailies** |

**Nur der Text auf dem Bildschirm.** Code, Spielstand und ADRs sagen weiter
„Grube“.

**Ohne Rückfrage entschieden:** „Tagesdungeon“ statt „Tagesgrube“, und
„Sprosse“ in den Errungenschaften wird auch „Etage“ („Zehn Etagen“).
Gefunden beim Suchen: ein viertes Wort für dieselbe Sache.

App 1066, unverändert; zehn Tests suchten nach den alten Wörtern. **Nicht
gerendert, nicht am Handy.**

### Offen

- Der Kreis heißt „Kampf“, der Bildschirm dahinter „Dungeon“. Passt das, oder
  soll auch der Kreis „Dungeon“ heißen?
- **AktivesBrett hat ADR-0094 nicht gesehen.**

## 01.11.2026, zuletzt: der Ertrag steht rechts, Timer-Knopf und Plus sind weg

Frederik, mit Skizze auf dem Screenshot: der Zeit-Knopf kann weg, „weil das
funktioniert ja eigentlich eben, wenn man die Gewohnheit abhaken will“; die
Belohnung „auf die rechte Seite komplett und vielleicht auch ein bisschen größer
und halt auch in verschiedenen Farben“; die Zeit „nach links unten“ als
„0 von 2 Minuten“. Und: „das Plus auch nicht als Button sondern nur das man die
Aufgabe komplett abhaken kann“.

| Was | Wie |
|---|---|
| **Timer-Knopf** | weg; ein Tipp auf die Kachel öffnet den Timer (`tapHabit`, wie bisher) |
| **Ertrag** | rechts, untereinander, 17 statt 12 Punkte: Erfahrung grün, Gold gelb (`Palette.ertragXp`, `ertragGold`) |
| **Zeit** | unter dem Namen: „0 von 2 Minuten“ |
| **Plus-Knopf** | weg; auch eine Menge hakt ein Tipp auf die Kachel **ganz** ab, unter dem Namen steht nur ihr Ziel („5 Gläser“) |

**Ohne Rückfrage entschieden:**

- **Solange der Timer läuft, steht dort die Restzeit** („01:23“), sonst sähe man
  ihn nicht ticken. Pausiert zählen ganze Minuten („12 von 20 Minuten“).
- **Das Gelb ist ein dunkles Goldgelb**: Helles Gelb ist auf Pergament nicht zu
  lesen. Beide neuen Farben schaffen 3:1, nicht die 4,5 für Text, und sind nur
  für große Zahlen gedacht. Erledigt stehen die Zahlen dunkler.
- **Bei einer Menge steht das Ziel, kein Zwischenstand** („5 Gläser“ statt
  „0/5“): Ohne Plus käme die Zahl nie über null. `HabitTracker.advance` bleibt
  im Package, es hat auf dem Bildschirm nur keinen Knopf mehr.
- Die Flamme bleibt rechts, links neben dem Ertrag.
- **„Heute“ auf der Startseite bleibt, wie es ist.**

App 1066 (vorher 1064). In 390 × 844 gerendert und angesehen, mit Zeit, Menge,
Kopplung und erledigt. **Nicht am Handy.**

### Offen

- Ob das Goldgelb Frederik gelb genug ist.
- **Eine Menge lässt sich nicht mehr über den Tag füllen.** Wer fünf Gläser
  trinkt, hakt einmal ab. Beim Anlegen wird trotzdem weiter nach der Menge gefragt.
- **AktivesBrett hat es nicht gesehen.**

## 01.11.2026, danach: das Kreuz ist rot und steht in der Ecke

Frederik, mit Skizze: „den entfernen button von gewohnheiten oben links ohne
hintergrund button nur als rotes x“. Das Kreuz auf dem Gewohnheiten-Bildschirm
hat keinen Holzknopf mehr, ist rot und sitzt in der Ecke der Kachel
(`MitEntfernenKreuz`).

**Ohne Rückfrage entschieden:** **Oben rechts**, wie in der Skizze, obwohl der
Satz „oben links“ sagt: Links steht das Häkchen. Das gilt auch für die Kacheln,
die heute nicht dran sind. Rechts bleibt ein schmaler Streifen frei, damit kein
Name und kein Timer-Knopf unter dem Kreuz liegt; Namen haben dadurch etwas mehr
Platz als vorher.

App 1064 (vorher 1062). In 390 × 844 gerendert und angesehen. **Nicht am Handy.**

### Offen

- **Das Kreuz stoppt weiter ohne Rückfrage**, und Rot ist bisher dem Gegner
  vorbehalten. Ob es sich neben dem Häkchen zu leicht trifft, zeigt nur das Handy.

## 01.11.2026: Kopplung durch Einrücken, der Wecker ist weg

Frederik, mit Markierungen im Screenshot: „das kleine Icon Zeit entfernen und
wenn Gewohnheiten aneinander gekoppelt sind das eher durch das Einrücken als
durch extra Text anzeigen“.

Auf dem Gewohnheiten-Bildschirm sind der Wecker und die Zeile „Nach: …“ weg;
was gekoppelt ist, sieht man nur noch an der Einrückung.

**Ohne Rückfrage entschieden:**

- **Der Wecker verschwindet auf allen Kacheln**, nicht nur bei Zeitzielen: Er
  war kein Zeichen für die Zeit, sondern der Knopf zu „Wann machst du das?“.
- **Halten öffnet jetzt diesen Dialog**, sonst gäbe es ohne Wecker keinen Weg
  mehr zu Auslöser, Tagen, Kopplung und Belohnung. Das geht auch auf erledigten
  Kacheln. Ein Tipp auf eine vorhandene Zeile öffnet ihn weiter.
- Ein eingetippter Satz, die Wochentage und die Belohnung bleiben stehen,
  **der Satz ohne das Ketten-Zeichen** davor.
- Der Vorleser hört weiter, woran eine Gewohnheit hängt („…, nach …“).
- **Die Startseite bleibt, wie sie ist**, dort steht weiter „Nach: …“.

App 1062 (vorher 1061). In 390 × 844 gerendert und angesehen. **Nicht am Handy.**

### Offen

- **Dass man halten kann, zeigt nichts an** — Frederik wollte sich für Auslöser
  und Kreuz ohnehin noch etwas überlegen (ADR-0092).
- Hängt eine Gewohnheit an einer, die heute nicht fällig ist, steht sie nicht
  eingerückt, und von der Kopplung ist an dem Tag nichts mehr zu sehen.
- **AktivesBrett hat es nicht gesehen.**

## 31.10.2026: drei eigene Gewohnheiten nach dem Mentor

Frederik: „dann würde ich gerne, dass man nach dem Tutorial die Möglichkeit
hat 3 Gewohnheiten schon zu haben“.
[ADR-0093](../decisions/0093-drei-gewohnheiten-nach-dem-mentor.md).

Der erste Sieg in der Grube bringt zwei Plätze für eigene Gewohnheiten, mit
dem Platz der Startvorlage also drei. Jede weitere Vorlage bringt wie bisher
einen dazu. Der Mentor sagt es in seinem letzten Satz im Beute-Dialog.

**Ohne Rückfrage entschieden:** „nach dem Tutorial“ ist der erste Sieg, dann
schweigt der Mentor; die Plätze werden dazugezählt statt als Mindestzahl,
damit die ersten Vorlagen aus dem Baum weiter einen bringen; es werden keine
Gewohnheiten vorgegeben. Stände mit einem Sieg bekommen sie rückwirkend.

**Beim Prüfen gefunden, an Frederiks Stand nicht bestätigt:** Die Feier sagt
„+1 Theoriepunkt“, auch wenn ein alter Stand noch Schulden aus ADR-0078 hat
und nichts frei wird (`show_level_up.dart`). Nicht geändert.

App 1061 (vorher 1058), habits 375 (vorher 374). Der Beute-Dialog in 390 × 844
gerendert und angesehen. **Nicht am Handy.**

### Offen

- Wie viel schneller drei Gewohnheiten früh das Level treiben, ist nicht
  gemessen: `runway_sim` spielt nur Vorlagen.
- **AktivesBrett hat ADR-0093 nicht gesehen.**

## 30.10.2026: der Gewohnheiten-Bildschirm aufgeräumt

Frederik: „Als erstes hat man oben die 4 Bereiche mit Farbe. Die
Gewohnheiten selber zeigen nur die Belohnung in XP und Gold an sowie die
aktuelle StreakAnzahl. Der Rest kann eigentlich alles weg.“ In einer
Fragerunde entschieden, dreimal wie empfohlen:
[ADR-0092](../decisions/0092-gewohnheiten-aufgeraeumt.md).

| Was | Wie |
|---|---|
| **Oben** | die vier Gebiete als Kacheln in ihrer Farbe: Zeichen, Stufe, Name, Balken; stehen fest, die Liste rollt darunter |
| **Level und Gold** | klein in der Titelzeile; Münzen und Funken fliegen weiter dorthin |
| **Die Funken des Gebiets** | fliegen in die Kachel des Gebiets, nicht mehr in einen Balken, der dafür einblendet |
| **Die Kachel** | Häkchen, Name, Erfahrung, Gold, Flamme mit den Tagen am Stück |
| **Ein Tagesziel** | „3/5“ mit Plus oder die Restzeit mit dem Timer-Knopf, der Balken ist weg |
| **Weg** | Skill, Kettenbonus, nächste Kettenstufe, die zweite Erfahrungszahl, „Tage gesamt“, der Zähler „2 / 5“ über der Liste |
| **Bleibt vorerst** | die Zeile mit dem Auslöser und das Kreuz. Frederik: „da überlegen wir uns noch was für“ |

**Ohne Rückfrage entschieden:** Der Farbstreifen links bleibt, er zeigt, zu
welcher Kachel oben eine Gewohnheit gehört. Gekoppeltes bleibt eingerückt.
Das Streak-Eis bleibt, solange es etwas zu retten gibt: Hier ist der einzige
Knopf dafür. Was heute nicht dran ist, steht weiter darunter, mit Tagen und
Kreuz, sonst ließe es sich an den anderen Tagen nicht erreichen.

**Beim Ansehen gefunden** (gerendert in 390 × 844): Die Goldzahl stand im
Lederton auf dem hellen Pergament der Titelzeile und war kaum zu lesen.

Neu: `lib/skills/widgets/gebiets_kacheln.dart`,
`test/gebiets_kacheln_test.dart` (5). App 1058 (vorher 1054). Beim Aufräumen
sind die Einträge vom 21. und 22.10. nach `verlauf.md` gezogen. **Nicht am
Handy.**

### Offen

- **Was mit Auslöser und Kreuz wird** — Frederik will noch etwas dafür.
- **Die Kachel zeigt wieder die Tage, und die fallen sichtbar.** ADR-0085
  hatte genau das vermieden; ob der Skill oben das auffängt, ist nicht
  gespielt.
- Der Bonus der Kette steht hier nirgends mehr, nur in der größeren Zahl.
- **AktivesBrett hat ADR-0092 nicht gesehen.**

## 29.10.2026, zum Schluss: die Rückfrage steht offen da

Frederik: „dann soll die rückfrage automatisch aufgehen wenn man auf
theorie drückt. Außer sie ist natürlich gemacht“.

Wer die Theorie betritt, solange die Rückfrage des Tages offen ist,
sieht sie aufgeklappt mit Frage und Antworten. Beantwortet beginnt sie
wie bisher als eine Zeile.

**Ohne Rückfrage entschieden:** Oben rechts in der Karte steht ein
Pfeil, der sie auch **unbeantwortet** zuklappt. Offen nimmt sie am
Handy gut 300 Punkte, und der Baum darunter wird eng — eine Ebene
tiefer deckte die Kopfzeile den Knoten zu (`phone_layout_test.dart`).
Bis dahin ließ sie sich unbeantwortet nicht schließen, damit ein Tipp
daneben die Frage nicht wegnimmt; der Pfeil ist ein eigenes Ziel.

App 1054 (vorher 1053). In 390 × 844 gerendert und angesehen. **Nicht
am Handy.**

## 29.10.2026, ganz zuletzt: jedes Zeichen bleibt in seinem Kreis

Frederik: „Die Logos sollen aber innerhalb des Kreises bleiben damit das
Ordentlich aussieht.“

**Ein Fehler aus #171:** Die Kreise wurden kleiner, die Zeichen nicht im
selben Maß — sie nahmen 82 statt 64 % des Kreises ein. Und die
Schwerter stachen schon vorher über den Rand, weil sie bis in die Ecken
ihres Bildes reichen.

Jetzt ist ein Zeichen so groß wie bisher (46 von 72), **aber nie über
die Pergamentfläche hinaus**: Wie weit jedes von seiner Mitte reicht,
steht in `BereichZeichen.reichweite`, und `HubCircle.symbolSideFor`
verkleinert danach. Kleiner werden dadurch nur die Schwerter und ein
wenig der Münzbeutel. Ein Test misst die Bilder nach, ob keine Zahl zu
klein ist (`test/bereich_zeichen_test.dart`, 3).

App 1053 (vorher 1050). In 390 × 844 gerendert und angesehen. **Nicht
am Handy.**

## 29.10.2026, zuletzt: die Holzleisten der Startseite ein Fünftel niedriger

Frederik: „Mach es 20% kleiner“ — die beiden Holzleisten mit den Kreisen.

| Was | vorher | jetzt |
|---|---|---|
| Kreise oben | 72 | **56** |
| Kreise unten | 64 | **50** |
| Leiste oben (gerendert, 390 × 844) | 138 | **112** (−19 %) |
| Leiste unten im Store-Build | etwa 130 | etwa **106** |

Dazu knappere Abstände (Kreis, Name, Innenrand der Leiste). **Das Holz
selbst bleibt 12 Punkte breit**: Es liegt schon 1:1 auf seinen
Bildpunkten, schmaler fielen Pixel weg.

**Ohne Rückfrage entschieden:** Der Name darf jetzt 30 statt 16 Punkte
breiter sein als sein Kreis — unter 56 Punkten stand sonst
„Gewohnheit…“. Im Debug-Build ist die untere Leiste höher (144), weil
der Knopf des Entwicklermodus über „Charakter“ sitzt. Im Browser bei
einfacher Dichte werden die Kreise weich gezeichnet (56 < 64), am Handy
nicht.

In 390 × 844 gerendert und angesehen. App 1050, unverändert. **Nicht am
Handy.**

## 29.10.2026, danach: die Tagesaufgaben kommen kurz von unten

Frederik: „wenn man was abschließt was mit den täglichen Aufgaben zu tun
hat, [sollen] die kurz von unten reingeslidet kommen, sich füllen und
dann wieder verschwinden“. Gebaut ohne Fragerunde.

| Was | Wie |
|---|---|
| **Wann** | nach einem Häkchen und einer richtigen Rückfrage, wenn eine Tagesaufgabe dadurch vorankommt |
| **Was** | ein dunkler Streifen mit Goldrand über der Leiste unten: je Aufgabe Zeichen, Satz, „1 / 2“ und ein Balken |
| **Ablauf** | fährt herein (0,4 s), der Balken füllt sich vom alten zum neuen Stand (0,7 s), steht (1,1 s), fährt hinaus — gut 2,5 s |
| **Geschafft** | Balken und Zeichen werden grün mit Haken; abgeholt wird weiter am Lagerfeuer |

**Ohne Rückfrage entschieden:**

- **Nur, was sich bewegt hat**, nicht alle drei: Ein zurückgenommenes
  Häkchen zeigt nichts, und Abgeholtes auch nicht.
- **Erst, wenn die Startseite die Aufgaben zeigt**
  (`ErsterStart.zeigtTagesaufgaben`) — sonst kämen sie, bevor es sie gibt.
- **Nimmt keinen Tipp an** und liegt über der Leiste, in der das Häkchen
  seinen Ertrag nennt.
- Das Zeichen einer Aufgabe steht jetzt an einer Stelle
  (`DailyQuestsCard.zeichenOf`).

Neu: `lib/habits/widgets/aufgaben_streifen.dart`,
`test/aufgaben_streifen_test.dart` (5). App 1050 (vorher 1045). Mitten
im Füllen und voll in 390 × 844 gerendert und angesehen. **Nicht am
Handy.**

### Offen

- Ob der Streifen neben Zahlen, Münzen und Flamme zu viel auf einmal ist.
- Ein Ton dazu fehlt.
- **AktivesBrett hat es nicht gesehen.**

## 29.10.2026: „Morgen zuerst“ gleich nach dem geschafften Tag

Frederik: „morgen zuerst als abfrage wenn alle gewohnheiten erfüllt
sind. Also das wenn man die letzte Gewohnheit abhakt das gefeiert wird
und dann gefragt wird was du den nächsten Tag als erstes machst sowie
beim Feuer.“ Gebaut ohne Fragerunde.

| Was | Wie |
|---|---|
| **Wann** | nach dem Häkchen, das den Tag schafft — erst Konfetti, Flamme, Errungenschaft, Aufstieg und Fähigkeit, dann die Frage |
| **Wie** | ein Holzdialog mit dem brennenden Feuer, darunter dieselben Knöpfe wie am Lagerfeuer (`MorgenZuerst`) |
| **Ein Tipp** | wählt; die Flamme erscheint am Knopf, nach knapp einer halben Sekunde geht der Dialog zu |
| **Später** | ein Kreuz oben rechts schließt, ohne zu wählen; das Feuer fragt am Abend weiter |

**Ohne Rückfrage entschieden:**

- **Nur, wenn morgen mindestens zwei fällig sind**: Bei einer gibt es
  nichts zu wählen — und sonst stünde die Frage schon beim allerersten
  Häkchen eines Neuen mitten im Weg des Mentors.
- **Nicht, wenn schon gewählt ist**: Wer am Feuer gewählt hat, wird
  nicht zweimal gefragt.
- Die Liste „morgen fällig“ steht jetzt an einer Stelle
  (`morgenFaellig`), für Feuer und Dialog.

Neu: `lib/lagerfeuer/morgen_zuerst_frage.dart`,
`test/morgen_zuerst_frage_test.dart` (5). App 1045 (vorher 1040). Der
Dialog in 390 × 844 gerendert und angesehen. **Nicht am Handy.**

### Offen

- Ob nach Konfetti und Flamme noch ein Dialog zu viel ist.
- **AktivesBrett hat es nicht gesehen.**

## 28.10.2026, danach: Zeichen, die Spieler aus anderen Spielen kennen

Frederik: „UI: passendere Icons wählen (vielleicht gucken was der
Spieler aus anderen Spielen gelernt hat)“. Claude schlug eine Tabelle
vor, Frederik: „ja leg los find ich alles gut“.

| Kreis | vorher | jetzt |
|---|---|---|
| Gewohnheiten | Haken im Kreis (Systemzeichen) | **Schriftrolle mit Haken** — die Quest |
| Kampf | Karate-Figur | **gekreuzte Schwerter**, wie auf „Hinab“ |
| Statistik | Liniendiagramm | **drei Balken, die steigen** |
| Laden | Ladenfront mit Markise | **Münzbeutel** |
| Fähigkeiten | Sternenfall | **Runenstein, der blau leuchtet** |
| Ausrüstung | Plattenharnisch | **Rucksack** — das Inventar |
| Charakter | Profil-Männchen (`CharacterButton.png`) | **Helm** — der Charakterbogen |
| Theorie | Frederiks Buch | bleibt |

Alles im Pixelstil statt als Systemzeichen: fünf aus Raven, Rucksack
und Balken gezeichnet (`tool/kreis_zeichen.py`, Raven hat keinen
Rucksack). **Angriff ist jetzt ein Schwert statt einer Hantel** —
gezeichnet, ein Schwert gibt es unter den Systemzeichen nicht
(`StatIcon`).

**Ein Bereich, ein Zeichen**: Dieselben Bilder stehen jetzt auch auf den
Tipps nach einer Niederlage und auf den drei Planken im Charakter
(`lib/ui/bereich_zeichen.dart`, eine Tabelle). Bis dahin standen dort
Schild, Ladenfront und Glitzer.

**Eine Korrektur an Claudes Vorschlag:** Er nannte Schild und Glitzer
auf der Startseite doppelt belegt. Dort lagen aber schon Harnisch und
Sternenfall — die Systemzeichen waren nur der Ersatz. Doppelt waren sie
auf den Planken im Charakter und bei den Tipps.

Neu: sieben Bilder `assets/UI/Kreis_*.png`, `lib/ui/bereich_zeichen.dart`,
`tool/kreis_zeichen.py`, ein Test, dass jeder Kreis ein eigenes
gezeichnetes Zeichen trägt. App 1040 (vorher 1039). Startseite und
Charakter in 390 × 844 gerendert und angesehen. **Nicht am Handy.**
`CharacterButton.png` liegt noch im Repo, gebraucht wird es nicht mehr.

### Offen

- Der vorgeschlagene Test: drei Tester sehen die Kreise **ohne Namen**
  und sagen, was dahinter ist.
- Der Rucksack ist gezeichnet und wirkt neben den Raven-Bildern
  schlichter.
- **AktivesBrett hat es nicht gesehen.**

## 28.10.2026: die Flamme tickt groß in der Mitte

Frederik: „ich hätte gerne, dass immer wenn die erste Gewohnheit am Tag
abgehakt wird in der Mitte des Screens die Flamme einen Tag höher tickt
und ne coole Animation ist so wie bei Duolingo“. Gebaut ohne Fragerunde
als Prototyp.

| Was | Wie |
|---|---|
| **Wann** | beim ersten Häkchen des Tages, auf der Startseite und im Gewohnheiten-Bildschirm — wo die kleine Flamme auf „Heute“ schon zündet |
| **Die Flamme** | gezeichnet, groß in der Mitte: glimmt erst grau, zündet dann — springt auf, ein Ring geht nach außen, Funken platzen —, flackert, Funken steigen |
| **Die Zahl** | die alte steigt hinaus, die neue springt von unten herein; am allerersten Tag springt die Eins einfach auf |
| **Die Woche** | Mo bis So darunter: was die Kette getragen hat, brennt mit Haken, Streak-Eis blau, heute fängt mit einem Ring Feuer |
| **Klang** | neu `KetteSteigt.wav`: vier Glocken hinauf mit Knistern, wenn die Zahl umspringt, dazu ein kräftiger Stoß; das Fauchen beim Tipp bleibt |
| **Dauer** | 2,6 s, dann blendet sie aus und steigt wie Rauch; **ein Tipp blendet sofort aus** und hakt nichts darunter ab |
| **Danach** | Errungenschaft, Aufstieg und Fähigkeit warten, bis sie aus ist; Münzen und Konfetti fliegen über sie, die aufsteigenden Zahlen liegen darunter |

**Ohne Rückfrage entschieden:**

- **Ein dunkler Schleier**, zum Rand hin heller: Die Leiste oben bleibt
  zu sehen, damit man die Münzen ankommen sieht.
- **Keine Sätze** (ADR-0060): Flamme, Zahl, Wochentage. „7 Tage am
  Stück“ steht nur für den Vorleser.
- **Ein Tipp blendet aus, statt durchzugehen**: Sonst hakte ein zweiter
  schneller Tipp eine Gewohnheit ab, die unter der Flamme liegt.
- **Wer abhakt, zurücknimmt und wieder abhakt, sieht sie noch einmal** —
  wie die kleine Flamme auf „Heute“. Gezählt wird ohnehin nur einmal.
- **Die Woche zeigt Häkchen, nicht Fälliges**: Ein Ruhetag steht leer da,
  obwohl er die Kette trägt.

**Beim Ansehen gefunden** (gerendert in 390 × 844, fünf Zeitpunkte): Die
aufsteigenden „+15 EP …“ lagen genau auf der Zahl, weil „Heute“ mitten
auf der Startseite liegt; sie steigen jetzt unter der Flamme. Und der
Schleier war zu blass.

Neu: `lib/habits/tages_flamme.dart`, `lib/habits/widgets/tages_flamme_feier.dart`,
`AufstiegHost.zeigeInDerMitte`, `SoundEffect.ketteSteigt`,
`test/tages_flamme_test.dart` (7). App 1039 (vorher 1032). Beim Aufräumen
sind die Einträge vom 13. bis 20.10. nach `verlauf.md` gezogen. **Nicht
gehört, nicht am Handy.**

### Offen

- Ob 2,6 s jeden Morgen zu lang sind — oder ob sie bei Meilensteinen
  (7, 30, 100 Tage) größer feiern soll als an einem gewöhnlichen Tag.
- Ob die kleine Flamme auf „Heute“ daneben noch nötig ist.
- **AktivesBrett hat es nicht gesehen.**

## 26.10.2026, danach: Vorschläge für das nächste Kapitel

Frederik: „Wenn ein Skillpunkt offen ist: Vorschläge für nächstes
Kapitel. So muss der Spieler selber nicht selber entscheiden, kann es
aber, wenn er will.“ In einer Fragerunde, viermal wie empfohlen:
[ADR-0091](../decisions/0091-vorschlaege-fuers-naechste-kapitel.md).

**Die Lücke vorher:** Ein Vorschlag, und wer die Grundlagen durch hatte,
bekam gar keinen mehr.

| Was | Wie |
|---|---|
| **Bis zu drei** | jeder mit seinem Grund als Zeichen: schon offen (Buch), Grundlagen (Hut), weiter, wo du warst (Pfeil), passt zu deinen Gewohnheiten (Häkchen), neues Gebiet (Kompass) |
| **Der erste** | ist der alte Vorschlag; auf ihn zeigt der Mentor |
| **Wo** | oben im Baum statt der einen Kachel, und in der Feier eines Aufstiegs unter dem neuen Punkt |
| **Ein Tipp** | öffnet und liest; der Preis steht dran |

**Ohne Rückfrage entschieden:** „Zuletzt gelesen“ ist die Seite, die
zuletzt **zum ersten Mal** versucht und bestanden wurde — eine Uhrzeit
steht nirgends. Die Gewohnheiten zählen mit der Erfahrung ihrer Häkchen
je Gebiet. Jede Kachel trägt die Farbe ihres Gebiets (ADR-0090).

Neu: `packages/theory/lib/src/vorschlag.dart`,
`lib/theory/vorschlag_flow.dart`, `vorschlag_test.dart` (8),
`test/vorschlaege_test.dart` (2). App 1030 (vorher 1028), theory 218
(vorher 210). Fünf Tests gingen von einer Kachel aus und nehmen jetzt
die erste. Baum und Aufstieg in 390 × 844 gerendert und angesehen.
**Baut auf #165 auf. Nicht am Handy.**

### Offen

- Ob drei Kacheln oben den Baum zu weit nach unten drücken — am Handy
  ansehen.
- **AktivesBrett hat ADR-0091 nicht gesehen.**

## 26.10.2026: jedes Gebiet eine Farbe

Frederik: „Hinter jedem Theorie-Gebiet eine Farbe — auch bei Charakter
und Gewohnheiten verwenden, also wirklich alles, was irgendwie mit den
Gebieten zu tun hat, wird mit der gleichen Farbe eingefärbt.“ In einer
Fragerunde entschieden, viermal wie empfohlen:
[ADR-0090](../decisions/0090-jedes-gebiet-eine-farbe.md).

| Gebiet | Farbe | auf Pergament | auf Leder |
|---|---|---|---|
| Körper | Glut | `#93360B` | `#FF8A3D` |
| Geist | Blau, wie Mana | `#234F8C` | `#7FA8D9` |
| Wissenschaft | Violett | `#5E2E94` | `#B78EEB` |
| Gesellschaft | Rosa, wie das Herz | `#8E2559` | `#EE8DBE` |

**Kein Rot, Grün oder Gold** — die heißen schon Gegner, erledigt und
Gold. Gebaut in drei Blöcken mit je einem PR.

### Block 1: Baum und Lesen

| Was | Wie |
|---|---|
| **Knoten** | bestanden gefüllt in der Farbe des Gebiets, offen mit einem Rand darin; kaufbar bleibt gold, Gesperrtes grau, „alles darunter“ gold |
| **Ring, Linien, Zeichen am Knoten** | in der Farbe des Gebiets statt Grün und Akzent |
| **Kopf** | Stand und Skill-Abzeichen in der Farbe; die vier Kacheln darunter jede in ihrer eigenen |
| **„Weiterlesen“** | in der Farbe des Gebiets der vorgeschlagenen Seite — sie kann woanders liegen |
| **Die Seite** | betonte Wörter, Merksatz, die Striche beim Lesen und der Balken bei den Fragen; ob eine Antwort sitzt, bleibt grün und rot |
| **Rückfrage des Tages** | Buch und Rand in der Farbe ihrer Seite |

**Ein Knoten trägt die Farbe des Gebiets, in dem man ihn sieht**:
*Stress* ist unter Geist blau, unter Schlaf & Regeneration glut.
Außerhalb des Baums die seines Zuhauses, der Wurzel seines ersten
Elternteils (`TheoryGraph.rootIdsOf`, neu).

Neu: `lib/skills/gebiet_farbe.dart`, `lib/theory/widgets/seiten_farbe.dart`,
`test/gebiet_farbe_test.dart` (10). App 1019 (vorher 1009; mit #162 zusammen 1021), theory 210
(vorher 208). Alle vier Gebiete, die Legende und eine Seite aus Geist in
390 × 844 gerendert und angesehen. **Nicht am Handy** — auch die
anderen Blöcke nicht.

### Block 2: Gewohnheiten, Häkchen und Startseite

| Was | Wie |
|---|---|
| **Kachel und Zettel** | ein Streifen am linken Rand in der Farbe des Gebiets, erledigt blass; Zeichen, Skill und „+15“ fürs Gebiet ebenso. **Das Häkchen bleibt grün** |
| **Das Häkchen** | die Funken zum Gebiet, „+15 EP Geist“, der Aufstieg des Skills, der Punkt eines Werts und die Tagesform eines Werts steigen in der Farbe auf; „In Form“ bleibt im Akzent |
| **Der Balken des Gebiets** | neben dem Level-Ring in seiner Farbe statt Grün |
| **Die Wahl** | beim Anlegen, auf der Startseite und bei der Frage nach dem Gebiet alter Gewohnheiten trägt jedes Zeichen seine Farbe |

Neu: `lib/skills/widgets/gebiet_streifen.dart`, `Steckbrief.streifen`.
App 1023 (vorher 1019). Startseite, ein Häkchen mitten im Flug, die
Gewohnheiten und die Wahl beim Anlegen in 390 × 844 gerendert und
angesehen.

### Block 3: Charakter, Kampfwerte, Errungenschaften, Haustier, Statistik

| Was | Wie |
|---|---|
| **Kampfwerte** | Hantel, Herz, Schild und Tropfen in der Farbe ihres Gebiets (`StatIcons.colorOf`), auch in der Tagesform; **die Grube bleibt, wie sie ist** |
| **Charakter** | die vier Skills mit Zeichen und Balken in ihrer Farbe; bei jedem Wert das Zeichen seines Gebiets darin |
| **Errungenschaften** | die zwölf Titel der Gebiete: Rand, Pokal und Balken in der Farbe; dafür nennt jeder sein Gebiet (`Achievement.skillAreaId`) |
| **Haustier** | die Prägung nimmt die eine Tabelle; seine eigenen vier Farben sind weg |
| **Statistik** | über alle bleibt sie grün; die einer Gewohnheit trägt die Farbe ihres Gebiets (`StatTon`), auch der gewählte Zeitraum; jeder Ring in der Übersicht in seiner |

App 1028 (vorher 1023), achievements 25 (unverändert, ein Test prüft
mehr). Charakter, Errungenschaften, Statistik über alle und für eine
Gewohnheit und vier Prägungen in 390 × 844 gerendert und angesehen.

**Die drei PRs** (#163, #164, #165) bauen aufeinander auf und werden in
dieser Reihenfolge gemergt.

### Offen

- Körper liegt nah am Akzent; im Baum steht der nicht mehr daneben.
- **In der Statistik von Geist** sind erledigte Tage blau und Tage mit
  Streak-Eis hellblau — nicht mit einem Eis-Tag angesehen.
- In der Grube trägt nichts die Farbe eines Gebiets, auch nicht die
  Leiste der Fähigkeiten, deren Mana aus Geist kommt.
- **AktivesBrett hat ADR-0090 nicht gesehen.**

## 26.10.2026: Schwerter auf „Hinab“, im Blatt nur das angetippte Exemplar

AktivesBrett schickte ein Schwert-Icon: „das packst du da hin, wo man
beim Kampfmenü ganz unten drauf klickt … zur Zeit sind da nur zwei
Pfeile“. Und: „in dem Item-Menü, wenn man auf ein Item klickt … die
anderen Items raus“. In zwei Fragerunden entschieden, alle sechs Fragen
wie empfohlen.

| Was | Wie |
|---|---|
| **Die Schwerter** | zwei gekreuzte Schwerter statt der zwei Pfeile, auf „Hinab“ im Eingang **und** in der Tagesgrube; hell wie die Schrift auf dem Holzknopf |
| **Nachgezeichnet** | die Vorlage hat keine bekannte Herkunft; das Zeichen ist aus Linien gerechnet (`SchwerterZeichen`) und gehört dem Projekt |
| **Das Blatt eines Stücks** | zeigt nur noch das Exemplar, das angetippt wurde — im Rucksack, auf dem Platz, im Siegerblatt; die anderen desselben Stücks nicht mehr. Aus der Sammlung: nur die Werte |
| **Die Anzahl** | „2 Mal im Besitz.“ bleibt als Info |
| **Verkauft** | geht das Blatt zu, sobald auch eine Feier dazu vorbei ist |
| **Die Knöpfe** | danach, auf AktivesBretts Wunsch: Ablegen, Verkaufen und Sperren sind Holzplanken wie Anlegen, nicht mehr bloßer Text |

**Beim Bauen gefunden:** Verkaufen im Blatt lief über den Kontext des
Exemplars. Ist es verkauft, verschwindet es samt Kontext — die Feier des
Verkaufs fand ihren Bildschirm dann nicht mehr. Das war schon vorher
so, jetzt läuft der Verkauf über das Blatt.

Neu: `lib/combat/widgets/schwerter_zeichen.dart`,
`test/schwerter_zeichen_test.dart`. App 1011 (vorher 1009). Die
Schwerter groß neben der Vorlage und im Eingang gerendert und angesehen.
**Nicht am Handy.**

## 25.10.2026, danach: eine Frage nach der anderen (Block B)

Der zweite Teil von Frederiks Wunsch: „Neue Gewohnheiten werden über
einen grünen kreisförmigen [Knopf] mit einem Plus unten rechts
hinzugefügt … immer nur eine Frage auf einmal.“ In einer Fragerunde
entschieden, dreimal wie empfohlen:
[ADR-0089](../decisions/0089-eine-frage-nach-der-anderen.md).

| Was | Wie |
|---|---|
| **Plus-Knopf** | grün, rund, unten rechts auf dem Gewohnheiten-Bildschirm — der einzige Weg zu einer neuen |
| **Erstes Blatt** | „Eigene erstellen“ (mit freien Plätzen) oder „Vorlage“; Vorlage klappt auf: „Deine“ (pausierte eigene) und „Von der App“ |
| **Eigene** | Name → Gebiet (mit dem Kampfwert, ADR-0088) → Schwierigkeit → Tagesziel → Wann → Tage → Danach |
| **Vorlage** | nur Wann → Tage → Danach; eine pausierte mit Auslöser startet sofort |
| **Bedienung** | eine Wahl führt mit einem Tipp weiter, ein Feld mit „Weiter“, freiwillige Fragen haben „Ohne“; oben Striche, zurück und schließen |
| **Weg** | „Warum?“, „Wie wichtig?“, die Reiter Eigene / Vorerstellte, die Kopplung als eigene Frage |

**Angelegt wird erst am Ende**; wer abbricht, hat nichts verändert. Bis
dahin legte das Formular an, und den Dialog danach konnte man
wegklicken.

**Ohne Rückfrage entschieden:** Wann vor Tagen vor Danach; Vorgaben
„jeden Tag“, „mittel“, „nur abhaken“; bei voller Liste endet eine eigene
nach dem Tagesziel und wartet unter „Deine“; die erste Frage auf der
Startseite bleibt, wie sie ist (ADR-0068). Der Dialog „Wann machst du
das?“ bleibt fürs Ändern einer laufenden.

**Beim Ansehen gefunden** (gerendert in 390 × 844, jedes Blatt): Auf
„Wann machst du das?“ mit Vorschlägen und Kopplungen rutschte „Weiter“
unter den Rand. Kopf und Knöpfe stehen jetzt fest, nur die Frage rollt;
ein Test in `phone_layout_test.dart` geht jeden Schritt am Handy durch.

Neu: `gewohnheit_anlegen.dart`, `anlegen_ergebnis.dart`,
`anlegen_teile.dart`, `test/gewohnheit_anlegen_test.dart` (10).
Gelöscht: `custom_habit_sheet.dart`, `habit_template_tile.dart`. App
1009 (vorher 999). **Nicht am Handy.**

### Offen

- **Pausierte eigene sieht man nur noch im Ausklappmenü** — wer eine
  sucht, muss wissen, dass sie dort liegt.
- Ob „Eigene oder Vorlage“ als erster Schritt nötig ist, oder ob der
  Name mit Vorlagen als Vorschlägen reicht (wie auf der Startseite).
- Der Plus-Knopf hat auf dem dunklen Leder einen dunklen Schatten-Ring.
- **AktivesBrett hat ADR-0089 nicht gesehen.**

## 25.10.2026: der Kampfwert folgt dem Gebiet

Frederik will das Anlegen einer Gewohnheit umbauen (grüner Plus-Knopf,
eine Frage nach der anderen) und fragte: „Können wir irgendwelche von
diesen Fragen noch wegmachen, weil sie sich doppeln?“ Auf „Wert“ und
„Gebiet“, die wie eine Frage klingen: „Können wir nicht sagen abhängig
von Gebiet wird ein anderer Kampfwert erhöht?“
[ADR-0088](../decisions/0088-der-kampfwert-folgt-dem-gebiet.md).
Das ist **Block A**; der Plus-Knopf und die Fragen kommen als Block B.

| Gebiet | steigert |
|---|---|
| Körper | Angriff |
| Geist | Mana |
| Wissenschaft | Abwehr |
| Gesellschaft | Leben |

**Für alle Gewohnheiten und rückwirkend** — so gewählt, gegen Claudes
Empfehlung (ab einem Stichtag, Bisheriges bleibt). Die Werte heißen auf
den Bildschirmen nur noch Angriff, Leben, Abwehr und Mana; Stärke,
Ausdauer, Disziplin und Klarheit stehen nur noch im Spielstand.

| Wo | Was |
|---|---|
| Startseite, erste Frage | nur noch das Gebiet, daneben das Zeichen des Werts, der daraus folgt |
| Frage nach dem Gebiet alter Gewohnheiten | „Körper · Angriff“ und so weiter; sie verschiebt jetzt Skill **und** Wert |
| Formular einer eigenen | „Worauf zahlt es ein?“ ist weg |
| Charakter | bei jedem Wert das Zeichen seines Gebiets statt des Häkchens |
| Aufsteigende Zahl, Tagesform, Wochenrückblick | „+1 Angriff“ statt „+1 Stärke“ |

**Gemessen** (`pit_sim`, Bot mit den ersten fünf Vorlagen — drei aus
Geist, zwei aus Körper): An Tag 14 stärker (Stufe 7 zu 42 % statt 8 %),
ab Tag 30 **etwa eine Stufe schwächer** (Tag 30: Stufe 9 statt 10, Level
50: 38 statt 39). Ihm fehlen Leben und Abwehr. Nicht nachgestellt.

Neu: `SkillArea.kampfwert`, `HabitStat.gebiet`,
`CustomHabit.statOhneGebiet`; weg: `HabitStat.combatLabel`,
`DailyFormText.pitNameOf`, der Wert an den Vorlagen. habits 374 (vorher
366), App 999 (unverändert). Startseite und Charakter in 390 × 844
gerendert und angesehen. **Nicht am Handy.**

### Offen

- **Bestehende Stände verlieren Werte**: Wer keine Gewohnheit in
  Gesellschaft hat, verliert seinen Lebensbonus, ohne Wissenschaft den
  Abwehrbonus. Das trifft auch eure Stände.
- **Abwehr kommt nur aus Wissenschaft**, und dort gibt es eine Vorlage.
- Die Ausrüstung sagt weiter „Lebenspunkte“, „Verteidigung“, „Energie“.
- **AktivesBrett hat ADR-0088 nicht gesehen.**

## 24.10.2026, danach: das Haustier steht in der Leiste

Frederik: „Ich würde gerne das Haustier ohne Rahmen in die gleiche
Ebene wie das Level und Gold, aber auf die linke Seite machen.“ Das
Tier steht jetzt oben links auf der Startseite, auf einer Höhe mit
Level-Ring und Gold, ohne Holzrahmen; die Marke mit seinem Level hängt
daneben, ein Tipp öffnet weiter sein Blatt. „Heute“ rückt dafür nach
oben.

**Ohne Rückfrage entschieden:** Die **Wahl der Eier bleibt eine Karte**
über „Heute“ — drei Eier passen nicht in eine Zeile. Das Tier ist 80
Punkte groß: Bei 64 war ein junges Tier kleiner als der Ring daneben.
Der Gewohnheiten-Bildschirm zeigt die Leiste weiter ohne Tier.

In 390 × 844 gerendert und angesehen. **Nicht am Handy.**

## 24.10.2026: die Kreise tragen wieder ihre Namen

Frederik: „Uns ist aufgefallen, dass Nutzer der App die Intuitivität
beklagen.“ Zuerst nur Recherche, was Intuitivität im Game Design
ausmacht. Danach: „Die Texte unter den Kreisen können wir erstmal
wieder einführen.“

Die acht Kreise der Startseite tragen wieder ihren Namen darunter, wie
bis zum 23.10. Das entfernte ADR-0060 nicht: Dort sind die Namen der
Bereiche ausdrücklich ausgenommen („ein Kreis ohne Namen … ist Lesen mit
mehr Schritten“). Auch die Nielsen Norman Group sagt, ein Zeichen
braucht einen sichtbaren Namen, weil kaum eines eine feste Bedeutung
hat. Vier große Kreise mit Namen passen oben: Sie brauchen 352 Punkte,
und im Rahmen über die ganze Breite bleiben 358. Der Kasten des Mentors
lässt die 20 Punkte für die Namen frei. Ein Test prüft, dass jeder Kreis
seinen Namen zeigt.

### Offen: was die Intuitivität sonst kostet (Vermutungen, nicht gemessen)

- **23 Tooltips öffnen sich nur auf Tipp**, und nichts zeigt an, dass
  hinter einer Zahl ein Satz steht.
- **„Stufe“ meint mindestens vier Dinge**: die Grube, einen Skill, das
  Haustier und die Gegner der Sammlung. Dieselbe Grube heißt im Eingang
  „Ebene“ und drinnen „Stufe“.
- **Rund zehn Arten von Belohnung**, jede mit eigener Regel: Erfahrung,
  Gold, Ruhm, Theoriepunkte, Schlüssel, Streak-Eis, vier Skills und die
  Tagesform.
- **Der Mentor schweigt nach dem ersten Sieg.** Lagerfeuer, Tagesgrube,
  Sets, Sammlung, Ultimate und Haustier erscheinen ohne Einführung.
- **Ob ein Neuer sagen kann, wie Häkchen in der Grube stärker machen**,
  weiß niemand.
- Vorschlag: fünf Neue beim ersten Spielen beobachten, laut denkend und
  ohne Hilfe — mit den Testern ab 26.10.

## 23.10.2026, ganz zum Schluss: das Haustier nur mit Level

Frederik schickte eine Skizze (das Tier, unten rechts eine kleine
Marke): „Bei Haustier nur Level drunter anzeigen“. Die Karte auf der
Startseite zeigt jetzt nur noch das Tier, mittig, und sein Level als
dunkle Marke unten rechts. **Name, Stufe und der Balken bis zum
nächsten Level** stehen nur noch im Blatt, das ein Tipp öffnet; der
Name bleibt für den Vorleser.

**Ohne Rückfrage entschieden:** Die Marke ist dunkel mit Holzkante,
nicht das Level-Abzeichen des Spielers — sonst stünden zwei gleiche
Abzeichen mit verschiedenen Zahlen auf einer Seite.

In 390 × 844 gerendert und angesehen. App 999, unverändert (ein Test
prüft jetzt Marke statt Name). **Nicht am Handy.**

## 23.10.2026, ganz zuletzt: Tagesaufgaben und „Heute“ als Anschlagtafel

Frederik: „Dailies als Tafel mäßig. Also mit so einem dunklen
Holzhintergrund und vielleicht den einzelnen Dailies als Steckbrief.
Bisschen wie ein Ankündigungsboard in einer Gemeinde“. Gebaut ohne
Fragerunde.

| Was | Wie |
|---|---|
| **Die Tafel** | dunkle, senkrechte Bretter mit Maserung und Nägeln im Holzrahmen der Karten — gezeichnet auf dem Raster der Bildpunkte, damit sie neben Rahmen und Planke nicht weich aussieht |
| **Das Schild** | eine Planke oben auf dem Rahmen, darauf Fahne und „1 / 3“ |
| **Steckbriefe** | je Aufgabe ein Blatt mit Messing-Reißzwecke, leicht schief, unten abgerissen: oben das Zeichen wie das Bild auf einem Steckbrief, darunter der Satz, Kästchen zum Ankreuzen, unter dem Strich die Belohnung |
| **Abholen** | ein Tipp aufs ganze Blatt; die Belohnung wird dafür zum braunen Knopf |
| **Abgeholt** | ein grüner Stempel mit Häkchen schlägt oben rechts aufs Bild, das Blatt wird dunkler; wer die Tafel öffnet, sieht ihn liegen |

**Ohne Rückfrage entschieden:** drei Blätter nebeneinander, auch wenn
heute nur zwei hängen (dann bleibt Platz); **Messing statt Rot** für
die Reißzwecken, weil Rot Gegner heißt; die Bretter dunkler als der
Rahmen, ihre Farben stehen in der Palette.

**Beim Ansehen gefunden** (gerendert in 390 × 844, auch am Feuer und
mitten im Stempeln):

- **Der Stempel schlug nie auf**: Beim Abholen fiel die Hülle des
  Knopfs weg, das Blatt baute sich neu und hatte den Stempel von
  Anfang an (`gotchas.md`). Ein Test hält es fest und fällt ohne die
  Korrektur um.
- Die Maserung hing unten aus dem Rahmen.
- „Hol nach, was gestern liegen blieb: …“ schnitt längere Namen ab;
  ein Blatt darf jetzt sieben Zeilen haben.
- **Der Titel „Lagerfeuer“ stand seit dem 18.10. in Tinte auf dem
  Nachthimmel** und war kaum zu lesen. Jetzt hell.

**Danach** (Frederik: „die Gewohnheiten aber eigentlich auch“), in
einer Fragerunde beide Male wie empfohlen: **„Heute“ auf der Startseite
ist jetzt auch eine Tafel**, jede Gewohnheit ein **Zettel
untereinander** — nicht als Steckbrief im Raster, damit „Wann“ lesbar
bleibt und Gekoppeltes eingerückt unter seinem Anker steht. Das Schild
trägt „Heute“, die Flamme der Tageskette und den Stand und führt wie
vorher der Kopf zu den Gewohnheiten. Abgehakt bleibt der Kreis, dazu
schlägt ein kleiner Stempel auf; Durchstreichen und das Zeichen des
Gebiets fallen auf erledigten Zetteln weg. Der Gewohnheiten-Bildschirm
bleibt, wie er ist — er wäre der nächste Block.

**Beim Rendern gefunden — ein Fehler seit ADR-0079:** Der Ring des
Mentors um „Heute“ fiel nach dem ersten Häkchen weg, und dabei baute
sich die ganze Karte neu. Beim allerersten Häkchen überhaupt sprang
deshalb der Kreis nicht auf und die Flamme zündete nicht; jetzt läge
der Stempel sofort da. Der Ring blendet jetzt aus, statt wegzufallen
(`ZeigeRing.sichtbar`); ein Test fällt ohne die Korrektur um.

App 999 (vorher 997). Startseite mit vier Gewohnheiten, einer
gekoppelten und zwei erledigten in 390 × 844 gerendert und angesehen.
**Nicht am Handy.**

### Offen

- **Der Gewohnheiten-Bildschirm** als Tafel — eigener Block, wenn die
  Startseite gefällt.
- Ein kleines Dach über der Tafel, wie am Gemeindehaus — wenn sie noch
  mehr nach Dorf aussehen soll.
- Ob drei schmale Blätter am Handy lesbar sind (zwölf Punkte Schrift).
- „Heute“ ist höher als vorher: Mit fünf Gewohnheiten rollt die
  Startseite früher.

## 23.10.2026, abends: die Seite ist ein Buch

AktivesBrett: „wenn man sich eine Seite bei Theorie durchliest, kannst
du so machen, dass die Seite aussieht wie eine Seite aus einem Buch und
auch so eine Animation hat, wenn man auf die nächste Seite geht oder
eben eine Seite zurück … und der Text erscheint ja so smooth und
stückweise, das bitte beibehalten.“ In zwei Fragerunden entschieden,
viermal wie empfohlen, einmal dagegen.

| Was | Wie |
|---|---|
| **Umblättern** | das Blatt dreht sich in 3D am Rücken (linker Rand), die freie Kante kommt dem Auge entgegen, es dunkelt und wirft einen Schatten auf die Seite darunter |
| **Steuerung** | der Finger zieht das Blatt mit — halb losgelassen fällt es zurück, ein schneller Wisch schlägt um; nach rechts legt sich die vorige Seite wieder darüber; „Weiter“ blättert per Animation |
| **Buch** | **ein aufgeschlagenes Buch**: ein Ledereinband mit eingeprägter Linie, darin das Blatt, rechts und unten die Kanten der übrigen Seiten, links wölbt sich das Papier in den Rücken |
| **Papier** | heller als das Pergament, cremefarben, mit Fasern und Flecken (`Palette.papier`) |
| **Klang** | ein Rascheln mit leisem Klapp, gerechnet (`tool/lern_klaenge.py`), dazu ein leichtes Tippen |
| **Zu den Fragen** | „Fragen beantworten“ schlägt das letzte Blatt auf ein leeres um, dann kommen die Fragen wie bisher |
| **Der Text** | schreibt sich weiter Wort für Wort — **sobald das Blatt liegt**; zurückgeblättert steht er ganz da |

**Ohne Rückfrage entschieden:** Das Blatt schlägt bis 90° um und steht
dann auf der Kante, statt auf die linke Seite hinüberzufallen — am
Handy gibt es links keine zweite Seite. Die Striche oben bleiben, eine
Seitenzahl oder Initiale kam nicht dazu (nicht gewählt). Wer Bewegung im
System abgeschaltet hat, blättert ohne Animation.

**Erst Papier über den ganzen Bildschirm**, so gewählt — gegen Claudes
Empfehlung, ein Blatt auf Leder. AktivesBrett danach am Bildschirm:
„sieht halt noch nicht aus wie eine Buchseite“. In einer zweiten Runde
gewählt: das aufgeschlagene Buch und helleres Papier mit Struktur;
Buchschrift, Seitenzahl und Initiale nicht.

Neu: `lib/theory/widgets/umblaettern.dart`, `assets/Sound/Blaettern.wav`,
`test/buchseite_test.dart` (5). Der `PageView` der Häppchen ist weg. App
997 (vorher 991). Ruhend, mitten im Umblättern und halb zurückgezogen
in 390 × 844 gerendert und angesehen. **Nicht gehört, nicht am Handy.**

### Offen

- Wie das Rascheln klingt — und ob es nach zwanzig Seiten nervt.
- Ob die Perspektive am Handy-Browser flüssig läuft.
- Frederik hat es nicht gesehen.

## 23.10.2026: die Statistik (#139)

AktivesBrett: das Statistik-Ticket — Issue #139: „Claude mach einfach
geilen scheiß, mit Monat Jahr und Wochenansicht mindestens und bau bitte
noch ein paar coole Graphen ein und so.“ In vier Fragerunden entschieden:
[ADR-0087](../decisions/0087-die-statistik.md).

| Was | Wie |
|---|---|
| **Wo** | ein eigener Kreis, oben als vierter großer, **mit dem ersten Häkchen** |
| **Zeiträume** | Woche, Monat, Jahr, Gesamt — mit Blättern zurück, nie über heute hinaus |
| **Quote** | erledigt durch fällig nach dem Plan, der damals galt; Ruhetage grau, Streak-Eis blau, zählt nicht als erledigt |
| **Vergleich** | ▲/▼ in Prozentpunkten gegen **die gleichen Tage davor**; schlechter gedämpft, nicht rot |
| **Graphen** | Kalender-Raster (Jahr wie bei GitHub), Balken, Kurve der Quote mit der Kette, Wochentage mit dem stärksten in Gold, ein Ring je Gewohnheit |
| **Je Gewohnheit** | ein Tipp auf den Ring öffnet dieselbe Statistik für sie; mit Ziel auch Summe und Schnitt |
| **Rekorde** | längste Kette, perfekte Wochen, bester Monat, meiste Häkchen an einem Tag, Häkchen insgesamt |
| **Jahresrückblick** | baut sich auf, vom 20.12. bis 7.1. angekündigt, sonst ein Knopf in der Jahresansicht |
| **Bewegung** | beim Öffnen und Blättern wachsen die Balken, die Kurve zeichnet sich, die Kästchen füllen sich |

**Gegen Claudes Empfehlung:** der Kreis oben (statt unten als fünfter
kleiner), ab dem ersten Häkchen (statt nach sieben Tagen) und **fl_chart**
(statt selbst zeichnen). Das Raster ist trotzdem gezeichnet: fl_chart hat
keins.

**Ohne Rückfrage entschieden:** Ein bester Monat braucht sieben fällige
Tage, die Gewohnheit des Jahres vierzehn. Ein Tipp aufs Raster zeigt den
Tag darunter, statt 365 Tooltips zu bauen.

**Beim Mergen:** Auf `main` stehen die Kreise seit heute ohne Namen in
zwei Holzrahmen vor dem Berg. Damit passen vier große oben ohne
Verkleinerung; die Rechnung dafür ist wieder weg.

**Beim Ansehen gefunden** (gerendert in 390 × 844 mit echter Schrift): Im
Jahresraster standen die Monate als Kästchen — der Maler nahm nicht die
Schrift der App (`gotchas.md`); an der Jahreskurve stand „JJ“, und
„100 %“ brach um.

**Eine Lücke, die bleibt:** Auf einem erledigten Tag steht bei Mengen das
Ziel, nicht mehr — beim Abhaken fällt der Zähler weg. Wer 40 statt 20
Minuten las, steht mit 20 da.

Neu: `packages/habits/lib/src/statistik.dart`, `lib/statistik/` (sechs
Dateien), `statistik_test.dart` (21), `test/statistik_screen_test.dart`
(10), fl_chart 1.3.0. App 991 (vorher 981), habits 366 (vorher 345).
Alle Zeiträume, eine Gewohnheit, die Ankündigung, der Jahresrückblick und
die Startseite gerendert und angesehen. **Nicht gespielt, nicht am
Handy.**

### Offen

- **Frederik hat ADR-0087 nicht gesehen** — es gibt jetzt acht Kreise.
- AktivesBrett hat ADR-0084, -0085 und -0086 von Frederik nicht gesehen
  (die Niederlage nimmt, Skills je Gebiet, das Haustier für alle).
- Mengen über dem Ziel werden nicht gespeichert.
- Wie schnell der Jahresrückblick bei Jahren voller Daten rechnet, ist
  nicht gemessen.

## 23.10.2026, zuletzt: die Kreise ohne Namen

Frederik: „ich würde die texte unten den buttons entfernen“. Die sieben
Kreise der Startseite tragen nur noch ihr Zeichen (ADR-0060: die App
geht ohne Lesen). Der Name bleibt für den Vorleser und als Schlüssel
für Tests (`HubCircle.keyFor`); 16 Tests suchen den Kreis jetzt darüber
statt über den Text.

**Danach** (Frederik: „dass die Button mit den Holzrahmen unten und oben
abschließen … Sie sollen sozusagen unten und oben einen rahmen bilden“):
Die beiden Holzrahmen gehen jetzt über die ganze Breite und sitzen
bündig am oberen und unteren Rand; hinter Statusleiste und Gestenleiste
des Handys liegt nur Holz (`_Leiste` mit `SafeArea` innen). Level und
Gold stehen darunter, rechts über „Heute“. Der Kasten des Mentors lässt
jetzt auch oben Platz (`MentorFlaeche.obenFrei`).

In 390 × 844 gerendert und angesehen, auch mit Statusleiste. App 981, unverändert. **Nicht am
Handy.** Offen: ob Laden und Kampf ohne Namen zu erkennen sind — ein
neuer Spieler sieht beide zum ersten Mal ohne Wort.

## 23.10.2026, danach: der Berg hinter der Startseite

Frederik schickte ein Bild (ein verschneiter Berg, Pixelart): „können
wir das als Hintergrund für den Startscreen nehmen, vielleicht mit
bisschen weniger transparenz? Und außerdem fände ich so eine Art
Holzrahmen um die Button gruppen oben und unten cool“.

| Was | Wie |
|---|---|
| **Hintergrund** | `assets/UI/Berg.jpg`, aus Frederiks Bild: unten der dunkle Streifen abgeschnitten, auf 880 × 1017 verkleinert (4,7 MB → 170 KB); füllt den Bildschirm, mittig beschnitten |
| **Schleier** | ein Viertel Leder darüber (`HomeScreen.bergSchleier`), damit Karten davor stehen |
| **Holzrahmen** | `HolzGruppe` um die drei Kreise oben und die vier unten: der Rahmen der Karten, innen abgedunkeltes Holz statt Pergament |
| **Rand** | die Startseite hat seitlich 12 statt 20 Punkte, sonst passten die vier unteren Kreise samt Rahmen nicht |

**Ohne Rückfrage entschieden:** „weniger Transparenz“ gelesen als: der
Berg kräftig, nur leicht abgedunkelt. Wer ihn heller oder dunkler will,
dreht an `bergSchleier` (0 bis 1).

In 390 × 844 gerendert und angesehen. App 981, unverändert. **Nicht am
Handy.**

### Offen

- Die Herkunft des Bildes steht nur hier: Frederiks Datei vom Desktop.
- Andere Bildschirme liegen weiter auf Leder.

## 23.10.2026: das Haustier für alle

Frederik: „ich hätte gerne das haustier auf der normalen edition“.
[ADR-0086](../decisions/0086-das-haustier-fuer-alle.md).

| Was | Wie |
|---|---|
| **Startseite** | die Karte des Tiers über „Heute“ in jeder Fassung, auch im Store-Build |
| **Wann** | erst, wenn es eine Gewohnheit gibt — vorher fragt die Startseite nach ihr, und der Mentor zeigt darauf |
| **Vorspulen** | bleibt im Entwicklermodus |

**Ohne Rückfrage entschieden:** „erst mit der ersten Gewohnheit“, damit
die drei Eier nicht neben der ersten Frage des Mentors stehen.

App 981 (vorher 980): ein Test, dass ein leerer Stand kein Ei zeigt.
**Nicht gespielt, nicht am Handy, nicht gerendert.**

### Offen

- **AktivesBrett hat es nicht gesehen** — es geht jetzt mit in den
  Tester-Build am 26.10.
- Zubehör zieht im Store-Build echtes Gold ab; `runway_sim` zählt es
  nicht.
- Ob „Heute“ mit der Karte darüber zu tief rutscht.

---

Ältere Einträge: [`verlauf.md`](verlauf.md).
