import 'dart:ui';

const double winWidth = 800;
const double winHeight = 600;
const double fps = 60;
const String title = 'Turbo-Arkanoid';

const black = Color(0xFF000000);
const white = Color(0xFFFFFFFF);
const neonBlue = Color(0xFF00CCFF);
const neonPink = Color(0xFFFF1493);
const neonGreen = Color(0xFF39FF14);
const neonOrange = Color(0xFFFF8C00);
const neonPurple = Color(0xFFB400FF);
const neonYellow = Color(0xFFFFFF00);
const neonRed = Color(0xFFFF1E1E);
const neonFire = Color(0xFFFF3C00);

const double paddleWidth = 120;
const double paddleHeight = 16;
const double paddleSpeed = 600;
const paddleColor = neonBlue;
const paddleGlow = Color(0xFF0064B4);

const double ballRadius = 8;
const double ballSpeed = 7;
const double ballMaxSpeed = 15;
const ballColor = white;
const ballGlow = Color(0xFF6464FF);

const double brickWidth = 70;
const double brickHeight = 25;
const double brickPadding = 4;
const double brickOffsetTop = 60;
const double brickOffsetLeft = 15;

class BrickTypeInfo {
  final Color color;
  final int hp;
  final int score;
  final Color glow;
  const BrickTypeInfo(this.color, this.hp, this.score, this.glow);
}

const Map<int, BrickTypeInfo> brickTypes = {
  1: BrickTypeInfo(neonRed, 1, 10, Color(0xFF640A0A)),
  2: BrickTypeInfo(neonOrange, 1, 20, Color(0xFF643200)),
  3: BrickTypeInfo(neonYellow, 1, 30, Color(0xFF646400)),
  4: BrickTypeInfo(neonGreen, 2, 40, Color(0xFF0A640A)),
  5: BrickTypeInfo(neonPurple, 3, 50, Color(0xFF3C0064)),
  6: BrickTypeInfo(Color(0xFF50505F), 999, 0, Color(0xFF282837)),
};

const List<int> brickOrder = [1, 2, 3, 4, 5];

class PowerUpType {
  final Color color;
  final int duration;
  final String desc;
  final String icon;
  const PowerUpType(this.color, this.duration, this.desc, this.icon);
}

const Map<String, PowerUpType> powerupTypes = {
  'expand': PowerUpType(neonBlue, 10000, 'Expand Paddle', 'E'),
  'shrink': PowerUpType(neonPurple, 10000, 'Shrink Paddle', 'S'),
  'multi': PowerUpType(neonGreen, 0, 'Multi Ball', 'M'),
  'laser': PowerUpType(neonRed, 8000, 'Laser', 'L'),
  'fast': PowerUpType(neonOrange, 8000, 'Fast Ball', 'F'),
  'slow': PowerUpType(neonYellow, 8000, 'Slow Ball', 'S'),
  'fire': PowerUpType(neonFire, 8000, 'Fire Ball', 'F'),
  'life': PowerUpType(neonPink, 0, 'Extra Life', '\u2665'),
  'portal': PowerUpType(Color(0xFF64CCFF), 0, 'Portal', 'P'),
};

const Map<String, int> powerupWeights = {
  'expand': 15,
  'shrink': 15,
  'multi': 15,
  'laser': 15,
  'fast': 12,
  'slow': 10,
  'fire': 10,
  'life': 5,
  'portal': 1,
};

const double powerupSize = 20;
const double powerupSpeed = 3;
const double powerupChance = 0.25;
const double debrisPowerupChance = 0.2;

const int maxLives = 5;
const int initialLives = 3;

const int particleMaxAge = 60;
const int maxParticles = 500;

const int debrisSpawnMin = 5000;
const int debrisSpawnMax = 10000;
const int debrisScore = 25;
