import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:action_combat/action_combat.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:gear/gear.dart';

import '../audio/sound_effects.dart';
import '../ui/palette.dart';
import '../ui/schrift.dart';
import 'action_sprites.dart';
import 'beute_am_boden.dart';
import 'beute_bild.dart';
import 'beute_regen.dart';
import 'damage_popup.dart';
import 'drache_bild.dart';
import 'fels_tiefe.dart';
import 'figure_state.dart';
import 'grube_licht.dart';
import 'kampfgefuehl.dart';
import 'neue_arten_bild.dart';
import 'mauer.dart';
import 'lauf_zeichen.dart';
import 'laufstaub.dart';
import 'minimap.dart';
import 'pit_beute.dart';
import 'pit_tints.dart';

/// Die Halle, gezeichnet.
///
/// **Sie spielt nicht mit.** Die Welt rechnet in `package:action_combat`
/// und gibt Ereignisse aus; hier wird nur gezeichnet und abgespielt —
/// dieselbe Naht wie zwischen `CombatSession` und `battle_game.dart`
/// (ADR-0002). Der einzige Weg hinein ist [moveInput].
///
/// Gezeichnet wird ohne Flames Komponentenbaum, direkt auf die Leinwand:
/// Für dreissig Quadrate ist ein Baum aus Komponenten mehr Buchhaltung
/// als Nutzen, und ein Prototyp soll an einer Stelle lesbar sein.
class ActionGame extends Game {
  ActionGame({
    required this.sim,
    required this.klang,
    required this.startXp,
    this.onRunEnded,
    this.zeichen,
    this.funde,
  }) : assert(
         !sim.dropsItems || funde != null,
         'Eine Grube mit Beute braucht jemanden, der sie würfelt',
       );

  final ActionWorld sim;

  /// Die Erfahrung des Spielers vor dem Lauf — für den Balken unten, der
  /// mit jedem Funken voller wird. **Pflicht, aber nullbar**: Die
  /// Tagesgrube und der Prototyp zahlen keine Erfahrung und geben null;
  /// die Grube soll ihn nicht vergessen können wie früher den Klang.
  final int? startXp;

  /// Münzen und Funken, die zum Helden fliegen — nur Darstellung dessen,
  /// was die Welt schon gezahlt hat (`beute_regen.dart`).
  late final BeuteRegen beute = BeuteRegen(startXp: startXp);

  /// Womit die Grube klingt. **Pflicht, ohne Standardwert**: Mit einem
  /// stillen Standard bliebe ein Lauf stumm, sobald eine Stelle vergisst,
  /// ihn zu reichen, und nichts meldete es (`gotchas.md`).
  final SoundPlayer klang;

  /// Die Zeichen des ersten Laufs (ADR-0069), oder null, wenn die Grube
  /// sich nicht mehr erklärt. Gezeichnet werden sie über dem Spielfeld
  /// (`LaufZeichenView`); hier erfahren sie nur, was geschehen ist.
  final LaufZeichen? zeichen;

  /// Was an Beute gefallen ist (ADR-0083) — in der Grube, nicht in der
  /// Tagesgrube und nicht im Prototyp. Würfelt beim Fallen, was es ist;
  /// gezeichnet wird es mit [BeuteAmBoden].
  final PitBeute? funde;

  /// Wird genau einmal gerufen, wenn der Lauf vorbei ist.
  final VoidCallback? onRunEnded;

  /// Zählt Bilder hoch, damit die Anzeige darüber sich neu bauen kann.
  ///
  /// **Ein Notifier statt `setState`.** Der Bildschirm sechzigmal je
  /// Sekunde neu zu bauen hiesse, auch das Steuerkreuz und die Overlays
  /// neu zu bauen. So hängt nur die Kopfzeile daran.
  final ValueNotifier<int> frame = ValueNotifier<int>(0);

  /// Zählt hoch, wenn sich Kopfzeile, Karte und Knöpfe neu bauen sollen —
  /// **höchstens [anzeigeAbstand] oft**, nicht in jedem Bild.
  ///
  /// Balken, Zahlen und Abklingzeiten müssen nicht mit 60 oder 120 Bildern
  /// je Sekunde laufen; das Spielfeld darunter tut es weiter. Was der
  /// Spieler auslöst, meldet sich sofort ([meldeAnzeige]), damit ein Knopf
  /// nicht hinterherhinkt.
  final ValueNotifier<int> anzeige = ValueNotifier<int>(0);

  /// Der Abstand zwischen zwei Neubauten der Anzeige, in Sekunden.
  static const double anzeigeAbstand = 1 / 30;

  double _seitAnzeige = 0;

  /// Baut die Anzeige sofort neu — nach einem Tipp, nicht aus einem Bau.
  void meldeAnzeige() {
    _seitAnzeige = 0;
    anzeige.value++;
  }

  /// Wirkt eine Fähigkeit ohne Ziel und zeigt es sofort.
  bool wirke(String id) {
    final gewirkt = sim.cast(id);
    meldeAnzeige();
    return gewirkt;
  }

  /// Gibt beide Takte frei.
  void disposeTakte() {
    frame.dispose();
    anzeige.dispose();
    fog.dispose();
  }

  /// Was der Held schon gesehen hat — für die Karte oben links. Beim
  /// Start ist der Umkreis des Eingangs schon aufgedeckt.
  late final MinimapFog fog = MinimapFog()
    ..reveal(sim.level, sim.heroView.position);

  /// Die Laufrichtung, gesetzt von Steuerkreuz oder Tastatur.
  Vec2 moveInput = Vec2.zero;

  final DamagePopups _popups = DamagePopups();
  final List<SwingMark> _swings = <SwingMark>[];
  final List<Burst> _bursts = <Burst>[];

  /// Die Strahlen der Wächteraugen, solange sie nachleuchten.
  final List<BeamFlash> _strahlen = <BeamFlash>[];

  /// Wer gerade getroffen wurde, und wie lange das noch aufblitzt.
  ///
  /// **Im Renderer, nicht in der Welt.** Ein Trefferblitz ist Anzeige;
  /// die Simulation weiss nichts davon und soll es nicht.
  final Map<int, double> _flashes = <int, double>{};

  /// Wer gerade geheilt wurde, leuchtet kurz grün auf — wie ein Treffer
  /// weiss, nur länger: Man soll sehen, welchen Gegner der Sporenpilz
  /// gerade wieder aufgefüllt hat.
  final Map<int, double> _heilBlitze = <int, double>{};
  static const double _heilBlitzZeit = 0.35;

  bool _endeGemeldet = false;

  /// Die Bilder der Figuren — `null`, solange sie laden oder wenn sie
  /// fehlen. Dann stehen dort die Würfel des ersten Prototyps; ein Lauf
  /// bleibt spielbar, auch ohne ein einziges Bild.
  GrubeBilder? _bilder;

  /// Was jede Figur gerade tut, je Id. Anzeige, nicht Simulation.
  final Map<int, FigureState> _figuren = <int, FigureState>{};

  /// Das Spiegelbild hat eine eigene Haltung (ADR-0074): Es steht, wo es
  /// gerufen wurde, und schlägt aus, wenn es trifft — es macht nicht
  /// nach, was der Held tut.
  FigureState? _abbild;
  Vec2 _abbildBlick = const Vec2(1, 0);

  /// Wer gefallen ist und gerade umkippt.
  final List<FallenFigure> _leichen = <FallenFigure>[];

  @override
  Future<void> onLoad() async {
    // **Nicht abwarten.** Mit `await` zeigte das Spiel bis zum Ende des
    // Ladens gar nichts — und in Widget-Tests, in denen Bilder nie fertig
    // entpackt werden, bliebe es für immer leer. So läuft der Lauf sofort
    // mit Würfeln los, und die Figuren erscheinen, sobald sie da sind.
    // Hat der Ladebildschirm sie vorher geholt, sind sie sofort da.
    _bilder = GrubeBilder.fertig;
    unawaited(
      GrubeBilder.load().then(
        (bilder) => _bilder = bilder,
        onError: (Object fehler) {
          debugPrint('Die Grube läuft ohne Bilder: $fehler');
        },
      ),
    );
    // Die Umrisse der Beute (ADR-0083) — bis sie da sind, ein Zeichen.
    if (funde != null) {
      unawaited(
        BeuteAmBoden.laden().catchError((Object fehler) {
          debugPrint('Beute ohne Bilder: $fehler');
        }),
      );
    }
  }

  // --- Zielen ---

