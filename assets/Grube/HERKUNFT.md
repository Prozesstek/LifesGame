# Herkunft der Bilder in `assets/Grube/`

Aus Frederiks Download-Paket (`Desktop\Pixelart\Runtergeladen\Kampf`),
übernommen am 21.09.2026. **Die Lizenz hat Frederik geprüft** — sie
erlaubt die Verwendung im Spiel.

| Datei | Aus dem Paket |
|---|---|
| `Soldier_*.png` | `Characters/Soldier/Soldier/` — der Held |
| `Orc_*.png` | `Characters/Orc/Orc/` — das Fussvolk |
| `BloodshotEye.png` | `Characters/Basic Monster Animations/Bloodshot Eye/` — der Schütze |
| `CrushingCyclops.png` | `Characters/Basic Monster Animations/Crushing Cyclops/` — der Wächter „Zyklop“ |
| `HumongousEttin.webp` | `Characters/Basic Monster Animations/Humongous Ettin/` — der Wächter „Zweikopf“ (01.10.2026) |
| `CrimsonSlaad.png` | `Characters/Basic Monster Animations/Crimson Slaad/` — der Wächter „Schlund“ (01.10.2026) |
| `SwampTroll.png` | `Characters/Basic Monster Animations/Swamp Troll/` — der Wächter „Sumpftroll“ (01.10.2026) |
| `DeathSlime.png` | `…/Death Slime/` — der Schleim (01.10.2026) |
| `OchreJelly.png` | `…/Ochre Jelly/` — der Schleimling, in den er zerfällt (01.10.2026) |
| `BlindedGrimlock.png` | `…/Blinded Grimlock/` — der Grimlock (01.10.2026) |
| `ShriekerMushroom.png` | `…/Shrieker Mushroom/` — der Kreischpilz (01.10.2026) |
| `FungalMyconid.png` | `…/Fungal Myconid/` — der Sporenpilz (01.10.2026) |
| `OcularWatcher.png` | `…/Ocular Watcher/` — das Wächterauge (01.10.2026) |
| `RedCap.png` | `Characters/Basic Monster Animations/Red Cap/` — der Kobold (schnell) |
| `StoneTroll.png` | `Characters/Basic Monster Animations/Stone Troll/` — der Troll (gross) |

Dazu zwei eigene Zeichnungen von Frederik, 64 × 64 gezeichnet, als
256 × 256 abgelegt, übernommen am 24.09.2026:

| Datei | Wofür |
|---|---|
| `Stein.webp` | die Wände der Grube und der Felswurf des Wächters |
| `Fledermaus.png` | die Fledermaus (sechste Gegnerart) |

Ebenfalls Frederiks Zeichnungen, 256 × 256, nahtlos:

| Datei | Wofür | Übernommen |
|---|---|---|
| `Boden.png` | der Boden der Grube | 27.09.2026 |
| `BodenMoos.png` | derselbe Boden mit Moos, auf einzelnen Flecken | 28.09.2026 |
| `BodenRisse.png` | derselbe Boden mit Rissen, auf einzelnen Flecken | 28.09.2026 |

Diese drei liegen seit dem 29.12.2026 ungenutzt; der Boden sind jetzt acht
Platten aus Frederiks Vorlage `docs/vorlagen/boden/bodenplatten.jpg`,
geschnitten mit `tool/bodenplatten.py`, je 110 × 110: `Platte_Glatt`,
`_Risse`, `_Moos`, `_Rune`, `_Pfuetze`, `_Gras`, `_Geroell`, `_Gitter`.
`Platte_Gras_Rand` und `Platte_Moos_Rand` rechnet dasselbe Skript daraus.
**Womit die Vorlage gemacht ist, ist offen.**

Die Mauern seit dem 30.12.2026: `Wand_Glatt`, `_Risse`, `_Moos`, `_Runen`,
`_Nass`, `_Bewuchs`, `_Schutt`, dazu `Wand_Krone` und `Wand_Fackel`,
geschnitten mit `tool/wandstuecke.py` aus Frederiks Vorlage
`docs/vorlagen/boden/waende.jpg`. **Mit Gemini erzeugt** (Dateiname);
ob dessen Bedingungen das erlauben, vor dem Store klären.

Offen: **Quelle und Urheber** als Link nachtragen, damit die Lizenz auch
für den anderen nachprüfbar ist. Im Paket liegt keine Lizenzdatei.

Welche Datei wem gehört und wie viele Bilder ein Streifen hat, steht in
`lib/action/action_sprites.dart` (`GrubeFiguren`) — nicht in den
Dateinamen. `test/action_sprites_test.dart` liest die Dateien und prüft
die Zahlen nach.

Dazu der Ritter (13.12.2026, AktivesBrett):

| Datei | Wofür |
|---|---|
| `Ritter_Idle_Ohne.webp`, `Ritter_Lauf_Ohne.webp`, `Ritter_Hieb_Ohne.webp`, `Ritter_Bogen.webp`, `Ritter_Bogen_Idle.webp`, `Ritter_Bogen_Lauf.webp`, `Pfeil.webp` | der Held, 28 Bilder Stehen ohne Waffe (die Waffe kommt aus dem Laden) und 14 Bilder Laufen, ebenso ohne Waffe (derselbe Schritt wie der alte Lauf mit Schwert) und 8 Bilder Hieb ohne Waffe — mit Gemini erzeugt und gepixelt; **ob Geminis Bedingungen das erlauben, ist offen**, vor dem Store klären |
| `Crit.webp` | der Stern über einem kritischen Treffer (16.12.2026, AktivesBrett) — **Herkunft der Vorlage offen** |
