# Herkunft der Bilder in `assets/UI/`

Bisher nur für die Bilder, deren Herkunft geklärt ist. Die übrigen
(Bibliothek, Kreis-Zeichen …) stehen in `state.md`
unter „Offen“ oder sind mit pxl gezeichnet (`tool/pixel/`).

| Datei | Woher |
|---|---|
| `Laden.webp` | **mit Gemini erzeugt** (Google), von AktivesBrett, 22.11.2026 („Neu laden.webp“), unverändert übernommen. Die Fassung vom 21.11. stammte ebenfalls aus einer KI. |
| `Laden_Pfosten_links.webp`, `Laden_Pfosten_rechts.webp` | aus `Laden.webp` ausgeschnitten (`x` 0–12 und 420–432, `y` 430–600) |
| `Faehigkeiten_Hintergrund.webp` | aus einem KI-Bild von AktivesBrett, 29.11.2026 (Ruinen mit Kristall bei Nacht, 992 × 1586); **welche KI, ist offen**. Auf ein Raster von 4 Pixeln gelegt: 248 × 396, je Bildpunkt die häufigste Farbe der Blockmitte |
| `Dungeon_Hintergrund.webp` | **mit Gemini erzeugt** (Frederik, 10.12.2026, Höhlenschlund mit Fackeln, 756 × 1344). Auf ein Raster von 4 Pixeln gelegt: 189 × 336, je Bildpunkt die häufigste Farbe der Blockmitte |
| `Kreis_Kugel.webp`, `Kreis_Glanz.webp` | **mit Gemini erzeugt** (Frederik, 31.12.2026, dunkle Glaskugel, 1024 × 1024). Mit `tool/kreis_kugel.py` auf ihrem Raster von 8 Pixeln ausgeschnitten: 102 × 102, vierfach vergrößert abgelegt; Spiegelung und Schein im Glanz sind gerechnet |
| `Gewohnheit_Tafel.webp`, `Gewohnheit_Licht.webp` | **mit Gemini erzeugt** (Frederik, 31.12.2026, vier Tafeln in Türkis, Violett, Pink und Grün, 1344 × 756). Mit `tool/gewohnheitstafel.py` auf ihr Raster von 4,2 Pixeln gelegt und in Rahmen und Licht zerlegt: 270 × 34 |
| `Runenrahmen.webp` | **mit Gemini erzeugt** (Frederik, 31.12.2026, Steinrahmen mit Runen, 864 × 1152). Mit `tool/runenrahmen.py` auf ihr Raster von 2 Pixeln gelegt: 386 × 505, der Grund innen leicht durchsichtig |
| `Startseite_Nacht.webp` | **mit Gemini erzeugt** (Frederik, 31.12.2026, Tal bei Nacht mit Berg, Burg und Lagerfeuer, 756 × 1344). Mit `tool/startseite_hintergrund.py` auf ihr Raster von 2 Pixeln gelegt: 378 × 672 |

**Vor dem Store prüfen:** Ob die Nutzungsbedingungen von Gemini die
kommerzielle Nutzung erlauben, und unter welchem Konto erzeugt wurde.
Bilder von Gemini tragen ein unsichtbares Wasserzeichen (SynthID).
