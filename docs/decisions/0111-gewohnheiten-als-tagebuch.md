# ADR-0111: Die Gewohnheiten stehen in einem Tagebuch

**Datum:** 01.01.2027
**Status:** Aktiv
**Entschieden von:** Frederik

## Kontext

Der Gewohnheiten-Bildschirm trug nach ADR-0110 dunkle Metalltafeln vor einer
gezeichneten Landschaft. Frederik brachte einen Entwurf: die Gewohnheiten als
Einträge in einem aufgeschlagenen Tagebuch, darüber die vier Gebiete als
Wimpel mit Wachssiegel. Die Gebietstafeln, am selben Tag gebaut, fallen damit
wieder weg.

## Entscheidung

Der Bildschirm ist ein Buch vor dem Tal der Startseite (`Tagebuch`). Es steht
fest, die Einträge rollen auf seiner Seite. Die Gebiete sind Wimpel
(`GebietWimpel`), der Fortschritt ist ein Ring im Siegel. **Das Kreuz auf jedem
Eintrag ist weg**: Halten öffnet das Fenster „Wann machst du das?“, dort steht
„Entfernen“.

## Begründung

Ein Habit-Tracker ist ein Tagebuch; das Bild erklärt den Bildschirm ohne Wort
(ADR-0060). Papier gibt es in der App schon, im Lernbuch. Seine Tinte und
Schrift gelten hier mit (`BuchStil`). Das Kreuz stoppte ohne Rückfrage und lag
nah an der Fläche, auf die man zum Abhaken tippt.

„Entfernen“ hieß in dem Fenster bis dahin „den Auslöser löschen“. Zweimal
dasselbe Wort wäre eine Falle. Den Auslöser nimmt jetzt weg, wer das Feld
leert oder die Kopplung abwählt.

## Verworfene Alternativen

| Alternative | Warum verworfen |
|---|---|
| Die Gebietstafeln behalten | Metall vor Papier; der Entwurf hat Wimpel |
| Das Kreuz als kleine Tinte | war im Versuch gebaut, machte jede Zeile unruhig |
| Gotische Schrift für den Titel | stünde nur auf diesem einen Bildschirm |

## Konsequenzen

- ADR-0110 („jede Fläche ist Stein“) hat hier eine Ausnahme, wie beim
  Lernbuch und beim Laden. „Heute“ auf der Startseite bleibt Stein.
- **Dass man halten kann, sagt nichts auf dem Bildschirm.** Wer das nicht
  weiß, findet „Entfernen“ nicht.
- Entfernen fragt nicht nach. Die Kette pausiert, über das Plus kommt die
  Gewohnheit zurück.
- Lange Namen brechen eher um: Die Seite ist schmaler als der Bildschirm.
- Die Vorlage des Buchs ist 756 Pixel breit und auf dem Handy etwas weich.
