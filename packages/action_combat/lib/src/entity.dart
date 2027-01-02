import 'vec2.dart';

/// Wer auf wen schlägt.
enum Faction { held, gegner }

/// Welche Art Gegner. Der Held trägt [EnemyKind.keiner].
enum EnemyKind {
  keiner,

  /// Läuft heran und schlägt zu.
  fussvolk,

  /// Bleibt auf Abstand und schiesst.
  schuetze,

  /// Der Wächter am Ende. Wird nicht zurückgestossen.
  endgegner,

  /// Klein, schnell, schwach — schneller als der Held. Kommt im Rudel.
  ///
  /// **Er ist der Grund, dass Weglaufen nicht immer geht.** Gegen Fussvolk
  /// und Schützen ist Abstand die sichere Antwort; der Kobold holt einen
  /// ein, und man muss sich stellen.
  flink,

  /// Gross, langsam, zäh — ein Gegner zwischendurch, kein Endgegner.
  ///
  /// **Er ist der Grund, eine Fähigkeit aufzuheben.** Wer alles in die
  /// Traube davor verbrannt hat, steht vor ihm mit leerem Mana. Wird nicht
  /// zurückgestossen und lässt immer eine Heilkugel fallen.
  brocken,

  /// Flattert heran, beisst und ist gleich wieder weg.
  ///
  /// **Sie ist der Grund, aus der Ferne zu treffen.** Der Grundangriff
  /// schlägt nur, was in Reichweite steht, und die Fledermaus steht dort
  /// nie lange: Nach jedem Biss flattert sie zurück und kommt im Zickzack
  /// wieder. Ein Funke, eine Fläche oder ein Bogen erwischen sie.
  flatterer,

  // --- Seit ADR-0062: wer davon in einer Grube steht, sagt ihre
  // Besetzung (`PitCast`). ---

  /// Der Schleim: langsam, und beim Tod zerfällt er in zwei
  /// [schleimling]e.
  ///
  /// **Er ist der Grund für Flächenschaden.** Wer ihn einzeln erschlägt,
  /// hat danach zwei Gegner statt einem; wer in die Traube wirbelt,
  /// erledigt die Kleinen gleich mit.
  schleim,

  /// Was vom Schleim bleibt: klein, flink, schwach. Steht in keinem
  /// Raum — er entsteht nur aus einem [schleim] und zahlt nichts.
  schleimling,

  /// Der Grimlock: blind. Er bemerkt den Helden nur aus nächster Nähe
  /// oder wenn er getroffen wird, schlägt dann aber hart.
  ///
  /// **Er ist der Grund, hinzusehen, wohin man läuft.** An ihm vorbei
  /// kommt man, in ihn hinein besser nicht.
  grimlock,

  /// Der Kreischpilz: steht still und greift nicht an. Sieht er den
  /// Helden, kündigt er einen Schrei an, der alle im Umkreis weckt.
  ///
  /// **Er ist der Grund, zuerst ihn zu töten** — oder ausser Sicht zu
  /// bleiben.
  kreischer,

  /// Der Sporenpilz: hält Abstand und heilt die anderen.
  ///
  /// **Er ist der Grund, sich die Reihenfolge zu überlegen.** Solange er
  /// steht, wächst nach, was man abträgt.
  heiler,

  /// Das Wächterauge: lädt einen Strahl auf, angekündigt als Linie.
  ///
  /// **Es ist der Grund, seitlich auszuweichen.** Vor einem Pfeil hilft
  /// Abstand, vor dem Strahl nur der Schritt zur Seite.
  strahler,
}

/// Welcher Wächter am Ende der Grube wartet (ADR-0062).
///
/// **Vier, und jeder Lauf würfelt einen** (`LevelBuilder`). Jeder hat
/// einen eigenen ersten Angriff, den man an seiner Ankündigung erkennt;
/// was er sonst kann, steht in `boss.dart`. Für die Simulation sind alle
/// vier [EnemyKind.endgegner] — die Art sagt, *dass* er der Wächter ist,
/// dies hier, *welcher*.
enum BossKind {
  /// Bodenstoss, Felswurf, Ansturm — der erste, den es gab.
  zyklop,

