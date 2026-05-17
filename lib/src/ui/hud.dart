import 'dart:ui' show Canvas, Color, Offset, Paint, PaintingStyle, Rect, RRect, Radius;
import 'dart:math' show sin;
import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle, TextDirection;
import '../config.dart';

class HUD {
  int comboCount = 0;
  int comboTimer = 0;
  String comboText = '';

  void showCombo(int count) {
    comboCount = count;
    comboTimer = 60;
    if (count >= 3) comboText = '${count}x Combo!';
  }

  void update() {
    if (comboTimer > 0) comboTimer--;
  }

  void draw(Canvas canvas, int score, int lives, String levelName, double fps, {int? levelNum, int? totalLevels}) {
    _drawText(canvas, 'Score: $score', 15, 15, 24, white);
    _drawText(canvas, 'Lives: ${'♥' * lives}', 15, 40, 24, neonRed);
    if (levelNum != null && totalLevels != null) {
      final text = 'Lv $levelNum/$totalLevels $levelName';
      final tp = _measureText(text, 24);
      _drawText(canvas, text, winWidth - 15 - tp.width, 15, 24, neonBlue);
    } else {
      final text = 'Level: $levelName';
      final tp = _measureText(text, 24);
      _drawText(canvas, text, winWidth - 15 - tp.width, 15, 24, neonBlue);
    }
    if (comboTimer > 0) {
      _drawText(canvas, comboText, winWidth / 2 - 50, 120, 48, neonPink);
    }
  }

  void _drawText(Canvas canvas, String text, double x, double y, double size, Color color) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: size)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x, y));
  }

  TextPainter _measureText(String text, double size) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: white, fontSize: size)),
      textDirection: TextDirection.ltr,
    )..layout();
    return tp;
  }
}

class MenuUI {
  int selected = 0;
  final List<String> items = ['Start Game', 'CPU Play', 'Export Data', 'Import Data', 'Quit'];
  double titleGlow = 0;
  final List<Rect> itemRects = [];

  void update(double dt) {
    titleGlow += dt;
  }

  void navigate(bool up) {
    if (up) {
      selected = (selected - 1) % items.length;
    } else {
      selected = (selected + 1) % items.length;
    }
  }

  String? confirm() => items[selected];

