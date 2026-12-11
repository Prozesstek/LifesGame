import 'item.dart';
import 'prices.dart';

/// Alles, was der Shop führt.
///
/// **Zehn Stücke je Platz, fünf Seltenheiten** (bis ADR-0077 acht). Fünf davon sind von
/// Anfang an kaufbar — zwei gewöhnliche, zwei ungewöhnliche, ein seltenes
/// (ADR-0029). Der Laden soll dreißig Tage lang etwas zu entscheiden geben;
/// mit neun Stücken war nach zwei Wochen alles gesehen.
///
/// **Die drei übrigen hängen an der Gegnerreihe** (ADR-0034): zwei
/// epische ab Etage zehn, ein legendäres ab Etage zwanzig. Sie tragen
/// keine Set-Marke — ein Set soll in dreißig Tagen erreichbar bleiben — und
/// sind nur mäßig teurer als Selten: Die Sperre ist die Hürde, nicht der
/// Preis.
///
/// **Die Waffen sind der Sonderfall.** Jede bringt eine eigene Fähigkeit
/// mit — `test/abilities_seam_test.dart` in der App besteht darauf, und
/// zu Recht: Der Waffenslot ist auf Level 1 der einzige offene
/// (ADR-0016). Damit ist die Waffe der einzige Platz, auf dem der Preis
/// keine Rangfolge ist, sondern eine Richtung.
///
/// **Warum die Energie-Stücke die interessanten sind.** Das Konzept
/// (Abschnitt 3.1) warnt ausdrücklich davor, dass Ausrüstung nur Zahlen
/// erhöht: „Ein Ring, der Energie schneller füllt, erzeugt eine
/// Entscheidung. +3 Angriff nicht." Energie ist im Kampf die einzige
/// taktische Ressource — ein Punkt mehr heißt, dass der Wuchtschlag eine
/// Runde früher bezahlbar ist. Deshalb sitzt Energie auf Ring und
/// Talisman, den beiden Plätzen ohne Rüstungsfunktion.
abstract final class GearCatalog {
  static const List<GearItem> all = <GearItem>[
    // ---------------------------------------------------------------
    // Waffe — fünf Rhythmen, keine Leiter
    //
    // **Der einzige Platz, auf dem der Preis wenig sagt.** Jede Waffe
    // bringt eine eigene Fähigkeit mit (`AbilityCatalog.weaponMoves`),
    // und die unterscheiden sich nicht in „mehr" oder „weniger", sondern
    // in *Schaden jetzt* gegen *Energie für später*. Der Kriegsstab
    // richtet je Treffer am wenigsten an und ist trotzdem das seltene
    // Stück: Er bezahlt die teuren Fähigkeiten auf den Plätzen 2 bis 4 —
    // und die gibt es erst später (ADR-0016, ADR-0029).
    // ---------------------------------------------------------------
    GearItem(
      id: 'gear-kurzbogen',
      setId: 'set-ruhiger-stand',
      name: 'Kurzbogen',
      slot: GearSlot.waffe,
      rarity: GearRarity.common,
      price: GearPrices.waffeCommon1,
      bonus: GearBonus(attack: 1),
      why: 'Der Bogen, mit dem jeder anfängt — nur ein gepflegter. Sein '
          'Bogenschuss ist genau der Zug, den ein Charakter ohne Waffe '
          'schon hat: ausgewogen, ohne Schwäche, ohne Aussage.',
    ),
    GearItem(
      id: 'gear-uebungsklinge',
      setId: 'set-eiserner-wille',
      name: 'Übungsklinge',
      slot: GearSlot.waffe,
      rarity: GearRarity.common,
      price: GearPrices.waffeCommon2,
      bonus: GearBonus(attack: 2),
      why: 'Der Hieb trifft härter als jeder andere Waffenzug und bringt '
          'dafür am wenigsten Energie. Auf Level 1, wo nur der Waffenplatz '
          'offen ist, gibt es nichts, wofür sich Energie lohnen würde — '
          'hier ist sie die beste Wahl im Laden.',
    ),
    GearItem(
      id: 'gear-streitkolben',
      name: 'Streitkolben',
      slot: GearSlot.waffe,
      rarity: GearRarity.uncommon,
      price: GearPrices.waffeUncommon1,
      bonus: GearBonus(attack: 3),
      why: 'Der einzige Waffenzug, der etwas anrichtet außer Schaden: Sein '
          'Wuchtstoß senkt die Verteidigung des Gegners. Gegen den '
          'Bergwaechter zählt das mehr als zwei Punkte Angriff.',
    ),
    GearItem(
      id: 'gear-geschliffene-klinge',
      name: 'Geschliffene Klinge',
      slot: GearSlot.waffe,
      rarity: GearRarity.uncommon,
      price: GearPrices.waffeUncommon2,
      bonus: GearBonus(attack: 4),
      why: 'Dünn und scharf: zwei schnelle Stiche statt eines schweren '
          'Hiebs. Je Treffer richtet sie weniger an als die Übungsklinge — '
          'sie lohnt sich erst, wenn auf den freien Plätzen etwas liegt, '
          'das Energie kostet.',
    ),
    GearItem(
      id: 'gear-kriegsstab',
      setId: 'set-sturmruf',
      name: 'Kriegsstab',
      slot: GearSlot.waffe,
      rarity: GearRarity.rare,
      price: GearPrices.waffeRare,
      bonus: GearBonus(attack: 2, abilityPower: 4, maxEnergy: 1),
      why: 'Fünf Energie je Runde, dazu ein Punkt mehr Vorrat. Damit wird '
          'Sternenfall (kostet zehn) überhaupt spielbar. Wer nur zuschlagen '
          'will, ist mit der halb so teuren Übungsklinge besser bedient.',
    ),

    // Hinter der Gegnerreihe (ADR-0034): keine Set-Marke, dafür je ein
    // Rhythmus, den es unter den fünf ersten nicht gab.
    GearItem(
      id: 'gear-zweihaender',
      name: 'Zweihänder',
      slot: GearSlot.waffe,
      rarity: GearRarity.epic,
      price: GearPrices.waffeEpic1,
      bonus: GearBonus(attack: 5),
      why: 'Der härteste Einzelschlag im Spiel — und der langsamste Weg zu '
          'Energie. Wer ihn trägt, spielt fast nur diesen einen Zug. Ab '
          'Etage zehn im Dungeon.',
    ),
    GearItem(
      id: 'gear-langbogen',
      name: 'Langbogen',
      slot: GearSlot.waffe,
      rarity: GearRarity.epic,
      price: GearPrices.waffeEpic2,
      bonus: GearBonus(attack: 5, maxHp: 10),
      why: 'Zwei Pfeile, zwei Tipps. Jeder für sich schwach, beide zusammen '
          'etwa ein Bogenschuss — aber mit zwei Chancen auf Perfect und '
          'deutlich mehr Energie je Runde.',
    ),
    GearItem(
      id: 'gear-sonnenklinge',
      name: 'Sonnenklinge',
      slot: GearSlot.waffe,
      rarity: GearRarity.legendary,
      power: 'legendaer-sonnenglut',
      price: GearPrices.waffeLegendary,
      bonus: GearBonus(attack: 6, abilityPower: 3, maxEnergy: 1),
      why: 'Der einzige Waffenzug mit einer Perfect-Wirkung: Ein perfekter '
          'Treffer entzündet den Gegner, ohne Energie zu kosten. Verdient '
          'ab Etage zwanzig im Dungeon.',
    ),

    // ---------------------------------------------------------------
    // Rüstung — Leben und Verteidigung, der Platz zum Aushalten
    // ---------------------------------------------------------------
    GearItem(
      id: 'gear-lederwams',
      name: 'Lederwams',
      slot: GearSlot.ruestung,
      rarity: GearRarity.common,
      price: GearPrices.ruestungCommon1,
      bonus: GearBonus(maxHp: 16, defense: 1),
      why: 'Lebenspunkte verlängern den Kampf, und ein längerer Kampf gibt '
          'der Energieleiste Zeit, überhaupt eine Rolle zu spielen.',
    ),
    GearItem(
      id: 'gear-gestepptes-wams',
      setId: 'set-sturmruf',
      name: 'Gestepptes Wams',
      slot: GearSlot.ruestung,
      rarity: GearRarity.common,
      price: GearPrices.ruestungCommon2,
      bonus: GearBonus(maxHp: 24, defense: 1),
      why: 'Mehr Polster bei gleicher Verteidigung. Acht Lebenspunkte sind '
          'grob eine Runde länger stehen bleiben — und eine Runde reicht '
          'für einen teuren Zug.',
    ),
    GearItem(
      id: 'gear-schuppenpanzer',
      name: 'Schuppenpanzer',
      slot: GearSlot.ruestung,
      rarity: GearRarity.uncommon,
      price: GearPrices.ruestungUncommon1,
      bonus: GearBonus(maxHp: 32, defense: 3),
      why: 'Das Stück, mit dem der Bergwaechter kippt: Er schlägt hart, und '
          'genau dagegen wirkt Verteidigung am stärksten.',
    ),
    GearItem(
      id: 'gear-kettenpanzer',
      setId: 'set-ruhiger-stand',
      name: 'Kettenpanzer',
      slot: GearSlot.ruestung,
      rarity: GearRarity.uncommon,
      price: GearPrices.ruestungUncommon2,
      bonus: GearBonus(maxHp: 40, defense: 3),
      why: 'Der Schuppenpanzer mit acht Lebenspunkten mehr. Wer den '
          'Bergwaechter knapp verliert, gewinnt ihn damit knapp.',
    ),
    GearItem(
      id: 'gear-plattenharnisch',
      setId: 'set-eiserner-wille',
      name: 'Plattenharnisch',
      slot: GearSlot.ruestung,
      rarity: GearRarity.rare,
      price: GearPrices.ruestungRare,
      bonus: GearBonus(maxHp: 44, defense: 4),
      why: 'Vier Punkte Verteidigung gibt es sonst auf keinem Platz. Sie '
          'senken jeden eingehenden Treffer anteilig — gegen harte Gegner '
          'wirken sie deshalb stärker als gegen weiche.',
    ),

    GearItem(
      id: 'gear-drachenschuppenpanzer',
      setId: 'set-drache',
      name: 'Drachenschuppenpanzer',
      slot: GearSlot.ruestung,
      rarity: GearRarity.epic,
      price: GearPrices.ruestungEpic1,
      bonus: GearBonus(maxHp: 50, defense: 4, maxEnergy: 1),
      why: 'Der erste Panzer, der auch Energie gibt. Wer bisher zwischen '
          'Aushalten und Zuschlagen wählen musste, bekommt hier ein Stück '
          'von beidem. Ab Etage zehn.',
    ),
    GearItem(
      id: 'gear-runenharnisch',
      name: 'Runenharnisch',
      slot: GearSlot.ruestung,
      rarity: GearRarity.epic,
      price: GearPrices.ruestungEpic2,
      bonus: GearBonus(maxHp: 56, defense: 5),
      why: 'Fünf Punkte Verteidigung — einen mehr, als der Plattenharnisch '
          'je hatte. Gegen den Erzdämon ist das der Unterschied zwischen '
          'zwölf und fünfzehn Runden.',
    ),
    GearItem(
      id: 'gear-titanenpanzer',
      name: 'Titanenpanzer',
      slot: GearSlot.ruestung,
      rarity: GearRarity.legendary,
      power: 'legendaer-steinerne-haut',
      price: GearPrices.ruestungLegendary,
      bonus: GearBonus(maxHp: 64, defense: 5, maxEnergy: 1),
      why: 'Der Panzer für die letzten zehn Etagen. Vierundsechzig '
          'Lebenspunkte sind mehr, als ein frischer Charakter am ersten Tag '
          'überhaupt hat. Verdient ab dem Bergwächter.',
    ),

    // ---------------------------------------------------------------
    // Helm — der billigste Einstieg, später Leben und Verteidigung
    // ---------------------------------------------------------------
    GearItem(
      id: 'gear-lederkappe',
      name: 'Lederkappe',
      slot: GearSlot.helm,
      rarity: GearRarity.common,
      price: GearPrices.helmCommon1,
      bonus: GearBonus(maxHp: 8),
      why: 'Der billigste Platz, und der erste, den man belegen sollte: '
          'Lebenspunkte wirken gegen jeden Gegner gleich gut.',
    ),
    GearItem(
      id: 'gear-eisenhaube',
      setId: 'set-eiserner-wille',
      name: 'Eisenhaube',
      slot: GearSlot.helm,
      rarity: GearRarity.common,
      price: GearPrices.helmCommon2,
      bonus: GearBonus(maxHp: 14),
      why: 'Sechs Lebenspunkte mehr als die Lederkappe, zum immer noch '
          'zweitbilligsten Preis im Laden. Wer nicht weiß, wo er anfangen '
          'soll, fängt hier an.',
    ),
    GearItem(
      id: 'gear-schuppenhaube',
      setId: 'set-sturmruf',
      name: 'Schuppenhaube',
      slot: GearSlot.helm,
      rarity: GearRarity.uncommon,
      price: GearPrices.helmUncommon1,
      bonus: GearBonus(maxHp: 18, defense: 1),
      why: 'Der erste Helm, der auch Verteidigung mitbringt. Ab hier zählt '
          'der Platz gegen starke Gegner doppelt.',
    ),
    GearItem(
      id: 'gear-visierhelm',
      name: 'Visierhelm',
      slot: GearSlot.helm,
      rarity: GearRarity.uncommon,
      price: GearPrices.helmUncommon2,
      bonus: GearBonus(maxHp: 24, defense: 1),
      why: 'Sechs Lebenspunkte über der Schuppenhaube. Ein ruhiger Kauf für '
          'alle, die lieber lange stehen als schnell treffen.',
    ),
    GearItem(
      id: 'gear-turnierhelm',
      setId: 'set-ruhiger-stand',
      name: 'Turnierhelm',
      slot: GearSlot.helm,
      rarity: GearRarity.rare,
      price: GearPrices.helmRare,
      bonus: GearBonus(maxHp: 26, defense: 2),
      why: 'Zwei Punkte Verteidigung auf dem Kopf. Zusammen mit einem '
          'Panzer ist das der Unterschied zwischen zehn und dreizehn '
          'Runden gegen den Bergwaechter.',
    ),

    GearItem(
      id: 'gear-drachenhelm',
      setId: 'set-drache',
      name: 'Drachenhelm',
      slot: GearSlot.helm,
      rarity: GearRarity.epic,
      price: GearPrices.helmEpic1,
      bonus: GearBonus(attack: 1, maxHp: 30, defense: 2),
      why: 'Der erste Helm mit Angriff. Ein Punkt klingt nach wenig — aber '
          'er wirkt auf jeden Zug, den man in den nächsten zwanzig Etagen '
          'drückt. Ab Etage zehn.',
    ),
    GearItem(
      id: 'gear-runenkrone',
      name: 'Runenkrone',
      slot: GearSlot.helm,
      rarity: GearRarity.epic,
      price: GearPrices.helmEpic2,
      bonus: GearBonus(
        maxHp: 30,
        defense: 2,
        maxEnergy: 1,
      ),
      why: 'Energie auf dem Kopf, zum ersten Mal. Wer Ring und Talisman '
          'schon auf Energie hat, kommt hier auf den Vorrat, den '
          'Sternenfall braucht.',
    ),
    GearItem(
      id: 'gear-krone-des-hochwaechters',
      name: 'Krone des Hochwächters',
      slot: GearSlot.helm,
      rarity: GearRarity.legendary,
      power: 'legendaer-weitblick',
      price: GearPrices.helmLegendary,
      bonus: GearBonus(maxHp: 36, defense: 3, maxEnergy: 1),
      why: 'Drei Punkte Verteidigung auf dem Kopf gab es bisher nirgends. '
          'Zusammen mit einem Titanenpanzer stehen acht — mehr trägt kein '
          'Charakter. Verdient ab dem Bergwächter.',
    ),

    // ---------------------------------------------------------------
    // Schuhe — der Platz für Verteidigung
    // ---------------------------------------------------------------
    GearItem(
      id: 'gear-feste-stiefel',
      setId: 'set-ruhiger-stand',
      name: 'Feste Stiefel',
      slot: GearSlot.schuhe,
      rarity: GearRarity.common,
      price: GearPrices.schuheCommon1,
      bonus: GearBonus(defense: 1),
      why: 'Verteidigung senkt jeden eingehenden Treffer prozentual. Gegen '
          'starke Gegner ist sie deshalb mehr wert als gegen schwache.',
    ),
    GearItem(
      id: 'gear-genagelte-stiefel',
      setId: 'set-sturmruf',
      name: 'Genagelte Stiefel',
      slot: GearSlot.schuhe,
      rarity: GearRarity.common,
      price: GearPrices.schuheCommon2,
      bonus: GearBonus(maxHp: 6, defense: 1),
      why: 'Dieselbe Verteidigung wie die festen Stiefel, dazu etwas '
          'Polster. Der billigste Weg zu beidem auf einem Platz.',
    ),
    GearItem(
      id: 'gear-schienbeinschutz',
      setId: 'set-eiserner-wille',
      name: 'Schienbeinschutz',
      slot: GearSlot.schuhe,
      rarity: GearRarity.uncommon,
      price: GearPrices.schuheUncommon1,
      bonus: GearBonus(defense: 2),
      why: 'Zwei Punkte Verteidigung senken jeden Treffer spürbar — gegen '
          'den Söldner deutlich mehr als gegen den Wegelagerer.',
    ),
    GearItem(
      id: 'gear-stahlbeinlinge',
      name: 'Stahlbeinlinge',
      slot: GearSlot.schuhe,
      rarity: GearRarity.uncommon,
      price: GearPrices.schuheUncommon2,
      bonus: GearBonus(maxHp: 10, defense: 2),
      why: 'Verteidigung und Leben auf demselben Platz. Wer beides will, '
          'zahlt hier weniger als für zwei getrennte Stücke.',
    ),
    GearItem(
      id: 'gear-schwere-schienen',
      name: 'Schwere Schienen',
      slot: GearSlot.schuhe,
      rarity: GearRarity.rare,
      price: GearPrices.schuheRare,
      bonus: GearBonus(maxHp: 6, defense: 3),
      why: 'Drei Punkte Verteidigung auf dem billigsten Platz des Ladens. '
          'Zusammen mit einem Panzer stehen damit sieben zusammen — mehr '
          'geht im Spiel nicht.',
    ),

    GearItem(
      id: 'gear-windlaeufer',
      name: 'Windläufer',
      slot: GearSlot.schuhe,
      rarity: GearRarity.epic,
      price: GearPrices.schuheEpic1,
      bonus: GearBonus(maxHp: 8, defense: 3, maxEnergy: 1),
      why: 'Die Verteidigung der schweren Schienen, dazu ein Punkt Energie. '
          'Der billigste Weg, einen dritten Platz auf Energie zu legen. Ab '
          'Etage zehn.',
    ),
    GearItem(
      id: 'gear-drachenschuppenstiefel',
      setId: 'set-drache',
      name: 'Drachenschuppenstiefel',
      slot: GearSlot.schuhe,
      rarity: GearRarity.epic,
      price: GearPrices.schuheEpic2,
      bonus: GearBonus(maxHp: 14, defense: 4),
      why: 'Vier Punkte Verteidigung auf dem Platz, der sonst höchstens '
          'drei trägt. Gegen die harten Gegner ab Etage zwanzig zählt '
          'jeder davon doppelt.',
    ),
    GearItem(
      id: 'gear-stiefel-des-titanen',
      name: 'Stiefel des Titanen',
      slot: GearSlot.schuhe,
      rarity: GearRarity.legendary,
      power: 'legendaer-beben',
      price: GearPrices.schuheLegendary,
      bonus: GearBonus(maxHp: 16, defense: 4, maxEnergy: 1),
      why: 'Verteidigung, Leben und Energie auf einem Platz, der mit hundert '
          'Gold angefangen hat. Verdient ab dem Bergwächter.',
    ),

    // ---------------------------------------------------------------
    // Ring — Energie, und damit die Reihenfolge der Züge
    // ---------------------------------------------------------------
    GearItem(
      id: 'gear-schlichter-ring',
      name: 'Schlichter Ring',
      slot: GearSlot.ring,
      rarity: GearRarity.common,
      price: GearPrices.ringCommon1,
      bonus: GearBonus(maxEnergy: 1, manaRegen: 1),
      why: 'Ein Punkt Energie mehr heißt: Der Wuchtschlag ist eine Runde '
          'früher bezahlbar. Das teuerste der gewöhnlichen Stücke, weil es '
          'nicht eine Zahl erhöht, sondern eine Entscheidung ändert.',
    ),
    GearItem(
      id: 'gear-kupferring',
      name: 'Kupferring',
      slot: GearSlot.ring,
      rarity: GearRarity.common,
      price: GearPrices.ringCommon2,
      bonus: GearBonus(maxHp: 6, maxEnergy: 1, manaRegen: 1),
      why: 'Derselbe Energiepunkt wie der schlichte Ring, dazu etwas Leben. '
          'Der ruhigere von beiden — und der bessere, wenn Kämpfe zu früh '
          'enden.',
    ),
    GearItem(
      id: 'gear-taktring',
      name: 'Taktring',
      slot: GearSlot.ring,
      rarity: GearRarity.uncommon,
      price: GearPrices.ringUncommon1,
      bonus: GearBonus(maxEnergy: 2, manaRegen: 1),
      why: 'Zwei Punkte Energie machen aus „Wuchtschlag, wenn es reicht" '
          'ein „Wuchtschlag, wann ich will". Das Stück, das die '
          'Reihenfolge der Züge verändert.',
    ),
    GearItem(
      id: 'gear-siegelring',
      name: 'Siegelring',
      slot: GearSlot.ring,
      rarity: GearRarity.uncommon,
      price: GearPrices.ringUncommon2,
      bonus: GearBonus(maxHp: 10, maxEnergy: 2, manaRegen: 1),
      why: 'Der Taktring mit zehn Lebenspunkten obendrauf. Für alle, denen '
          'der Kampf endet, bevor die zwei Punkte Energie sich auszahlen.',
    ),
    GearItem(
      id: 'gear-aderring',
      name: 'Aderring',
      slot: GearSlot.ring,
      rarity: GearRarity.rare,
      price: GearPrices.ringRare,
      bonus: GearBonus(maxHp: 8, maxEnergy: 3, manaRegen: 2),
      why: 'Drei Punkte Energie ändern nicht einen Zug, sondern den ganzen '
          'Rhythmus. Sternenfall kostet zehn — mit diesem Ring wird er '
          'überhaupt erst erreichbar.',
    ),

    GearItem(
      id: 'gear-sternenring',
      name: 'Sternenring',
      slot: GearSlot.ring,
      rarity: GearRarity.epic,
      price: GearPrices.ringEpic1,
      bonus: GearBonus(abilityPower: 1, maxHp: 10, maxEnergy: 3, manaRegen: 2),
      why: 'Der Aderring mit einem Punkt Angriff und etwas mehr Leben. Für '
          'alle, denen die drei Energie schon reichen und die den Rest des '
          'Platzes nicht verschenken wollen. Ab Etage zehn.',
    ),
    GearItem(
      id: 'gear-ring-der-glut',
      name: 'Ring der Glut',
      slot: GearSlot.ring,
      rarity: GearRarity.epic,
      price: GearPrices.ringEpic2,
      bonus: GearBonus(
        abilityPower: 2,
        maxHp: 8,
        maxEnergy: 4,
        manaRegen: 2,
        cooldownReduction: 6,
      ),
      why: 'Vier Punkte Energie auf einem Platz. Damit ist Sternenfall '
          'nicht nur erreichbar, sondern jede dritte Runde bezahlbar.',
    ),
    GearItem(
      id: 'gear-ring-des-erzdaemons',
      name: 'Ring des Erzdämons',
      slot: GearSlot.ring,
      rarity: GearRarity.legendary,
      power: 'legendaer-erzhunger',
      price: GearPrices.ringLegendary,
      bonus: GearBonus(
        abilityPower: 3,
        maxHp: 12,
        maxEnergy: 4,
        manaRegen: 3,
        cooldownReduction: 8,
      ),
      why: 'Das teuerste Stück des Ladens, und das einzige, das auf drei '
          'Werte zugleich wirkt, ohne einen davon klein zu halten. Verdient '
          'ab dem Bergwächter.',
    ),

    // ---------------------------------------------------------------
    // Talisman — Vielseitigkeit, später die zweite Energiequelle
    // ---------------------------------------------------------------
    GearItem(
      id: 'gear-glasperle',
      name: 'Glasperle',
      slot: GearSlot.talisman,
      rarity: GearRarity.common,
      price: GearPrices.talismanCommon1,
      bonus: GearBonus(attack: 1, maxHp: 4),
      why: 'Der Platz für kleine Vielseitigkeit. Wer nicht weiß, was fehlt, '
          'nimmt hier etwas von beidem.',
    ),
    GearItem(
      id: 'gear-flusskiesel',
      name: 'Flusskiesel',
      slot: GearSlot.talisman,
      rarity: GearRarity.common,
      price: GearPrices.talismanCommon2,
      bonus: GearBonus(attack: 1, maxHp: 12),
      why: 'Mehr Leben als die Glasperle bei gleichem Angriff. Der Talisman '
          'für alle, die erst einmal überleben wollen.',
    ),
    GearItem(
      id: 'gear-bernsteinamulett',
      name: 'Bernsteinamulett',
      slot: GearSlot.talisman,
      rarity: GearRarity.uncommon,
      price: GearPrices.talismanUncommon1,
      bonus: GearBonus(abilityPower: 1, maxHp: 8, maxEnergy: 1),
      why: 'Der erste Talisman mit Energie. Ab hier ist der Platz keine '
          'Kleinigkeit mehr, sondern eine Entscheidung.',
    ),
    GearItem(
      id: 'gear-silberamulett',
      name: 'Silberamulett',
      slot: GearSlot.talisman,
      rarity: GearRarity.uncommon,
      price: GearPrices.talismanUncommon2,
      bonus: GearBonus(abilityPower: 2, maxHp: 10, maxEnergy: 1),
      why: 'Energie, Angriff und Leben auf einem Platz. Nichts davon viel, '
          'alles davon nützlich — der vielseitigste Kauf im Laden.',
    ),
    GearItem(
      id: 'gear-runenamulett',
      name: 'Runenamulett',
      slot: GearSlot.talisman,
      rarity: GearRarity.rare,
      price: GearPrices.talismanRare,
      bonus: GearBonus(abilityPower: 2, maxHp: 6, maxEnergy: 2),
      why: 'Zwei Punkte Energie außerhalb des Rings. Wer beide Plätze auf '
          'Energie legt, spielt einen sichtbar anderen Kampf als jemand '
          'mit denselben Werten in Angriff.',
    ),
    GearItem(
      id: 'gear-phoenixfeder',
      name: 'Phönixfeder',
      slot: GearSlot.talisman,
      rarity: GearRarity.epic,
      price: GearPrices.talismanEpic1,
      bonus: GearBonus(
        abilityPower: 2,
        maxHp: 14,
        maxEnergy: 2,
      ),
      why: 'Das Runenamulett mit acht Lebenspunkten mehr. Für die, denen '
          'der Kampf endet, bevor die zwei Energie sich auszahlen. Ab '
          'Etage zehn.',
    ),
    GearItem(
      id: 'gear-drachenzahn',
      name: 'Drachenzahn',
      slot: GearSlot.talisman,
      rarity: GearRarity.epic,
      price: GearPrices.talismanEpic2,
      bonus: GearBonus(attack: 4, maxHp: 14, maxEnergy: 2),
      why: 'Vier Punkte Angriff auf einem Platz ohne Waffe. Der Talisman '
          'für alle, die ihre Energie in Donnerkeil und Sternenfall '
          'stecken und jeden Treffer davon härter wollen.',
    ),
    GearItem(
      id: 'gear-herz-des-titanen',
      name: 'Herz des Titanen',
      slot: GearSlot.talisman,
      rarity: GearRarity.legendary,
      power: 'legendaer-lebensquell',
      price: GearPrices.talismanLegendary,
      bonus: GearBonus(attack: 4, maxHp: 16, maxEnergy: 3),
      why: 'Drei Punkte Energie außerhalb des Rings gab es bisher nicht. '
          'Wer Ring und Herz zusammen trägt, hat sieben — und damit jede '
          'Fähigkeit des Spiels jede zweite Runde. Verdient ab dem '
          'Bergwächter.',
    ),

    // ---------------------------------------------------------------
    // Seit ADR-0077: zwei je Platz, jedes mit einer Kraft
    //
    // **Kräfte gibt es jetzt auf jeder Seltenheit**, nicht nur auf
    // Legendär. Vier davon sind das Vampirset, zwei kamen von
    // AktivesBrett (Frostreif, Irrlichter), sechs hat Claude dazugelegt.
    // ---------------------------------------------------------------
    GearItem(
      id: 'gear-langspeer',
      name: 'Langspeer',
      slot: GearSlot.waffe,
      rarity: GearRarity.uncommon,
      price: GearPrices.langspeer,
      bonus: GearBonus(attack: 4, maxHp: 6),
      why: 'Reicht doppelt so weit wie eine Klinge, und wer hintereinander '
          'steht, wird zusammen getroffen. Wer Gegner in Reihen kommen '
          'lässt, trifft mit einem Stich zwei.',
    ),
    GearItem(
      id: 'gear-blutsichel',
      setId: 'set-vampir',
      name: 'Blutsichel',
      slot: GearSlot.waffe,
      rarity: GearRarity.epic,
      power: 'kraft-lebensraub-sichel',
      price: GearPrices.blutsichel,
      bonus: GearBonus(attack: 5, maxHp: 14),
      why: 'Schnelle Hiebe im Bogen, jeder schwach, aber jeder raubt Leben '
          '— und wer viele auf einmal trifft, raubt viel. Teil des '
          'Vampirsets, ab Etage zehn.',
    ),
    GearItem(
      id: 'gear-flickenmantel',
      name: 'Flickenmantel',
      slot: GearSlot.ruestung,
      rarity: GearRarity.rare,
      power: 'kraft-flickwerk',
      price: GearPrices.flickenmantel,
      bonus: GearBonus(maxHp: 42, defense: 3),
      why: 'Weniger Panzer als der Harnisch, dafür ein Schild, der sich '
          'nach drei Sekunden ohne Treffer von selbst aufbaut. Belohnt '
          'jeden, der aus den Ringen des Bosses läuft.',
    ),
    GearItem(
      id: 'gear-nachtmantel',
      setId: 'set-vampir',
      name: 'Vampirharnisch',
      slot: GearSlot.ruestung,
      rarity: GearRarity.epic,
      power: 'kraft-lebensraub-mantel',
      price: GearPrices.nachtmantel,
      bonus: GearBonus(maxHp: 58, defense: 5),
      why: 'Die schwerste epische Rüstung, und sie raubt Leben. Teil des '
          'Vampirsets, ab Etage zehn.',
    ),
    GearItem(
      id: 'gear-falkenhaube',
      name: 'Falkenhaube',
      slot: GearSlot.helm,
      rarity: GearRarity.uncommon,
      power: 'kraft-falkenblick',
      price: GearPrices.falkenhaube,
      bonus: GearBonus(maxHp: 26, defense: 1),
      why: 'Mehr kritische Treffer, und jeder füllt Mana nach. Je öfter '
          'man trifft, desto öfter kommt die nächste Fähigkeit.',
    ),
    GearItem(
      id: 'gear-fledermaushaube',
      setId: 'set-vampir',
      name: 'Vampirhelm',
      slot: GearSlot.helm,
      rarity: GearRarity.epic,
      power: 'kraft-lebensraub-haube',
      price: GearPrices.fledermaushaube,
      bonus: GearBonus(attack: 1, maxHp: 30, defense: 2, maxEnergy: 1),
      why: 'Ein wenig von allem, und ein wenig Lebensraub. Teil des '
          'Vampirsets, ab Etage zehn.',
    ),
    GearItem(
      id: 'gear-hasenlaeufer',
      name: 'Hasenläufer',
      slot: GearSlot.schuhe,
      rarity: GearRarity.common,
      power: 'kraft-hasenlauf',
      price: GearPrices.hasenlaeufer,
      bonus: GearBonus(maxHp: 8, defense: 1),
      why: 'Nach jedem Kill kurz schneller — zum nächsten Gegner oder weg '
          'von ihm. Die einzige gewöhnliche Ausrüstung mit einer Kraft.',
    ),
    GearItem(
      id: 'gear-schattenstiefel',
      setId: 'set-vampir',
      name: 'Vampirstiefel',
      slot: GearSlot.schuhe,
      rarity: GearRarity.epic,
      power: 'kraft-lebensraub-stiefel',
      price: GearPrices.schattenstiefel,
      bonus: GearBonus(maxHp: 16, defense: 4),
      why: 'Die festesten epischen Schuhe, und sie rauben Leben. Teil des '
          'Vampirsets, ab Etage zehn.',
    ),
    GearItem(
      id: 'gear-waechterhose',
      setId: 'set-ruhiger-stand',
      name: 'Wächterhose',
      slot: GearSlot.hose,
      rarity: GearRarity.common,
      price: GearPrices.waechterhose,
      bonus: GearBonus(maxHp: 8, defense: 1),
      why: 'Das fünfte Teil des Ruhigen Stands (10.12.2026): geflickte '
          'Lederhosen, in denen man lange steht. Die erste Hose, die es '
          'von Anfang an gibt.',
    ),
    GearItem(
      id: 'gear-gesteppte-hose',
      setId: 'set-sturmruf',
      name: 'Gesteppte Hose',
      slot: GearSlot.hose,
      rarity: GearRarity.common,
      price: GearPrices.gesteppteHose,
      bonus: GearBonus(maxHp: 10, defense: 1),
      why: 'Das fünfte Teil des Sturmrufs (11.12.2026): Steppstoff mit '
          'Lederflicken, passend zum Gesteppten Wams.',
    ),
    GearItem(
      id: 'gear-plattenhose',
      setId: 'set-eiserner-wille',
      name: 'Plattenhose',
      slot: GearSlot.hose,
      rarity: GearRarity.common,
      price: GearPrices.plattenhose,
      bonus: GearBonus(maxHp: 12, defense: 2),
      why: 'Das fünfte Teil des Eisernen Willens (11.12.2026): '
          'Stahlplatten über Leder. Gewöhnlich, damit die drei offenen '
          'Sets gleich viel kosten.',
    ),
    GearItem(
      id: 'gear-drachenschuppenhose',
      setId: 'set-drache',
      name: 'Drachenschuppenhose',
      slot: GearSlot.hose,
      rarity: GearRarity.epic,
      price: GearPrices.drachenschuppenhose,
      bonus: GearBonus(maxHp: 30, defense: 3),
      why: 'Das vierte Teil des Drachensets (10.12.2026): Schuppen bis zum '
          'Knie. Erst mit ihr speit der Held Feuer. Ab Etage zehn.',
    ),
    GearItem(
      id: 'gear-vampirhose',
      setId: 'set-vampir',
      name: 'Vampirhose',
      slot: GearSlot.hose,
      rarity: GearRarity.epic,
      power: 'kraft-lebensraub-hose',
      price: GearPrices.vampirhose,
      bonus: GearBonus(maxHp: 24, defense: 3),
      why: 'Das fünfte Teil des Vampirsets (30.11.2026): gepanzerte Beine, '
          'die Leben rauben. Ab Etage zehn.',
    ),
    GearItem(
      id: 'gear-seelenring',
      name: 'Seelenring',
      slot: GearSlot.ring,
      rarity: GearRarity.rare,
      power: 'kraft-seelenernte',
      price: GearPrices.seelenring,
      bonus: GearBonus(maxHp: 6, maxEnergy: 3, manaRegen: 2),
      why: 'Jeder Kill gibt Mana. In einem vollen Raum bezahlt er die '
          'Fähigkeiten, die ihn leeren.',
    ),
    GearItem(
      id: 'gear-frostreif',
      name: 'Frostreif',
      slot: GearSlot.ring,
      rarity: GearRarity.legendary,
      power: 'kraft-frostreif',
      price: GearPrices.frostreif,
      bonus: GearBonus(abilityPower: 2, maxHp: 12, maxEnergy: 4, manaRegen: 3),
      why: 'Ein Kreis aus Eis geht mit dir: Wer hineinläuft, wird langsamer '
          'und friert. Wer rückwärts schlägt, behält Abstand. Verdient ab '
          'dem Bergwächter.',
    ),
    GearItem(
      id: 'gear-echostein',
      name: 'Echostein',
      slot: GearSlot.talisman,
      rarity: GearRarity.rare,
      power: 'kraft-echo',
      price: GearPrices.echostein,
      bonus: GearBonus(abilityPower: 2, maxHp: 8, maxEnergy: 2),
      why: 'Jede vierte Fähigkeit mit Schaden trifft ein zweites Mal, halb '
          'so hart. Lohnt sich für den, der seine Knöpfe oft drückt.',
    ),
    GearItem(
      id: 'gear-irrlichtamulett',
      name: 'Amulett der Irrlichter',
      slot: GearSlot.talisman,
      rarity: GearRarity.legendary,
      power: 'kraft-irrlichter',
      price: GearPrices.irrlichtamulett,
      bonus: GearBonus(abilityPower: 4, maxHp: 18, maxEnergy: 3),
      why: 'Alle fünf Sekunden ein Irrlicht, bis zu drei. Sie kreisen, bis '
          'ein Gegner auftaucht, und zerplatzen an ihm — wer einen Raum '
          'betritt, hat schon drei Schüsse frei. Verdient ab dem '
          'Bergwächter.',
    ),

    // --- Die Stäbe (Skalierung, 08.11.2026) ---
    //
    // Ein Stab schlägt mit der Fähigkeitsstärke statt mit dem
    // Angriffsschaden (`PitWeapon.fs`). Ohne ihn bliebe ein Geist-Spieler
    // schwach, denn den Lauf entscheidet der Grundangriff.
    GearItem(
      id: 'gear-eichenstab',
      name: 'Eichenstab',
      slot: GearSlot.waffe,
      rarity: GearRarity.common,
      price: GearPrices.eichenstab,
      bonus: GearBonus(abilityPower: 3),
      why: 'Der erste Stab: Er wirft Funken statt zu schlagen, und jeder '
          'Funke trifft so hart, wie dein Geist ist.',
    ),
    GearItem(
      id: 'gear-wanderstab',
      name: 'Wanderstab',
      slot: GearSlot.waffe,
      rarity: GearRarity.uncommon,
      price: GearPrices.wanderstab,
      bonus: GearBonus(abilityPower: 4, maxEnergy: 1),
      why: 'Jeder Splitter bringt Mana zurück — die Waffe für den, der '
          'lieber zaubert als schlägt.',
    ),
    GearItem(
      id: 'gear-runenstab',
      name: 'Runenstab',
      slot: GearSlot.waffe,
      rarity: GearRarity.epic,
      price: GearPrices.runenstab,
      bonus: GearBonus(abilityPower: 6, maxEnergy: 2),
      why: 'Ein Blitz, der nachbrennt. Mit viel Geist hält kein Gegner '
          'lange stand.',
    ),
    GearItem(
      id: 'gear-sternenstab',
      name: 'Sternenstab',
      slot: GearSlot.waffe,
      rarity: GearRarity.legendary,
      price: GearPrices.sternenstab,
      power: 'legendaer-sternenglanz',
      bonus: GearBonus(abilityPower: 7, maxHp: 4, maxEnergy: 2),
      why: 'Drei Kometen auf einmal. Der stärkste Stab, den es gibt.',
    ),
  ];

