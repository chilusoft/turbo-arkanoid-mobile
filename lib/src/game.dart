import 'dart:math';
import 'package:flutter/painting.dart';
import 'package:flame/game.dart';
import 'package:flame/events.dart' show MultiTouchTapDetector, MultiTouchDragDetector, TapDownInfo, TapUpInfo, DragUpdateInfo;
import 'package:wakelock_plus/wakelock_plus.dart';
import 'config.dart';
import 'entities/ball.dart';
import 'entities/paddle.dart';
import 'entities/powerup.dart';
import 'entities/debris.dart';
import 'levels/manager.dart';
import 'systems/physics.dart';
import 'systems/particles.dart';
import 'systems/effects.dart';
import 'systems/sound.dart';
import 'ui/hud.dart';
import 'database.dart';

class _Star {
  final double x, y, size, brightness;
  _Star(this.x, this.y, this.size, this.brightness);
}

class TurboArkanoidGame extends FlameGame with MultiTouchTapDetector, MultiTouchDragDetector {
  late Paddle paddle;
  late List<Ball> balls;
  final List<PowerUp> powerups = [];
  final List<Map<String, double>> bullets = [];
  final List<FloatingDebris> debris = [];
  double _debrisTimer = 0;

  late LevelManager levelMgr;
  final physics = PhysicsSystem();
  final particles = ParticleSystem();
  final effects = ScreenEffects();
  final sound = SoundManager();
  final hud = HUD();
  final menu = MenuUI();
  late LevelSelectUI levelSelect;
  final confirmQuit = ConfirmQuitUI();
  final pause = PauseUI();
  final gameOver = GameOverUI();
  final db = GameDatabase();

  int score = 0;
  int lives = initialLives;
  int combo = 0;
  int comboTimer = 0;
  String levelName = '';
  String state = 'menu';
  String? prevState;
  int stuckTimer = 0;
  bool cpuMode = false;
  double cpuOffset = 0;
  Ball? cpuTargetBall;
  int cpuFireTimer = 0;

  bool topBricksHit = false;
  double topBrickY = 0;
  int playerNameId = 0;
  int unlocked = 1;

  Map<String, dynamic>? portal;
  double scale = 1.0;
  double offsetX = 0;
  double offsetY = 0;
  final List<_Star> _stars = [];

