# ADR-0104: Ein Platz für Hosen, ein gewürfelter Laden

**Datum:** 30.11.2026
**Status:** Aktiv
**Entschieden von:** AktivesBrett

## Kontext

AktivesBrett hat eine KI-Vorlage für eine Vampirhose geschickt und wollte
dazu „bei Ausrüstung einen neuen Slot ‚Hosen‘“. Bis dahin hatte der Held
sechs Plätze. Der Laden bot seit dem 22.11. eins je Platz und drei
gewürfelte Angebote an. Mit sieben Plätzen wären davon sieben fest
gewesen, und jeden Tag hätte eine Hose dagelegen, obwohl es nur eine gibt.

Gefragt, wie weit es gehen soll, entschied er: nur den Platz und die
Vampirhose. Die übrigen Sets bleiben, wie sie sind („darum kümmere ich
mich später“). Der Laden wird zufällig. Das Vampirset bekommt fünf Teile.

## Entscheidung

- `GearSlot.hose` ist der siebte Platz. Er führt bisher nur die
  **Vampirhose**: episch, Teil des Vampirsets, Lebensraub 3 %
  (`kraft-lebensraub-hose`), 820 Gold.
- **Das Vampirset hat fünf Teile** (`GearSet.size`). Die volle Stufe, der
  Blutpakt, greift erst mit allen fünf. Die anderen Sets bleiben bei vier.
- **Der Laden würfelt jedes seiner neun Angebote** nach Platz
  (`GearRolls.slotWeights`, die Hose wiegt wie jeder andere Platz),
  Seltenheit und Stück. Die Uids heißen `laden-<tag>-<n>`.
- **Ein Platz ohne Stück der gewürfelten Seltenheit** nimmt eines dieser
  Seltenheit von einem anderen Platz (`GearRolls.pick`). Erst danach geht
  es eine Stufe nach unten.

## Begründung

Ohne den Ausweg in `pick` hätte ein gewöhnlicher Wurf auf die Hose die
epische Vampirhose verschenkt, denn `pick` nahm dann das erste Stück des
Platzes. Ein legendärer Wurf wäre zu ihr abgesunken. So bleibt die Hose
hinter Etage zehn (ADR-0034), und kein Wurf wird schlechter als gewürfelt.

## Verworfene Alternativen

| Alternative | Warum verworfen |
|---|---|
| zehn Hosen wie auf jedem Platz | nicht gewünscht, „erstmal nur den Slot“ |
| eins je Platz plus Extras weiter | zehn Fächer, jeden Tag eine Hose |
| Hose ohne Gewicht im Würfel | dann fiele die Vampirhose nie |

## Konsequenzen

- **Wer das Vampirset mit vier Teilen voll hatte, hat es nicht mehr voll.**
  Der Blutpakt fehlt, bis die Hose da ist.
- Der Laden zeigt manchmal zwei Waffen und keinen Helm.
- **Wer heute vor dem Update kaufte, sieht sein Angebot wieder offen.** Die
  Uids haben sich geändert. Das gilt einen Tag lang.
- Auf Ebenen unter zehn weicht etwa jeder siebte Fund vom Hosenplatz auf
  einen anderen Platz aus. Die Verteilung der Plätze ist dort ungleich.
- „Je besessen alle Plätze“ zählt jetzt sieben. „Voll ausgerüstet“ hängt
  weiter an sechs.
- Auf der Figur ist die Hose nicht zu sehen.
- `runway_sim` und `pit_sim beute` sind nicht neu gelaufen.
- **Frederik hat es nicht gesehen.**
