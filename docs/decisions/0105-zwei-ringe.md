# ADR-0105: Zwei Ringe

**Datum:** 30.11.2026
**Status:** Aktiv
**Entschieden von:** AktivesBrett

## Kontext

AktivesBrett: „ich will das du noch einen slot für ringe hinzufügst“.
Einen Ringplatz gab es schon. Rechts neben der Figur standen drei Plätze,
links seit der Hose (ADR-0104) vier.

## Entscheidung

- **Ein zweiter Ringplatz.** Er nimmt jedes Stück, dessen Platz `ring`
  ist. Es ist **kein neuer `GearSlot`**: Laden, Beute, Katalog und
  Errungenschaften zählen weiter sieben Plätze, und kein Ring wird für
  den zweiten Platz gewürfelt.
- Im Spielstand steht er unter `equipped.ring2`. Ältere Fassungen
  überspringen den Schlüssel, der Ring liegt dort dann im Rucksack.
- **Was getragen wird, sagt `Loadout.getragene`** — eine Stelle für
  Werte, Sets und die Kräfte in der Grube.
- Ein neuer Ring nimmt erst einen freien Ringplatz. Sind beide belegt,
  ersetzt „Anlegen“ den ersten; gezogen geht er auf den Platz, auf dem
  er losgelassen wird. Liegt er schon auf dem anderen, tauschen die zwei.
- **Ein Ring misst sich am schwächeren der beiden** (`vergleichsStueck`)
  — für Pfeil, Ausschuss und den Vergleich im Blatt.

## Verworfene Alternativen

| Alternative | Warum verworfen |
|---|---|
| `GearSlot.ring2` | jede Liste über alle Plätze würfelte, zählte und prüfte ihn mit — Laden, Beute, `catalog_test` („jeder Platz führt zehn“) |

## Konsequenzen

- **Ein Ring mehr ist mehr Kraft.** Die Ringe tragen Fähigkeitsstärke,
  Mana und die teuersten Abklingzeit; zwei davon sind nicht gemessen.
  `pit_sim` ist nicht gelaufen.
- Wer schon einen zweiten Ring im Rucksack hat, muss ihn selbst anlegen.
- Auf Ebenen mit vielen Ringen fällt weniger Ausschuss an: Ein Ring ist
  erst schlechter, wenn beide Plätze belegt sind.
- **Frederik hat es nicht gesehen.**
