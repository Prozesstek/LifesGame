import 'dart:math' as math;

import 'balance.dart';
import 'entity.dart';
import 'pit_ability.dart';
import 'vec2.dart';
import 'world.dart';

/// Ein Spieler ohne Bildschirm — für Simulationen, nicht fürs Spiel.
///
/// **Bewusst dumm.** Er läuft auf den nächsten Gegner zu und drückt seine
/// Plätze nach der Art ihrer Wirkung — Fläche bei einer Traube, Heilung
/// bei wenig Leben. Aus einer Ankündigung des Wächters läuft er heraus,
/// aus einer Giftpfütze ebenso; einem Felswurf weicht er nicht aus. Er weicht keinem Pfeil aus, er kitet
/// nicht, er sammelt Heilkugeln nur ein, wenn sie zufällig im Weg liegen.
/// Alles, was ein Mensch besser macht, fehlt — Zahlen aus seinen Läufen
/// sind eine **untere** Schranke, genau wie bei `tool/balance_sim.dart`.
///
/// Er liegt im Package statt in einem Beispiel, weil ihn zwei Stellen
/// brauchen: `example/headless_run.dart` und `tool/pit_sim.dart`.
abstract final class PitBot {
  /// Wie nah ein Gegner sein muss, damit der Bot ihn zur Traube zählt.
  static const double _nahe = 60;

  /// Höchstens so viele Sekunden je Lauf — ein Patt darf keine
  /// Simulation aufhängen.
  static const double timeLimit = 300;

  /// Spielt [world] bis zum Ende oder bis [timeLimit].
  ///
  /// [mana] zählt mit, wie oft ein Platz am Mana hing (ADR-0073) — für
  /// die Messung in `tool/pit_sim.dart`. Ohne sie spielt er genauso.
  static void play(ActionWorld world, {PitManaLog? mana}) {
    while (!world.isOver && world.elapsed < timeLimit) {
      playStep(world, mana: mana);
    }
  }

  /// Ein Schritt: Plätze drücken, laufen. Für Tests, die zwischen zwei
  /// Schritten hineinsehen wollen.
  static void playStep(ActionWorld world, {PitManaLog? mana}) {
    _abilities(world, mana);
    world.step(_input(world));
  }

  static void _abilities(ActionWorld welt, PitManaLog? mana) {
    final held = welt.heroView;

    var nah = 0;
    for (final sicht in welt.views) {
      if (sicht.faction != Faction.gegner) continue;
      final reichweite = _nahe + sicht.radius;
      if (held.position.distanceSquaredTo(sicht.position) <=
          reichweite * reichweite) {
        nah++;
      }
    }

    _slots(welt, nah, mana);
  }

  /// Die Plätze, nach der Art ihrer Wirkung — nicht nach Namen, damit
  /// eine neue Fähigkeit ohne Änderung hier mitgespielt wird.
  static void _slots(ActionWorld welt, int nah, PitManaLog? mana) {
    mana?._schritte++;
    var hingAmMana = false;
    for (final ability in welt.slots) {
      if (welt.isOver || welt.slotCooldownRatio(ability.id) > 0) continue;
      final lohnt = ability.effects.any((e) => _lohnt(e, welt, nah));
      if (!lohnt) continue;
      if (welt.mana < ability.manaCost) {
        hingAmMana = true;
        continue;
      }
      if (welt.cast(ability.id)) mana?._wuerfe++;
    }
    if (hingAmMana) mana?._amMana++;

    // Die Ultimate, sobald sie voll ist und es sich lohnt: bei einer
    // Traube oder vor dem Wächter (ADR-0073).
    final ult = welt.ultimate;
    if (ult != null &&
        welt.canCast(ult.id) &&
        (nah >= 2 || welt.bossView != null)) {
      welt.cast(ult.id);
    }
  }

