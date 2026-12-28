# ADR-0109: Itemlevel — Beute und Laden wachsen mit

**Datum:** 23.12.2026
**Status:** Aktiv
**Entschieden von:** Frederik, in zwei Fragerunden mit Claude
**Ändert:** [ADR-0072](0072-die-tagesgrube.md) (der Tagesdungeon zahlte nur
Ruhm), [ADR-0081](0081-der-rucksack-und-das-schloss.md) (erst die
Seltenheit, dann die Werte)
**Vorlage:** [`itemlevel.md`](../vorlagen/itemlevel.md)

## Kontext

Frederik: Items sollen „öfter gefunden werden können und besser mit dem
Level werden. Eben wie bei Diablo und Path of Exile“. Bis dahin würfelte ein
Kurzbogen von Etage 40 dieselben Werte wie einer von Etage 1, im Laden stieg
nur die Seltenheit, und ab Etage 20 änderte sich gar nichts mehr.

## Entscheidung

| Was | Wie |
|---|---|
| **Itemlevel** | die Etage, **nie höher als das Charakterlevel**; je Level +3 % des Katalogwerts auf Angriffsschaden, Fähigkeitsstärke, Leben und Abwehr (`ItemLevel`) |
| **Laden** | dasselbe aus der tiefsten geschafften Etage, zum selben Preis |
| **Seltenheit** | steigt auch ab Etage 30, 40 und 60 noch (`GearRolls.weightsFor`) |
| **In Form** | jeder vierte Fund ist eine Seltenheit höher (`GearRolls.formLuck`), eingefroren beim Hinabsteigen |
| **Tagesdungeon** | ein Sieg bringt ein Stück, gewürfelt auf der eigenen tiefsten Etage (`GearLoot.daily`) |
| **Alte Stücke** | Level 1, Werte unverändert |

**Nicht geändert:** Je Lauf fällt so viel wie vorher, was am Boden liegen
bleibt, ist weg, und geschaffte Etagen lassen sich nicht wiederholen.

## Begründung

Das Charakterlevel als Grenze hält den Grundsatz, dass Gewohnheiten und
Theorie stark machen und nicht das Spielen allein. Mana, Nachfluss und
Abklingzeit wachsen nicht mit, sonst bremste Mana nicht mehr.

Gemessen mit `pit_sim itemlevel` (Bot, 16 Läufe je Feld, zwei Ringe, Siege
ohne / mit Itemlevel):

| Held | Etage | ohne Form | in Form |
|---|---|---|---|
| Level 17, Ungewöhnliches | 18 | 0 / 44 % | 81 / 100 % |
| Level 29, bestes Gear | 34 | 0 / 100 % | 25 / 100 % |
| | 36 | 0 / 19 % | 0 / 94 % |
| Level 50, bestes Gear | 44 | 0 / 50 % | 0 / 100 % |
| | 48 | 0 / 0 % | 0 / 0 % |

Die Wand rückt um rund zwei bis vier Etagen. Die Gegner sind deshalb nicht
nachgestellt.

**Der Vergleich** rechnet eine Seltenheit wie zehn Itemlevel. Bei „erst die
Seltenheit“ bliebe ein ungewöhnliches Stück von Etage 3 für immer besser als
ein gewöhnliches von Etage 30, und „Schlechteres“ zeigte auf das Falsche.

## Verworfene Alternativen

| Alternative | Warum verworfen |
|---|---|
| Geschaffte Etagen wiederholen, Beuteläufe | Frederik: der Dungeon soll bleiben, wie er ist |
| Mehr Funde je Lauf, Liegengebliebenes beim Sieg einsammeln | Frederik hat widersprochen |
| Preis im Laden steigt mit dem Level | das Gold wächst nicht mit, der Laden würde unbezahlbar |
| 5 % je Level | verschiebt die Wand weiter, ohne dass Neues dazukommt |

## Konsequenzen

- Wer weiterkommt, ersetzt seine Ausrüstung öfter, auch durch dasselbe Stück
  auf höherem Level.
- Ein Stück aus dem Tagesdungeon lässt sich verkaufen. Das ist täglich etwas
  zusätzliches Gold; `runway_sim` zählt es nicht.
- Der Vergleich über Seltenheiten bleibt eine Faustregel; Kräfte und Sets
  zählt er nicht.
- Zufällige Eigenschaften (Affixe) sind nicht gebaut.