  /// Welche Fähigkeit gerade gehalten wird, oder null.
  String? get aimingId => _zielId;
  String? _zielId;

  /// Wohin gezielt wird, in Weltkoordinaten. Null heisst: Die Fähigkeit
  /// zielt selbst, wie beim kurzen Tippen.
  Vec2? _zielPunkt;

  /// Wie weit der Daumen gezogen werden muss, damit der Skillshot seine
  /// volle Reichweite hat. Näher als [_totzone] gilt als Tippen.
  static const double _vollerZug = 80;
  static const double _totzone = 12;

  /// Ein Platz wird gehalten. Ab jetzt zeigt das Bild die Vorschau.
  void beginAim(String id) {
    _zielId = id;
    _zielPunkt = null;
  }

  /// Der Daumen ist um [zug] Bildpunkte vom Knopf weggezogen: Richtung
  /// und Länge werden auf die Reichweite der Fähigkeit umgelegt.
  void aimDrag(Vec2 zug) {
    final id = _zielId;
    if (id == null) return;
    if (zug.length < _totzone) {
      _zielPunkt = null;
      return;
    }
    final weite = _reachOf(id);
    final anteil = (zug.length / _vollerZug).clamp(0.0, 1.0);
    _zielPunkt = sim.heroView.position + zug.normalized * (weite * anteil);
  }

  /// Gezielt wird auf einen Punkt im Bild — die Maus am Rechner.
  void aimAtScreen(Offset punkt) {
    if (_zielId == null) return;
    _zielPunkt = screenToWorld(punkt);
  }

  /// Losgelassen: kurz getippt zielt selbst, gezogen wirkt dorthin.
  bool releaseAim() {
    final id = _zielId;
    final punkt = _zielPunkt;
    _zielId = null;
    _zielPunkt = null;
    if (id == null) return false;
    final gewirkt = punkt == null ? sim.cast(id) : sim.castAt(id, punkt);
    meldeAnzeige();
    return gewirkt;
  }

  void cancelAim() {
    _zielId = null;
    _zielPunkt = null;
  }

  double _reachOf(String id) {
    for (final ability in sim.slots) {
      if (ability.id == id) return ability.reach;
    }
    return 0;
  }

  /// Ein Punkt im Bild als Punkt in der Grube.
  Vec2 screenToWorld(Offset punkt) {
    final kamera = _cameraOffset(sim.heroView.position);
    return Vec2(punkt.dx - kamera.x, punkt.dy - kamera.y);
  }

  /// Wo der Held im Bild steht — für Zeichen, die über dem Spielfeld
  /// liegen und ihm folgen.
  Offset get heroOnScreen {
    final held = sim.heroView.position;
    final kamera = _cameraOffset(held);
    return Offset(held.x + kamera.x, held.y + kamera.y);
  }

  /// Nur für Tests: was gerade an Zahlen in der Luft steht.
  int get popupCount => _popups.count;

  @override
  Color backgroundColor() => Palette.background;

  /// Stopp, Beben und Klänge — wie laut das Bild auf die Welt antwortet
  /// (`kampfgefuehl.dart`).
  final Trefferstopp _stopp = Trefferstopp();
  final Zeitlupe _zeitlupe = Zeitlupe();
  final Beben _beben = Beben();
  final KampfKlang _klaenge = KampfKlang();

  /// Wie viele Angriffe beim letzten Bild angekündigt waren. Die Welt
  /// meldet eine Ankündigung nicht als Ereignis; eine mehr als eben heisst,
  /// dass jemand ausholt.
  /// Was die Arten aus ADR-0073 ins Bild bringen.
  final NeueArtenBild _neueArten = NeueArtenBild();

  int _angekuendigt = 0;

  /// Licht und Dunkel, und was an Gefallenen liegen bleibt — nur Bild.
  late final GrubeLicht _licht = GrubeLicht(sim.level);
  final Flecken _flecken = Flecken();

  /// Nur für Tests: ob das Bild gerade steht, und wie stark es bebt.
  bool get haelt => _stopp.haelt;
  double get bebenStaerke => _beben.staerke;

