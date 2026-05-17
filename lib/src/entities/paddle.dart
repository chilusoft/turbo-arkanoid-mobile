import 'dart:ui';
import '../config.dart';
import 'dart:math';

class Paddle {
  double w;
  final double h;
  double x;
  final double y;
  final double baseSpeed;
  double speed;
  Color color;
  Color glow;
  bool laserActive;
  int laserTimer;
  int shotCooldown;
  bool sticky;
  int widthTimer;

  Paddle()
      : w = paddleWidth,
        h = paddleHeight,
        x = winWidth / 2 - paddleWidth / 2,
        y = 560,
        baseSpeed = paddleSpeed,
        speed = paddleSpeed,
        color = paddleColor,
        glow = paddleGlow,
        laserActive = false,
        laserTimer = 0,
        shotCooldown = 0,
        sticky = false,
        widthTimer = 0;

  Rect get rect => Rect.fromLTWH(x, y, w, h);

  bool update(double dt, bool moveLeft, bool moveRight, bool firePressed) {
    shotCooldown = max(0, shotCooldown - 1);
    final dtSec = dt / 1000.0;
    if (moveLeft) x -= speed * dtSec;
    if (moveRight) x += speed * dtSec;
    if (firePressed && laserActive && shotCooldown == 0) {
      shotCooldown = 15;
      return true;
    }
    x = x.clamp(0, winWidth - w);
    return false;
  }

  void reset() {
    x = winWidth / 2 - w / 2;
    speed = baseSpeed;
    w = paddleWidth;
    widthTimer = 0;
    laserActive = false;
    laserTimer = 0;
  }

  void activateLaser(int duration) {
    laserActive = true;
    laserTimer = duration;
  }

  void activateExpand(int duration) {
    widthTimer = duration;
    w = min(200, paddleWidth * 1.5);
  }

  void activateShrink(int duration) {
    widthTimer = duration;
    w = max(60, paddleWidth / 1.5);
  }

  void updatePowerups(double dt) {
    if (laserActive) {
      laserTimer -= dt.toInt();
      if (laserTimer <= 0) laserActive = false;
    }
    if (widthTimer > 0) {
      widthTimer -= dt.toInt();
      if (widthTimer <= 0) w = paddleWidth;
    }
  }

  void draw(Canvas canvas) {
    for (var r = 10; r > 0; r--) {
      final a = (30 - r * 2).clamp(0, 255);
      final paint = Paint()
        ..color = glow.withAlpha(a)
        ..style = PaintingStyle.fill;
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x - r, y - r, w + r * 2, h + r * 2),
        const Radius.circular(8),
      );
      canvas.drawRRect(rrect, paint);
    }
    final bodyColor = sticky ? neonPurple : neonBlue;
    final paint = Paint()
      ..color = bodyColor
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), const Radius.circular(4)),
      paint,
    );
    final highlight = Paint()
      ..color = const Color(0x28FFFFFF)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(x + 4, y + 2, w - 8, h / 2), highlight);
  }
}
