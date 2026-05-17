import 'dart:math';
import 'dart:ui';
import '../config.dart';

class ScreenEffects {
  double shakeIntensity = 0;
  double shakeOffsetX = 0;
  double shakeOffsetY = 0;
  int flashAlpha = 0;

  void shake(double intensity) {
    shakeIntensity = intensity;
  }

  void flash({int duration = 4}) {
    flashAlpha = duration * 25;
  }

  void update(double dt) {
    if (shakeIntensity > 0) {
      shakeOffsetX = (-shakeIntensity + Random().nextDouble() * shakeIntensity * 2);
      shakeOffsetY = (-shakeIntensity + Random().nextDouble() * shakeIntensity * 2);
      shakeIntensity *= 0.9;
      if (shakeIntensity < 0.5) {
        shakeIntensity = 0;
        shakeOffsetX = 0;
        shakeOffsetY = 0;
      }
    }
    if (flashAlpha > 0) {
      flashAlpha = (flashAlpha - dt * 400).clamp(0, 255).toInt();
    }
  }

  Offset get offset => Offset(shakeOffsetX, shakeOffsetY);

  void drawFlash(Canvas canvas) {
    if (flashAlpha > 0) {
      final paint = Paint()
        ..color = white.withAlpha(flashAlpha)
        ..style = PaintingStyle.fill;
      canvas.drawRect(Rect.fromLTWH(0.0, 0.0, winWidth, winHeight), paint);
    }
  }

  void drawScanlines(Canvas canvas) {
    final paint = Paint()
      ..color = const Color(0x0F000000)
      ..style = PaintingStyle.fill;
    for (var y = 0; y < winHeight; y += 3) {
      paint.color = const Color(0x0F000000);
      canvas.drawRect(Rect.fromLTWH(0, y.toDouble(), winWidth, 1), paint);
    }
  }
}