  @override
  void update(double wirklich) {
    // **Der Trefferstopp.** Solange er hält, vergeht für Welt und Bild
    // keine Zeit. `update(0)` aus Flames Bau läuft wie bisher durch.
    final dt = _zeitlupe.zeit(_stopp.zeit(wirklich));
    if (wirklich > 0 && dt <= 0) return;

    final vorher = sim.heroView.position;
    sim.advance(dt, moveInput);
    fog.reveal(sim.level, sim.heroView.position);
    zeichen?.advance(dt, gelaufen: (sim.heroView.position - vorher).length);
    _beben.advance(dt);

    for (final event in sim.drainEvents()) {
      switch (event) {
        case HitLanded():
          _trefferGefuehl(event);
          _popups.hit(event);
          _flashes[event.targetId] = Burst.flashTime;
          _figuren[event.targetId]?.hit();
        case PetHurt(:final amount, :final at):
          _popups.add(DamagePopup.forPet(amount, at));
        case AttackSwung():
          if (event.faction == Faction.held) zeichen?.heldSchlaegt();
          _figuren[event.attackerId]?.swing(Pose.attack);
          _swings.add(
            SwingMark(
              origin: event.from,
              direction: event.direction,
              isHero: event.faction == Faction.held,
            ),
          );
        case EntityDied():
          if (event.faction != Faction.held) {
            _stopp.ausloesen();
            _klaenge.melde(SoundEffect.gefallen);
          }
          _bursts.add(Burst.death(event.at, event.kind));
          if (event.faction != Faction.held) {
            _flecken.fallen(event.at, event.kind);
          }
          _flashes.remove(event.id);
          _heilBlitze.remove(event.id);
          _leichen.add(
            FallenFigure(
              figure: _figurFuer(event.kind),
              at: event.at,
              facesLeft: _figuren[event.id]?.facesLeft ?? false,
            ),
          );
          _figuren.remove(event.id);
        case OrbDropped():
          break;
        case EnemyNoticed(:final id):
          // Der Kreischpilz holt Luft, sobald er den Helden bemerkt: Sein
          // Schrei läuft als Bild, bis die Welt schreit.
          final pilz = _figuren[id];
          if (pilz != null && identical(pilz.figure, GrubeFiguren.kreischer)) {
            pilz.swing(Pose.attack);
          }
        case OrbCollected():
          if (event.healed > 0) {
            _popups.add(DamagePopup.forHeal(event.healed, event.at));
          }
        case TimeGained():
          _popups.add(DamagePopup.forTime(event.seconds, event.at));
        case AbilityCast():
          _klaenge.melde(SoundEffect.faehigkeit);
          _figuren[sim.heroView.id]?.swing(Pose.attack2);
          // Ein Flächentreffer bekommt den goldenen Ring, so gross wie
          // seine Reichweite — sonst sähe man nicht, was er erfasst hat.
          for (final effect
              in PitAbilities.byId(event.id)?.effects ?? const <PitEffect>[]) {
            if (effect is StrikeAround) {
              _bursts.add(Burst.cleave(event.at, effect.radius));
            }
          }
        case HeroHealed():
          if (event.amount > 0) {
            _popups.add(DamagePopup.forHeal(event.amount, event.at));
          }
        case EnemyHealed():
          _heilBlitze[event.targetId] = _heilBlitzZeit;
          // Der Sporenpilz hebt die Arme und hüllt sich in Sporen — einmal
          // je Heilung, auch wenn sie mehrere trifft.
          final heiler = _figuren[event.healerId];
          if (heiler != null && heiler.pose != Pose.attack) {
            heiler.swing(Pose.attack);
          }
          // Dieselbe grüne Zahl wie beim Helden — über einem Gegner sagt
          // sie: Hier wächst nach, was du abträgst. Such den Pilz.
          if (event.amount > 0) {
            _popups.add(DamagePopup.forHeal(event.amount, event.at));
          }
        case EnemyScreamed():
          _bursts.add(Burst.scream(event.at, event.radius));
        case BossThrowStarted(:final id):
          // Der Zyklop bückt sich nach dem Fels; er fliegt, wenn er ihn
          // im Bild loslässt.
          _figuren[id]?.swing(Pose.wurf);
        case BeamCharging(:final id):
          // Das Wächterauge lädt: Sein Bild glüht auf und platzt im Moment
          // des Strahls.
          _figuren[id]?.swing(Pose.attack);
        case BeamFired():
          _strahlen.add(BeamFlash(from: event.from, to: event.to));
        case BossSlammed():
          _bursts.add(Burst.slam(event.at, event.radius));
        case BossEnraged():
          _bursts.add(Burst.slam(event.at, 60));
        case GateClosed():
          // Staub, wo das Gitter fällt.
          _bursts.add(Burst.slam(event.at, ActionBalance.tileSize * 1.5));
        case LootDropped():
          // Der Wächter wirft einen Brunnen. Er ist es, wenn die Welt im
          // selben Bild gewonnen hat — die Meldung selbst sagt es nicht.
          beute.wirf(event, gross: sim.isWon);
        case BossLanded():
          // Er schlägt auf: ein grosser Ring und ein Beben.
          _bursts.add(Burst.slam(event.at, 110));
          _beben.stoss(
            dauer: Beben.landungDauer,
            staerke: Beben.landungStaerke,
          );
        case RunEnded():
          _endeGemeldet = true;
          if (sim.isWon) {
            _zeitlupe.ausloesen();
            _beben.stoss(dauer: Beben.siegDauer, staerke: Beben.siegStaerke);
          }
          // **Verloren nimmt alles wieder** (ADR-0084): Was gefallen ist,
          // verlässt den Helden, bevor das Blatt kommt.
          if (!sim.isWon &&
              beute.verliere(
                sim.heroView.position,
                // Auch das Eingesammelte (ADR-0083) geht wieder.
                funde: funde == null ? const <int>[] : sim.collectedItems,
              )) {
            _klaenge.melde(SoundEffect.falsch);
          }
        case ItemDropped():
          final item = funde?.fallen(event).item;
          if (item?.rarity == GearRarity.legendary) {
            _klaenge.melde(SoundEffect.legendaer);
          }
        case ItemCollected():
          _klaenge.melde(SoundEffect.fund);
        case HookThrown() ||
            LuckRolled() ||
            TrapSprung() ||
            RockChanged() ||
            CompanionStruck() ||
            BossStunNotched() ||
            HeroBlinked() ||
            AttackParried() ||
            ChainJumped() ||
            LastStandTriggered() ||
            BloodLashed() ||
            WispBurst() ||
            DragonBreathed() ||
            ShieldRaised() ||
            AbilityEchoed():
          if (event is CompanionStruck) _abbildSchlaegt(event);
          _neueArten.melde(event);
      }
    }

    final ankunft = beute.update(dt, sim.heroView.position);
    if (ankunft.gold) _klaenge.melde(SoundEffect.muenze);
    if (ankunft.xp) _klaenge.melde(SoundEffect.funke);
    if (ankunft.aufstieg) {
      _klaenge.melde(SoundEffect.aufstieg);
      _bursts.add(Burst.aufstieg(sim.heroView.position));
    }

    _wachterHoltAus();
    final angekuendigt = sim.telegraphs.length;
    if (angekuendigt > _angekuendigt) {
      _klaenge.melde(SoundEffect.ankuendigung);
    }
    _angekuendigt = angekuendigt;
    // Mit der wirklichen Zeit: Der Abstand zwischen zwei Klängen ist für
    // das Ohr, und das hört auch, während das Bild steht.
    _klaenge.abholen(wirklich).forEach(klang.play);

    _popups.update(dt);
    _neueArten.update(dt);

    for (final swing in _swings) {
      swing.update(dt);
    }
    _swings.removeWhere((s) => !s.isAlive);

    for (final burst in _bursts) {
      burst.update(dt);
    }
    _bursts.removeWhere((b) => !b.isAlive);

    for (final strahl in _strahlen) {
      strahl.age += dt;
    }
    _strahlen.removeWhere((s) => !s.isAlive);

    _updateFiguren(dt);
    _updateAbbild(dt);
    for (final leiche in _leichen) {
      leiche.age += dt;
    }
    _leichen.removeWhere((l) => !l.isAlive);
    _flecken.update(dt);

    _flashes.removeWhere((_, rest) => rest - dt <= 0);
    for (final id in _flashes.keys.toList()) {
      _flashes[id] = _flashes[id]! - dt;
    }
    _heilBlitze.removeWhere((_, rest) => rest - dt <= 0);
    for (final id in _heilBlitze.keys.toList()) {
      _heilBlitze[id] = _heilBlitze[id]! - dt;
    }

    // **Nicht aus einem Bau heraus.** Flame ruft `update(0)`, sobald das
    // Spielfeld neu gebaut wird — mitten im Layout. Wer dann zählt, weckt
    // die Kopfzeile neben dem Spielfeld, während gebaut wird
    // (`gotchas.md`). Ohne vergangene Zeit hat sich ohnehin nichts
    // geändert.
    if (dt > 0) {
      frame.value++;
      _seitAnzeige += dt;
      if (_seitAnzeige >= anzeigeAbstand) meldeAnzeige();
    }
    if (_endeGemeldet) {
      // **Erst wenn eingesammelt ist.** Der Brunnen des Wächters ist der
      // Höhepunkt des Laufs; stünde das Ergebnis sofort darüber, sähe ihn
      // niemand. Gezählt mit der wirklichen Zeit und gedeckelt, damit ein
      // hängendes Stück das Ende nie aufhält.
      _endeWartet += wirklich;
      final hoechstens = beute.verloren
          ? BeuteRegen.verlustDauer + BeuteRegen.verlorenLebt
          : endeWartetHoechstens;
      if (beute.leer || _endeWartet >= hoechstens) {
        _endeGemeldet = false;
        onRunEnded?.call();
      }
    }
  }

  /// So lange wartet das Ergebnis höchstens auf die Beute in der Luft,
  /// die Zeitlupe des letzten Schlags eingerechnet.
  /// Nach einer Niederlage wartet es, bis alles genommen ist.
  static const double endeWartetHoechstens = 2.2;
  double _endeWartet = 0;

  /// Was ein Treffer ausser der Zahl auslöst.
  ///
  /// **Ein Tick Dauerschaden löst nichts aus.** Er fällt mehrmals je
  /// Sekunde; mit Klang und Beben wäre eine Pfütze des Sumpftrolls ein
  /// Dauerton und ein Dauerwackeln.
  void _trefferGefuehl(HitLanded event) {
    if (event.overTime) return;
    if (event.targetFaction == Faction.held) {
      _klaenge.melde(SoundEffect.getroffen);
      _beben.stoss(dauer: Beben.trefferDauer, staerke: Beben.trefferStaerke);
      return;
    }
    _klaenge.melde(SoundEffect.treffer);
    if (event.isCrit) _stopp.ausloesen();
  }

  @override
  void render(Canvas canvas) => sim.zwischenbild(() => _zeichne(canvas));

  void _zeichne(Canvas canvas) {
    final held = sim.heroView;
    final kamera = _cameraOffset(held.position);

    canvas.save();
    canvas.translate(kamera.x, kamera.y);
    final beben = _beben.versatz;
    canvas.translate(beben.dx, beben.dy);

    final bilder = _bilder;
    _drawFloor(canvas, kamera, bilder);
    final sichtbar = Rect.fromLTWH(-kamera.x, -kamera.y, size.x, size.y);
    _flecken.zeichne(canvas, sichtbar);
    _licht.zeichneFackeln(canvas, sichtbar, sim.elapsed, bilder: bilder);
    _drawZones(canvas);
    _neueArten.drawBoden(canvas, sim);
    _drawOrbs(canvas);
    if (bilder == null) {
      _drawEntities(canvas);
    } else {
      _drawCorpses(canvas, bilder);
      _staub.zeichne(canvas);
      _drawFigures(canvas, bilder);
    }
    _drawStatus(canvas);
    // Das Dunkel liegt über Boden und Figuren, unter allem, dem man
    // ausweichen muss: Ankündigungen, Geschosse und Zahlen bleiben hell.
    _licht.zeichneDunkel(
      canvas,
      sichtbar,
      held: Offset(held.position.x, held.position.y),
      zeit: sim.elapsed,
    );
    // Beute leuchtet selbst: Unter dem Dunkel wäre sie nur ein Fleck.
    final gefunden = funde;
    if (gefunden != null) {
      BeuteAmBoden.zeichne(canvas, sim.itemDrops, gefunden, sim.elapsed);
    }
    _neueArten.drawOben(canvas, sim);
    _drawProjectiles(canvas, bilder);
    if (bilder != null) _drawGiftFlug(canvas, bilder);
    _drawWard(canvas, held);
    _drawTelegraphs(canvas);
    _drawAlarms(canvas);
    _drawBeams(canvas);
    _drawAim(canvas);
    // Mit Bildern zeigt der Schlag sich selbst; der Ring war der Ersatz.
    if (bilder == null) _drawSwings(canvas);
    _drawBursts(canvas);
    BeuteBild.zeichne(canvas, beute);
    if (gefunden != null) {
      BeuteAmBoden.zeichneGehende(canvas, beute.gehendeFunde, gefunden);
    }
    _drawPopups(canvas);

    canvas.restore();
    _drawLebensRand(canvas, held);
  }

