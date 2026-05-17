import 'package:flutter/painting.dart';
import '../config.dart';

class Brick {
  final double x, y;
  final double w, h;
  final int type;
  final bool wall;
  late int hp;
  late int maxHp;
  late int score;
  late Color color;
  late Color glow;
  bool alive;
  int hitTimer;

  Brick(this.x, this.y, this.type)
      : w = brickWidth,
        h = brickHeight,
        wall = type == 6,
        alive = true,
        hitTimer = 0 {
    if (wall) {
      hp = 999;
      maxHp = 999;
      score = 0;
      color = const Color(0xFF50505F);
      glow = const Color(0xFF282837);
    } else {
      final info = brickTypes[type]!;
      hp = info.hp;
      maxHp = info.hp;
      score = info.score;
      color = info.color;
      glow = info.glow;
    }
  }

  Rect get rect => Rect.fromLTWH(x, y, w, h);

  bool hit() {
    if (wall) {
      hitTimer = 8;
      return false;
    }
    hp -= 1;
    hitTimer = 8;
    if (hp <= 0) {
      alive = false;
      return true;
    }
    final colors = {
      1: neonRed,
      2: neonOrange,
      3: neonYellow,
      4: neonGreen,
      5: neonPurple,
    };
    final c = colors[type] ?? neonRed;
    color = Color.fromARGB(
      255,
      (c.r * 255 + 60).clamp(0, 255).toInt(),
      (c.g * 255 + 60).clamp(0, 255).toInt(),
      (c.b * 255 + 60).clamp(0, 255).toInt(),
    );
    return false;
  }

  void update() {
    if (hitTimer > 0) hitTimer--;
  }

  void draw(Canvas canvas) {
    if (!alive) return;
    final flash = hitTimer > 0 && hitTimer % 4 < 2;
    for (var r = 6; r > 0; r--) {
      final a = (25 - r * 3).clamp(0, 255);
      final paint = Paint()
        ..color = glow.withAlpha(a)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - r, y - r, w + r * 2, h + r * 2),
          const Radius.circular(3),
        ),
        paint,
      );
    }
    if (wall) {
      final bodyColor = flash ? const Color(0xFFB4B4C8) : color;
      final paint = Paint()
        ..color = bodyColor
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        paint,
      );
      final borderPaint = Paint()
        ..color = const Color(0xFF3C3C4B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        borderPaint,
      );
      final tp = TextPainter(
        text: TextSpan(text: 'W', style: TextStyle(color: const Color(0xFF8C8CA0), fontSize: 18)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(rect.center.dx - tp.width / 2, rect.center.dy - tp.height / 2));
    } else {
      final bodyPaint = Paint()
        ..color = flash ? white : color
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        bodyPaint,
      );
      if (maxHp > 1) {
        final tp = TextPainter(
          text: TextSpan(text: '$hp', style: const TextStyle(color: white, fontSize: 16)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(rect.center.dx - tp.width / 2, rect.center.dy - tp.height / 2));
      }
    }
  }
}
