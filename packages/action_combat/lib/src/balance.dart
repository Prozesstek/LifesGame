/// Sämtliche Stellschrauben des Echtzeit-Kampfs an einem Ort.
///
/// Gleiche Regel wie bei `combat/balance.dart` und `habits/rewards.dart`:
/// Steht eine dieser Zahlen irgendwo anders im Code, ist das ein Bug.
///
/// Alle Längen sind **Weltpunkte**, und ein Feld der Halle ist
/// [tileSize] gross. Der Renderer skaliert das auf Bildpunkte; die
/// Simulation weiss von Bildschirmen nichts.
abstract final class ActionBalance {
  // --- Zeit ---

  /// Der feste Zeitschritt, mit dem die Welt rechnet.
  ///
  /// **Fest, nicht aus dem Renderer.** Nur so läuft derselbe Lauf mit
  /// demselben Startwert zweimal gleich ab — und nur so lässt sich ein
  /// Dungeon ohne Bildschirm durchsimulieren, wie es
  /// `tool/balance_sim.dart` für den rundenbasierten Kampf tut. Wer hier
  /// das `dt` des Bildschirms einsetzt, verliert beides.
  static const double stepSeconds = 1 / 60;

  /// Wie viele Schritte höchstens nachgeholt werden, wenn ein Bild lange
  /// gedauert hat. Ohne Deckel holt eine hängende Anwendung Minuten auf
  /// einmal nach ("spiral of death").
  ///
  /// Fünfzehn sind eine Viertelsekunde. **Zu niedrig ist auch falsch:**
  /// Bei fünf verlor ein Bild von 100 ms jedes Mal einen Schritt, und die
  /// Welt lief dauerhaft langsamer als die Uhr — der erste Test dieses
  /// Packages hat genau das gemeldet.
  static const int maxCatchUpSteps = 15;

  // --- Die Halle ---

  /// Kantenlänge eines Feldes.
  static const double tileSize = 32;

  // --- Der Held ---

  static const double heroRadius = 11;
  static const double heroSpeed = 120;

  /// Reichweite des Nahkampfs, ab Mittelpunkt gerechnet.
  static const double heroAttackRange = 34;

  /// Sekunden zwischen zwei Schlägen bei einem Wert von [energyReference]
  /// in Energie. Mehr Energie schlägt schneller — das ist der einzige
  /// Ort, an dem Klarheit im Echtzeit-Kampf etwas tut.
  static const double heroAttackCooldown = 0.55;
  static const int energyReference = 8;

  /// Wie stark Energie die Schlagfolge beschleunigt, je Punkt über
  /// [energyReference]. Bei 12 Energie sind das 16 % schneller.
  static const double cooldownPerEnergy = 0.04;

  /// Der Deckel dafür. Ohne ihn wird aus einem Wert ein Exploit.
  static const double minAttackCooldown = 0.3;

  // --- Mana (ADR-0039) ---
  //
  // Der Energiewert des Charakters wird in der Grube zu Mana. Er bleibt
  // damit, was er im Rundenkampf war: der Wert, der Fähigkeiten bezahlt.

  /// **Energie aus dem Level** (Skalierung, 08.11.2026): Bis dahin kam sie
  /// aus der Klarheit, 8 bis 12. Jetzt wächst sie mit dem Level, damit
  /// Geist frei wird für die Fähigkeitsstärke: Level 1 hat 8, Level 41
  /// und darüber 12 — dieselbe Spanne wie vorher.
  static const int energyBase = 8;
  static const double energyPerLevel = 0.1;
  static const int energyLevelCap = 41;

  static int energyAt(int level) =>
      energyBase +
      ((level.clamp(1, energyLevelCap) - 1) * energyPerLevel).round();

  /// Mehr als so viel kürzer klingt keine Fähigkeit ab (wie in LoL).
  static const double maxCooldownReduction = 0.4;

  /// Wie weit Heilung und Schutz mit der Fähigkeitsstärke wachsen oder
  /// fallen: ihr Verhältnis zum Angriff, in diesen Grenzen.
  static const double schutzMin = 0.75;
  static const double schutzMax = 1.5;

  /// Mana je Punkt Energie. Tag 0 hat 8 Energie, also 40 Mana.
  static const int manaPerEnergy = 5;

  /// Mana je Sekunde, unabhängig von der Energie.
  ///
  /// **Seit dem 13.11.2026 ein Sechstel** (AktivesBrett: „viel zu stark“,
  /// dann „2 ist immer noch viel zu viel“): Bis dahin kamen 6 je Sekunde
  /// zurück, eine Fähigkeit für 20 Mana war nach gut drei Sekunden bezahlt,
  /// und Mana bremste nichts. Jetzt ist es auf Level 1 genau 1 — eine
  /// solche Fähigkeit braucht zwanzig Sekunden. Manaregeneration der
  /// Ausrüstung legt weiter drauf.
  static const double manaRegenBase = 0.5;

  /// Mana je Sekunde zusätzlich, je Punkt Energie. Bei 8 Energie (Level 1)
  /// ist das 0,5 — zusammen 1 je Sekunde; bei 12 (ab Level 41) 1,25.
  static const double manaRegenPerEnergy = 0.0625;

  /// Wie viele Fähigkeitsplätze ein Lauf höchstens mitnimmt — die drei
  /// freien des Charakters (ADR-0016). Der Waffenplatz ist der
  /// Grundangriff, nicht ein Knopf.
  static const int maxAbilitySlots = 3;

  // --- Die Gegner ---

  static const double trashRadius = 10;
  static const double trashSpeed = 68;
  static const double trashAttackRange = 30;
  static const double trashAttackCooldown = 1.3;