  /// Der rote Rand bei wenig Leben — über dem Spielfeld, fest am Bild,
  /// damit er nicht mitbebt.
  ///
  /// Rot ist in der Grube sonst dem Wächter vorbehalten. Das hier ist
  /// keine Fläche in der Welt, der man ausweicht, sondern ein Rand am
  /// Bild; verwechseln lässt er sich nicht.
  void _drawLebensRand(Canvas canvas, EntityView held) {
    final deckkraft = LebensRand.deckkraft(held.hpRatio, sim.elapsed);
    if (deckkraft <= 0) return;
    final farben = <Color>[
      Palette.raumBlutig.withValues(alpha: 0.7 * deckkraft),
      Palette.raumBlutig.withValues(alpha: 0),
    ];
    const b = LebensRand.breite;
    final w = size.x;
    final h = size.y;
    // Je Kante ein Streifen, der nach innen ausläuft.
    final kanten = <(Rect, Offset, Offset)>[
      (Rect.fromLTWH(0, 0, w, b), Offset.zero, const Offset(0, b)),
      (Rect.fromLTWH(0, h - b, w, b), Offset(0, h), Offset(0, h - b)),
      (Rect.fromLTWH(0, 0, b, h), Offset.zero, const Offset(b, 0)),
      (Rect.fromLTWH(w - b, 0, b, h), Offset(w, 0), Offset(w - b, 0)),
    ];
    for (final (flaeche, aussen, innen) in kanten) {
      canvas.drawRect(
        flaeche,
        Paint()..shader = ui.Gradient.linear(aussen, innen, farben),
      );
    }
  }

  /// Kündigt der Wächter Bodenstoss oder Ansturm an, spielt seine Figur
  /// den Angriff — sofern sie ihn hat (bisher nur der Zyklop).
  void _wachterHoltAus() {
    final boss = sim.bossView;
    if (boss == null) return;
    final zustand = _figuren[boss.id];
    if (zustand == null) return;
    for (final zone in sim.telegraphs) {
      final pose = switch (zone.move) {
        BossMove.bodenstoss => Pose.stoss,
        BossMove.ansturm => Pose.ansturm,
        BossMove.sprung => Pose.sprung,
        BossMove.pfuetze => Pose.wurf,
        _ => null,
      };
      if (pose == null || !zustand.figure.has(pose)) continue;
      if (zustand.pose == pose || zone.progress > 0.5) continue;
      zustand.swing(pose);
    }
  }

  // --- Kamera ---

  /// Der Held in der Mitte, aber nie über den Rand der Halle hinaus.
  ///
  /// Ohne das Festhalten am Rand sieht man in jedem Raum am Rand die
  /// Hälfte des Bildes schwarz, und die Halle wirkt kleiner, als sie ist.
  ///
  /// **Oben gilt das nicht** (28.12.2026, AktivesBrett): Dort liegen Leben,
  /// Mana und Karte über dem Spielfeld. Hielt die Kamera am oberen Rand
  /// fest, lief der Held darunter und war nicht mehr zu sehen. Jetzt geht
  /// das Bild mit, und er bleibt in der Mitte.
  Vec2 _cameraOffset(Vec2 hero) {
    final breite = sim.level.worldWidth;
    final hoehe = sim.level.worldHeight;

    var x = size.x / 2 - hero.x;
    var y = size.y / 2 - hero.y;

    if (breite > size.x) {
      x = x.clamp(size.x - breite, 0);
    } else {
      x = (size.x - breite) / 2;
    }
    if (hoehe > size.y) {
      y = math.max(y, size.y - hoehe);
    } else {
      y = (size.y - hoehe) / 2;
    }
    return Vec2(x, y);
  }

  // --- Boden und Wände ---

  static final Paint _bodenHell = Paint()..color = Palette.backgroundRaised;
  static final Paint _bodenDunkel = Paint()..color = Palette.background;
  static final Paint _wand = Paint()..color = Palette.surfaceSunken;
  static final Paint _wandOben = Paint()..color = Palette.surfaceRaised;
  static final Paint _gitter = Paint()
    ..color = Palette.textOnDarkDim
    ..strokeWidth = 3;

  /// Was zwischen den Steinen einer Wand durchscheint.
  static final Paint _fuge = Paint()
    ..color = Colors.black.withValues(alpha: 0.45);

  /// Wie viel breiter ein Stein ist als sein Feld. Ein wenig, damit die
  /// Blöcke aneinanderstossen statt als Kacheln dazustehen.
  static const double _steinBreite = 1.15;

  /// Welche Wandfelder ohne Stein bleiben — einmal je Karte gerechnet.
  late final FelsTiefe _felsTiefe = FelsTiefe.aus(sim.level);

  void _drawFloor(Canvas canvas, Vec2 kamera, GrubeBilder? bilder) {
    const feld = ActionBalance.tileSize;

    // Nur zeichnen, was auch zu sehen ist. Bei 46 x 34 Feldern spart das
    // wenig — bei einer grösseren Halle ist es der Unterschied.
    final vonX = ((-kamera.x) / feld).floor() - 1;
    final bisX = ((-kamera.x + size.x) / feld).ceil() + 1;
    final vonY = ((-kamera.y) / feld).floor() - 1;
    final bisY = ((-kamera.y + size.y) / feld).ceil() + 1;

    // Frederiks Platten unter allem; Wände und Tore liegen darüber. Fehlt
    // das Bild noch, bleibt das Schachbrett.
    final gepflastert =
        bilder?.drawFloor(
          canvas,
          Rect.fromLTRB(
            math.max(vonX, 0) * feld,
            math.max(vonY, 0) * feld,
            math.min(bisX + 1, sim.level.width) * feld,
            math.min(bisY + 1, sim.level.height) * feld,
          ),
          feld,
        ) ??
        false;

    for (var y = vonY; y <= bisY; y++) {
      // **Tiefer Fels als eine Fläche je Zeile** (`FelsTiefe`): Steine
      // bekommt nur der Rand, zwei Felder breit. Sonst wären es drei
      // Zeichenbefehle je Wandfeld, die niemand als Wand wahrnimmt.
      int? felsVon;
      void felsZu(int bis) {
        final von = felsVon;
        if (von == null) return;
        felsVon = null;
        final flaeche = Rect.fromLTWH(
          von * feld,
          y * feld,
          (bis - von) * feld,
          feld,
        );
        canvas.drawRect(flaeche, bilder != null ? _bodenDunkel : _wand);
        if (bilder != null) canvas.drawRect(flaeche, _fuge);
      }

      for (var x = vonX; x <= bisX; x++) {
        if (x < 0 || y < 0 || x >= sim.level.width || y >= sim.level.height) {
          felsZu(x);
          continue;
        }
        if (_felsTiefe.istTief(x, y)) {
          felsVon ??= x;
          continue;
        }
        felsZu(x);
        final rect = Rect.fromLTWH(x * feld, y * feld, feld, feld);

        if (sim.level.gatesClosed && sim.level.isGateAt(x, y)) {
          _drawGate(canvas, rect);
        } else if (bilder != null &&
            bilder.hatMauer &&
            sim.level.tileAt(x, y) == Tile.wand) {
          _drawMauer(canvas, x, y, bilder);
        } else if (sim.level.isWallAt(x, y) && bilder != null) {
          _drawStoneWall(canvas, rect, bilder);
        } else if (sim.level.isWallAt(x, y)) {
          canvas.drawRect(rect, _wand);
          // Ein heller Streifen oben macht aus dem Quadrat einen Klotz.
          canvas.drawRect(
            Rect.fromLTWH(x * feld, y * feld, feld, feld * 0.22),
            _wandOben,
          );
        } else if (!gepflastert) {
          // Schachbrett, damit Bewegung sichtbar ist. Auf einer
          // einfarbigen Fläche merkt man nicht, dass man läuft.
          final hell = (x + y).isEven;
          canvas.drawRect(rect, hell ? _bodenHell : _bodenDunkel);
        }
      }
      felsZu(bisX + 1);
    }
  }