  void draw(Canvas canvas) {
    final glow = titleGlow;
    final glowPhase = (sin(glow * 1.5) * 0.5 + 0.5);

    // Title glow layers
    for (var r = 25; r > 0; r -= 2) {
      final a = (30 - r * 1.2).clamp(0, 255).toInt();
      if (a <= 0) continue;
      final phase = (sin(glow * 0.7 + r * 0.15) * 0.5 + 0.5);
      final rCol = (180 + (75 * phase).toInt()).clamp(0, 255);
      final gCol = (100 + (100 * phase).toInt()).clamp(0, 255);
      final bCol = (20 + (60 * glowPhase).toInt()).clamp(0, 255);
      final paint = Paint()
        ..color = Color.fromARGB(a, rCol, gCol, bCol)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(winWidth / 2 - 220 - r, 115.0 - r, 440.0 + r * 2, 90.0 + r * 2),
          Radius.circular(20.0 + r / 2),
        ),
        paint,
      );
    }

    // Title
    final tR = (200 + (55 * glowPhase).toInt()).clamp(0, 255);
    final tG = (120 + (100 * glowPhase).toInt()).clamp(0, 255);
    final tB = (30 + (80 * (1 - glowPhase)).toInt()).clamp(0, 255);
    final titleColor = Color.fromARGB(255, tR, tG, tB);

    // Subtitle
    _drawText(canvas, 'A Modern Arkanoid Experience', winWidth / 2 - 120, 200, 18, const Color(0xFFC8B464));

    // Decorative line under title
    final linePaint = Paint()
      ..color = const Color(0xFFC8B464).withAlpha(60)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(winWidth / 2 - 180, 215), Offset(winWidth / 2 + 180, 215), linePaint);
    canvas.drawLine(Offset(winWidth / 2 - 180, 217), Offset(winWidth / 2 + 180, 217), linePaint);

    // Menu items
    itemRects.clear();
    for (var i = 0; i < items.length; i++) {
      final isSel = i == selected;
      final tp = TextPainter(
        text: TextSpan(
          text: items[i],
          style: TextStyle(
            color: isSel ? neonBlue : const Color(0xFFC8AA50),
            fontSize: 36,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final xx = winWidth / 2 - tp.width / 2;
      final yy = 240.0 + i * 55;
      final rect = Rect.fromLTWH(xx, yy, tp.width, tp.height);
      itemRects.add(rect);

      if (isSel) {
        // Background highlight bar
        final barPaint = Paint()
          ..color = const Color(0xFF002850).withAlpha(120)
          ..style = PaintingStyle.fill;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(xx - 25, yy - 4, tp.width + 50, tp.height + 8),
            const Radius.circular(6),
          ),
          barPaint,
        );
        // Selection glow
        final selAlpha = (20 + 15 * glowPhase).toInt().clamp(0, 255);
        final glowPaint = Paint()
          ..color = const Color(0xFF0096FF).withAlpha(selAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(xx - 25, yy - 4, tp.width + 50, tp.height + 8),
            const Radius.circular(6),
          ),
          glowPaint,
        );
      }
      tp.paint(canvas, Offset(xx, yy));
    }

    // Instructions
    _drawText(canvas,
      'Tap Left: Move Left  |  Tap Right: Move Right  |  Tap Center: Launch',
      winWidth / 2 - 175, winHeight - 50, 14, const Color(0xFFAA965A));

    // Draw title AFTER menu items so it overlays nicely
    final titlePaint = Paint();
    for (var s = 4; s > 0; s -= 1) {
      final sa = (80 - s * 20).clamp(0, 255);
      titlePaint.color = titleColor.withAlpha(sa);
      _drawTextWithPaint(canvas, 'TURBO-ARKANOID', winWidth / 2 - 160 - s, 145.0 + s, 64, titlePaint);
      _drawTextWithPaint(canvas, 'TURBO-ARKANOID', winWidth / 2 - 160 + s, 145.0 - s, 64, titlePaint);
    }
    _drawText(canvas, 'TURBO-ARKANOID', winWidth / 2 - 160, 145, 64, titleColor);

    // Version/subtitle
    _drawText(canvas,
      'v1.0',
      winWidth / 2 - 15, 198, 12, const Color(0xFF887050));
  }

  int? handleClick(Offset pos) {
    for (var i = 0; i < itemRects.length; i++) {
      if (itemRects[i].contains(pos)) {
        selected = i;
        return i;
      }
    }
    return null;
  }

  void _drawText(Canvas canvas, String text, double x, double y, double size, Color color) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: size)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x, y));
  }

  void _drawTextWithPaint(Canvas canvas, String text, double x, double y, double size, Paint paint) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: paint.color, fontSize: size)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x, y));
  }
}

class LevelSelectUI {
  static const int cols = 10;
  static const double cellW = 56;
  static const double cellH = 20;
  static const double gap = 4;
  static const int rowsPerPage = 5;
  static const int perPage = cols * rowsPerPage;

  final int totalLevels;
  int totalPages;
  int page = 0;
  int selected = 0;
  int unlocked = 1;

  LevelSelectUI(this.totalLevels) : totalPages = ((totalLevels + perPage - 1) / perPage).toInt();

  void setUnlocked(int count) { unlocked = count > 0 ? count : 1; }

  Offset gridStart() {
    final gw = cols * (cellW + gap) - gap;
    return Offset((winWidth - gw) / 2, 155);
  }

  Rect cellRect(int col, int row) {
    final sx = gridStart().dx;
    final sy = gridStart().dy;
    return Rect.fromLTWH(sx + col * (cellW + gap), sy + row * (cellH + gap), cellW, cellH);
  }

  void move(int dx, int dy) {
    var idx = selected + dx + dy * cols;
    if (idx < 0 || idx >= totalLevels) return;
    final newPage = idx ~/ perPage;
    if (newPage != page) page = newPage;
    selected = idx.clamp(0, totalLevels - 1);
  }