  /// Der Fernkämpfer: bleibt auf Abstand und schiesst.
  ///
  /// **Er ist der Grund, sich zu bewegen.** Gegen Nahkämpfer allein ist
  /// Stehenbleiben und Draufhalten die beste Antwort — genau das, was
  /// einen Kampf nach zwei Räumen gleichförmig macht.
  static const double archerRadius = 10;
  static const double archerSpeed = 58;

  /// Näher will er nicht heran. Kommt der Held trotzdem, weicht er zurück.
  static const double archerPreferredRange = 175;

  /// Ab wo er schiesst.
  static const double archerShootRange = 230;
  static const double archerCooldown = 1.9;

  static const int archerHp = 26;
  static const int archerAttack = 11;
  static const int archerDefense = 0;

  // --- Geschosse ---

  static const double projectileSpeed = 215;
  static const double projectileRadius = 5;

  /// Nach so vielen Sekunden verfällt ein Geschoss, falls es nie
  /// ankommt. Ohne das sammelt eine lange Partie Geschosse an, die
  /// niemand mehr sieht.
  static const double projectileLifetime = 4;

  /// Wie schnell ein Geschoss des Helden fliegt — schneller als ein
  /// Pfeil, damit ein Funke auf einen fliehenden Schützen ankommt.
  static const double heroBoltSpeed = 330;
  static const double heroBoltRadius = 6;

  /// Wie lange der Brand einer Waffe nachglüht (Sonnenhieb).
  static const double weaponBurnSeconds = 2;

  // --- Heilkugeln ---

  /// Wie oft ein gefallener Gegner eine Heilkugel hinterlässt.
  ///
  /// **Sie macht aus 27 Einzelkämpfen einen Lauf.** Ohne sie ist die
  /// verbliebene Gesundheit eine Zahl, die nur fällt; mit ihr wird sie
  /// zur Ressource, über die man unterwegs entscheidet.
  static const double orbDropChance = 0.28;

  /// Wie viel eine Kugel heilt, als Anteil der vollen Gesundheit. Ein
  /// Anteil statt einer festen Zahl, damit sie über alle Machtstufen
  /// gleich viel wert ist.
  static const double orbHealShare = 0.08;

  static const double orbRadius = 7;

  /// Ab wo sie von selbst zum Helden fliegt. Ein Prototyp soll nicht am
  /// Pixelgenauen scheitern.
  static const double orbMagnetRange = 64;
  static const double orbMagnetSpeed = 260;

  /// Nach so vielen Sekunden verschwindet eine liegengebliebene Kugel.
  static const double orbLifetime = 12;

  /// Der Kobold: **schneller als der Held** (120), dafür nach zwei, drei
  /// Schlägen erledigt. Die Zahl, auf die es ankommt, ist das Tempo —
  /// wer an ihr dreht, prüft, dass er den Helden noch einholt.
  ///
  /// **Knapp schneller reicht nicht.** Bei 135 holte er einen
  /// weglaufenden Helden nie ein: Der schlägt im Laufen von selbst, und
  /// jeder Schlag stösst 9 Punkte zurück — mehr, als 15 Punkte Vorsprung
  /// je Sekunde bis zum nächsten Schlag gutmachen. `enemy_kinds_test.dart`
  /// hat es gemeldet.
  static const double flinkRadius = 8;
  static const double flinkSpeed = 155;
  static const double flinkAttackRange = 26;
  static const double flinkAttackCooldown = 0.8;
  static const int flinkHp = 16;
  static const int flinkAttack = 6;
  static const int flinkDefense = 0;

  /// Die Fledermaus: noch schneller als der Kobold, noch zerbrechlicher —
  /// und nach jedem Biss [flattererRetreatSeconds] lang auf dem Rückzug.
  /// Wer nur mit dem Grundangriff kämpft, trifft sie selten; das ist der
  /// Sinn.
  static const double flattererRadius = 7;
  static const double flattererSpeed = 165;
  static const double flattererAttackRange = 22;
  static const double flattererAttackCooldown = 1.2;
  static const int flattererHp = 12;
  static const int flattererAttack = 7;
  static const int flattererDefense = 0;

  /// Wie lange sie nach einem Biss davonflattert, bevor sie wiederkommt.
  static const double flattererRetreatSeconds = 0.7;

  /// Wie weit ihr Zickzack seitlich ausschlägt, als Anteil der
  /// Vorwärtsrichtung, und wie schnell es hin und her geht (je Sekunde,
  /// im Bogenmass).
  static const double flattererWobble = 0.7;
  static const double flattererWobbleSpeed = 7;

  /// Der Troll: fünfmal so viel Leben wie Fussvolk, doppelter Schlag,
  /// halbes Tempo. Ein Brocken, kein Endgegner — ein Drittel des Wächters.
  static const double brockenRadius = 18;
  static const double brockenSpeed = 44;
  static const double brockenAttackRange = 42;
  static const double brockenAttackCooldown = 2.0;
  static const int brockenHp = 180;
  static const int brockenAttack = 18;
  static const int brockenDefense = 4;

  // --- Die Gegner der Besetzung (ADR-0062) ---
  //
  // Jeder hat einen Grund (`EnemyKind`). Die Zahlen sind an denen des
  // Fussvolks ausgerichtet (34 Leben, 9 Angriff, Tempo 68): Was mehr
  // kann, hält weniger aus oder ist langsamer.

