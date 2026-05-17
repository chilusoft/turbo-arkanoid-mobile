import 'dart:math';
import 'dart:ui';
import '../config.dart';

class Particle {
  double x, y;
  double vx, vy;
  Color color;
  double size;
  int age;
  int maxAge;
  bool glow;
  bool alive;

  Particle(this.x, this.y, this.vx, this.vy, this.color,
      {this.size = 4, int? lifetime, this.glow = true})
      : age = 0,
        maxAge = lifetime ?? particleMaxAge,
        alive = true;

  void update() {
    x += vx;
    y += vy;
    vy += 0.05;
    vx *= 0.98;
    vy *= 0.98;
    age++;
    if (age >= maxAge) alive = false;
  }

  void draw(Canvas canvas) {
    final ratio = 1 - (age / maxAge);
    final alpha = (255 * ratio).toInt();
    final sz = (size * ratio).toInt();
    if (sz < 1) return;
    if (glow) {
      final glowSize = sz * 3;
      for (var r = glowSize; r > 0; r--) {
        final a = (alpha * 0.3 * (1 - r / glowSize)).toInt().clamp(0, 255);
        final paint = Paint()
          ..color = color.withAlpha(a)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(x, y), r.toDouble(), paint);
      }
    }
    final paint = Paint()
      ..color = color.withAlpha(alpha)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(x, y), sz.toDouble(), paint);
  }
}

class ParticleSystem {
  final List<Particle> particles = [];

  void emit(double x, double y, {int count = 20, Color color = white, double speed = 5, double size = 4, int? lifetime, bool glow = true}) {
    for (var i = 0; i < count; i++) {
      final angle = Random().nextDouble() * pi * 2;
      final spd = 1 + Random().nextDouble() * (speed - 1);
      final vx = cos(angle) * spd;
      final vy = sin(angle) * spd;
      final sz = 1 + Random().nextDouble() * (size - 1);
      final lt = lifetime != null
          ? (lifetime - 20 + Random().nextInt(21))
          : particleMaxAge;
      particles.add(Particle(x, y, vx, vy, color, size: sz, lifetime: lt, glow: glow));
    }
  }

  void emitBurst(double x, double y, Color color) {
    emit(x, y, count: 40, color: color, speed: 8, size: 5, lifetime: 30, glow: true);
    emit(x, y, count: 20, color: white, speed: 4, size: 3, lifetime: 20, glow: false);
  }

  void emitTrail(double x, double y) {
    emit(x, y, count: 2, color: const Color(0xFF6464FF), speed: 1, size: 3, lifetime: 15, glow: false);
  }

  void update() {
    particles.removeWhere((p) => !p.alive);
    if (particles.length > maxParticles) {
      particles.removeRange(0, particles.length - maxParticles);
    }
    for (final p in particles) {
      p.update();
    }
  }

  void draw(Canvas canvas) {
    for (final p in particles) {
      p.draw(canvas);
    }
  }

  void clear() => particles.clear();
}