  void pageUp() {
    page = (page - 1).clamp(0, totalPages - 1);
    selected = selected.clamp(page * perPage, (page * perPage + perPage - 1).clamp(0, totalLevels - 1));
  }

  void pageDown() {
    page = (page + 1).clamp(0, totalPages - 1);
    selected = selected.clamp(page * perPage, totalLevels - 1);
  }

  int? confirm() => selected < unlocked ? selected : null;

  void draw(Canvas canvas) {
    final bgPaint = Paint()..color = const Color(0xD8000000);
    canvas.drawRect(Rect.fromLTWH(0.0, 0.0, winWidth, winHeight), bgPaint);

    // Top bar
    final barBg = Paint()..color = const Color(0xFF1A1508);
    canvas.drawRect(Rect.fromLTWH(0.0, 0.0, winWidth, 50), barBg);
    _drawText(canvas, 'SELECT LEVEL', winWidth / 2 - 80, 8, 30, const Color(0xFFFFC832));

    // Grid
    for (var r = 0; r < rowsPerPage; r++) {
      for (var c = 0; c < cols; c++) {
        final idx = page * perPage + r * cols + c;
        if (idx >= totalLevels) break;
        final cell = cellRect(c, r);
        final locked = idx >= unlocked;
        final sel = idx == selected;
        var bg = locked ? const Color(0xFF1A1510) : const Color(0xFF2A2218);
        if (sel) bg = locked ? const Color(0xFF4A3E28) : const Color(0xFF8C7A3C);
        if (!locked && !sel) bg = const Color(0xFF3A3020);
        final cellPaint = Paint()..color = bg;
        canvas.drawRRect(RRect.fromRectAndRadius(cell, const Radius.circular(3)), cellPaint);
        if (!locked && !sel) {
          final borderPaint = Paint()
            ..color = const Color(0xFF5A4E36).withAlpha(100)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1;
          canvas.drawRRect(RRect.fromRectAndRadius(cell, const Radius.circular(3)), borderPaint);
        }
        if (sel) {
          for (var br = 4; br > 0; br--) {
            final a = (25 - br * 5).clamp(0, 255);
            final selPaint = Paint()
              ..color = const Color(0xFFFFD060).withAlpha(a)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5;
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(cell.left - br * 2, cell.top - br * 2, cell.width + br * 4, cell.height + br * 4),
                Radius.circular(4.0 + br),
              ),
              selPaint,
            );
          }
        }
        if (locked) {
          _drawText(canvas, 'X', cell.center.dx - 5, cell.center.dy - 8, 18, const Color(0xFF3A2E20));
        } else {
          _drawText(canvas, '${idx + 1}', cell.center.dx - 9, cell.center.dy - 8, 18, const Color(0xFFDCC878));
          if (sel) _drawText(canvas, '${idx + 1}', cell.center.dx - 9, cell.center.dy - 8, 18, white);
        }
      }
    }

    // Bottom bar
    final barBg2 = Paint()..color = const Color(0xFF1A1508);
    canvas.drawRect(Rect.fromLTWH(0.0, 545, winWidth, 55), barBg2);
    final unlockedCount = unlocked > totalLevels ? totalLevels : unlocked;
    _drawText(canvas,
      'Page ${page + 1}/$totalPages',
      winWidth / 2 - 35, 550, 16, const Color(0xFF968250));
    _drawText(canvas,
      'Unlocked: $unlockedCount/$totalLevels',
      winWidth / 2 - 40, 572, 14, const Color(0xFF887050));
  }

  void _drawText(Canvas canvas, String text, double x, double y, double size, Color color) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: size)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x, y));
  }
}

class ConfirmQuitUI {
  int selected = 0;
  final List<String> options = ['Yes', 'No'];

  void navigate(bool left) {
    selected = left ? (selected - 1) % 2 : (selected + 1) % 2;
  }

  String confirm() => options[selected];