  static final Paint _mauerLicht = Paint()..color = const Color(0x8C8B8371);
  static final Paint _mauerKante = Paint()..color = const Color(0xCC0B0D14);
  static final Paint _mauerSchatten = Paint()..color = const Color(0x52000000);

  /// Ein Stück Mauer (`Mauer`): vorn die Steine, von oben die dunklere
  /// Krone mit einer hellen Kante zum Boden hin — daran sieht man, wo man
  /// gehen kann. Vor der Mauer liegt ihr Schatten.
  ///
  /// Gezeichnet wird Zeile für Zeile von oben, also liegt die Vorderseite
  /// über der Krone dahinter. Das gibt der Mauer Höhe.
  void _drawMauer(Canvas canvas, int x, int y, GrubeBilder bilder) {
    const feld = ActionBalance.tileSize;
    const kante = 2.0;
    final level = sim.level;
    final rect = Rect.fromLTWH(x * feld, y * feld, feld, feld);
    bool frei(int dx, int dy) {
      final nx = x + dx, ny = y + dy;
      return nx >= 0 &&
          ny >= 0 &&
          nx < level.width &&
          ny < level.height &&
          level.tileAt(nx, ny) != Tile.wand;
    }

    final front = Mauer.teilAn(level, x, y) == Mauerteil.front;
    if (front && frei(0, 1)) {
      canvas
        ..drawRect(
          Rect.fromLTWH(rect.left, rect.bottom, feld, 9),
          _mauerSchatten,
        )
        ..drawRect(
          Rect.fromLTWH(rect.left, rect.bottom, feld, 4),
          _mauerSchatten,
        );
    }
    bilder.drawMauerKrone(canvas, x, y, feld);
    if (frei(0, -1)) {
      canvas
        ..drawRect(Rect.fromLTWH(rect.left, rect.top, feld, kante), _mauerKante)
        ..drawRect(
          Rect.fromLTWH(rect.left, rect.top + kante, feld, kante),
          _mauerLicht,
        );
    }
    final dick = Mauer.istDick(level, x, y);
    if (front) bilder.drawMauerFront(canvas, x, y, feld, dick: dick);
    // Eine dünne Mauer ist etwas höher als ihr Feld.
    final oben = front && !dick
        ? rect.bottom - Mauer.duenneHoehe(feld)
        : rect.top;
    for (final seite in const <int>[-1, 1]) {
      if (!frei(seite, 0)) continue;
      final aussen = seite < 0 ? rect.left : rect.right - kante;
      canvas.drawRect(
        Rect.fromLTRB(aussen, oben, aussen + kante, rect.bottom),
        _mauerKante,
      );
      if (front) continue;
      canvas.drawRect(
        Rect.fromLTWH(aussen - seite * kante, rect.top, kante, feld),
        _mauerLicht,
      );
    }
  }

  /// Ein Feld Fels, das der Held gerufen hat, aus Frederiks Stein — und
  /// die Wand, solange die Mauerstücke noch laden.
  ///
  /// Der Stein steht auf der Unterkante seines Feldes und ragt ein Stück
  /// nach oben hinaus. Gezeichnet wird Zeile für Zeile von oben, also liegt
  /// er über dem Feld darüber — das gibt der Wand Höhe.
  void _drawStoneWall(Canvas canvas, Rect feld, GrubeBilder bilder) {
    canvas.drawRect(feld, _bodenDunkel);
    canvas.drawRect(feld, _fuge);
    final aus = GrubeFiguren.steinAusschnitt;
    final breite = feld.width * _steinBreite;
    final hoehe = breite * aus.height / aus.width;
    bilder.drawStone(
      canvas,
      Rect.fromLTWH(
        feld.center.dx - breite / 2,
        feld.bottom - hoehe,
        breite,
        hoehe,
      ),
    );
  }

  /// Ein geschlossenes Tor: Gitterstäbe auf dunklem Grund. Es soll nach
  /// Absicht aussehen, nicht nach einem Stück Fels, das plötzlich da ist.
  void _drawGate(Canvas canvas, Rect rect) {
    canvas.drawRect(rect, _bodenDunkel);
    const staebe = 4;
    for (var i = 0; i < staebe; i++) {
      final x = rect.left + rect.width * (i + 0.5) / staebe;
      canvas.drawLine(Offset(x, rect.top), Offset(x, rect.bottom), _gitter);
    }
    final mitte = rect.top + rect.height / 2;
    canvas.drawLine(
      Offset(rect.left, mitte),
      Offset(rect.right, mitte),
      _gitter,
    );
  }

  // --- Figuren mit Bildern ---

  final Laufstaub _staub = Laufstaub();

  /// Der Held und alles Schwere — bei hundert Gegnern staubte sonst der
  /// ganze Raum.
  static bool _staubt(EntityView view) =>
      view.faction == Faction.held ||
      view.kind == EnemyKind.brocken ||
      view.kind == EnemyKind.endgegner;

  void _updateFiguren(double dt) {
    final lebend = <int>{};
    for (final view in sim.views) {
      lebend.add(view.id);
      _figuren
          .putIfAbsent(
            view.id,
            () => FigureState(
              view.position,
              figure: _figurFuer(view.kind),
              versatz: FigureState.versatzFuer(view.id),
            ),
          )
          .update(view, dt);
      if (_staubt(view)) {
        _staub.lauf(
          view.id,
          _fussVon(view.position, view.radius),
          groesse: view.faction == Faction.held ? 1 : 1.5,
        );
      }
    }
    _staub
      ..advance(dt)
      ..vergiss(lebend);
    _figuren.removeWhere((id, _) => !lebend.contains(id));
  }

  /// Das Bild zu einer Art — beim Wächter das des Wächters, der in
  /// dieser Grube wartet (ADR-0062).
  Figure _figurFuer(EnemyKind kind) {
    if (kind == EnemyKind.keiner) return GrubeFiguren.heldMit(sim.weapon);
    return kind == EnemyKind.endgegner
        ? GrubeFiguren.forBoss(sim.bossKind)
        : GrubeFiguren.forKind(kind);
  }

  /// Wo die Füsse stehen: an der Unterkante des Kreises, auf dem Schatten.
  static Offset _fussVon(Vec2 position, double radius) {
    return Offset(position.x, position.y + radius * 0.8);
  }

  void _drawFigures(Canvas canvas, GrubeBilder bilder) {
    final schatten = Paint()..color = Colors.black.withValues(alpha: 0.35);

    // Von oben nach unten zeichnen, damit vorn steht, wer weiter unten
    // steht — sonst läuft ein Ork über den Kopf des Helden.
    final views = sim.views
      ..sort((a, b) => a.position.y.compareTo(b.position.y));

    // Der Drache, der als Haustier mitgeht (23.12.2026): hinter dem
    // Helden, wenn er weiter oben steht, sonst davor.
    final drache = sim.pet;
    final heldY = sim.heroView.position.y;
    if (drache != null && drache.position.y <= heldY) {
      DracheBild.zeichne(canvas, drache, bilder, sim.elapsed);
    }

    for (final view in views) {
      final zustand = _figuren[view.id];
      if (zustand == null) continue;
      final figur = _figurFuer(view.kind);
      final fuss = _fussVon(view.position, view.radius);

      canvas.drawOval(
        Rect.fromCenter(
          center: fuss,
          // Der Ritter macht weite Schritte, darunter braucht es mehr.
          width: view.radius * (view.faction == Faction.held ? 2.6 : 1.8),
          height: view.radius * (view.faction == Faction.held ? 0.8 : 0.7),
        ),
        schatten,
      );

      final blitz = _flashes[view.id] ?? 0;
      final heilung = _heilBlitze[view.id] ?? 0;
      // Unsichtbar heisst im Bild: kaum noch da (ADR-0074).
      final unsichtbar = view.faction == Faction.held && sim.isVanished;
      bilder.draw(
        canvas,
        figure: figur,
        pose: zustand.pose,
        time: zustand.poseTime,
        foot: fuss,
        faceLeft: zustand.facesLeft,
        neigung: zustand.neigung,
        loop: !zustand.pose.playsOnce,
        flash: blitz > 0
            ? (blitz / Burst.flashTime) * 0.8
            : (heilung > 0 ? (heilung / _heilBlitzZeit) * 0.7 : 0),
        flashColor: blitz > 0 ? Colors.white : Palette.successOnDark,
        opacity: unsichtbar ? 0.3 : 1,
        waffe: view.faction == Faction.held
            ? bilder.waffe(sim.weapon.moveId)
            : null,
        waffenZug: sim.weapon.moveId,
      );

      if (view.faction == Faction.gegner && view.hpRatio < 1) {
        _drawHpBarAt(canvas, view, fuss.dy - figur.visibleHeight - 6);
      }
      if (view.faction == Faction.held && view.isAlive) {
        _drawHeroBar(canvas, view, fuss.dy - figur.visibleHeight - 10);
      }
    }
    if (drache != null && drache.position.y > heldY) {
      DracheBild.zeichne(canvas, drache, bilder, sim.elapsed);
    }
    _drawSpiegelbild(canvas, bilder);
  }