  /// Der Schleim: etwas weniger Leben als Fussvolk, deutlich langsamer.
  /// Dazu kommen die zwei Schleimlinge — zusammen hält er mehr aus als
  /// ein Ork, wenn man ihn einzeln abarbeitet.
  static const double schleimRadius = 11;
  static const double schleimSpeed = 50;
  static const double schleimAttackRange = 28;
  static const double schleimAttackCooldown = 1.4;
  static const int schleimHp = 26;
  static const int schleimAttack = 8;
  static const int schleimDefense = 0;

  /// In wie viele er zerfällt, und wie weit sie auseinander entstehen.
  static const int schleimSplit = 2;
  static const double schleimSplitOffset = 10;

  /// Der Schleimling: ein Schlag, und er ist weg — aber er ist schnell.
  static const double schleimlingRadius = 7;
  static const double schleimlingSpeed = 95;
  static const double schleimlingAttackRange = 24;
  static const double schleimlingAttackCooldown = 1.0;
  static const int schleimlingHp = 10;
  static const int schleimlingAttack = 5;
  static const int schleimlingDefense = 0;

  /// Der Grimlock: anderthalbmal so viel Leben und Schlag wie Fussvolk — und
  /// blind. Er bemerkt den Helden nur innerhalb von
  /// [grimlockNoticeRadius], ein Drittel von [aggroRadius].
  static const double grimlockRadius = 11;
  static const double grimlockSpeed = 74;
  static const double grimlockAttackRange = 32;
  static const double grimlockAttackCooldown = 1.5;
  static const int grimlockHp = 50;
  static const int grimlockAttack = 14;
  static const int grimlockDefense = 2;
  static const double grimlockNoticeRadius = 70;

  /// Der Kreischpilz: steht, schlägt nicht, hält wenig aus. Sein Schrei
  /// ist angekündigt — wer ihn in dieser Zeit fällt, hat Ruhe.
  static const double kreischerRadius = 10;
  static const int kreischerHp = 26;
  static const int kreischerDefense = 0;
  static const double kreischerWindup = 1.6;

  /// Wie weit der Schrei reicht: etwa ein Raum (14 × 10 Felder), auch
  /// durch Wände.
  static const double kreischerRadiusOfScream = 330;

  /// Der Sporenpilz: hält Abstand wie ein Schütze und heilt im Takt.
  static const double heilerRadius = 9;
  static const double heilerSpeed = 55;
  static const int heilerHp = 28;
  static const int heilerDefense = 0;

  /// Näher will er nicht heran; weiter weg läuft er hinterher.
  static const double heilerPreferredRange = 150;
  static const double heilerFollowRange = 230;

  /// Wie oft er heilt, wie weit, und wie viel — **ein Anteil des Lebens
  /// des Geheilten**, nie eine feste Zahl. Klein genug, dass ein Held
  /// schneller abträgt, als nachwächst: Sonst endete der Lauf nie
  /// (`gotchas.md`, Heilung als Anteil).
  static const double heilerCooldown = 2.5;
  static const double heilerHealRadius = 130;
  static const double heilerHealShare = 0.12;

  /// Das Wächterauge: bleibt auf Abstand wie der Schütze. Der Strahl ist
  /// angekündigt und trifft dann sofort die ganze Linie.
  static const double strahlerRadius = 10;
  static const double strahlerSpeed = 52;
  static const int strahlerHp = 30;
  static const int strahlerAttack = 11;
  static const int strahlerDefense = 0;
  static const double strahlerCooldown = 3.4;
  static const double strahlerWindup = 0.9;

  /// Als Vielfaches seines Angriffs. Mehr als ein Pfeil, weil man ihm
  /// ausweichen kann.
  static const double strahlerBeamPower = 1.7;
  static const double strahlerBeamLength = 280;

  /// Die halbe Breite des Strahls. Schmal: ein Schritt zur Seite genügt.
  static const double strahlerBeamHalfWidth = 9;

  /// Wie oft ein gewöhnlicher Raum den Sondergegner der Besetzung
  /// bekommt (Kreischpilz oder Sporenpilz). Er ersetzt dort einen Platz
  /// des Fussvolks.
  static const double castSpecialChance = 0.5;

  /// Welcher Anteil der Nahkampf-Plätze an den zweiten Nahkämpfer der
  /// Besetzung geht. Der Rest bleibt Fussvolk.
  static const double castSecondMeleeShare = 0.5;

  /// Wie wahrscheinlich ein gewöhnlicher Raum einen Troll bekommt — auf
  /// Stufe 1 und auf Stufe 30. Er ersetzt dort einen Fussvolk-Platz, die
  /// Zahl der Gegner bleibt also gleich.
  static const double brockenChanceFirst = 0.15;
  static const double brockenChanceLast = 0.6;

  static const double bossRadius = 22;
  static const double bossSpeed = 52;

  /// **Der Auftritt**, sobald das Tor hinter dem Helden zufällt: So lange
  /// fällt der Wächter herab und brüllt, unverwundbar und untätig.
  static const double bossEntranceSeconds = 2.4;

  /// Nach diesem Anteil des Auftritts landet er — erst dann erscheinen
  /// Name und Balken, und der Balken füllt sich im Rest.
  static const double bossLandsShare = 0.35;

  /// Aus dieser Höhe fällt er, in Punkten über seinem Platz. Mehr als
  /// ein halber Bildschirm: Er soll von oben ins Bild kommen.
  static const double bossDropHeight = 420;
  static const double bossAttackRange = 46;
  static const double bossAttackCooldown = 1.6;

  // --- Die Angriffe des Wächters (ADR-0039, Schritt 4) ---
  //
  // **Jeder ist angekündigt.** Seit es keinen Sturmschritt mehr gibt, muss
  // man jedem durch Laufen entkommen können: Die Ankündigung dauert länger,
  // als der Held braucht, um aus dem Ring zu laufen (95 Punkte bei 120 je
  // Sekunde sind 0,8 s — der Ring füllt sich in 1,0 s).