  void draw(Canvas canvas) {
    final bgPaint = Paint()..color = const Color(0xC4000000);
    canvas.drawRect(Rect.fromLTWH(0.0, 0.0, winWidth, winHeight), bgPaint);

    // Dialog box
    final dialogBg = Paint()..color = const Color(0xFF1A1508);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(winWidth / 2 - 140, 220, 280, 120),
        const Radius.circular(12),
      ),
      dialogBg,
    );
    final borderPaint = Paint()
      ..color = const Color(0xFFC8B464).withAlpha(80)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(winWidth / 2 - 140, 220, 280, 120),
        const Radius.circular(12),
      ),
      borderPaint,
    );

    _drawText(canvas, 'Quit to menu?', winWidth / 2 - 55, 240, 26, const Color(0xFFFFC832));

    const btnW = 80.0;
    const btnH = 36.0;
    for (var i = 0; i < options.length; i++) {
      final isSel = i == selected;
      final bx = winWidth / 2 - btnW - 10 + i * (btnW + 20);
      final by = 285.0;
      if (isSel) {
        final btnPaint = Paint()..color = const Color(0xFF003868);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(bx, by, btnW, btnH), const Radius.circular(6)),
          btnPaint,
        );
        final glowPaint = Paint()
          ..color = const Color(0xFF0096FF).withAlpha(100)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(bx, by, btnW, btnH), const Radius.circular(6)),
          glowPaint,
        );
      }
      _drawText(canvas, options[i], bx + btnW / 2 - (options[i].length * 4), by + 6, 20,
        isSel ? neonBlue : const Color(0xFFB49650));
    }
  }

  void _drawText(Canvas canvas, String text, double x, double y, double size, Color color) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: size)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x, y));
  }
}

class PauseUI {
  void draw(Canvas canvas) {
    final bgPaint = Paint()..color = const Color(0x88000000);
    canvas.drawRect(Rect.fromLTWH(0.0, 0.0, winWidth, winHeight), bgPaint);

    // Pause overlay
    final boxBg = Paint()..color = const Color(0xFF1A1508);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(winWidth / 2 - 100, winHeight / 2 - 55, 200, 110),
        const Radius.circular(12),
      ),
      boxBg,
    );
    final borderPaint = Paint()
      ..color = const Color(0xFFC8B464).withAlpha(60)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(winWidth / 2 - 100, winHeight / 2 - 55, 200, 110),
        const Radius.circular(12),
      ),
      borderPaint,
    );

    _drawText(canvas, 'PAUSED', winWidth / 2 - 40, winHeight / 2 - 30, 32, white);
    _drawText(canvas, 'Tap to resume', winWidth / 2 - 50, winHeight / 2 + 15, 20, const Color(0xFF969696));
  }

  void _drawText(Canvas canvas, String text, double x, double y, double size, Color color) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: size)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x, y));
  }
}

class GameOverUI {
  void draw(Canvas canvas, int score, int level, {bool won = false}) {
    final bgPaint = Paint()..color = const Color(0xC4000000);
    canvas.drawRect(Rect.fromLTWH(0.0, 0.0, winWidth, winHeight), bgPaint);

    final msg = won ? 'YOU WIN!' : 'GAME OVER';
    final color = won ? neonGreen : neonRed;

    // Glow behind text
    for (var r = 20; r > 0; r -= 2) {
      final a = (25 - r).clamp(0, 255);
      final glowPaint = Paint()
        ..color = color.withAlpha(a)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(winWidth / 2 - 160 - r, winHeight / 2 - 80 - r, 320.0 + r * 2, 70.0 + r * 2),
          Radius.circular(16.0 + r),
        ),
        glowPaint,
      );
    }

    _drawText(canvas, msg, winWidth / 2 - 120, winHeight / 2 - 65, 56, color);
    _drawText(canvas, 'Score: $score  |  Level: $level', winWidth / 2 - 130, winHeight / 2 + 10, 26, white);
    _drawText(canvas, 'Tap to continue', winWidth / 2 - 55, winHeight / 2 + 55, 18, const Color(0xFF969696));
  }

  void _drawText(Canvas canvas, String text, double x, double y, double size, Color color) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: size)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x, y));
  }
}
