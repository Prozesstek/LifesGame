# Designphilosophie: Mystical Dark Fantasy Pixel Art

> Vorgabe von Frederik, 30.12.2026, im Wortlaut. **Sie entscheidet, wenn
> etwas an der Oberfläche unklar ist.** Wie sie gebaut ist, steht in
> [ADR-0110](../decisions/0110-stein-und-metall.md); was noch fehlt, unten.

Eine geheimnisvolle Fantasy-Welt, die von uralten Ruinen, vergessenen
Zivilisationen, magischen Energien und gefährlichen Kreaturen geprägt ist. Die
Benutzeroberfläche fügt sich nahtlos in diese Welt ein, statt wie eine separate
App darübergelegt zu wirken.

- **Oberflächen:** Dunkelblaue, anthrazitfarbene und leicht transparente Panels
  mit subtilen Texturen. Filigrane Metall- und Steinrahmen statt überladener
  Holz- und Goldverzierungen.
- **Farbgebung:** Dunkelblau, Anthrazit und Violett als Grundlage. Türkis und
  Cyan für Magie und Interaktionen. Gold ausschließlich für besondere
  Belohnungen und wichtige Elemente.
- **Hintergründe:** Hochwertige Pixel-Art-Umgebungen mit räumlicher Tiefe,
  atmosphärischem Nebel, Lichtquellen und liebevollen Details. Jeder
  Spielbereich erhält eine eigene Umgebung.
- **Icons:** Einheitliche Pixel-Art-Optik mit klaren Silhouetten, detaillierter
  Ausarbeitung und konsistenter Beleuchtung.
- **Animationen:** Dezente magische Partikel, fließende Energie, leuchtende
  Runen und atmosphärische Bewegungen. Keine übertriebenen Effekte.
- **Items:** Gegenstände werden wie besondere Artefakte inszeniert. Ihre
  Seltenheit wird durch eigene Farben, Materialien und gezielte magische Effekte
  vermittelt.
- **Typografie:** Mittelalterlich inspirierte Schrift für Überschriften, gut
  lesbare und klare Schrift für Informationen und Spielwerte.
- **Navigation:** Einheitliche runde Icons, dezente Metallrahmen und eindeutige
  Zustände für aktive, inaktive und neue Inhalte.

**Wichtigste Gestaltungsregel:** Die Spielwelt steht im Mittelpunkt. Die UI soll
sich organisch in sie integrieren, Informationen klar vermitteln und besondere
Momente emotional verstärken.

**Vermeide unbedingt** generisches Mobile-Game-Design, überladene goldene
Rahmen, unnötige Dekorationen, übermäßige Glanzeffekte und Stilbrüche zwischen
verschiedenen Screens.

Das Ergebnis soll sich wie ein zusammenhängendes, hochwertiges
Indie-Fantasy-RPG anfühlen – geheimnisvoll, atmosphärisch und episch.

## Zwei Ausnahmen (Frederik, 30.12.2026)

**Der Laden und die Bibliothek bleiben in warmer Holzoptik**: „der Laden kann
in der Holzoptik von vorher bleiben ebenso wie die Bibliothek“. Es sind
bewohnte Räume in der dunklen Welt, kein Stilbruch. Im Laden sind auch das
Schild, der Zurück-Pfeil, „Kaufen“ und die Fächer aus Holz (`LadenHolz`).

## Was noch fehlt (Stand 30.12.2026)

- **Gemalte Umgebungen** für Gewohnheiten, Charakter, Statistik, Sammlung und
  Einstellungen. Dort liegt bis dahin ein im Code gezeichneter Ort (`Umgebung`).
- **Die Zeichen** im Inneren (Buch, Pokal, Schloss …) sind Systemzeichen.