  /// Bodenstoss: ein Ring um den Wächter, der sich füllt, dann trifft.
  static const double bossSlamRadius = 95;
  static const double bossSlamWindup = 1.0;
  static const double bossSlamPower = 1.8;
  static const double bossSlamCooldown = 5.5;

  /// Felswurf: ein grosser, langsamer Brocken — seitlich ausweichen.
  static const double bossThrowCooldown = 5.0;
  static const double bossThrowPower = 1.2;
  static const double bossBoulderSpeed = 150;
  static const double bossBoulderRadius = 12;

  /// Wann nach dem Bemerken der erste Wurf kommt.
  static const double bossFirstThrow = 0.5;

  /// Wie lange der Zyklop ausholt, bevor der Fels fliegt (28.12.2026,
  /// AktivesBrett): Er bückt sich, reisst ihn hoch und lässt ihn los — im
  /// Bild bei Bild 23 von 30. Solange steht er still.
  static const double zyklopThrowWindup = 1.1;

  /// Wo der Fels des Zyklopen losfliegt: aus der Hand, so wie sie im Bild
  /// steht (Bild 23 des Wurfs) — vor ihm und über seiner Mitte, Blick
  /// nach rechts. Von dort fliegt er gerade auf den Helden.
  static const double zyklopThrowHandX = 48;
  static const double zyklopThrowHandY = -52;

  /// Ab welchem Abstand er wirft statt zu laufen — näher dran stampft er.
  static const double bossThrowMinRange = 110;

  /// Ansturm: erst ab halbem Leben. Eine Linie zeigt die Richtung, dann
  /// rennt er los, bis zur Wand oder bis die Zeit um ist.
  static const double bossChargeWindup = 0.8;
  static const double bossChargeSpeed = 330;
  static const double bossChargeDuration = 0.6;
  static const double bossChargePower = 1.8;
  static const double bossChargeCooldown = 7;

  /// **Er lernt mit der Tiefe dazu.** Auf Stufe 1 stampft er nur; ab
  /// diesen Stufen kommen Felswurf und Ansturm hinzu. Mit allen dreien
  /// schaffte ein frischer Charakter Stufe 1 nur noch zu 40 % statt 90 %
  /// — und das wäre sein allererster Kampf. So wird der Wächter auf dem
  /// Weg nach unten sichtbar gefährlicher, statt es von Anfang an zu sein.
  static const int bossThrowFromStage = 4;
  static const int bossChargeFromStage = 8;

  /// Unter diesem Anteil seines Lebens wird er wütend: Ansturm kommt dazu,
  /// und alle Abklingzeiten laufen so viel schneller ab.
  static const double bossEnrageAt = 0.5;
  static const double bossEnrageTempo = 1.5;

  // --- Die anderen drei Wächter (ADR-0062) ---
  //
  // Leben, Angriff und Grösse teilen sich alle vier; verschieden ist, was
  // sie tun. **Dieselbe Treppe für jeden:** der erste Angriff ab Stufe 1,
  // der zweite ab [bossThrowFromStage], der dritte ab
  // [bossChargeFromStage] und nur in Wut. Und dieselbe Regel: Jede
  // Ankündigung dauert länger als der Weg hinaus (`boss_test.dart`).

  /// Der Ettin: Nach dem Bodenstoss kommt ein zweiter, grösserer Ring.
  /// Wer nach dem ersten wieder hineinläuft, steht im zweiten.
  ///
  /// **Nicht grösser als der Raum.** Ein Wächterraum ist zehn Felder hoch
  /// (320 Punkte), der Wächter steht in der Mitte: Bei 140 reichte der
  /// Ring oben und unten bis an die Wand, und hinaus ging es nur noch
  /// seitlich. `boss_test.dart` hält fest, dass ringsum Platz bleibt.
  static const double ettinSecondRadius = 120;
  static const double ettinSecondWindup = 0.75;
  static const double ettinSecondPower = 1.8;

  /// So lange wirft er nach dem Nachstoss mindestens nicht. Wer aus dem
  /// zweiten Ring gelaufen ist, steht genau auf Wurfweite — ohne diese
  /// Pause folgte auf jeden Doppelstoss sofort der Doppelwurf, und es
  /// gäbe keinen Moment, um wieder heranzukommen (`pit_sim`, Stufe 30:
  /// 3 von 40 Siegen statt 27 gegen den Zyklopen).
  static const double ettinBreathSeconds = 2.5;

  /// Sein Wurf sind zwei Brocken, einer je Kopf — der zweite so viel
  /// später, neu gezielt. Wer dem ersten ausweicht und stehen bleibt,
  /// steht im zweiten. Jeder für sich schwächer als der des Zyklopen.
  static const double ettinSecondThrowDelay = 0.5;
  static const double ettinThrowPower = 0.6;

  /// Der Slaad springt dorthin, wo der Held beim Absprung steht. Der Ring
  /// liegt am Landeplatz.
  static const double slaadJumpRadius = 70;
  static const double slaadJumpWindup = 1.0;
  static const double slaadJumpPower = 1.4;
  static const double slaadJumpCooldown = 6.5;

  /// Wie hoch er im Scheitel über dem Boden ist — nur fürs Bild.
  static const double slaadJumpHeight = 70;

  /// Sein zweiter Angriff: Er spuckt. Schneller als ein Pfeil, schwächer
  /// als ein Brocken.
  static const double slaadSpitPower = 0.8;
  static const double slaadSpitSpeed = 300;
  static const double slaadSpitRadius = 7;
  static const double slaadSpitCooldown = 4.5;