  Offset touchStart = Offset.zero;
  bool lastTouchLeft = false;
  bool lastTouchRight = false;
  bool touchActive = false;
  double _longPressTimer = 0;
  bool _cpuToggled = false;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    await WakelockPlus.enable();
    final rng = Random(42);
    for (var i = 0; i < 60; i++) {
      _stars.add(_Star(
        rng.nextDouble() * winWidth,
        rng.nextDouble() * winHeight,
        0.5 + rng.nextDouble() * 1.5,
        0.2 + rng.nextDouble() * 0.8,
      ));
    }
    levelMgr = LevelManager();
    levelSelect = LevelSelectUI(levelMgr.totalLevels);
    final progress = await db.getProgress();
    unlocked = progress;
    levelSelect.setUnlocked(progress);
    paddle = Paddle();
    balls = [Ball()];
    balls[0].followPaddle(paddle);
  }

  @override
  void onRemove() {
    WakelockPlus.disable();
    super.onRemove();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    scale = min(size.x / winWidth, size.y / winHeight);
    offsetX = (size.x - winWidth * scale) / 2;
    offsetY = (size.y - winHeight * scale) / 2;
  }

  Offset screenToGame(Vector2 pos) => Offset(
    (pos.x - offsetX) / scale,
    (pos.y - offsetY) / scale,
  );

  void startGame([int levelIdx = 0]) {
    score = 0;
    lives = initialLives;
    combo = 0;
    comboTimer = 0;
    stuckTimer = 0;
    cpuMode = false;
    cpuOffset = 0;
    cpuTargetBall = null;
    cpuFireTimer = 0;
    powerups.clear();
    bullets.clear();
    debris.clear();
    _debrisTimer = 0;
    portal = null;
    topBricksHit = false;
    topBrickY = 0;
    particles.clear();
    state = 'playing';
    levelName = levelMgr.loadLevel(levelIdx);
    if (levelMgr.bricks.isNotEmpty) {
      topBrickY = levelMgr.bricks.map((b) => b.y).reduce(min);
    }
    paddle.reset();
    balls = [Ball()];
    balls[0].followPaddle(paddle);
  }

  void resetBall() {
    lives--;
    if (lives <= 0) {
      db.addHighScore('Player', score, levelMgr.currentLevel + 1);
      state = 'game_over';
      sound.play('game_over');
      return;
    }
    balls = [Ball()];
    balls[0].followPaddle(paddle);
    stuckTimer = 0;
    cpuMode = false;
    effects.flash();
  }

  void handleTapDownLocal(Vector2 pos) {
    final op = screenToGame(pos);
    if (state == 'menu') {
      final idx = menu.handleClick(op);
      if (idx != null) {
        final choice = menu.items[idx];
        if (choice == 'Start Game') {
          state = 'level_select';
          levelSelect.setUnlocked(unlocked);
          levelSelect.selected = (unlocked - 1).clamp(0, levelMgr.totalLevels - 1);
        } else if (choice == 'CPU Play') {
          startGame();
          stuckTimer = 30001;
          cpuMode = true;
        } else if (choice == 'Quit') {
          // Exit handled by app
        }
      }
    } else if (state == 'level_select') {
      final ls = levelSelect;
      for (var r = 0; r < LevelSelectUI.rowsPerPage; r++) {
        for (var c = 0; c < LevelSelectUI.cols; c++) {
          final idx = ls.page * LevelSelectUI.perPage + r * LevelSelectUI.cols + c;
          if (idx >= ls.totalLevels) break;
          final cell = ls.cellRect(c, r);
          if (cell.contains(op)) {
            ls.selected = idx;
            final chosen = ls.confirm();
            if (chosen != null) startGame(chosen);
            return;
          }
        }
      }
      if (pos.x < winWidth / 2 && pos.y > winHeight - 40) {
        ls.pageUp();
      } else if (pos.x > winWidth / 2 && pos.y > winHeight - 40) {
        ls.pageDown();
      }
    } else if (state == 'playing') {
      paddle.x = (op.dx - paddle.w / 2).clamp(0, winWidth - paddle.w);
      touchActive = true;
      _longPressTimer = 0;
      _cpuToggled = false;
      if (op.dx > winWidth * 0.3 && op.dx < winWidth * 0.7) {
        if (!cpuMode) {
          for (final ball in balls) {
            if (ball.stuck) {
              ball.launch();
              sound.play('paddle_hit');
            }
          }
        }
        if (paddle.laserActive && paddle.shotCooldown == 0) {
          paddle.shotCooldown = 15;
          sound.play('laser');
          bullets.add({'x': paddle.x + paddle.w / 2 - 2, 'y': paddle.y, 'w': 4, 'h': 12});
        }
      }
    } else if (state == 'paused') {
      if (pos.x > winWidth / 4 && pos.x < winWidth * 3 / 4 && pos.y > winHeight / 2 - 30 && pos.y < winHeight / 2 + 30) {
        state = 'playing';
      }
    } else if (state == 'quit_confirm') {
      if (pos.x > winWidth / 2) {
        confirmQuit.selected = 1;
      } else {
        confirmQuit.selected = 0;
      }
      if (confirmQuit.confirm() == 'Yes') {
        state = 'menu';
        menu.selected = 0;
      } else {
        state = prevState ?? 'menu';
      }
    } else if (state == 'game_over') {
      startGame();
    }
  }

  void handleTapUpLocal(Vector2 pos) {
    if (state == 'playing') {
      touchActive = false;
      _longPressTimer = 0;
      _cpuToggled = false;
    }
  }

  void handleDragUpdateLocal(Vector2 pos) {
    if (state == 'playing') {
      final gamePos = screenToGame(pos);
      paddle.x = (gamePos.dx - paddle.w / 2).clamp(0, winWidth - paddle.w);
    }
  }

  @override
  void onTapDown(int pointerId, TapDownInfo info) {
    handleTapDownLocal(info.eventPosition.widget);
  }

  @override
  void onTapUp(int pointerId, TapUpInfo info) {
    handleTapUpLocal(info.eventPosition.widget);
  }

  @override
  void onDragUpdate(int pointerId, DragUpdateInfo info) {
    handleDragUpdateLocal(info.eventPosition.widget);
  }

  void updateStatePlay(double dt) {
    final dtMs = dt * 1000;

    if (touchActive && !_cpuToggled) {
      _longPressTimer += dt;
      if (_longPressTimer > 0.8) {
        cpuMode = !cpuMode;
        _cpuToggled = true;
        _longPressTimer = 0;
        effects.flash(duration: 3);
        sound.play('powerup');
      }
    }

    final anyStuck = balls.any((b) => b.stuck);
    if (anyStuck) {
      stuckTimer += dtMs.toInt();
      if (stuckTimer >= 30000 && !cpuMode) cpuMode = true;
    }

    if (cpuMode) {
      final launchedBalls = balls.where((b) => !b.stuck).toList();
      double targetX;
      if (launchedBalls.isNotEmpty) {
        final targetBall = launchedBalls.reduce((a, b) => a.y > b.y ? a : b);
        final nearPaddle = targetBall.y > winHeight - 250;
        if (nearPaddle && cpuTargetBall != targetBall) {
          final direction = targetBall.vx < 0 ? 1 : -1;
          final error = (Random().nextDouble() - 0.5) * 30;
          cpuOffset = direction * 25 + error;
          cpuTargetBall = targetBall;
        }
        if (nearPaddle) {
          targetX = targetBall.cx - paddle.w / 2 + cpuOffset;
        } else {
          targetX = targetBall.cx - paddle.w / 2;
          cpuTargetBall = null;
        }
      } else {
        targetX = balls[0].cx - paddle.w / 2;
        if (stuckTimer >= 30500) {
          for (final ball in balls) {
            if (ball.stuck) {
              ball.launch();
              sound.play('paddle_hit');
            }
          }
        }
      }
      final diff = targetX - paddle.x;
      final dtSec = dt;
      final cpuSpeed = paddle.speed * 1.5 * dtSec;
      if (diff.abs() > 2) {
        paddle.x += diff.sign * min(diff.abs(), cpuSpeed);
      }
      paddle.x = paddle.x.clamp(0, winWidth - paddle.w);

      if (cpuMode && paddle.laserActive) {
        cpuFireTimer -= dtMs.toInt();
        if (cpuFireTimer <= 0) {
          cpuFireTimer = 300 + Random().nextInt(501);
          if (paddle.shotCooldown == 0) {
            paddle.shotCooldown = 15;
            sound.play('laser');
            bullets.add({'x': paddle.x + paddle.w / 2 - 2, 'y': paddle.y, 'w': 4, 'h': 12});
          }
        }
      }
    }

    paddle.update(dtMs, false, false, false);

    for (final ball in balls.toList()) {
      if (ball.stuck) {
        ball.followPaddle(paddle);
      } else {
        ball.update(dtMs);
        particles.emitTrail(ball.x, ball.y);
      }
      if (ball.isOffScreen()) {
        sound.play('ball_lost');
        balls.remove(ball);
      }
    }
    if (balls.isEmpty) {
      resetBall();
      return;
    }

    for (final pw in powerups.toList()) {
      pw.update(dtMs);
      if (pw.isOffScreen()) powerups.remove(pw);
    }

    if (topBricksHit) {
      _debrisTimer -= dtMs;
      if (_debrisTimer <= 0) {
        _debrisTimer = debrisSpawnMin + Random().nextDouble() * (debrisSpawnMax - debrisSpawnMin);
        debris.add(FloatingDebris());
      }
    }
    for (final d in debris.toList()) {
      final brickRects = levelMgr.bricks.where((b) => b.alive).map((b) => b.rect).toList();
      d.update(dtMs, brickRects);
      if (!d.alive) {
        debris.remove(d);
        continue;
      }
      if (d.rect.overlaps(paddle.rect)) {
        score += debrisScore;
        particles.emitBurst(d.x, d.y, d.color);
        sound.play('powerup');
        if (Random().nextDouble() < debrisPowerupChance) {
          final types = powerupTypes.keys.where((t) => t != 'portal').toList();
          final debrisPtype = types[Random().nextInt(types.length)];
          collectPowerup(PowerUp(d.x, d.y, debrisPtype));
        }
        debris.remove(d);
      }
    }

    if (portal != null) {
      portal!['timer'] = (portal!['timer'] as int) - dtMs.toInt();
      portal!['angle'] = (portal!['angle'] as double) + 0.03;
      portal!['y'] = paddle.y;
      if ((portal!['timer'] as int) <= 0) portal = null;
    }

    for (final b in bullets.toList()) {
      b['y'] = b['y']! - 500 * dt;
      if (b['y']! < -20) bullets.remove(b);
    }

    handleCollisions();
    levelMgr.bricks.removeWhere((b) => !b.alive);
    for (final brick in levelMgr.bricks) {
      brick.update();
    }

    if (levelMgr.cleared) advanceLevel();

    paddle.updatePowerups(dtMs);
    particles.update();
    effects.update(dt);
    hud.update();

    if (comboTimer > 0) {
      comboTimer--;
      if (comboTimer == 0) combo = 0;
    }
  }

  void handleCollisions() {
    for (final ball in balls) {
      if (ball.stuck) continue;
      if (physics.paddleBounce(ball, paddle)) {
        sound.play('paddle_hit');
      }
    }

    for (final brick in levelMgr.activeBricks) {
      for (final ball in balls) {
        if (ball.stuck) continue;
        if (ball.rect.overlaps(brick.rect)) {
          physics.bounceBallRect(ball, brick.rect);
          if (brick.wall) {
            particles.emit(brick.rect.center.dx, brick.rect.center.dy, count: 5, color: const Color(0xFF8C8CA0), speed: 3, size: 3, lifetime: 15, glow: true);
            sound.play('brick_hit');
            brick.hit();
            continue;
          }
          if (ball.fire) {
            brick.hp = 1;
            effects.shake(3);
          }
          final destroyed = brick.hit();
          final cx = brick.rect.center.dx;
          final cy = brick.rect.center.dy;
          var pts = brick.score;
          if (destroyed) {
            if (brick.y == topBrickY) topBricksHit = true;
            particles.emitBurst(cx, cy, brick.color);
            sound.play('brick_break');
            combo++;
            comboTimer = 120;
            if (combo >= 3) {
              pts = (pts * (1 + combo * 0.1)).toInt();
              hud.showCombo(combo);
              sound.play('combo');
            }
            score += pts;
            effects.shake(4);
            if (brick.type >= 3 && brick.type <= 5 && lives < maxLives) {
              lives++;
            }
            if (DateTime.now().millisecondsSinceEpoch % 100 < powerupChance * 100) {
              spawnPowerup(cx, cy);
              sound.play('powerup_spawn');
            }
          } else {
            particles.emit(cx, cy, count: 10, color: brick.color, speed: 3, size: 3, lifetime: 20, glow: true);
            sound.play('brick_hit');
          }
        }
      }
    }

    for (final pw in powerups.toList()) {
      if (pw.rect.overlaps(paddle.rect)) {
        collectPowerup(pw);
        sound.play('powerup');
        powerups.remove(pw);
      }
    }

    if (portal != null) {
      final pr = Rect.fromLTWH(
        portal!['x'] - portal!['radius'],
        portal!['y'] - portal!['radius'],
        portal!['radius'] * 2,
        portal!['radius'] * 2,
      );
      for (final ball in balls) {
        if (ball.stuck) continue;
        if (ball.rect.overlaps(pr)) {
          portal = null;
          advanceLevel();
          break;
        }
      }
    }

    for (final b in bullets.toList()) {
      final bRect = Rect.fromLTWH(b['x']!, b['y']!, b['w']!, b['h']!);
      for (final brick in levelMgr.activeBricks) {
        if (bRect.overlaps(brick.rect)) {
          final destroyed = brick.hit();
          final cx = brick.rect.center.dx;
          final cy = brick.rect.center.dy;
          if (destroyed) {
            score += brick.score;
            if (brick.y == topBrickY) topBricksHit = true;
            particles.emitBurst(cx, cy, brick.color);
          } else {
            particles.emit(cx, cy, count: 10, color: brick.color, speed: 3, size: 3, lifetime: 20, glow: true);
          }
          bullets.remove(b);
          break;
        }
      }
    }

    for (final d in debris.toList()) {
      for (final ball in balls) {
        if (ball.stuck) continue;
        if (ball.rect.overlaps(d.rect)) {
          physics.bounceBallRect(ball, d.rect);
          if (ball.fire) effects.shake(2);
          particles.emitBurst(d.x, d.y, d.color);
          sound.play('brick_break');
          score += debrisScore;
          debris.remove(d);
          break;
        }
      }
    }
  }

  void advanceLevel() {
    if (levelMgr.currentLevel + 1 < levelMgr.totalLevels) {
      final nextLevel = min(levelMgr.currentLevel + 2, unlocked + 3);
      db.saveProgress(nextLevel);
      unlocked = nextLevel;
      levelName = levelMgr.loadNext();
      paddle.reset();
      balls = [Ball()];
      balls[0].followPaddle(paddle);
      powerups.clear();
      bullets.clear();
      debris.clear();
      portal = null;
      _debrisTimer = 0;
      topBricksHit = false;
      if (levelMgr.bricks.isNotEmpty) {
        topBrickY = levelMgr.bricks.map((b) => b.y).reduce(min);
      }
      stuckTimer = 0;
      cpuMode = false;
      sound.play('level_up');
    } else {
      db.addHighScore('Player', score, levelMgr.currentLevel + 1);
      sound.play('level_up');
      state = 'game_over';
    }
  }

  void spawnPowerup(double x, double y) {
    final types = powerupWeights.keys.toList();
    final weights = types.map((t) => powerupWeights[t]!).toList();
    final totalWeight = weights.fold(0, (a, b) => a + b);
    var r = Random().nextInt(totalWeight);
    String selectedType = types.last;
    for (var i = 0; i < types.length; i++) {
      r -= weights[i];
      if (r < 0) {
        selectedType = types[i];
        break;
      }
    }
    powerups.add(PowerUp(x, y, selectedType));
  }

  void collectPowerup(PowerUp pw) {
    final ptype = pw.ptype;
    switch (ptype) {
      case 'expand':
        paddle.activateExpand(powerupTypes['expand']!.duration);
        break;
      case 'shrink':
        paddle.activateShrink(powerupTypes['shrink']!.duration);
        break;
      case 'portal':
        portal = {
          'x': winWidth - 35,
          'y': paddle.y,
          'radius': 30,
          'timer': 15000,
          'angle': 0.0,
        };
        break;
      case 'multi':
        for (final ball in balls.toList()) {
          for (final angleOffset in [-0.3, 0.3]) {
            final b = Ball(x: ball.x, y: ball.y);
            final spd = sqrt(ball.vx * ball.vx + ball.vy * ball.vy);
            final angle = atan2(ball.vy, ball.vx) + angleOffset;
            b.vx = spd * cos(angle);
            b.vy = spd * sin(angle);
            b.stuck = false;
            balls.add(b);
          }
        }
        break;
      case 'laser':
        paddle.activateLaser(powerupTypes['laser']!.duration);
        break;
      case 'fast':
        for (final ball in balls) {
          ball.activateFast(powerupTypes['fast']!.duration);
        }
        break;
      case 'slow':
        for (final ball in balls) {
          physics.updateBallSpeed(ball, 0.67);
        }
        break;
      case 'fire':
        for (final ball in balls) {
          ball.activateFire(powerupTypes['fire']!.duration);
        }
        break;
      case 'life':
        lives = min(maxLives, lives + 1);
        break;
    }
    particles.emitBurst(pw.x + pw.size / 2, pw.y + pw.size / 2, pw.color);
  }

  void drawBackground(Canvas canvas) {
    final gradient = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF001020), Color(0xFF020810)],
    );
    final paint = Paint()
      ..shader = gradient.createShader(Rect.fromLTWH(0, 0, winWidth, winHeight));
    canvas.drawRect(Rect.fromLTWH(0, 0, winWidth, winHeight), paint);
    for (final star in _stars) {
      final a = (192 * star.brightness).toInt().clamp(0, 255);
      paint
        ..shader = null
        ..color = Color.fromARGB(a, 180, 210, 255);
      canvas.drawCircle(Offset(star.x, star.y), star.size, paint);
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final clearPaint = Paint()..color = const Color(0xFF000000);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), clearPaint);
    canvas.save();
    canvas.translate(offsetX, offsetY);
    canvas.scale(scale, scale);

    drawBackground(canvas);

    if (state == 'menu') {
      menu.draw(canvas);
    } else if (state == 'level_select') {
      levelSelect.draw(canvas);
    } else if (['playing', 'paused', 'game_over', 'quit_confirm'].contains(state)) {
      canvas.save();
      canvas.translate(effects.offset.dx, effects.offset.dy);

      for (final brick in levelMgr.bricks) {
        brick.draw(canvas);
      }
      for (final pw in powerups) {
        pw.draw(canvas);
      }
      for (final d in debris) {
        d.draw(canvas);
      }

      if (portal != null) {
        final p = portal!;
        final px = p['x'] as double;
        final py = p['y'] as double;
        final radius = p['radius'] as double;
        final angle = p['angle'] as double;
        for (var r = (radius + 10).toInt(); r > 0; r -= 2) {
          final a = (40 - r).clamp(0, 255);
          final colorShift = (sin(angle + r * 0.1).abs() * 155).toInt();
          final paint = Paint()
            ..color = Color.fromARGB(a, 100 + colorShift, 200, 255)
            ..style = PaintingStyle.fill;
          canvas.drawCircle(Offset(px, py), r.toDouble(), paint);
        }
        for (var i = 0; i < 6; i++) {
          final a = angle * 2 + i * 1.047;
          final cx = px + cos(a) * radius * 0.5;
          final cy = py + sin(a) * radius * 0.5;
          final paint = Paint()
            ..color = const Color(0x78B4E6FF)
            ..style = PaintingStyle.fill;
          canvas.drawCircle(Offset(cx, cy), 4, paint);
        }
      }

      for (final b in bullets) {
        final paint = Paint()..color = neonRed;
        canvas.drawRect(Rect.fromLTWH(b['x']!, b['y']!, b['w']!, b['h']!), paint);
        final glowPaint = Paint()
          ..color = const Color(0x50FF6464)
          ..style = PaintingStyle.fill;
        canvas.drawRect(Rect.fromLTWH(b['x']! - 2, b['y']! - 2, b['w']! + 4, b['h']! + 4), glowPaint);
      }

      for (final ball in balls) {
        ball.draw(canvas);
      }

      paddle.draw(canvas);
      particles.draw(canvas);
      effects.drawFlash(canvas);

      canvas.restore();

      hud.draw(canvas, score, lives, levelName, 60, levelNum: levelMgr.currentLevel + 1, totalLevels: levelMgr.totalLevels);
      if (cpuMode) {
        final tp = TextPainter(
          text: const TextSpan(text: 'CPU', style: TextStyle(color: neonRed, fontSize: 32)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(winWidth - 15 - tp.width, 65));
      }
      effects.drawScanlines(canvas);

      if (state == 'paused') {
        pause.draw(canvas);
      } else if (state == 'game_over') {
        final won = levelMgr.currentLevel >= levelMgr.totalLevels - 1 && levelMgr.cleared;
        gameOver.draw(canvas, score, levelMgr.currentLevel + 1, won: won);
      } else if (state == 'quit_confirm') {
        confirmQuit.draw(canvas);
      }
    }

    canvas.restore();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (state == 'playing') {
      updateStatePlay(dt);
    } else if (state == 'menu') {
      menu.update(dt);
    }
  }
}
