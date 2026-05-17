import 'package:flutter/painting.dart';
import '../config.dart';

class PowerUp {
  double x, y;
  final double size;
  final String ptype;
  final PowerUpType info;
  Color color;
  final double speed;
  bool alive;
  double bobOffset;

  PowerUp(this.x, this.y, this.ptype)
      : size = powerupSize,
        info = powerupTypes[ptype]!,
        color = powerupTypes[ptype]!.color,
        speed = powerupSpeed,
        alive = true,
        bobOffset = 0;

  Rect get rect => Rect.fromLTWH(x, y, size, size);

  void update(double dt) {
    bobOffset += 0.05;
    y += speed;
  }

  bool isOffScreen() => y > winHeight;

  void draw(Canvas canvas) {
    for (var r = 6; r > 0; r--) {
      final a = (30 - r * 4).clamp(0, 255);
      final paint = Paint()
        ..color = color.withAlpha(a)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x + size / 2, y + size / 2), size / 2 + r, paint);
    }
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(x + size / 2, y + size / 2), size / 2, paint);
    final tp = TextPainter(
      text: TextSpan(
        text: info.icon,
        style: const TextStyle(color: black, fontSize: 22, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x + size / 2 - tp.width / 2, y + size / 2 - tp.height / 2));
  }
}