  /// Er holt aus, bevor er spuckt — so lang wie im Bild, bis der Ball das
  /// Maul verlässt (Bild 10 bei 20 je Sekunde). Der Ball kommt aus dem
  /// Maul, vor ihm und über seiner Mitte, Blick nach rechts.
  static const double slaadSpitWindup = 0.5;
  static const double slaadSpitMouthX = 39;
  static const double slaadSpitMouthY = -31;

  /// Der Sumpftroll wirft Gift. Der Ring liegt, wo es landet; danach
  /// bleibt dort eine Pfütze, die schadet, solange man drinsteht.
  static const double swampPuddleRadius = 60;
  static const double swampPuddleWindup = 0.9;
  static const double swampPuddleCooldown = 6;

  /// Der Aufschlag, als Vielfaches des Angriffs.
  static const double swampPuddleHitPower = 0.6;

  /// Was die Pfütze je Sekunde anrichtet, als Vielfaches des Angriffs —
  /// nie eine feste Zahl — und wie lange sie liegt. **Kürzer als die
  /// Abklingzeit**: Sonst stünde der Troll, den ein Nahkämpfer angreift,
  /// dauerhaft in seinem eigenen Gift, und es gäbe keinen Moment, in dem
  /// man gefahrlos an ihn herankommt.
  static const double swampPuddlePerSecond = 0.35;
  static const double swampPuddleSeconds = 4;

  /// In Wut wirft er drei: eine auf den Helden, zwei daneben, so weit
  /// entfernt. Mehr als ein Durchmesser, damit dazwischen Platz bleibt.
  static const double swampPuddleSpread = 135;

  /// In welchem Takt eine feindliche Fläche schadet.
  static const double hostileZoneTick = 0.5;

  // --- Die Uhr ---

  /// Wie viel Zeit ein Lauf hat: ein Sockel plus je Raum vor dem Wächter
  /// ein fester Betrag (`PitStage.timeLimitSeconds`).
  ///
  /// **Gegen das Kiten, nicht gegen das Spielen.** Gemessen am `PitBot`,
  /// der geradewegs durchgeht: Seine gewonnenen Läufe brauchten höchstens
  /// rund 17 s je Raum, auf Stufe 30 insgesamt 87 s. Das Limit liegt bei
  /// etwa dem Doppelten (Stufe 1: 120 s, Stufe 30: 170 s). Wer normal
  /// kämpft, sieht die Uhr kaum; wer jede Traube einzeln im Kreis zieht,
  /// schafft es nicht.
  static const double timeBaseSeconds = 45;
  static const double timePerRoomSeconds = 25;

  /// Wie oft ein gefallener Gegner eine Zeitkugel hinterlässt, und was sie
  /// bringt. Nie mehr, als das Limit war — die Uhr lässt sich auffüllen,
  /// nicht ansparen.
  static const double timeDropChance = 0.15;
  static const double timeDropSeconds = 8;

  /// Ab welcher Entfernung ein Gegner den Helden bemerkt — **und nur mit
  /// Blickkontakt**. Durch eine Wand bemerkt ihn niemand, es sei denn, er
  /// wurde getroffen (`ActionWorld._enemiesAct`).
  ///
  /// Kein ganzer Raum: Die Halle soll sich in Wellen anfühlen, nicht als
  /// eine einzige Traube, die ab Sekunde eins hinterherläuft.
  static const double aggroRadius = 210;

  /// Hat ein Gegner einmal angefangen, gibt er nicht mehr auf. Ein Gegner,
  /// der abdreht, weil man zwei Schritte zurückgeht, macht jeden Kampf
  /// beliebig.
  static const bool aggroIsPermanent = true;

  /// Wie viele Schritte zwischen zwei Neuberechnungen des Wegfelds
  /// liegen. Bei 12 ist das fuenfmal je Sekunde -- genug, damit niemand
  /// einem Geist hinterherlaeuft, und wenig genug, dass die Flutfuellung
  /// nicht ins Gewicht faellt.
  static const int pathRefreshSteps = 12;

  /// Naeher als das wird nicht ueber das Wegfeld gelaufen, sondern
  /// geradeaus. Auf kurze Sicht ist das Feld zu grob: Es zeigt auf
  /// Feldmitten, und ein Gegner wuerde vor dem Helden stehenbleiben und
  /// zucken.
  static const double directChaseRange = 46;

  /// So viele Felder am Wegfeld entlang schaut ein Gegner voraus, um den
  /// weitesten frei erreichbaren Punkt anzusteuern. Mehr macht Wege um
  /// lange Ecken glatter und kostet je Gegner und Schritt mehr Prüfungen.
  static const int chaseLookaheadTiles = 8;

  /// So lange darf ein Verfolger auf der Stelle treten, bevor er für
  /// [ghostSeconds] durch Verbündete hindurchgeht. Ohne das verkeilten
  /// sich ein Troll und zwei Fussvolk in einem Durchgang für immer: Jeder
  /// wollte zum selben Wegpunkt, und das Wegschieben hielt alle fest.
  static const double stuckSeconds = 0.6;

  /// Wie weit ein gezielter Schlag neben seine Richtung reicht, zu jeder
  /// Seite, im Bogenmass (etwa 52°). Breit genug, dass ein Daumen trifft,
  /// schmal genug, dass hinter dem Helden niemand getroffen wird.
  static const double strikeHalfAngle = 0.9;

  /// So lange wirkt eine liegende Fläche nach, wenn man sie verlässt —
  /// knapp über dem Takt, damit Bremsen und Brennen nicht flackern.
  static const double zoneLinger = 0.35;
  static const double ghostSeconds = 0.8;

