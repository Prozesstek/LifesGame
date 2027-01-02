part of 'world.dart';

/// Das Haustier in der Grube (23.12.2026): bisher nur der Drache.
///
/// **Es ist keine Figur** wie der Begleiter (`summons.dart`): Es steht
/// nicht in der Liste der Figuren, zählt nicht für „erledigt“ und hält
/// kein Tor auf. Treffen kann man es trotzdem — Nahkämpfer, die näher am
/// Drachen stehen als am Helden, und Geschosse der Gegner.
class _Pet {
  _Pet({required this.position, required this.maxHp}) : hp = maxHp;

  Vec2 position;

  /// Wo er vor dem letzten Schritt war — nur für die Darstellung.
  Vec2? vorher;
  final double maxHp;
  double hp;
  bool facingLeft = true;
  PetPhase phase = PetPhase.ruht;
  double phaseTime = 0;

  /// Wohin das Feuer geht, festgelegt beim Ansetzen.
  Vec2 breathDirection = const Vec2(-1, 0);
  bool breathed = false;
  double restLeft = 0;
  double lostFor = 0;

  /// Wohin der Held zuletzt **gelaufen** ist — nicht, wohin er schlägt,
  /// sonst spränge der Drache bei jedem Hieb auf die andere Seite.
  Vec2 heroHeading = const Vec2(1, 0);
  Vec2? heroBefore;

  bool get isUp => phase != PetPhase.liegt;
}

extension _Pets on ActionWorld {
  void _tickPet(double dt) {
    final drache = _pet;
    if (drache == null) return;
    drache.phaseTime += dt;

    if (drache.phase == PetPhase.liegt) {
      if (drache.phaseTime >= ActionBalance.petReviveSeconds) {
        drache.hp = drache.maxHp / 2;
        drache.position = _hero.position;
        _setPetPhase(drache, PetPhase.ruht);
      }
      return;
    }

    if (drache.phase == PetPhase.speit) {
      if (!drache.breathed && drache.phaseTime >= ActionBalance.petBreathAt) {
        drache.breathed = true;
        _petBreathes(drache);
      }
      if (drache.phaseTime >= ActionBalance.petAttackSeconds) {
        drache.restLeft = ActionBalance.petRestSeconds;
        _setPetPhase(drache, PetPhase.ruht);
      }
      return;
    }

    drache.restLeft -= dt;
    final ziel =
        drache.restLeft > 0 || !_hero.isAlive ? null : _petTarget(drache);
    if (ziel == null) {
      _followHero(drache, dt);
      return;
    }
    // Zu weit oder ohne Sicht: hinfliegen, bis der Gegner im Feuer steht.
    final r = ActionBalance.petBreathRange + ziel.radius;
    if (drache.position.distanceTo(ziel.position) > r * 0.9 ||
        !_canSee(drache.position, ziel.position)) {
      final weg = ziel.position - drache.position;
      drache.position = _slide(
        drache.position,
        weg.normalized * math.min(weg.length, ActionBalance.petHuntSpeed * dt),
        ActionBalance.petRadius,
      );
      if (weg.x.abs() > 1) drache.facingLeft = weg.x < 0;
      if (drache.phase != PetPhase.laeuft) {
        _setPetPhase(drache, PetPhase.laeuft);
      }
      return;
    }
    // Das Bild speit zur Seite: nach links oder, gespiegelt, nach rechts.
    final links = ziel.position.x < drache.position.x;
    drache.facingLeft = links;
    drache.breathDirection = Vec2(links ? -1 : 1, 0);
    drache.breathed = false;
    _setPetPhase(drache, PetPhase.speit);
  }

  void _setPetPhase(_Pet drache, PetPhase phase) {
    drache.phase = phase;
    drache.phaseTime = 0;
  }

  /// Hinter dem Helden her, auf Abstand. Hängt er fest, springt er.
  void _followHero(_Pet drache, double dt) {
    final abstand = drache.position.distanceTo(_hero.position);
    drache.lostFor =
        _canSee(drache.position, _hero.position) ? 0 : drache.lostFor + dt;
    if (abstand > ActionBalance.petCatchUpDistance ||
        drache.lostFor > ActionBalance.petLostSeconds) {
      drache.position = _hero.position;
      drache.lostFor = 0;
      return;
    }
    final vorher = drache.heroBefore;
    drache.heroBefore = _hero.position;
    if (vorher != null) {
      final schritt = _hero.position - vorher;
      if (schritt.length > 0.5) drache.heroHeading = schritt.normalized;
    }
    final platz =
        _hero.position - drache.heroHeading * ActionBalance.petFollowDistance;
    final weg = platz - drache.position;
    // Zu weit weg oder zu nah dran — dann geht er an seinen Platz.
    final noetig = abstand > ActionBalance.petFollowDistance * 1.2 ||
        abstand < ActionBalance.petFollowDistance * 0.5;
    if (!noetig || weg.length < 2) {
      if (drache.phase == PetPhase.laeuft) {
        _setPetPhase(drache, PetPhase.ruht);
      }
      return;
    }
    final schritt = math.min(weg.length, ActionBalance.petSpeed * dt);
    drache.position = _slide(
      drache.position,
      weg.normalized * schritt,
      ActionBalance.petRadius,
    );
    if (weg.x.abs() > 1) drache.facingLeft = weg.x < 0;
    if (drache.phase != PetPhase.laeuft) {
      _setPetPhase(drache, PetPhase.laeuft);
    }
  }

