# ADR-0106: Keine Schlüssel mehr, Dailies zahlen Gold

**Datum:** 23.12.2026
**Status:** Aktiv
**Entschieden von:** Frederik

## Kontext

Seit [ADR-0048](0048-exemplare-tagesladen-und-beute.md) gab es Schlüssel:
einen je Häkchen, bestandener Seite, richtiger Rückfrage und abgeholter
Tagesaufgabe, höchstens zehn auf Vorrat. Nach einem Sieg öffnete einer
einen Extra-Wurf auf der Kaskade (ADR-0083). Frederik: „entferne überall
die Schlüsselmechanik, da wir die nicht mehr nutzen“.

Seit Beute in der Grube selbst fällt (ADR-0083), war der Extra-Wurf ein
drittes Fenster nach Siegerblatt und Aufstieg, und im Tutorial wurde er
schon ausgelassen, weil ihn niemand erklärt hatte.

## Entscheidung

Schlüssel gibt es nicht mehr: kein Vorrat, keine Frage nach dem Sieg,
kein Zeichen im Eingang, kein „+1 Schlüssel“ beim Häkchen, auf der Seite
und bei der Rückfrage. Die **Tagesaufgaben zahlen stattdessen 5 Gold**
je abgeholter (`DailyQuests.goldPerQuest`), so viel wie ein Häkchen.

## Begründung

Die Dailies hatten den Schlüssel als einzige Belohnung; ohne ihn wären
sie leer. Gold war in einer Rückfrage gewählt. 5 Gold hält den Zufluss
klein: höchstens 15 am Tag, gegen rund 25 aus Häkchen und 11 aus der
Truhe.

## Verworfene Alternativen

| Alternative | Warum verworfen |
|---|---|
| Erfahrung für Dailies | verschiebt die Levelkurve, die mit Theoriepunkten und Fähigkeitsplätzen verzahnt ist |
| Dailies ohne Belohnung | ein Abholen-Knopf, der nichts bringt |
| Dailies auch streichen | nicht gewünscht |

## Konsequenzen

- **Abgeholte Dailies zahlen rückwirkend**: `HabitTracker.totalGold`
  rechnet sie aus der Historie, also bekommen bestehende Stände Gold für
  alles, was sie je abgeholt haben. Gold darf wachsen, nichts fällt.
- Der gespeicherte Verbrauch (`keys` im Ausrüstungsstand) wird beim
  Laden übersprungen und nicht mehr geschrieben.
- Weniger Beute: Der Extra-Wurf nach einem Sieg fällt weg. `runway_sim`
  zählt jetzt nur noch die Beute des ersten Siegs je Stufe (30 Stück in
  60 Tagen); an Tag 60 hat ein fleißiger Spieler rund 4.960 Gold.
- `pit_sim beute` ist nicht neu gelaufen; die Beute in der Grube selbst
  ist unverändert.
- Ergänzt ADR-0048 und ADR-0055, ohne sie umzuschreiben.