  /// Ob eine Wirkung sich gerade lohnt — nach ihrer Art, nicht nach dem
  /// Namen der Fähigkeit.
  static bool _lohnt(PitEffect effect, ActionWorld welt, int nah) {
    return switch (effect) {
      BoltAtNearest() || FreezeBolt() || Boomerang() => true,
      StrikeNearest() || SweepCone() || HookNearest() => nah >= 1,
      StrikeAround() || PullToCenter() || Rock() => nah >= 2,
      HealSelf() => welt.heroHpRatio < 0.5,
      GainMana() => welt.manaRatio < 0.3,
      ReduceIncoming() => nah >= 3 || welt.heroHpRatio < 0.4,
      ReflectIncoming() => nah >= 3,
      SlowAround() || DamageOverTime() || Dash() => nah >= 2,
      SelfBuff() || Companion() || Trap() => nah >= 1,
      RandomOf() => nah >= 1 || welt.heroHpRatio < 0.5,
      // ADR-0074. Der Bot springt nicht und pariert nicht gezielt; er
      // drückt, sobald jemand nah ist — eine untere Schranke wie immer.
      ChainBolt() || Stacking() => true,
      StunAround() => nah >= 2,
      Blink() || Vanish() => nah >= 3 && welt.heroHpRatio < 0.5,
      Parry() => nah >= 1,
      Overdrive() => nah >= 1,
      Rewind() => welt.heroHpRatio < 0.35,
      PitPassive() => false,
    };
  }

  /// Die Richtung aus einem Kreis um [mitte] mit [radius] hinaus.
  ///
  /// Geradewegs von der Mitte weg — es sei denn, auf dem Weg bis über den
  /// Rand steht eine Wand, oder der Held steht genau in der Mitte (der
  /// Ring eines Sprungs liegt auf ihm). Dann unter den acht Richtungen
  /// die freie, die am ehesten von der Mitte wegführt. Ohne das lief er
  /// vor einem Sprung zuverlässig in die nächste Wand und nahm ihn voll.
  static Vec2 _hinaus(
    ActionWorld welt,
    EntityView held,
    Vec2 mitte,
    double radius,
  ) {
    final weg = held.position - mitte;

    /// Ob der Weg in [richtung] bis über den Rand frei ist — abgetastet
    /// in halben Feldern, mit der Breite des Helden.
    bool frei(Vec2 richtung) {
      // Wie weit es in dieser Richtung bis zum Rand ist: die Sehne des
      // Kreises vom Helden aus.
      final laengs = weg.x * richtung.x + weg.y * richtung.y;
      final quer2 = weg.x * weg.x + weg.y * weg.y - laengs * laengs;
      final r = radius + held.radius;
      final sehne = -laengs + _wurzel(r * r - quer2);
      const schritt = ActionBalance.tileSize / 2;
      for (var d = schritt; d < sehne + schritt; d += schritt) {
        final punkt = held.position + richtung * d;
        for (final seite in <Vec2>[
          Vec2.zero,
          Vec2(-richtung.y, richtung.x) * held.radius,
          Vec2(richtung.y, -richtung.x) * held.radius,
        ]) {
          if (welt.level.isWallAtPoint(punkt + seite)) return false;
        }
      }
      return true;
    }

    if (weg.length > 1 && frei(weg.normalized)) return weg.normalized;

    const s = 0.7071;
    const richtungen = <Vec2>[
      Vec2(1, 0),
      Vec2(-1, 0),
      Vec2(0, 1),
      Vec2(0, -1),
      Vec2(s, s),
      Vec2(-s, s),
      Vec2(s, -s),
      Vec2(-s, -s),
    ];
    Vec2? beste;
    var besteNaehe = double.negativeInfinity;
    for (final richtung in richtungen) {
      if (!frei(richtung)) continue;
      // Unter den freien die, die am ehesten von der Mitte wegführt.
      final naehe = weg.x * richtung.x + weg.y * richtung.y;
      if (naehe > besteNaehe) {
        besteNaehe = naehe;
        beste = richtung;
      }
    }
    return beste ?? (weg.isZero ? const Vec2(1, 0) : weg.normalized);
  }