  /// Der Gegner, der ihm am nächsten ist, im Umkreis des Helden — und
  /// den der Held sieht, damit er keinen Raum hinter der Wand weckt.
  ActionEntity? _petTarget(_Pet drache) {
    ActionEntity? bester;
    var besteDistanz = double.infinity;
    for (final ziel in _entities) {
      if (!ziel.isAlive || ziel.isHero || ziel.untouchable) continue;
      final r = ActionBalance.petNoticeRange + ziel.radius;
      if (_hero.position.distanceSquaredTo(ziel.position) > r * r) continue;
      final d = drache.position.distanceSquaredTo(ziel.position);
      if (d >= besteDistanz) continue;
      if (!_canSee(_hero.position, ziel.position)) continue;
      besteDistanz = d;
      bester = ziel;
    }
    return bester;
  }

  /// Das Feuer: jeder Gegner im Kegel vor ihm, den er sieht. **Wie der
  /// Drachenatem der Ausrüstung** zählt es nicht als Hand des Helden.
  void _petBreathes(_Pet drache) {
    final grenze = math.cos(ActionBalance.petBreathDegrees / 2 * math.pi / 180);
    final richtung = drache.breathDirection;
    _events.add(
      DragonBreathed(
        from: drache.position,
        to: drache.position + richtung * ActionBalance.petBreathRange,
        degrees: ActionBalance.petBreathDegrees,
        byPet: true,
      ),
    );
    for (final ziel in _entities.toList()) {
      if (!ziel.isAlive || ziel.isHero || ziel.untouchable) continue;
      final weg = ziel.position - drache.position;
      final abstand = weg.length;
      if (abstand > ActionBalance.petBreathRange + ziel.radius) continue;
      if (abstand > 0) {
        final n = weg * (1 / abstand);
        if (n.x * richtung.x + n.y * richtung.y < grenze) continue;
      }
      if (!_canSee(drache.position, ziel.position)) continue;
      _hit(
        _hero,
        ziel,
        powerFactor: ActionBalance.petBreathPower,
        byCompanion: true,
      );
      if (ziel.isAlive) {
        _applyDot(
          ziel,
          _heroPower * ActionBalance.petBurnPerSecond,
          ActionBalance.petBurnSeconds,
        );
      }
    }
  }

  /// Ob ein Nahkämpfer lieber den Drachen schlägt: nur, wenn er näher
  /// an ihm steht als am Helden und ihn erreicht.
  bool _strikesPet(ActionEntity gegner) {
    final drache = _pet;
    if (drache == null || !drache.isUp) return false;
    final zumDrachen = gegner.position.distanceTo(drache.position);
    if (zumDrachen > gegner.attackRange + ActionBalance.petRadius) {
      return false;
    }
    return zumDrachen < gegner.position.distanceTo(_hero.position);
  }

  /// Schaden am Drachen — die Abwehr des Helden mindert ihn.
  void _hurtPet(double roh) {
    final drache = _pet;
    if (drache == null || !drache.isUp) return;
    final streuung =
        1 + (_rng.nextDouble() * 2 - 1) * ActionBalance.damageSpread;
    final schaden = math.max(
      ActionBalance.minDamage,
      (roh * streuung - _hero.defense / ActionBalance.defenseDivisor).round(),
    );
    drache.hp = math.max(0, drache.hp - schaden);
    _events.add(PetHurt(at: drache.position, amount: schaden));
    if (drache.hp <= 0) _setPetPhase(drache, PetPhase.liegt);
  }

  /// Ob ein Geschoss der Gegner den Drachen trifft.
  bool _projectileHitsPet(Projectile geschoss) {
    final drache = _pet;
    if (drache == null || !drache.isUp) return false;
    final r = geschoss.radius + ActionBalance.petRadius;
    return geschoss.position.distanceSquaredTo(drache.position) <= r * r;
  }
}