  /// Das Spiegelbild schlägt: Es dreht sich zum Ziel und holt aus.
  void _abbildSchlaegt(CompanionStruck schlag) {
    final zustand = _abbild;
    if (zustand == null || !(sim.companion?.mirror ?? false)) return;
    final richtung = schlag.at - schlag.from;
    if (!richtung.isZero) _abbildBlick = richtung.normalized;
    zustand.swing(Pose.attack);
  }

  /// Hält die Haltung des Spiegelbilds — angelegt, wenn es erscheint,
  /// verworfen, wenn es geht.
  void _updateAbbild(double dt) {
    final abbild = sim.companion;
    if (abbild == null || !abbild.mirror) {
      _abbild = null;
      return;
    }
    final held = sim.heroView;
    final zustand = _abbild ??= FigureState(
      abbild.position,
      figure: _figurFuer(held.kind),
    );
    zustand.update(
      EntityView(
        id: -1,
        faction: Faction.held,
        kind: held.kind,
        position: abbild.position,
        radius: held.radius,
        hpRatio: 1,
        facing: _abbildBlick,
        isAlive: true,
      ),
      dt,
    );
  }

  /// Das Spiegelbild (ADR-0074): der Held noch einmal, durchscheinend,
  /// dort, wo es gerufen wurde — mit eigener Haltung.
  void _drawSpiegelbild(Canvas canvas, GrubeBilder bilder) {
    final abbild = sim.companion;
    if (abbild == null || !abbild.mirror) return;
    final held = sim.heroView;
    final zustand = _abbild;
    if (zustand == null) return;
    final ausblenden = abbild.remaining < 0.1 ? abbild.remaining * 10 : 1.0;
    bilder.draw(
      canvas,
      figure: _figurFuer(held.kind),
      pose: zustand.pose,
      time: zustand.poseTime,
      foot: _fussVon(abbild.position, held.radius),
      faceLeft: zustand.facesLeft,
      loop: !zustand.pose.playsOnce,
      opacity: 0.45 * ausblenden,
      waffe: bilder.waffe(sim.weapon.moveId),
      waffenZug: sim.weapon.moveId,
    );
  }

  void _drawCorpses(Canvas canvas, GrubeBilder bilder) {
    for (final leiche in _leichen) {
      final figur = leiche.figure;
      final kippt = figur.has(Pose.death);
      bilder.draw(
        canvas,
        figure: figur,
        pose: kippt ? Pose.death : Pose.idle,
        time: leiche.age,
        foot: leiche.foot,
        faceLeft: leiche.facesLeft,
        loop: !kippt,
        opacity: leiche.opacity,
        // Wer keinen Sterbe-Streifen hat, schrumpft stattdessen weg.
        sizeFactor: kippt ? 1 : 1 - leiche.progress * 0.6,
      );
    }
  }

  void _drawHpBarAt(Canvas canvas, EntityView view, double oben) {
    final breite = view.radius * 2.2;
    final links = view.position.x - breite / 2;

    canvas.drawRect(
      Rect.fromLTWH(links, oben, breite, 3),
      Paint()..color = Palette.trackOnDark,
    );
    canvas.drawRect(
      Rect.fromLTWH(links, oben, breite * view.hpRatio, 3),
      Paint()..color = Palette.successOnDark,
    );
  }

  // --- Figuren als Würfel, solange keine Bilder da sind ---

  void _drawEntities(Canvas canvas) {
    final schatten = Paint()..color = Colors.black.withValues(alpha: 0.35);

    for (final view in sim.views) {
      final seite = view.radius * 2;
      final rect = Rect.fromCenter(
        center: Offset(view.position.x, view.position.y),
        width: seite,
        height: seite,
      );

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(view.position.x, view.position.y + view.radius * 0.8),
          width: seite * 0.9,
          height: seite * 0.35,
        ),
        schatten,
      );

      canvas.drawRect(rect, Paint()..color = _colorFor(view));

      // Ein Treffer blitzt weiss auf. Ohne das ist ein Schlag nur eine
      // Zahl, die irgendwo erscheint — man sieht nicht, wen es traf.
      final flash = _flashes[view.id];
      if (flash != null && flash > 0) {
        canvas.drawRect(
          rect,
          Paint()
            ..color = Colors.white.withValues(
              alpha: (flash / Burst.flashTime).clamp(0.0, 1.0) * 0.8,
            ),
        );
      }