  /// Weniger Bewegung als das gilt als „auf der Stelle".
  static const double stuckDistance = 4;

  // --- Schaden ---

  /// Schaden ist `Angriff * power - Verteidigung / 2`, wie im
  /// rundenbasierten Kampf. Der Nenner hält die Verteidigung spürbar,
  /// ohne dass sie einen Schlag ganz verschluckt.
  static const double defenseDivisor = 2;

  /// Streuung je Schlag der **Gegner**, als Anteil. 0,15 heisst 85 % bis
  /// 115 %. Schmal, damit Sterben nicht zur Lotterie wird.
  static const double damageSpread = 0.15;

  /// Streuung je Schlag des **Helden**: 60 % bis 140 %. Breit wie in
  /// Diablo — ein Treffer soll sich vom nächsten unterscheiden, und ein
  /// hoher soll auffallen. Im Mittel bleibt der Schaden derselbe.
  static const double heroDamageSpread = 0.4;

  /// Wie oft ein Schlag des Helden kritisch trifft, ohne jede Ausrüstung —
  /// und mit welchem Faktor ([ActionStats.critFactor], 2). Dazu kommt, was
  /// die Werte mitbringen.
  static const double heroBaseCritChance = 0.08;

  /// Welcher Anteil des Topfs einer Stufe beim **Wächter** liegt. Der Rest
  /// verteilt sich gleich auf alle anderen Gegner der Grube — jeder Kill
  /// zahlt sofort seinen Teil (ADR-0041).
  static const double bossLootShare = 0.3;

  /// Wie weit ein Treffer den Getroffenen zurückstösst.
  ///
  /// Klein, aber nicht null: Ohne Rückstoss fühlt sich ein Schlag an wie
  /// eine Zahlenänderung. Der Endgegner wird **nicht** geschoben — ein
  /// Koloss, den man durch den Raum schiebt, ist kein Koloss.
  static const double knockback = 9;

  /// Was ein Schlag mindestens anrichtet. Sonst gibt es Gegner, gegen die
  /// ein Lauf nicht endet — derselbe Fall wie der Heal-Lock aus
  /// `gotchas.md`.
  static const int minDamage = 1;

  // --- Lebenspunkte der Gegner ---
  //
  // **Bewusst niedrig.** Der Befund aus der Messung war, dass der
  // schwächste Gegner der Reihe auch nach zwei Monaten sieben Runden
  // braucht. Wenn Fussvolk nicht in ein bis drei Schlägen fällt, trägt
  // eine Halle aus dreissig Gegnern kein Gefühl von Stärke, sondern
  // zwanzig Minuten.

  static const int trashHp = 34;
  static const int trashAttack = 9;
  static const int trashDefense = 1;

  static const int bossHp = 520;
  static const int bossAttack = 22;
  static const int bossDefense = 6;

  // --- Die Stufen (ADR-0039) ---
  //
  // Die Werte oben sind die **Grundwerte**; jede Stufe setzt einen Faktor
  // darauf (`PitStage`). Gemessen mit `dart run tool/pit_sim.dart`, nicht
  // geschätzt — wer hier dreht, lässt die Simulation laufen.

  /// Faktor auf die Lebenspunkte auf Stufe 1 und Stufe 30.
  /// **Alle Kampfzahlen mal zehn** (ADR-0042) — für Held und Gegner
  /// gleich, das Verhältnis bleibt. Ein Schlag trifft mit 180 statt 18,
  /// ein Level mehr ist dann +7 statt +1, und die Streuung von 60 bis
  /// 140 % ist als Zahl zu sehen statt als 11 oder 12.
  static const int powerScale = 10;

  /// Um wie viel die Gegner auf Stufe 30 **zusätzlich** vervielfacht
  /// sind — Leben, Angriff und Verteidigung (ADR-0042). Geometrisch, von
  /// ×1 auf Stufe 1 bis hierher. Das Gegenstück zu Level und Seltenheit
  /// des Helden: Ohne es wäre ab der Mitte alles geschenkt.
  static const double stagePowerLast = 5.0;

  static const double stageHpFactorFirst = 0.5;
  static const double stageHpFactorLast = 3.4;

  /// Faktor auf den Angriff auf Stufe 1 und Stufe 30.
  static const double stageAttackFactorFirst = 0.6;
  static const double stageAttackFactorLast = 2.5;

  /// Was auf Stufe 30 zur Verteidigung jedes Gegners dazukommt.
  static const int stageDefenseBonusLast = 8;

  /// Räume vor dem Wächter: drei auf Stufe 1, zwei mehr auf Stufe 30.
  static const int stageBaseRooms = 3;
  static const int stageExtraRooms = 2;

  // --- Die Horde (ADR-0107) ---

  /// Wie viel voller ein Raum auf Stufe 30 ist als auf Stufe 1 — linear
  /// mit der Stufe, auf Stufe 1 wie im Katalog.
  static const double hordeGrowth = 1.2;

  /// Mehr als das wird es nie: Ein Raum hat 140 Felder, und jede Figur
  /// kostet am Handy Rechenzeit.
  static const double hordeMax = 2.5;

  /// Wie viel weicher und zahmer der Einzelne wird, wenn die Horde
  /// wächst: Leben und Angriff mal `Horde ^ -Exponent`. Bei 1 trüge die
  /// Horde zusammen so viel wie vorher der Raum. Gemessen mit
  /// `dart run tool/pit_sim.dart horde`.
  static const double hordeHpExponent = 1;
  static const double hordeAttackExponent = 0.6;

  // --- Die Aufstellung (ADR-0108) ---

