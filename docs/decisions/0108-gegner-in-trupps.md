# ADR-0108: Gegner stehen in losen Trupps statt auf festen Plätzen

**Datum:** 23.12.2026
**Status:** Aktiv
**Entschieden von:** Frederik (der Wunsch), Claude (das Verfahren)

## Kontext

Frederik: „in ‚natürlicher‘ Anordnung spawnen bisschen wie bei Path of Exile
oder Diablo und man nicht so sieht, dass sie festgelegte Spawnpunkte haben“.
Die Räume im Katalog sind von Hand gezeichnet, ihre Gegner standen
spiegelgleich, genau in der Mitte ihres Feldes und jedes Mal am selben Platz.

## Entscheidung

Der Katalog sagt nur noch, **wer** in einem Raum ist und wo Wände stehen. **Wo**
jemand steht, würfelt `Aufstellung` je Lauf: Fussvolk und Rudel in Trupps zu
dritt bis sechst (in Horden größer) mit ausgefranstem Rand, ab und zu ein
Einzelgänger, Schützen ein paar Felder daneben. Jeder steht etwas neben der
Mitte seines Feldes und schaut nach links oder rechts.

## Begründung

Die Räume bleiben das, was sie gut können: Deckung, Engstellen, eine Mischung
mit Absicht. Gestellt wird mit eigenem, gesätem Würfel und ohne
Winkelfunktionen, damit die Tagesgrube auf jedem Gerät dieselbe bleibt.

## Verworfene Alternativen

| Alternative | Warum verworfen |
|---|---|
| Nur ein kleiner Versatz je Gegner | das Muster bliebe erkennbar |
| Jeder für sich ausgewürfelt | sieht verstreut aus, nicht nach Trupps |
| Mehr gezeichnete Räume | auch die kennt man nach einer Woche |

## Konsequenzen

- Was ein Raum über Plätze erzählt (Schütze hinter der Mauer), gilt nicht mehr.
- Die Tagesgrube steht anders da und wurde nachgestellt: Montag und Dienstag
  von 12 auf 11, Samstag von 13 auf 11, Sonntag von 13 auf 12.
- Dabei gefunden: Der Bot schoss mit Bogen endlos in Mauerecken, bis die Uhr
  ablief (`hasShotTarget` tastete zu grob ab). Alle Quoten mit Bogen seit dem
  13.12. waren deshalb zu niedrig.