  /// Zwei Köpfe, zwei Stösse: Nach dem ersten Ring kommt ein grösserer.
  ettin,

  /// Springt dorthin, wo der Held steht.
  slaad,

  /// Wirft Gift, das als Pfütze liegen bleibt.
  sumpftroll,
}

/// Eine Figur in der Halle.
///
/// **Veränderlich — und das ist hier richtig.** Alle anderen Packages
/// dieses Projekts geben bei jeder Änderung einen neuen Wert zurück, und
/// das aus gutem Grund: Dort geht es um Nutzerzustand, der gespeichert,
/// abgeleitet und zurückgenommen wird. Hier geht es um eine Position, die
/// sechzigmal je Sekunde weiterrückt. Für dreissig Figuren wären das
/// 1800 neue Objekte je Sekunde, und Dart räumt sie mit Pausen weg, die
/// man als Ruckeln sieht.
///
/// Die Grenze bleibt trotzdem scharf: Aus der Halle kommt **nichts**
/// heraus ausser Ereignissen ([ActionEvent]) und dem Ergebnis. Niemand
/// ausserhalb dieses Packages bekommt eine Figur in die Hand, die er
/// verändern könnte.
class ActionEntity {
  ActionEntity({
    required this.id,
    required this.faction,
    required this.kind,
    required this.position,
    required this.maxHp,
    required this.attack,
    required this.defense,
    required this.radius,
    required this.speed,
    required this.attackRange,
    required this.attackCooldown,
    this.damageMultiplier = 1,
    this.critChance = 0,
    this.critFactor = 2,
  }) : hp = maxHp;

  final int id;
  final Faction faction;
  final EnemyKind kind;

  final int maxHp;
  final int attack;
  final int defense;
  final double radius;
  final double speed;
  final double attackRange;

  /// Sekunden zwischen zwei Schlägen.
  final double attackCooldown;

  final double damageMultiplier;
  final double critChance;
  final double critFactor;

  Vec2 position;

  /// Wo die Figur vor dem letzten Schritt stand — nur für die Darstellung
  /// (`ActionWorld.zwischenbild`).
  Vec2? vorher;
  int hp;

  /// Sekunden, bis wieder geschlagen werden darf.
  double cooldownLeft = 0;

  /// Ob dieser Gegner den Helden bemerkt hat.
  bool aggro = false;

  /// Ob die Figur gerade ausser Reichweite von allem ist — der Wächter,
  /// solange er schläft oder auftritt. Sie nimmt keinen Schaden, wird
  /// nicht anvisiert, von nichts geschoben und handelt nicht.
  bool untouchable = false;

  // --- Gegen Staus (ActionWorld._trackProgress) ---

  /// Wo die Figur zuletzt merklich vorangekommen ist.
  Vec2? progressAnchor;

  /// Wie lange sie beim Verfolgen schon auf der Stelle tritt.
  double stuckFor = 0;

  /// Solange das läuft, geht sie durch Verbündete hindurch — nicht durch
  /// Wände und nicht durch den Helden.
  double ghostLeft = 0;

  /// Solange das läuft, flattert eine Fledermaus nach ihrem Biss davon.
  double retreatLeft = 0;

  // --- Was sich ankündigt (Schrei des Kreischpilzes, Strahl des Auges) ---

  /// Wie lange die laufende Ankündigung noch dauert. Null oder weniger
  /// heisst: Es läuft keine.
  double windupLeft = 0;

  /// Wie lange sie insgesamt dauert — für den Fortschritt im Bild.
  double windupTotal = 1;

  /// Wohin der Strahl zeigt. Steht mit der Ankündigung fest: Die Linie
  /// folgt dem Helden nicht.
  Vec2 aim = Vec2.zero;

  /// Ob ein Kreischpilz schon geschrien hat. Einmal genügt — wer wach
  /// ist, bleibt wach.
  bool spent = false;

  /// Ob diese Figur nichts hinterlässt: keinen Anteil am Topf, keine
  /// Kugel. Für alles, was erst im Lauf entsteht (die [EnemyKind.schleimling]e)
  /// — sonst liesse sich aus einem Schleim mehr holen, als die Stufe hat.
  bool lootless = false;

  bool get isWindingUp => windupLeft > 0;

