import 'dart:math';
import 'dart:ui';
import '../config.dart';
import 'paddle.dart';

class Ball {
  double x, y;
  final double radius;
  late double vx, vy;
  double speed;
  Color color;
  Color glow;
  bool stuck;
  final List<Offset> trail;
  bool fire;
  int fireTimer;
  int fastTimer;
  double savedSpeed;

  Ball({double? x, double? y})
      : x = x ?? winWidth / 2,
        y = y ?? winHeight / 2,
        radius = ballRadius,
        speed = ballSpeed,
        color = ballColor,
        glow = ballGlow,
        stuck = true,
        trail = [],
        fire = false,
        fireTimer = 0,
        fastTimer = 0,
        savedSpeed = ballSpeed {
    final angle = pi / 4;
    vx = ballSpeed * cos(angle);
    vy = -ballSpeed * sin(angle);
  }

  Rect get rect => Rect.fromLTWH(x - radius, y - radius, radius * 2, radius * 2);
  double get cx => x;
  double get cy => y;

  void launch() {
    stuck = false;
  }

  void followPaddle(Paddle paddle) {
    x = paddle.x + paddle.w / 2;
    y = paddle.y - radius;
  }

  void activateFire(int duration) {
    fire = true;
    fireTimer = duration;
  }

  void activateFast(int duration, [double speedMult = 1.5]) {
    savedSpeed = speed;
    fastTimer = duration;
    final spd = sqrt(vx * vx + vy * vy);
    if (spd == 0) return;
    final newSpeed = (speed * speedMult).clamp(2.0, 15.0);
    speed = newSpeed;
    final ratio = newSpeed / spd;
    vx *= ratio;
    vy *= ratio;
  }

  void update(double dt) {
    if (stuck) return;
    if (fire) {
      fireTimer -= dt.toInt();
      if (fireTimer <= 0) fire = false;
    }
    if (fastTimer > 0) {
      fastTimer -= dt.toInt();
      if (fastTimer <= 0) {
        final spd = sqrt(vx * vx + vy * vy);
        if (spd > 0) {
          final ratio = savedSpeed / spd;
          speed = savedSpeed;
          vx *= ratio;
          vy *= ratio;
        }
      }
    }
    trail.add(Offset(x, y));
    if (trail.length > 10) trail.removeAt(0);
    x += vx;
    y += vy;
    if (x - radius <= 0) {
      x = radius;
      vx = vx.abs();
    }
    if (x + radius >= winWidth) {
      x = winWidth - radius;
      vx = -vx.abs();
    }
    if (y - radius <= 0) {
      y = radius;
      vy = vy.abs();
    }
  }

  bool isOffScreen() => y - radius > winHeight;

  void draw(Canvas canvas) {
    final glowColor = fire ? neonFire : glow;
    final coreColor = fire ? neonFire : color;
    for (var i = 0; i < trail.length; i++) {
      final t = trail[i];
      final a = (100 * (i / trail.length)).toInt();
      final r = radius * (0.3 + 0.7 * (i / trail.length));
      final paint = Paint()
        ..color = glowColor.withAlpha(a)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(t.dx, t.dy), r, paint);
    }
    for (var r = (radius * 3).toInt(); r > 0; r--) {
      final a = (50 - r * 2).clamp(0, 255);
      final paint = Paint()
        ..color = glowColor.withAlpha(a)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, y), r.toDouble(), paint);
    }
    final paint = Paint()
      ..color = coreColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(x, y), radius, paint);
  }
}