  /// Wie weit ein Gegner höchstens neben der Mitte seines Feldes
  /// anfängt, je Achse. Ein Feld ist [tileSize] breit.
  static const double spawnJitter = 12;

  /// Dasselbe zu einer Wand hin: Der breiteste, der verschoben wird, hat
  /// einen Radius von 11.
  static const double spawnJitterAtWall = 5;

  // --- Die Tagesgrube (ADR-0072) ---

  /// **Der Einheitsheld.** In die Tagesgrube gehen alle mit denselben
  /// Werten: denen eines fleissigen Spielers nach dreissig Tagen (fünf
  /// Vorlagen, Level 15, ohne Ausrüstung). Im Alltagsmassstab, wie sie
  /// aus den Gewohnheiten kämen — in den Kampf gehen sie über
  /// `PitPower.dailyHero` und damit mal [powerScale].
  ///
  /// Wer hier dreht, lässt `dart run tool/tagesgrube_sim.dart` laufen:
  /// Die Stufen der sieben Sätze (`DailyPit.loadouts`) sind gegen genau
  /// diesen Helden gemessen.
  static const int dailyHeroAttack = 19;
  static const int dailyHeroMaxHp = 216;
  static const int dailyHeroDefense = 14;
  static const int dailyHeroEnergy = 11;

  /// Was beim eigenen Helden Level und Seltenheit wären: so viel wie
  /// Level 15 ohne Ausrüstung.
  static const double dailyHeroPower = 1.73;

  /// **In Form:** der Aufschlag auf alle vier Werte, wenn heute alles
  /// Fällige erledigt ist. Ja oder nein, egal ob eine Gewohnheit oder
  /// fünf — nur so ist der Vergleich unter Freunden fair.
  ///
  /// Die Grube hat eine scharfe Kante: Zwei Stufen trennen „fast immer“
  /// von „fast nie“. Ein Viertel reicht deshalb, um aus einem Lauf, den
  /// der Bot jedes zweite Mal verliert, einen zu machen, den er fast
  /// immer gewinnt.
  static const double dailyFormBonus = 0.25;

  /// Ab welchem Anteil des vollen Lebens ein Raum in der Raumzeile des
  /// geteilten Texts gelb steht, und ab welchem rot.
  static const double dailyRoomLightShare = 0.10;
  static const double dailyRoomHeavyShare = 0.30;

  // --- Trennung ---

  /// Wie hart sich zwei Figuren auseinanderschieben, die sich
  /// überschneiden. 1 heisst sofort, kleiner heisst weicher.
  static const double separationStrength = 0.5;

  // --- Die Ultimate (ADR-0073) ---
  //
  // **Sie lädt an Ereignissen, nicht am Schaden**: Schaden wächst mit
  // Level und Seltenheit um ein Vielfaches (ADR-0042), eine Zählung ist
  // auf jeder Stufe gleich viel wert.

  /// Wie viel ein besiegter Gegner lädt — acht Kills, und sie ist voll.
  /// Was im Lauf entsteht (die Schleimlinge) und was ein Begleiter tötet,
  /// lädt nichts.
  static const double ultimatePerKill = 1 / 8;

  /// Wie viel ein Treffer am Wächter lädt — jeder zehnte ein Achtel.
  /// Sonst stünde sie im Wächterraum, wo es keine Kills mehr gibt, still.
  static const double ultimatePerBossHit = 1 / 80;

  // Ab welchem Level ihr Platz offen ist, steht in
  // `package:progression` (`AbilitySlots.ultimateLevel`).

  // --- Die neuen Arten (ADR-0073) ---

  /// So lange dauert ein Sturm nach vorn (`Dash`) — etwa eine
  /// Fünftelsekunde, wie in der Vorlage. Schutz gibt es dabei keinen.
  static const double dashSeconds = 0.2;

  /// So lange dauert es, bis ein Gezogener oder Geschleuderter ankommt —
  /// Haken, Strudel, Ranke. Er wird nicht versetzt, sondern bewegt, damit
  /// man sieht, woher er kam, und eine Wand ihn aufhält.
  static const double shoveSeconds = 0.3;

  /// Wie viele Kerben die Stun-Leiste des Wächters hat: Erst jeder
  /// dritte Stillstand wirkt (ADR-0073, Frederik: „Stun-Leiste“).
  static const int bossStunNotches = 3;

  /// Mit welchem Anteil seiner Dauer ein Stillstand den Wächter trifft,
  /// wenn die Leiste voll ist.
  static const double bossStunShare = 0.5;

  /// Wie viele Fallen höchstens zugleich liegen.
  static const int maxTraps = 2;

  /// Wie gross eine Falle ist — wer sie berührt, löst sie aus.
  static const double trapRadius = 12;

  // --- AktivesBretts Arten (ADR-0074) ---

  /// **Die Grenze für den Grundangriff**: Alle Stärkungen zusammen —
  /// Self-Buff, Rage, Bestform — machen ihn höchstens so viel härter.
  /// Ein Faktor auf das, was jede halbe Sekunde fällt, entschiede sonst
  /// den Kampf allein (ADR-0009, ADR-0073). Fähigkeiten trifft sie nicht.
  static const double weaponBuffCap = 1.25;

  /// So lange nach dem Ausholen trifft ein Schlag der Waffe aus der Nähe
  /// (13.12.2026, AktivesBrett) — wenn im Bild das Schwert durchzieht.
  /// Ein Bogen lässt nach derselben Zeit den Pfeil los.
  /// Vorher fiel der Schaden, bevor der Ritter geschlagen hatte. Ändert
  /// nur den Zeitpunkt, nicht wie viel je Sekunde fällt.
  static const double heroSwingDelay = 0.2;