      canvas.drawRect(
        rect,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      // Blickrichtung als heller Balken an der Kante.
      if (!view.facing.isZero) {
        final richtung = view.facing.normalized;
        canvas.drawCircle(
          Offset(
            view.position.x + richtung.x * view.radius * 0.6,
            view.position.y + richtung.y * view.radius * 0.6,
          ),
          3,
          Paint()..color = Colors.white.withValues(alpha: 0.75),
        );
      }

      if (view.faction == Faction.gegner && view.hpRatio < 1) {
        _drawHpBar(canvas, view);
      }
      if (view.faction == Faction.held && view.isAlive) {
        _drawHeroBar(canvas, view, view.position.y - view.radius - 12);
      }
    }
  }

  Color _colorFor(EntityView view) {
    return switch (view.kind) {
      EnemyKind.keiner => Palette.goldOnDark,
      EnemyKind.fussvolk => Palette.enemyOnDark,
      // Der Fernkämpfer hebt sich ab, weil er anders behandelt werden
      // muss: Auf ihn zuzulaufen ist die Entscheidung, die er erzwingt.
      EnemyKind.schuetze => Palette.accentOnDark,
      EnemyKind.endgegner => Palette.enemy,
      EnemyKind.flink => Palette.enemyOnDark,
      EnemyKind.brocken => Palette.enemy,
      EnemyKind.flatterer => Palette.enemyOnDark,
      EnemyKind.schleim => Palette.enemyOnDark,
      EnemyKind.schleimling => Palette.enemyOnDark,
      EnemyKind.grimlock => Palette.enemy,
      // Wer nicht selbst schlägt, hebt sich ab wie der Schütze.
      EnemyKind.kreischer => Palette.goldOnDark,
      EnemyKind.heiler => Palette.successOnDark,
      EnemyKind.strahler => Palette.accentOnDark,
    };
  }

  // --- Geschosse, Kugeln, Explosionen ---

  /// Was an einem Gegner hängt: blau verlangsamt, orange unter
  /// Dauerschaden.
  ///
  /// Ohne die Marke sähe man nicht, ob Frost und Gift noch wirken — und
  /// damit nicht, wann man sie erneuern muss.
  void _drawStatus(Canvas canvas) {
    for (final view in sim.views) {
      if (view.faction != Faction.gegner) continue;
      final mitte = Offset(view.position.x, view.position.y);
      if (view.isSlowed) {
        canvas.drawCircle(
          mitte,
          view.radius + 4,
          Paint()
            ..color = Palette.manaOnDark.withValues(alpha: 0.7)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
      if (view.isBurning) {
        canvas.drawCircle(
          Offset(mitte.dx, mitte.dy - view.radius - 6),
          3,
          Paint()..color = Palette.accentOnDark,
        );
      }
    }
  }

  /// Der Ring der Steinhaut, solange sie hält.
  ///
  /// Ohne ihn wüsste man nicht, ob die Fähigkeit noch wirkt — die
  /// Schadenszahlen werden nur kleiner, und das sieht niemand im Gewühl.
  /// Was der Wächter ankündigt: ein Ring oder eine Linie, rot, die sich
  /// füllt, bis es trifft.
  ///
  /// **Deutlich, nicht hübsch.** Die ganze Fairness der Angriffe hängt
  /// daran, dass man sie sieht — ein dezenter Ring im Gewühl wäre so gut
  /// wie keiner.
  /// Die liegenden Flächen: gefüllt in ihrer Farbe, mit Rand, und zum
  /// Ende hin blasser.
  ///
  /// **Was dem Helden schadet, trägt einen roten Rand** — die Pfütze des
  /// Sumpftrolls. Rot ist dem Wächter vorbehalten (`palette.dart`), und
  /// das hier ist seins. Gefüllt ist sie trotzdem giftgrün und dichter
  /// als eine eigene Fläche: Ganz in Rot sah sie aus wie eine
  /// Ankündigung, die nie einschlägt.
  void _drawZones(Canvas canvas) {
    for (final zone in sim.zones) {
      final farbe = tintColor(zone.tint);
      final rand = zone.hostile ? Palette.enemyOnDark : farbe;
      final dichte = zone.hostile ? 0.42 : 0.22;
      final mitte = Offset(zone.center.x, zone.center.y);
      final aus = zone.remaining.clamp(0.0, 1.0);
      // Die letzte halbe Sekunde blendet aus, sonst verschwindet sie
      // mitten im Laufen.
      final deckkraft = aus < 0.15 ? aus / 0.15 : 1.0;
      canvas.drawCircle(
        mitte,
        zone.radius,
        Paint()..color = farbe.withValues(alpha: dichte * deckkraft),
      );
      canvas.drawCircle(
        mitte,
        zone.radius,
        Paint()
          ..color = rand.withValues(alpha: 0.7 * deckkraft)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  /// Die Vorschau beim Halten — genau das, was beim Loslassen geschieht
  /// (`ActionWorld.aimPreview`).
  void _drawAim(Canvas canvas) {
    final id = _zielId;
    if (id == null) return;
    final vorschau = sim.aimPreview(id, _zielPunkt);
    if (vorschau == null) return;

    final farbe = tintColor(vorschau.tint);
    final flaeche = Paint()..color = farbe.withValues(alpha: 0.28);
    final kante = Paint()
      ..color = farbe.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    switch (vorschau) {
      case AimLine(:final from, :final to, :final width):
        canvas.drawLine(
          Offset(from.x, from.y),
          Offset(to.x, to.y),
          Paint()
            ..color = farbe.withValues(alpha: 0.35)
            ..strokeWidth = width + 8
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(Offset(to.x, to.y), width + 2, kante);
      case AimCone(
        :final origin,
        :final direction,
        :final range,
        :final halfAngle,
      ):
        final mitte = Offset(origin.x, origin.y);
        final winkel = math.atan2(direction.y, direction.x);
        final bogen = Rect.fromCircle(center: mitte, radius: range);
        canvas.drawArc(bogen, winkel - halfAngle, halfAngle * 2, true, flaeche);
        canvas.drawArc(bogen, winkel - halfAngle, halfAngle * 2, true, kante);
      case AimCircle(
        :final center,
        :final radius,
        :final castFrom,
        :final castRange,
      ):
        if (castRange > 0) {
          // Wie weit er abgesetzt werden darf — ein blasser Ring.
          canvas.drawCircle(
            Offset(castFrom.x, castFrom.y),
            castRange,
            Paint()
              ..color = farbe.withValues(alpha: 0.25)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5,
          );
        }
        final mitte = Offset(center.x, center.y);
        canvas.drawCircle(mitte, radius, flaeche);
        canvas.drawCircle(mitte, radius, kante);
    }
  }

  void _drawTelegraphs(Canvas canvas) {
    for (final zone in sim.telegraphs) {
      final mitte = Offset(zone.origin.x, zone.origin.y);
      final fuellung = Paint()
        ..color = Palette.enemy.withValues(alpha: 0.12 + 0.28 * zone.progress);
      final kante = Paint()
        ..color = Palette.enemyOnDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;

      if (zone.isRing) {
        canvas.drawCircle(mitte, zone.radius, fuellung);
        canvas.drawCircle(mitte, zone.radius, kante);
        // Der innere Kreis wächst bis zum Rand — dann trifft es.
        canvas.drawCircle(
          mitte,
          zone.radius * zone.progress,
          Paint()
            ..color = Palette.enemyOnDark.withValues(alpha: 0.5)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        continue;
      }

      final ende = Offset(
        zone.origin.x + zone.direction.x * zone.length,
        zone.origin.y + zone.direction.y * zone.length,
      );
      canvas.drawLine(
        mitte,
        ende,
        Paint()
          ..color = Palette.enemy.withValues(alpha: 0.15 + 0.3 * zone.progress)
          ..strokeWidth = zone.radius * 2
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        mitte,
        Offset.lerp(mitte, ende, zone.progress) ?? mitte,
        Paint()
          ..color = Palette.enemyOnDark.withValues(alpha: 0.6)
          ..strokeWidth = 3,
      );
    }
  }

  /// Ein Kreischpilz holt Luft: ein goldener Ring um ihn, der sich
  /// schliesst, und blass der Umkreis, den der Schrei wecken wird.
  ///
  /// **Gold, nicht rot.** Rot heisst „lauf hinaus“; hier hilft nur
  /// hinlaufen und zuschlagen, bevor der Ring zu ist.
  void _drawAlarms(Canvas canvas) {
    for (final alarm in sim.alarms) {
      final mitte = Offset(alarm.origin.x, alarm.origin.y);
      canvas.drawCircle(
        mitte,
        alarm.radius,
        Paint()
          ..color = Palette.goldOnDark.withValues(alpha: 0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      // Von weit aussen auf den Pilz zu — er „zieht Luft“.
      const aussen = 46.0;
      const innen = 14.0;
      canvas.drawCircle(
        mitte,
        aussen - (aussen - innen) * alarm.progress,
        Paint()
          ..color = Palette.goldOnDark.withValues(
            alpha: 0.45 + 0.5 * alarm.progress,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  /// Ein Strahl, der gerade gefeuert wurde: hell, dann schnell weg.
  void _drawBeams(Canvas canvas) {
    for (final strahl in _strahlen) {
      final von = Offset(strahl.from.x, strahl.from.y);
      final nach = Offset(strahl.to.x, strahl.to.y);
      canvas.drawLine(
        von,
        nach,
        Paint()
          ..color = Palette.enemyOnDark.withValues(alpha: 0.8 * strahl.opacity)
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        von,
        nach,
        Paint()
          ..color = Palette.textOnDark.withValues(alpha: strahl.opacity)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawWard(Canvas canvas, EntityView held) {
    if (!sim.isWarded) return;
    canvas.drawCircle(
      Offset(held.position.x, held.position.y),
      held.radius + 7,
      Paint()
        ..color = Palette.goldOnDark.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  /// Die Giftkugel des Sumpftrolls fliegt aus seiner Hand zur Pfütze
  /// (31.12.2026) — nur im Bild, im Bogen, in der letzten Spanne der
  /// Ankündigung. Die Welt lässt die Pfütze wie bisher am Ende entstehen.
  void _drawGiftFlug(Canvas canvas, GrubeBilder bilder) {
    final boss = sim.bossView;
    if (boss == null || sim.bossKind != BossKind.sumpftroll) return;
    final zustand = _figuren[boss.id];
    if (zustand == null) return;
    const abwurf = GrubeFiguren.sumpfGiftAbwurf;
    final figur = GrubeFiguren.sumpftroll;
    final fuss = _fussVon(boss.position, boss.radius);
    final hand = GrubeFiguren.sumpfGiftHand;
    final seite = zustand.facesLeft ? -1.0 : 1.0;
    final start = Offset(
      fuss.dx + seite * (hand.dx - figur.footX) * figur.scale,
      fuss.dy + (hand.dy - figur.footY) * figur.scale,
    );
    for (final zone in sim.telegraphs) {
      if (zone.move != BossMove.pfuetze || zone.progress < abwurf) continue;
      final t = ((zone.progress - abwurf) / (1 - abwurf)).clamp(0.0, 1.0);
      final ziel = Offset(zone.origin.x, zone.origin.y);
      Offset ort(double s) =>
          Offset.lerp(start, ziel, s)! - Offset(0, math.sin(math.pi * s) * 36);
      final hier = ort(t);
      final weiter = ort(math.min(1, t + 0.05));
      final richtung = t >= 1 ? ziel - start : weiter - hier;
      bilder.drawSumpfGift(canvas, hier, richtung);
    }
  }

  void _drawProjectiles(Canvas canvas, GrubeBilder? bilder) {
    for (final shot in sim.projectiles) {
      // Der Felswurf ist Frederiks Stein, und er rollt: Der Winkel folgt
      // dem Weg entlang der Flugrichtung, geteilt durch den Radius.
      if (shot.isBoulder && bilder != null) {
        final seite = shot.radius * 2.6;
        final weg =
            shot.position.x * shot.direction.x +
            shot.position.y * shot.direction.y;
        // Der Fels aus der Hand des Zyklopen (28.12.2026), sonst der Stein.
        if (bilder.drawFels(
          canvas,
          Rect.fromCenter(
            center: Offset(shot.position.x, shot.position.y),
            width: seite,
            height: seite,
          ),
          rotation: weg / shot.radius,
        )) {
          continue;
        }
        bilder.drawStone(
          canvas,
          Rect.fromCenter(
            center: Offset(shot.position.x, shot.position.y),
            width: seite,
            height: seite,
          ),
          rotation: weg / shot.radius,
        );
        continue;
      }
      // Der Blutball des Schlunds (30.12.2026), in Flugrichtung gedreht.
      if (shot.isSpit &&
          bilder != null &&
          bilder.drawSchlundBall(
            canvas,
            Offset(shot.position.x, shot.position.y),
            Offset(shot.direction.x, shot.direction.y),
          )) {
        continue;
      }
      // Der Bogen schiesst Pfeile, auf Höhe des Bogens (13.12.2026).
      if (shot.isWeaponShot &&
          shot.faction == Faction.held &&
          bilder != null &&
          GrubeFiguren.bogenZuege.contains(sim.weapon.moveId) &&
          bilder.drawArrow(
            canvas,
            Offset(shot.position.x, shot.position.y - GrubeFiguren.pfeilHoehe),
            Offset(shot.direction.x, shot.direction.y),
          )) {
        continue;
      }
      // Die eigenen Funken golden, die fremden Pfeile rot: Wer ausweichen
      // will, muss auf einen Blick sehen, was ihm gilt.
      // Ein Kettenblitz trägt die Farbe des Blitzes (ADR-0074).
      final farbe = shot.faction == Faction.held
          ? (shot.isChain ? Palette.tintBlitz : Palette.goldOnDark)
          : Palette.enemyOnDark;
      final mitte = Offset(shot.position.x, shot.position.y);
      final schweif = Offset(
        shot.position.x - shot.direction.x * 9,
        shot.position.y - shot.direction.y * 9,
      );

      canvas.drawLine(
        schweif,
        mitte,
        Paint()
          ..color = farbe.withValues(alpha: 0.5)
          ..strokeWidth = 3,
      );
      canvas.drawCircle(mitte, shot.radius, Paint()..color = farbe);
    }
  }

  void _drawOrbs(Canvas canvas) {
    for (final orb in sim.orbs) {
      // Eine blinkende Kugel ist gleich weg. Ohne die Vorwarnung liest
      // sich ihr Verschwinden als Fehler.
      final sichtbar = !orb.fading || (sim.elapsed * 6).floor().isEven;
      if (!sichtbar) continue;

      final mitte = Offset(orb.position.x, orb.position.y);
      final farbe = switch (orb.kind) {
        OrbKind.heilung => Palette.successOnDark,
        OrbKind.zeit => Palette.tintZeit,
      };
      canvas.drawCircle(
        mitte,
        orb.radius + 3,
        Paint()..color = farbe.withValues(alpha: 0.25),
      );
      switch (orb.kind) {
        case OrbKind.heilung:
          canvas.drawCircle(mitte, orb.radius, Paint()..color = farbe);
        case OrbKind.zeit:
          _drawHourglass(canvas, mitte, orb.radius, farbe);
      }
    }
  }

  /// Eine Sanduhr aus zwei Dreiecken — die Zeitkugel soll man nicht mit
  /// der Heilkugel verwechseln, auch nicht aus dem Augenwinkel.
  static void _drawHourglass(
    Canvas canvas,
    Offset mitte,
    double radius,
    Color farbe,
  ) {
    final r = radius * 1.1;
    final pfad = Path()
      ..moveTo(mitte.dx - r, mitte.dy - r)
      ..lineTo(mitte.dx + r, mitte.dy - r)
      ..lineTo(mitte.dx, mitte.dy)
      ..close()
      ..moveTo(mitte.dx - r, mitte.dy + r)
      ..lineTo(mitte.dx + r, mitte.dy + r)
      ..lineTo(mitte.dx, mitte.dy)
      ..close();
    canvas.drawPath(pfad, Paint()..color = farbe);
    canvas.drawPath(
      pfad,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  void _drawBursts(Canvas canvas) {
    for (final burst in _bursts) {
      canvas.drawCircle(
        Offset(burst.at.x, burst.at.y),
        burst.radius,
        Paint()
          ..color = burst.color.withValues(alpha: burst.opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = burst.strokeWidth,
      );
    }
  }

  /// Der Balken über dem Helden — **immer da**, auch bei vollem Leben.
  ///
  /// Breiter und dicker als der eines Gegners und dunkel umrandet, damit
  /// man ihn im Gedränge findet, ohne zur Kopfzeile zu schauen. Die Farbe
  /// kommt aus [heroBarColor].
  void _drawHeroBar(Canvas canvas, EntityView view, double oben) {
    const breite = 34.0;
    const hoehe = 5.0;
    final links = view.position.x - breite / 2;
    final rahmen = Rect.fromLTWH(links - 1, oben - 1, breite + 2, hoehe + 2);

    canvas.drawRect(rahmen, Paint()..color = Colors.black);
    canvas.drawRect(
      Rect.fromLTWH(links, oben, breite, hoehe),
      Paint()..color = Palette.trackOnDark,
    );
    canvas.drawRect(
      Rect.fromLTWH(links, oben, breite * view.hpRatio, hoehe),
      Paint()..color = heroBarColor(view.hpRatio),
    );
  }

  /// Rot wie in jedem Spiel — und heller, sobald es knapp wird, ab einem
  /// Drittel (ADR-0110).
  static Color heroBarColor(double anteil) =>
      anteil <= lowHpShare ? Palette.lebenKnapp : Palette.leben;

  /// Ab welchem Anteil der Balken des Helden warnt.
  static const double lowHpShare = 1 / 3;

  void _drawHpBar(Canvas canvas, EntityView view) {
    final breite = view.radius * 2.2;
    final links = view.position.x - breite / 2;
    final oben = view.position.y - view.radius - 8;

    canvas.drawRect(
      Rect.fromLTWH(links, oben, breite, 3),
      Paint()..color = Palette.trackOnDark,
    );
    canvas.drawRect(
      Rect.fromLTWH(links, oben, breite * view.hpRatio, 3),
      Paint()..color = Palette.successOnDark,
    );
  }

  // --- Schläge und Zahlen ---

  void _drawSwings(Canvas canvas) {
    for (final swing in _swings) {
      final anteil = 1 - swing.progress;
      final farbe = swing.isHero ? Palette.goldOnDark : Palette.enemyOnDark;
      final mitte = Offset(
        swing.origin.x + swing.direction.x * 18,
        swing.origin.y + swing.direction.y * 18,
      );

      canvas.drawCircle(
        mitte,
        6 + 10 * swing.progress,
        Paint()
          ..color = farbe.withValues(alpha: 0.6 * anteil)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  void _drawPopups(Canvas canvas) {
    for (final popup in _popups.live) {
      final painter = TextPainter(
        text: TextSpan(
          text: popup.text,
          style: TextStyle(
            fontFamily: Schrift.app,
            fontFeatures: Schrift.ziffern,
            fontSize: 13 * popup.size,
            fontWeight: FontWeight.bold,
            color: popup.color.withValues(alpha: popup.opacity),
            shadows: const <ui.Shadow>[
              ui.Shadow(color: Colors.black, blurRadius: 3),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final ort = popup.position;
      // Ein kritischer Treffer trägt den Stern, die Zahl liegt unten auf
      // seinem Rand. Er dreht sich nicht mit: Das Bild ist schon schräg.
      if (popup.isCrit) {
        _bilder?.drawCrit(
          canvas,
          Offset(ort.x, ort.y - painter.height * 0.6),
          breite: GrubeFiguren.critBreite * popup.size,
          deckkraft: popup.opacity,
        );
      }
      canvas
        ..save()
        ..translate(ort.x, ort.y)
        ..rotate(popup.tilt);
      painter.paint(canvas, Offset(-painter.width / 2, -painter.height));
      canvas.restore();
    }
  }
}
