part of 'world.dart';

/// **Nur für den Entwicklermodus**: Gegner und Funde von Hand in einen
/// laufenden Lauf setzen — um Legendäres anzusehen, ohne Gegner zu jagen,
/// und Schaden an einer bestimmten Art zu messen.
///
/// Beides nimmt denselben Weg wie im Spiel: ein Gegner aus `_enemyFor`
/// mit den Werten der Stufe, ein Fund als [ItemDropped] mit der nächsten
/// Nummer. Was es ist, würfelt weiter die App.
extension EntwicklerWerkzeug on ActionWorld {
  /// Setzt einen Gegner der Art [kind] auf das nächste freie Feld vor
  /// dem Helden. Der Wächter ist ausgenommen — er gehört in seinen Raum.
  void devBeschwoereGegner(EnemyKind kind) {
    if (kind == EnemyKind.endgegner || kind == EnemyKind.keiner) return;
    final feld = _freiesFeldVorDemHelden();
    if (feld == null) return;
    final gegner = _enemyFor(Spawn(kind: kind, tileX: feld.$1, tileY: feld.$2));
    _entities.add(gegner);
    _totalEnemies++;
  }

  /// Legt einen Fund neben den Helden und gibt seine Nummer zurück —
  /// darüber sagt die App, welche Seltenheit er haben soll.
  int devLegeFund() {
    _itemsDropped++;
    final fund = _ItemDrop(
      id: _nextId++,
      nth: _itemsDropped,
      position: _hero.position + _hero.facing * (ActionBalance.tileSize * 1.5),
      boss: false,
    );
    _items.add(fund);
    _events.add(
      ItemDropped(id: fund.id, nth: fund.nth, at: fund.position, boss: false),
    );
    return fund.nth;
  }

  /// Ob der Held noch in den Wächterraum springen kann: Es gibt ein Tor,
  /// und es ist noch offen.
  bool get devKannZumWaechter => level.hasGates && !level.gatesClosed;

  /// Setzt den Helden hinter das Tor in den Wächterraum und macht [kind]
  /// zum Wächter dieser Halle. Das Tor fällt im nächsten Schritt zu, und
  /// der Wächter tritt auf — derselbe Weg wie im Spiel.
  ///
  /// Gibt `false` zurück, wenn es keinen Raum gibt oder das Tor schon zu
  /// ist; dann ändert sich nichts.
  bool devZumWaechter(BossKind kind) {
    if (!devKannZumWaechter) return false;
    final ziel = _feldImWaechterraum();
    if (ziel == null) return false;
    _level = _level.withBoss(kind);
    const groesse = ActionBalance.tileSize;
    _hero.position = Vec2((ziel.$1 + 0.5) * groesse, (ziel.$2 + 0.5) * groesse);
    _pet?.position = _hero.position;
    _rebuildPath();
    return true;
  }

  /// Ein Feld im Wächterraum, möglichst nah am Tor und weit genug vom
  /// schlafenden Wächter, ringsum frei.
  (int, int)? _feldImWaechterraum() {
    final boss =
        level.spawns.where((s) => s.kind == EnemyKind.endgegner).firstOrNull;
    if (boss == null) return null;
    var tor = (0.0, 0.0);
    var tore = 0;
    for (var y = 0; y < level.height; y++) {
      for (var x = 0; x < level.width; x++) {
        if (level.isGateAt(x, y)) {
          tor = (tor.$1 + x, tor.$2 + y);
          tore++;
        }
      }
    }
    if (tore == 0) return null;
    final tx = tor.$1 / tore;
    final ty = tor.$2 / tore;
    (int, int)? best;
    var bestAbstand = double.infinity;
    for (var y = 1; y < level.height - 1; y++) {
      for (var x = 1; x < level.width - 1; x++) {
        var frei = true;
        for (var dy = -1; dy <= 1 && frei; dy++) {
          for (var dx = -1; dx <= 1 && frei; dx++) {
            if (!level.isArenaAt(x + dx, y + dy) ||
                level.isWallAt(x + dx, y + dy)) {
              frei = false;
            }
          }
        }
        if (!frei) continue;
        final zumBoss = (x - boss.tileX) * (x - boss.tileX) +
            (y - boss.tileY) * (y - boss.tileY);
        if (zumBoss < 16) continue;
        final zumTor = (x - tx) * (x - tx) + (y - ty) * (y - ty);
        if (zumTor < 4) continue;
        if (zumTor < bestAbstand) {
          bestAbstand = zumTor;
          best = (x, y);
        }
      }
    }
    return best;
  }

  /// Das erste begehbare Feld, zwei bis fünf Felder in Blickrichtung,
  /// sonst ringsum.
  (int, int)? _freiesFeldVorDemHelden() {
    const groesse = ActionBalance.tileSize;
    final hx = (_hero.position.x / groesse).floor();
    final hy = (_hero.position.y / groesse).floor();
    final blick = _hero.facing;
    for (var schritt = 3; schritt >= 2; schritt--) {
      final x = hx + (blick.x * schritt).round();
      final y = hy + (blick.y * schritt).round();
      if (!level.isWallAt(x, y)) return (x, y);
    }
    for (var r = 2; r <= 5; r++) {
      for (var dy = -r; dy <= r; dy++) {
        for (var dx = -r; dx <= r; dx++) {
          if (!level.isWallAt(hx + dx, hy + dy)) return (hx + dx, hy + dy);
        }
      }
    }
    return null;
  }
}