  /// Wie weit ein Blink vor einem Gegner, auf den er zielt, stehen
  /// bleibt — er landet daneben, nicht in ihm.
  static const double blinkGap = 6;

  /// Wie weit neben dem Helden das Spiegelbild erscheint — dort bleibt
  /// es dann stehen.
  static const double mirrorOffset = 26;

  /// Wie oft Rückspulen sich merkt, wo der Held stand: alle so viele
  /// Sekunden ein Bild.
  static const double rewindSampleSeconds = 0.1;

  // --- Die Kräfte der Ausrüstung (ADR-0077) ---

  /// In welchem Takt der Blutpakt Leben abzieht. Die Menge steht am
  /// Eintrag (`BloodPact.drainShare`), hier nur, wie oft sie fällt — in
  /// halben Sekunden wie jeder Dauerschaden.
  static const double bloodDrainTick = 0.5;

  /// Wie weit eine Heilung reicht, die der Blutpakt zum Schaden macht.
  /// Steht dort niemand, den der Held sieht, verpufft sie.
  static const double bloodLashRange = 240;

  /// In welchem Takt der Frostreif friert, und wie lange seine Bremse
  /// nach dem Hinauslaufen hält.
  static const double frostAuraTick = 0.5;
  static const double frostAuraHold = 0.25;

  /// Irrlichter: wie schnell sie fliegen, wie gross sie sind, wie weit
  /// und wie schnell sie um den Helden kreisen.
  static const double wispSpeed = 220;
  static const double wispRadius = 5;
  static const double wispOrbitRadius = 24;
  static const double wispOrbitSpeed = 2.4;

  /// Wie breit der Stich des Langspeers ist — von der Mitte zum Rand.
  static const double spearHalfWidth = 9;

  // --- Beute in der Grube (ADR-0083) ---

  /// **Die erste Stufe der Kaskade: ob überhaupt etwas fällt.** Was dann
  /// fällt — Platz, Seltenheit, Stück —, würfelt `package:gear`
  /// (`GearLoot.cascade`); die Grube weiß nur, wer gefallen ist.
  ///
  /// Gemessen gegen die Zahl der Gegner (rund 20 auf Ebene 1, 28 ab
  /// Ebene 10, 36 auf Ebene 30, davon 2 bis 5 zähe): Wer alles fällt,
  /// findet mit dem Stück des Wächters 4 bis 6 je Lauf.
  static const double itemDropChance = 0.13;

  /// Dasselbe für zähe Gegner — Troll und Grimlock.
  static const double itemDropChanceTough = 0.3;

  /// Wie gross ein Fund am Boden ist, und ab wie weit er zum Helden
  /// gleitet. Kleiner als bei den Kugeln: Beute soll man holen, nicht
  /// im Vorbeigehen einsaugen.
  static const double itemRadius = 8;
  static const double itemMagnetRange = 30;
  static const double itemMagnetSpeed = 160;

  /// So lange liegt ein Fund, bevor er gleitet oder eingesammelt wird —
  /// Zeit, Umriss und Farbe der Seltenheit zu sehen (13.11.2026). Länger
  /// als bis dahin (0,45), weil er seit dem 29.12.2026 erst durch die Luft
  /// fliegt und dann aufkommt.
  static const double itemPickupDelay = 0.65;

  // --- Der Drache als Haustier (23.12.2026) ---

  /// Wer als Haustier einen Drachen hat, nimmt ihn mit in die Grube. Er
  /// läuft dem Helden nach und speit Feuer — **von selbst**, einen Angriff
  /// lang, der so lang ist wie sein Bild: 30 Bilder zu 15 je Sekunde, das
  /// Feuer trifft mit dem 16. Danach ruht er, bevor er wieder speit.
  static const double petRadius = 12;

  /// Sein Leben, als Anteil am Leben des Helden.
  static const double petHpShare = 0.5;

  /// Wie weit hinter dem Helden er bleibt.
  static const double petFollowDistance = 30;

  /// So schnell wie der Held und ein wenig mehr, sonst hinge er ab.
  static const double petSpeed = heroSpeed * 1.15;

  /// Steht er weiter weg oder eine Weile ohne Sicht, springt er zum
  /// Helden — sonst bliebe er an einer Ecke oder vor dem Tor hängen.
  static const double petCatchUpDistance = tileSize * 7;
  static const double petLostSeconds = 1.5;

  /// Wie lange der Angriff dauert, wann das Feuer trifft, wie lange er
  /// danach ruht.
  static const double petFps = 15;
  static const double petAttackSeconds = 30 / petFps;
  static const double petBreathAt = 16 / petFps;
  static const double petRestSeconds = 2.0;

  /// Wie weit um den Helden er Gegner bemerkt — und hinfliegt, bis sie
  /// im Feuer stehen (AktivesBrett: „in einem viel größeren Radius“).
  static const double petNoticeRange = tileSize * 6;
  static const double petHuntSpeed = heroSpeed * 1.5;

  /// Wen er angreift: einen Gegner in dieser Weite um sich, den er sieht —
  /// so weit, wie das Feuer im Bild reicht.
  static const double petBreathRange = tileSize * 2.5;
  static const double petBreathDegrees = 70;

  /// Was das Feuer anrichtet: mal dem Angriff des Helden, dazu ein Brand.
  static const double petBreathPower = 2.0;
  static const double petBurnPerSecond = 0.2;
  static const double petBurnSeconds = 2;

  /// Fällt er, steht er nach dieser Zeit mit halbem Leben wieder auf.
  static const double petReviveSeconds = 20;
}
