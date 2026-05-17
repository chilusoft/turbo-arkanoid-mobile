import '../entities/brick.dart';
import 'data.dart' show allLevels, LevelData;

class LevelManager {
  int currentLevel = 0;
  late List<Brick> bricks;
  final List<LevelData> _levels;
  final int totalLevels;

  LevelManager() : _levels = allLevels(), totalLevels = allLevels().length {
    bricks = [];
    if (_levels.isNotEmpty) loadLevel(0);
  }

  String loadLevel(int index) {
    currentLevel = index % totalLevels;
    final data = _levels[currentLevel];
    bricks = data.bricks.map((b) => Brick(b['x'] as double, b['y'] as double, b['type'] as int)).toList();
    return data.name;
  }

  String loadNext() => loadLevel(currentLevel + 1);

  String restart() => loadLevel(currentLevel);

  String get levelName => _levels[currentLevel].name;

  List<Brick> get activeBricks => bricks.where((b) => b.alive).toList();

  bool get cleared => bricks.where((b) => b.alive && !b.wall).isEmpty;
}
