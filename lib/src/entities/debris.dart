import 'dart:math';
import 'dart:ui';
import '../config.dart';

final List<Color> debrisColors = [
  neonBlue,
  neonPink,
  neonGreen,
  neonYellow,
  neonOrange,
];

class FloatingDebris {
  double size;
  double x, y;
  double speed;
  double amplitude;
  double frequency;
  double phase;
  Color color;
  double age;
  bool alive;
  int bounceDir;
  double bounceTimer;
  double upwardTimer;

  FloatingDebris()
      : size = 10,
        x = 10 + Random().nextDouble() * (winWidth - 20),
        y = -10,
        speed = 60 + Random().nextDouble() * 40,
        amplitude = 20 + Random().nextDouble() * 30,
        frequency = 1.5 + Random().nextDouble() * 1.5,
        phase = Random().nextDouble() * pi * 2,
        color = debrisColors[Random().nextInt(debrisColors.length)],
        age = 0,
        alive = true,
        bounceDir = 0,
        bounceTimer = 0,
        upwardTimer = 0;

  Rect get rect => Rect.fromLTWH(x - size, y - size, size * 2, size * 2);

  bool _checkCollision(List<Rect> brickRects, double nx, double ny) {
    final test = Rect.fromLTWH(nx - size, ny - size, size * 2, size * 2);
    for (final br in brickRects) {
      if (test.overlaps(br)) return true;
    }
    return false;
  }

  void update(double dt, List<Rect> brickRects) {
    final dtSec = dt / 1000.0;
    age += dtSec;
    if (bounceTimer > 0) bounceTimer -= dtSec;
    if (upwardTimer > 0) {
      upwardTimer -= dtSec;
      final ny = y - speed * dtSec * 0.5;
      final nx = x + bounceDir * amplitude * dtSec * 0.5;
      if (!_checkCollision(brickRects, nx, ny)) {
        x = nx.clamp(size, winWidth - size);
        y = ny;
      } else {
        y -= speed * dtSec * 0.3;
      }
    } else {
      final ny = y + speed * dtSec;
      final nx = x + sin(age * frequency + phase) * amplitude * dtSec;
      if (!_checkCollision(brickRects, nx, ny)) {
        x = nx.clamp(size, winWidth - size);
        y = ny;
      } else {
        final tryLeft = nx - 10;
        final tryRight = nx + 10;
        final leftOk = !_checkCollision(brickRects, tryLeft, y + speed * dtSec);
        final rightOk = !_checkCollision(brickRects, tryRight, y + speed * dtSec);
        if (leftOk || rightOk) {
          bounceDir = (leftOk && (!rightOk || Random().nextDouble() < 0.5)) ? -1 : 1;
          x += bounceDir * 15;
          y += speed * dtSec * 0.3;
          bounceTimer = 0.3;
          phase += pi;
        } else {
          upwardTimer = 0.5 + Random().nextDouble() * 1.0;
          bounceDir = Random().nextBool() ? -1 : 1;
          y -= speed * dtSec * 0.6;
          x += bounceDir * 10;
        }
      }
    }
    x = x.clamp(size, winWidth - size);
    if (y - size > winHeight) alive = false;
  }

  void draw(Canvas canvas) {
    final ix = x.toInt();
    final iy = y.toInt();
    final s = size.toInt();
    final points = [
      Offset(ix.toDouble(), (iy - s).toDouble()),
      Offset((ix + s).toDouble(), iy.toDouble()),
      Offset(ix.toDouble(), (iy + s).toDouble()),
      Offset((ix - s).toDouble(), iy.toDouble()),
    ];
    for (var r = s * 3; r > 0; r--) {
      final a = (30 - r * 2).clamp(0, 255);
      final paint = Paint()
        ..color = color.withAlpha(a)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(ix.toDouble(), iy.toDouble()), r.toDouble(), paint);
    }
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()..addPolygon(points, true);
    canvas.drawPath(path, paint);
    final inner = [
      Offset(ix.toDouble(), (iy - s ~/ 2).toDouble()),
      Offset((ix + s ~/ 2).toDouble(), iy.toDouble()),
      Offset(ix.toDouble(), (iy + s ~/ 2).toDouble()),
      Offset((ix - s ~/ 2).toDouble(), iy.toDouble()),
    ];
    final innerPaint = Paint()
      ..color = white
      ..style = PaintingStyle.fill;
    final innerPath = Path()..addPolygon(inner, true);
    canvas.drawPath(innerPath, innerPaint);
  }
}