  static GearItem? byId(String id) {
    for (final item in all) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Alles, was auf einen Platz passt, günstigstes zuerst.
  static List<GearItem> forSlot(GearSlot slot) {
    final items = all.where((item) => item.slot == slot).toList()
      ..sort((a, b) => a.price.compareTo(b.price));
    return List<GearItem>.unmodifiable(items);
  }

  /// Die Stücke eines Sets, günstigstes zuerst.
  ///
  /// **Die einzige Antwort auf „was gehört zu diesem Set".** Die
  /// Zugehörigkeit steht an den Stücken (`GearItem.setId`); eine zweite
  /// Liste im Set-Katalog könnte davon abweichen.
  static List<GearItem> piecesOf(String setId) {
    final items = all.where((item) => item.setId == setId).toList()
      ..sort((a, b) => a.price.compareTo(b.price));
    return List<GearItem>.unmodifiable(items);
  }

  /// Was ein volles Set kostet.
  static int fullSetPrice(String setId) {
    var sum = 0;
    for (final item in piecesOf(setId)) {
      sum += item.price;
    }
    return sum;
  }

  /// Alles einer Seltenheit auf einem Platz, günstigstes zuerst.
  static List<GearItem> forSlotAndRarity(GearSlot slot, GearRarity rarity) {
    return List<GearItem>.unmodifiable(
      forSlot(slot).where((item) => item.rarity == rarity),
    );
  }

  /// Was ein kompletter Satz der günstigsten Stufe kostet — der Maßstab
  /// für „nach etwa einem Monat tragbar". Nur Offenes; seit dem
  /// 10.12.2026 zählt die Wächterhose mit.
  static int get cheapestFullSetPrice {
    var sum = 0;
    for (final slot in GearSlot.values) {
      final items = forSlot(slot).where((i) => !i.rarity.isGated);
      if (items.isNotEmpty) sum += items.first.price;
    }
    return sum;
  }

  /// Was das billigste Stück kostet.
  ///
  /// Der Maßstab für „im Laden gibt es etwas für mich“: Vorher ist er
  /// für einen neuen Spieler ein Schaufenster, in dem nichts bezahlbar
  /// ist (ADR-0068).
  static int get cheapestPrice {
    var min = all.first.price;
    for (final item in all) {
      if (item.price < min) min = item.price;
    }
    return min;
  }
}
