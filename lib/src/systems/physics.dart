import 'dart:math';
import 'dart:ui' show Rect;
import '../entities/ball.dart';
import '../entities/paddle.dart';

class PhysicsSystem {
  bool bounceBallRect(Ball ball, Rect rect) {
    final cx = ball.cx;
    final cy = ball.cy;
    final nearestX = max(rect.left, min(cx, rect.right));
    final nearestY = max(rect.top, min(cy, rect.bottom));
    var dx = cx - nearestX;
    var dy = cy - nearestY;
    final inside = dx == 0 && dy == 0;
    double nx, ny;
    if (inside) {
      final toLeft = cx - rect.left;
      final toRight = rect.right - cx;
      final toTop = cy - rect.top;
      final toBottom = rect.bottom - cy;
      final minDist = min(toLeft, min(toRight, min(toTop, toBottom)));
      if (minDist == toLeft) {
        nx = -1; ny = 0;
        ball.x = rect.left - ball.radius;
      } else if (minDist == toRight) {
        nx = 1; ny = 0;
        ball.x = rect.right + ball.radius;
      } else if (minDist == toTop) {
        nx = 0; ny = -1;
        ball.y = rect.top - ball.radius;
      } else {
        nx = 0; ny = 1;
        ball.y = rect.bottom + ball.radius;
      }
    } else {
      final overlap = ball.radius - sqrt(dx * dx + dy * dy);
      if (overlap <= 0) return false;
      final dist = sqrt(dx * dx + dy * dy);
      nx = dx / dist;
      ny = dy / dist;
      ball.x += nx * overlap;
      ball.y += ny * overlap;
    }
    final dot = ball.vx * nx + ball.vy * ny;
    if (dot > 0) return true;
    ball.vx -= 2 * dot * nx;
    ball.vy -= 2 * dot * ny;
    return true;
  }

  bool paddleBounce(Ball ball, Paddle paddle) {
    if (!ball.rect.overlaps(paddle.rect)) return false;
    var relX = (ball.cx - paddle.x) / paddle.w;
    relX = relX.clamp(0.1, 0.9);
    final angle = (relX - 0.5) * pi * 0.7;
    final speed = sqrt(ball.vx * ball.vx + ball.vy * ball.vy);
    ball.vx = speed * sin(angle);
    ball.vy = -speed * cos(angle);
    ball.y = paddle.y - ball.radius;
    return true;
  }

  void updateBallSpeed(Ball ball, double multiplier) {
    final speed = sqrt(ball.vx * ball.vx + ball.vy * ball.vy);
    if (speed == 0) return;
    final newSpeed = (ball.speed * multiplier).clamp(2.0, 15.0);
    ball.speed = newSpeed;
    final ratio = newSpeed / speed;
    ball.vx *= ratio;
    ball.vy *= ratio;
  }
}
