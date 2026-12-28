import 'dart:collection';
import 'dart:math' as math;

import 'balance.dart';
import 'entity.dart';
import 'vec2.dart';

/// Was auf einem Feld steht.
enum Tile { wand, boden }

/// Wo ein Gegner anfängt.
class Spawn {
  const Spawn({
    required this.kind,
    required this.tileX,
    required this.tileY,
    this.versatz = Vec2.zero,
  });

  final EnemyKind kind;
  final int tileX;
  final int tileY;

  /// Wie weit neben der Mitte des Feldes er steht (ADR-0108).
  final Vec2 versatz;
}

/// Ein Raum der Grube als Rechteck in Feldern (ADR-0072).
///
/// **Die ganze Zelle, nicht nur der Raum darin.** `LevelBuilder` legt
/// jeden Raum in eine Zelle mit einem Feld Fels ringsum; die Gänge laufen
/// von Mitte zu Mitte. Mit der Zelle gehört jedes begehbare Feld zu genau
/// einem Raum, auch die halben Gänge — sonst gäbe es Schritte, die
/// nirgends stattfinden.
class RoomArea {
  const RoomArea({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final int left;
  final int top;
  final int width;
  final int height;

  bool contains(int tileX, int tileY) {
    return tileX >= left &&
        tileX < left + width &&
        tileY >= top &&
        tileY < top + height;
  }
}

/// Eine Halle als Karte.
///
/// **Als Text geschrieben, nicht als Zahlenliste.** Ein Prototyp lebt
/// davon, dass man ihn ändern kann, ohne den Code zu lesen — wer einen
/// Gegner mehr will, tippt ein `e` in die Zeile. Dass die Karte danach
/// noch trägt, prüft [problems]: geschlossen, genau ein Startpunkt,
/// genau ein Endgegner, und **jeder Gegner vom Start aus erreichbar**.
///
/// Dieselbe Rolle wie `TheoryGraph.isHealthy`: Inhalt, den ein Test
/// mitprüft, statt Inhalt, dem man ansieht, dass er stimmt.
class Level {
  Level._({
    required this.name,
    required this.tiles,
    required this.heroStart,
    required this.spawns,
    required this.boss,
    required this.rooms,
    required Set<int> gates,
    required this.gatesClosed,
    required this.hordeFactor,
    Set<int> rocks = const <int>{},
  })  : _gates = gates,
        _rocks = rocks;

  /// Liest eine Karte aus Zeilen.
  ///
  /// | Zeichen | Bedeutung |
  /// |---|---|
  /// | `#` | Wand |
  /// | `.` | Boden |
  /// | `@` | Start des Helden |
  /// | `e` | Fussvolk |
  /// | `s` | Fernkämpfer |
  /// | `B` | Endgegner |
  /// | `k` | Kobold — schnell, schwach |
  /// | `t` | Troll — gross, zäh |
  /// | `f` | Fledermaus |
  /// | `j` | Schleim |
  /// | `g` | Grimlock |
  /// | `p` | Kreischpilz |
  /// | `m` | Sporenpilz |
  /// | `o` | Wächterauge |
  /// | `=` | Tor zum Wächterraum — Boden, bis der Held drin ist |
  ///
  /// Kürzere Zeilen werden rechts mit Wand aufgefüllt. Ein unbekanntes
  /// Zeichen wirft — anders als beim Spielstand ist das hier kein fremdes
  /// Datum, sondern ein Tippfehler im eigenen Repo, und der soll laut
  /// werden.
  ///
  /// [boss] sagt, welcher Wächter auf dem `B` steht. Ohne Angabe der
  /// Zyklop — so bleiben handgeschriebene Hallen und Tests, was sie waren;
  /// gewürfelt wird nur in `LevelBuilder`.
  ///
  /// Mit [streuung] steht niemand genau in der Mitte seines Feldes
  /// (ADR-0108) — ausser Troll und Wächter, die füllen es aus.
  ///
  /// [rooms] sagt, wo die Räume liegen, in der Reihenfolge des Wegs. Eine
  /// handgeschriebene Halle hat keine.
  factory Level.parse(
    String name,
    List<String> rows, {
    BossKind boss = BossKind.zyklop,
    List<RoomArea> rooms = const <RoomArea>[],
    double hordeFactor = 1,
    math.Random? streuung,
  }) {
    if (rows.isEmpty) throw ArgumentError('Die Halle "$name" ist leer.');

    final width =
        rows.fold<int>(0, (max, r) => r.length > max ? r.length : max);
    final tiles = <List<Tile>>[];
    final spawns = <Spawn>[];
    final gates = <int>{};
    Vec2? start;

    for (var y = 0; y < rows.length; y++) {
      final row = <Tile>[];
      for (var x = 0; x < width; x++) {
        final zeichen = x < rows[y].length ? rows[y][x] : '#';
        switch (zeichen) {
          case '#':
            row.add(Tile.wand);
          case '.':
            row.add(Tile.boden);
          case '=':
            row.add(Tile.boden);
            gates.add(_key(x, y));
          case '@':
            row.add(Tile.boden);
            start = _centerOf(x, y);
          default:
            final kind = symbols[zeichen];
            if (kind == null) {
              throw ArgumentError(
                'Unbekanntes Zeichen "$zeichen" in "$name" bei $x,$y.',
              );
            }
            row.add(Tile.boden);
            spawns.add(Spawn(kind: kind, tileX: x, tileY: y));
        }
      }
      tiles.add(List<Tile>.unmodifiable(row));
    }

    if (start == null) {
      throw ArgumentError('Die Halle "$name" hat kein "@".');
    }

    return Level._(
      name: name,
      tiles: List<List<Tile>>.unmodifiable(tiles),
      heroStart: start,
      spawns: List<Spawn>.unmodifiable(
        streuung == null
            ? spawns
            : spawns.map((s) => _verstreut(s, tiles, streuung)).toList(),
      ),
      boss: boss,
      rooms: List<RoomArea>.unmodifiable(rooms),
      gates: Set<int>.unmodifiable(gates),
      gatesClosed: false,
      hordeFactor: hordeFactor,
    );
  }

  /// Welches Zeichen welche Art setzt — **eine Tabelle** für das Lesen
  /// einer Karte und für `LevelBuilder`, der Rollen umbesetzt.
  ///
  /// Der Schleimling fehlt mit Absicht: Er steht in keinem Raum.
  static const Map<String, EnemyKind> symbols = <String, EnemyKind>{
    'e': EnemyKind.fussvolk,
    's': EnemyKind.schuetze,
    'B': EnemyKind.endgegner,
    'k': EnemyKind.flink,
    'f': EnemyKind.flatterer,
    't': EnemyKind.brocken,
    'j': EnemyKind.schleim,
    'g': EnemyKind.grimlock,
    'p': EnemyKind.kreischer,
    'm': EnemyKind.heiler,
    'o': EnemyKind.strahler,
  };

  /// Das Zeichen zu [kind]. Wirft für eine Art ohne Zeichen — das ist
  /// ein Fehler im eigenen Repo und soll laut werden.
  static String symbolOf(EnemyKind kind) {
    for (final e in symbols.entries) {
      if (e.value == kind) return e.key;
    }
    throw ArgumentError('Für $kind gibt es kein Zeichen.');
  }

  final String name;
  final List<List<Tile>> tiles;
  final Vec2 heroStart;
  final List<Spawn> spawns;

  /// Welcher Wächter hier wartet (ADR-0062).
  final BossKind boss;

  /// Wie viel mal so viele Gegner vor dem Wächter stehen, wie die Räume
  /// im Katalog vorsehen (ADR-0107). 1 in jeder Halle ohne Horde — dann
  /// ist auch der Einzelne so stark wie immer.
  final double hordeFactor;

  /// Die Räume in der Reihenfolge des Wegs: der Start, die Räume davor,
  /// zuletzt der des Wächters (ADR-0072). Leer in einer Halle, die nicht
  /// gesteckt wurde.
  final List<RoomArea> rooms;

  /// In welchem Raum der Weltpunkt [point] liegt, oder null.
  int? roomIndexAt(Vec2 point) {
    if (rooms.isEmpty) return null;
    final x = (point.x / ActionBalance.tileSize).floor();
    final y = (point.y / ActionBalance.tileSize).floor();
    for (var i = 0; i < rooms.length; i++) {
      if (rooms[i].contains(x, y)) return i;
    }
    return null;
  }

  /// Die Tor-Felder vor dem Wächterraum, als [_key].
  final Set<int> _gates;

  /// Ob die Tore gerade Wand sind. Die Karte selbst ändert sich nie —
  /// [withGates] gibt eine zweite zurück, und die Welt wechselt zwischen
  /// beiden.
  final bool gatesClosed;

  bool get hasGates => _gates.isNotEmpty;

  bool isGateAt(int x, int y) => _gates.contains(_key(x, y));

  /// Dieselbe Halle mit offenen oder geschlossenen Toren.
  Level withGates({required bool closed}) {
    if (closed == gatesClosed) return this;
    return Level._(
      name: name,
      tiles: tiles,
      heroStart: heroStart,
      spawns: spawns,
      boss: boss,
      rooms: rooms,
      gates: _gates,
      gatesClosed: closed,
      hordeFactor: hordeFactor,
      rocks: _rocks,
    );
  }

  /// Dieselbe Halle mit einem anderen Wächter — nur für den
  /// Entwicklermodus (`EntwicklerWerkzeug.devZumWaechter`).
  Level withBoss(BossKind other) {
    if (other == boss) return this;
    return Level._(
      name: name,
      tiles: tiles,
      heroStart: heroStart,
      spawns: spawns,
      boss: other,
      rooms: rooms,
      gates: _gates,
      gatesClosed: gatesClosed,
      hordeFactor: hordeFactor,
      rocks: _rocks,
    );
  }

  /// Die Felder, auf denen gerade ein Fels liegt (ADR-0073, Steinschlag).
  final Set<int> _rocks;

  /// Ob auf [x], [y] ein Fels liegt.
  bool isRockAt(int x, int y) => _rocks.contains(_key(x, y));

  /// Die Felder mit Fels, als (x, y) — für die Darstellung.
  List<(int, int)> get rocks => <(int, int)>[
        for (final key in _rocks) (key % 10000, key ~/ 10000),
      ];

  /// Dieselbe Halle mit einem Fels mehr oder weniger auf [x], [y]. Wie
  /// bei den Toren ändert sich die Karte selbst nie.
  Level withRock(int x, int y, {required bool present}) {
    final key = _key(x, y);
    if (_rocks.contains(key) == present) return this;
    return Level._(
      name: name,
      tiles: tiles,
      heroStart: heroStart,
      spawns: spawns,
      boss: boss,
      rooms: rooms,
      gates: _gates,
      gatesClosed: gatesClosed,
      hordeFactor: hordeFactor,
      rocks: Set<int>.unmodifiable(<int>{
        for (final k in _rocks)
          if (k != key) k,
        if (present) key,
      }),
    );
  }

  /// Die Felder des Wächterraums: alles, was vom Endgegner aus erreichbar
  /// ist, ohne durch ein Tor zu gehen. Leer, wenn die Halle keine Tore
  /// hat — dann schliesst sich auch nichts.
  late final Set<int> arena = _arena();

  /// Ob das Feld [x], [y] im Wächterraum liegt.
  bool isArenaAt(int x, int y) => arena.contains(_key(x, y));

  Set<int> _arena() {
    if (_gates.isEmpty) return const <int>{};
    final boss = spawns.where((s) => s.kind == EnemyKind.endgegner);
    if (boss.isEmpty) return const <int>{};
    final b = boss.first;
    return _flood(b.tileX, b.tileY, stopAtGates: true);
  }

  int get height => tiles.length;

  int get width => tiles.isEmpty ? 0 : tiles.first.length;

  double get worldWidth => width * ActionBalance.tileSize;

  double get worldHeight => height * ActionBalance.tileSize;

  int get trashCount {
    return spawns.where((s) => s.kind != EnemyKind.endgegner).length;
  }

  int get archerCount {
    return spawns.where((s) => s.kind == EnemyKind.schuetze).length;
  }

  Tile tileAt(int x, int y) {
    if (y < 0 || y >= height || x < 0 || x >= width) return Tile.wand;
    return tiles[y][x];
  }

  bool isWallAt(int x, int y) {
    if (gatesClosed && isGateAt(x, y)) return true;
    if (_rocks.isNotEmpty && isRockAt(x, y)) return true;
    return tileAt(x, y) == Tile.wand;
  }

  /// Ob der Weltpunkt [point] in einer Wand liegt.
  bool isWallAtPoint(Vec2 point) {
    return isWallAt(
      (point.x / ActionBalance.tileSize).floor(),
      (point.y / ActionBalance.tileSize).floor(),
    );
  }

  static Vec2 _centerOf(int tileX, int tileY) {
    const size = ActionBalance.tileSize;
    return Vec2(tileX * size + size / 2, tileY * size + size / 2);
  }

  /// Wo [spawn] anfängt: die Mitte seines Feldes samt Versatz.
  Vec2 centerOfSpawn(Spawn spawn) =>
      _centerOf(spawn.tileX, spawn.tileY) + spawn.versatz;

  /// Schiebt [s] aus der Mitte seines Feldes, zur Wand hin nur so weit,
  /// dass er nicht in ihr steckt.
  static Spawn _verstreut(
    Spawn s,
    List<List<Tile>> tiles,
    math.Random wuerfel,
  ) {
    if (s.kind == EnemyKind.endgegner || s.kind == EnemyKind.brocken) return s;
    bool wand(int dx, int dy) {
      final x = s.tileX + dx;
      final y = s.tileY + dy;
      if (y < 0 || y >= tiles.length || x < 0 || x >= tiles[y].length) {
        return true;
      }
      return tiles[y][x] == Tile.wand;
    }

    double wurf() => (wuerfel.nextDouble() * 2 - 1) * ActionBalance.spawnJitter;
    const amRand = ActionBalance.spawnJitterAtWall;
    var x = wurf();
    var y = wurf();
    final dx = x < 0 ? -1 : 1;
    final dy = y < 0 ? -1 : 1;
    if (wand(dx, 0) || wand(dx, dy)) x = x.clamp(-amRand, amRand);
    if (wand(0, dy) || wand(dx, dy)) y = y.clamp(-amRand, amRand);
    return Spawn(
      kind: s.kind,
      tileX: s.tileX,
      tileY: s.tileY,
      versatz: Vec2(x, y),
    );
  }

  /// Was an dieser Halle nicht stimmt. Leer heisst: sie trägt.
  ///
  /// Vier Prüfungen, jede mit einem Fehler dahinter, den man sonst erst
  /// im Spiel merkt — und die letzte erst nach zwei Minuten Suchen.
  List<String> get problems {
    final fehler = <String>[];

    for (var x = 0; x < width; x++) {
      if (!isWallAt(x, 0) || !isWallAt(x, height - 1)) {
        fehler.add('Die Halle ist oben oder unten offen (Spalte $x).');
        break;
      }
    }
    for (var y = 0; y < height; y++) {
      if (!isWallAt(0, y) || !isWallAt(width - 1, y)) {
        fehler.add('Die Halle ist links oder rechts offen (Zeile $y).');
        break;
      }
    }

    final endgegner = spawns.where((s) => s.kind == EnemyKind.endgegner);
    if (endgegner.length != 1) {
      fehler.add('Genau ein Endgegner, nicht ${endgegner.length}.');
    }
    if (spawns.length < 2) {
      fehler.add('Eine Halle ohne Gegner ist ein Spaziergang.');
    }

    if (_gates.isNotEmpty) {
      const size = ActionBalance.tileSize;
      final startX = (heroStart.x / size).floor();
      final startY = (heroStart.y / size).floor();
      if (isArenaAt(startX, startY)) {
        fehler.add('Der Held fängt hinter dem Tor an — es gäbe keinen Weg.');
      }
      final ausserhalb = <Spawn>[
        for (final s in spawns)
          if (s.kind == EnemyKind.endgegner && !isArenaAt(s.tileX, s.tileY)) s,
      ];
      if (ausserhalb.isNotEmpty) {
        fehler.add('Der Endgegner steht nicht hinter dem Tor.');
      }
    }

    final erreichbar = _reachableFromStart();
    for (final spawn in spawns) {
      if (!erreichbar.contains(_key(spawn.tileX, spawn.tileY))) {
        fehler.add(
          'Gegner bei ${spawn.tileX},${spawn.tileY} ist eingemauert.',
        );
      }
    }

    return fehler;
  }

  bool get isHealthy => problems.isEmpty;

  /// Flutfüllung vom Startfeld aus.
  Set<int> _reachableFromStart() {
    const size = ActionBalance.tileSize;
    return _flood(
      (heroStart.x / size).floor(),
      (heroStart.y / size).floor(),
    );
  }

  /// Flutfüllung von [startX], [startY] aus — mit [stopAtGates] so, als
  /// wären die Tore zu.
  Set<int> _flood(int startX, int startY, {bool stopAtGates = false}) {
    final gesehen = <int>{_key(startX, startY)};
    final queue = Queue<List<int>>()..add(<int>[startX, startY]);

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      const richtungen = <List<int>>[
        <int>[1, 0],
        <int>[-1, 0],
        <int>[0, 1],
        <int>[0, -1],
      ];
      for (final richtung in richtungen) {
        final nx = current[0] + richtung[0];
        final ny = current[1] + richtung[1];
        if (tileAt(nx, ny) == Tile.wand) continue;
        if (stopAtGates && isGateAt(nx, ny)) continue;
        if (!gesehen.add(_key(nx, ny))) continue;
        queue.add(<int>[nx, ny]);
      }
    }
    return gesehen;
  }

  static int _key(int x, int y) => y * 10000 + x;
}
