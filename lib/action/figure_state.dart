import 'dart:math' as math;
import 'dart:ui';

import 'package:action_combat/action_combat.dart';

import 'action_sprites.dart';

/// Was eine Figur gerade tut — abgeleitet aus Bewegung und Ereignissen.
///
/// **Anzeige, nicht Simulation.** Die Welt kennt weder Posen noch
/// Blickrichtung im Sinne eines Bildes; beides entsteht hier aus dem, was
/// sie ohnehin ausgibt. Deshalb liegt es in `lib/` und nicht in
/// `package:action_combat`.
class FigureState {
  FigureState(this._lastPosition, {required this.figure, this._versatz = 0});

  /// Wo im Streifen Stehen und Laufen beginnen, 0 bis 1 — sonst marschiert
  /// ein Trupp, der zusammen loszieht, im Gleichschritt.
  final double _versatz;

  /// Ein Versatz je Figur, über den goldenen Schnitt verteilt.
  static double versatzFuer(int id) => (id * 0.6180339887) % 1.0;

  /// Wie viel langsamer und schneller als gezeichnet die Beine laufen
  /// dürfen. Darüber strampelt eine Figur, statt zu laufen.
  static const double langsamster = 0.5;
  static const double schnellster = 1.8;

  /// Über wie viele Sekunden das Tempo geglättet wird.
  static const double _glaettung = 0.06;

  /// Über wie viele Sekunden der Körper den Beinen nachkommt.
  static const double _traegheit = 0.16;

  /// Ab diesem Tempounterschied neigt er sich ganz.
  static const double _volleNeigung = 120;
  static const double groessteNeigung = 0.13;

  /// So lange muss jemand zur anderen Seite sehen, bis er sich umdreht.
  /// Der Held sieht beim Schlag einen Schritt lang zum Ziel; im Laufen
  /// zuckte er sonst herum.
  static const double _wendeZeit = 0.04;

  /// Ab dieser Geschwindigkeit läuft jemand, darunter steht er.
  static const double walkThreshold = 12;

  /// Wie lange ein Treffer die Figur zucken lässt.
  static const double hurtTime = 0.22;

  final Figure figure;

  Vec2 _lastPosition;
  double _speed = 0;
  double _vx = 0;
  double _vxTraege = 0;
  double _andereSeite = 0;
  bool _hatGeblickt = false;

  /// Wie schräg die Figur steht: nach vorn beim Anlaufen, zurück beim
  /// Anhalten. Positiv heisst der Kopf nach rechts.
  double get neigung =>
      ((_vx - _vxTraege) / _volleNeigung).clamp(-1.0, 1.0) * groessteNeigung;

  bool facesLeft = false;
  Pose pose = Pose.idle;
  double poseTime = 0;

  double _attackLeft = 0;
  Pose _attackPose = Pose.attack;
  double _hurtLeft = 0;

  /// Ein Schlag beginnt — auch mitten in einem laufenden, dann von vorn.
  void swing(Pose which) {
    _attackPose = which;
    _attackLeft = figure.stripFor(which).duration;
    pose = which;
    poseTime = 0;
  }

  void hit() => _hurtLeft = hurtTime;

  void update(EntityView view, double dt) {
    if (dt > 0) {
      final schritt = view.position - _lastPosition;
      // Geglättet, sonst flackert die Figur zwischen Laufen und Stehen,
      // wenn die Wegfindung einen Schritt lang zögert. Nach Zeit, nicht
      // nach Bildern — sonst liefe sie auf 120 Hz anders.
      final t = 1 - math.exp(-dt / _glaettung);
      _speed += (schritt.length / dt - _speed) * t;
      _vx += (schritt.x / dt - _vx) * t;
      _vxTraege += (_vx - _vxTraege) * (1 - math.exp(-dt / _traegheit));
    }
    _lastPosition = view.position;
    _blicke(view.facing.x, dt);

    _attackLeft -= dt;
    _hurtLeft -= dt;

    final next = poseFor(
      attackLeft: _attackLeft,
      attackPose: _attackPose,
      // Ohne eigenes Bild fürs Zucken liefe sonst bei jedem Treffer kurz
      // das Stehen, mitten im Laufen. Dass es traf, zeigt das Aufblitzen.
      hurtLeft: figure.has(Pose.hurt) ? _hurtLeft : 0,
      isMoving: _speed > walkThreshold,
    );
    if (next != pose) {
      pose = next;
      poseTime = next.playsOnce ? 0 : figure.stripFor(next).duration * _versatz;
    } else {
      poseTime += dt * _takt;
    }
  }

  /// Wie schnell der Streifen läuft: beim Laufen so, dass die Füsse nicht
  /// rutschen.
  double get _takt {
    if (pose != Pose.walk) return 1;
    final streifen = figure.stripFor(pose);
    final weg = streifen.weg;
    if (weg == null) return 1;
    final gezeichnet = weg * figure.scale / streifen.duration;
    return (_speed / gezeichnet).clamp(langsamster, schnellster);
  }

  void _blicke(double x, double dt) {
    if (x.abs() <= 0.15) return;
    final links = x < 0;
    if (links == facesLeft) {
      _andereSeite = 0;
    } else {
      _andereSeite += dt;
      if (_hatGeblickt && _andereSeite < _wendeZeit) return;
      facesLeft = links;
      _andereSeite = 0;
    }
    _hatGeblickt = true;
  }
}

/// Ein Gefallener, der umkippt, kurz liegt und verblasst.
class FallenFigure {
  FallenFigure({
    required this.figure,
    required this.at,
    required this.facesLeft,
  });

  /// Wie lange er nach dem Umkippen noch liegt.
  static const double lieTime = 0.9;

  /// Wer keinen Sterbe-Streifen hat, schrumpft so lange weg.
  static const double shrinkTime = 0.35;

  final Figure figure;
  final Vec2 at;
  final bool facesLeft;
  double age = 0;

  double get duration =>
      (figure.has(Pose.death)
          ? figure.stripFor(Pose.death).duration
          : shrinkTime) +
      lieTime;

  double get progress => (age / duration).clamp(0.0, 1.0);

  /// Erst voll da, im letzten Drittel verblassen.
  double get opacity => progress < 0.66 ? 1 : (1 - progress) / 0.34;

  bool get isAlive => age < duration;

  /// Die Welt meldet den Mittelpunkt; gezeichnet wird auf den Füssen.
  Offset get foot => Offset(at.x, at.y + 8);
}
