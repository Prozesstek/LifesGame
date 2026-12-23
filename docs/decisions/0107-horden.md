# ADR-0107: Je tiefer die Etage, desto größer die Horde

**Datum:** 23.12.2026
**Status:** Aktiv
**Entschieden von:** Frederik (der Wunsch), Claude (Zahlen und Grenzen)

## Kontext

Frederik: „kriegen wir es hin, dass die Gegnerhorden in den Dungeons gerade
bei steigendem Level mehr werden?“ Bis dahin hing die Zahl der Gegner nur an
der Zahl der Räume (ADR-0063: „ersetzt, stellt nicht dazu“). Ein Raum auf
Etage 40 war so voll wie einer auf Etage 1, nur waren die Gegner härter.

## Entscheidung

Ein Raum wird mit der Etage voller: auf Etage 1 wie im Katalog, auf Etage 30
das 2,2-Fache, höchstens das 2,5-Fache. Die Neuen sind Fussvolk oder Rudel und
stehen in Trupps (ADR-0108). Der Einzelne wird dafür weicher
und zahmer, und was je Gegner fällt, fällt im selben Maß seltener.

## Begründung

Mehr Gegner bei gleicher Stärke wären nur eine zweite, unsichtbare
Schwierigkeitskurve neben `PitStage`. So ändert sich, wie sich ein Raum
anfühlt, und nicht, wie weit jemand kommt. Gemessen mit
`dart run tool/pit_sim.dart horde`.

| Held | Etage | Gegner ohne / mit | Siege des Bots |
|---|---|---|---|
| Tag 14 | 6 | 20 / 24 | 100 % / 100 % |
| Tag 30 | 10 | 28 / 39 | 8 % / 25 % |
| Level 30 | 26 | 37 / 74 | 100 % / 100 % |
| Level 50 | 36 | 37 / 89 | 67 % / 67 % |

12 Läufe je Feld; ein Unterschied von zwei Siegen ist Zufall. Ein Sieg
dauert bis zu 16 s länger, die Funde bleiben gleich (höchstens 1,8 weniger).

## Verworfene Alternativen

| Alternative | Warum verworfen |
|---|---|
| Mehr Räume | verlängert den Lauf, macht ihn nicht voller |
| Gleich starke Gegner dazu | verschiebt jede Wand nach oben |
| Auch mehr Schützen | zwanzig Geschosse zugleich lassen sich nicht umlaufen |
| Horden auch in der Tagesgrube | ihre sieben Sätze sind auf die alte Karte eingemessen (ADR-0072) |

## Konsequenzen

- Flächenschaden wird tief unten mehr wert, Einzelschaden weniger.
- Das Bestiarium füllt sich auf tiefen Etagen schneller.
- Die Grube und die Tagesgrube bauen verschieden (`LevelBuilder.build(horde:)`).
- Das Fussvolk überwiegt: Der zweite Nahkämpfer stellt nur noch die Hälfte der
  Plätze, die der Katalog vorsieht, nicht die Hälfte aller.