  static double _wurzel(double wert) => wert <= 0 ? 0 : math.sqrt(wert);

  /// Lauf auf den nächsten Gegner zu — **am Weg entlang**, nicht
  /// Luftlinie. Der erste Versuch ohne Wegfindung kam über zwei Gegner
  /// nicht hinaus.
  static Vec2 _input(ActionWorld welt) {
    final held = welt.heroView;

    // **Zuerst raus aus jeder Ankündigung des Wächters** — das Einzige,
    // was dieser Bot vorausschauend tut. Ohne das misst die Simulation
    // einen Spieler, der jeden Bodenstoss voll nimmt, und der Wächter
    // wäre für sie viel härter, als er für einen Menschen ist.
    for (final zone in welt.telegraphs) {
      if (!zone.covers(held.position, held.radius)) continue;
      if (zone.isRing) {
        return _hinaus(welt, held, zone.origin, zone.radius);
      }
      // Zur Seite, auf die kürzere.
      final quer = Vec2(-zone.direction.y, zone.direction.x);
      final seite = (held.position - zone.origin).x * quer.x +
          (held.position - zone.origin).y * quer.y;
      return seite >= 0 ? quer : quer * -1;
    }

    // Und raus aus allem, was liegt und schadet — die Pfütze des
    // Sumpftrolls. Wer darin stehen bleibt, misst nicht den Wächter,
    // sondern die eigene Sturheit.
    for (final flaeche in welt.zones) {
      if (!flaeche.hostile) continue;
      final r = flaeche.radius + held.radius;
      if (flaeche.center.distanceSquaredTo(held.position) > r * r) continue;
      return _hinaus(welt, held, flaeche.center, flaeche.radius);
    }

    // Mit Bogen wird nur im Stehen geschossen: Ist ein Gegner in
    // Schussweite, bleibt der Bot stehen.
    if (welt.weapon.nurImStehen && welt.hasShotTarget) return Vec2.zero;

    Vec2? ziel;
    var beste = 1 << 29;

    for (final sicht in welt.views) {
      if (sicht.faction != Faction.gegner) continue;
      final distanz = welt.pathDistanceTo(sicht.position);
      if (distanz == null || distanz >= beste) continue;
      beste = distanz;
      ziel = sicht.position;
    }

    // Niemand zu sehen: dann zum Wächter, der in seinem Raum schläft.
    ziel ??= welt.sleepingBossAt;
    if (ziel == null) return Vec2.zero;

    final direkt = ziel - held.position;
    if (direkt.length <= ActionBalance.tileSize * 1.5) {
      return direkt.normalized;
    }
    return welt.fieldTo(ziel).directionFrom(held.position);
  }
}

/// Was der Bot über das Mana mitzählt (ADR-0073): wie oft er gewirkt hat,
/// und in wie vielen Schritten er etwas wirken wollte, das bereit war,
/// aber zu teuer.
///
/// **Gezählt wird der Wunsch, nicht der Knopf.** Ein Platz, der bereit
/// ist und sich lohnt, aber am Mana scheitert, ist genau der Moment, in
/// dem Mana bremst — Abklingzeit und „lohnt nicht“ zählen nicht mit.
class PitManaLog {
  int _schritte = 0;
  int _amMana = 0;
  int _wuerfe = 0;
  double _sekunden = 0;

  /// Wie viele Fähigkeiten gewirkt wurden.
  int get casts => _wuerfe;

  /// Anteil der Zeit, in der ein gewollter Platz am Mana hing, 0 bis 1.
  double get starvedShare => _schritte == 0 ? 0 : _amMana / _schritte;

  /// Würfe je Minute über alle gezählten Läufe.
  double get castsPerMinute => _sekunden == 0 ? 0 : _wuerfe / _sekunden * 60;

  /// Legt die Dauer eines gespielten Laufs dazu.
  void addRun(ActionWorld welt) => _sekunden += welt.elapsed;
}