  /// Wie weit die Ankündigung ist, 0 bis 1.
  double get windupProgress => (1 - windupLeft / windupTotal).clamp(0.0, 1.0);

  /// Wohin die Figur zuletzt gesehen hat — nur für die Darstellung.
  Vec2 facing = const Vec2(0, 1);

  // --- Zustände aus Fähigkeiten (ADR-0039) ---

  /// Tempo-Faktor, solange [slowLeft] läuft: Laufen und Zuschlagen.
  double slowFactor = 1;
  double slowLeft = 0;

  /// Schaden je Sekunde, solange [dotLeft] läuft — Gift, Brand, Frost.
  double dotPerSecond = 0;
  double dotLeft = 0;

  /// Zeit seit dem letzten Dauerschaden-Tick.
  double dotTick = 0;

  // --- Seit ADR-0073 ---

  /// Solange das läuft, steht die Figur still: kein Schritt, kein Schlag,
  /// keine Ankündigung.
  double stunLeft = 0;

  /// Ob der Stillstand Eis ist — dann nimmt der nächste Treffer des
  /// Helden sicher kritisch und taut auf (Zerspringen).
  bool frozen = false;

  /// Die Stun-Leiste des Wächters: wie viele Kerben schon gefüllt sind.
  int stunNotches = 0;

  /// Wohin die Figur gerade gezogen oder geschleudert wird, und wie lange
  /// das noch dauert. Solange es läuft, handelt sie nicht.
  Vec2 shoveVelocity = Vec2.zero;
  double shoveLeft = 0;

  /// Ob zuletzt ein Begleiter sie getroffen hat — dann lädt ihr Tod die
  /// Ultimate nicht (ADR-0073).
  bool lastHitByCompanion = false;

  bool get isStunned => stunLeft > 0;

  /// Mit welchem Anteil seines Tempos diese Figur gerade handelt.
  double get tempo => slowLeft > 0 ? slowFactor : 1;

  bool get isSlowed => slowLeft > 0;

  bool get isBurning => dotLeft > 0;

  bool get isAlive => hp > 0;

  bool get isHero => faction == Faction.held;

  /// Anteil der verbliebenen Lebenspunkte, 0 bis 1.
  double get hpRatio => maxHp <= 0 ? 0 : (hp / maxHp).clamp(0.0, 1.0);

  /// Nimmt Schaden und gibt zurück, was tatsächlich abgezogen wurde.
  int takeDamage(int amount) {
    if (untouchable) return 0;
    final vorher = hp;
    hp = (hp - amount).clamp(0, maxHp);
    return vorher - hp;
  }
}

/// Ein Blick auf eine Figur, den der Renderer bekommt.
///
/// Eine Kopie, kein Verweis: Die Darstellung soll zeichnen, nicht
/// mitspielen. Dieselbe Trennung wie zwischen `CombatSession` und
/// `battle_game.dart`.
class EntityView {
  const EntityView({
    required this.id,
    required this.faction,
    required this.kind,
    required this.position,
    required this.radius,
    required this.hpRatio,
    required this.facing,
    required this.isAlive,
    this.isSlowed = false,
    this.isBurning = false,
    this.isStunned = false,
    this.isFrozen = false,
  });

  factory EntityView.of(ActionEntity entity) {
    return EntityView(
      id: entity.id,
      faction: entity.faction,
      kind: entity.kind,
      position: entity.position,
      radius: entity.radius,
      hpRatio: entity.hpRatio,
      facing: entity.facing,
      isAlive: entity.isAlive,
      isSlowed: entity.isSlowed,
      isBurning: entity.isBurning,
      isStunned: entity.isStunned,
      isFrozen: entity.frozen && entity.isStunned,
    );
  }

  final int id;
  final Faction faction;
  final EnemyKind kind;
  final Vec2 position;
  final double radius;
  final double hpRatio;
  final Vec2 facing;
  final bool isAlive;

  /// Verlangsamt oder unter Dauerschaden — für eine Tönung im Renderer.
  final bool isSlowed;
  final bool isBurning;

  /// Steht still — betäubt oder eingefroren (ADR-0073).
  final bool isStunned;

  /// Eingefroren: blau, und der nächste Treffer zerspringt.
  final bool isFrozen;
}
