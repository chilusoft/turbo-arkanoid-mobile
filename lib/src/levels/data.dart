import 'dart:math';
import '../config.dart';

class LevelData {
  final String name;
  final List<Map<String, dynamic>> bricks;
  LevelData(this.name, this.bricks);
}

LevelData _makeLevel(String name, List<Map<String, dynamic>> bricks) {
  return LevelData(name, bricks);
}

List<Map<String, dynamic>> _buildGrid(int rows, int cols, int Function(int r, int c) typeFunc, {double topOffset = brickOffsetTop}) {
  final bricks = <Map<String, dynamic>>[];
  for (var r = 0; r < rows; r++) {
    for (var c = 0; c < cols; c++) {
      final bt = typeFunc(r, c);
      if (bt == 0) continue;
      final x = brickOffsetLeft + c * (brickWidth + brickPadding);
      final y = topOffset + r * (brickHeight + brickPadding);
      bricks.add({'x': x, 'y': y, 'type': bt});
    }
  }
  return bricks;
}

List<LevelData> _genGrids() {
  final rowsList = [4, 5, 6, 7];
  final typeSets = [
    [[1], [1, 2], [2, 3], [3, 4, 5]],
    [[1, 2, 3], [2, 3], [4, 5], [1, 3, 5]],
    [[2, 4], [3, 5], [1, 2, 3, 4, 5], [2, 3, 4]],
    [[1, 3], [4, 5], [1, 2], [3, 4]],
  ];
  final names = [
    'Foundation', 'Grid', 'Matrix', 'Lattice',
    'Mesh', 'Web', 'Net', 'Raster',
    'Checker', 'Tile', 'Block', 'Stone',
    'Brick', 'Slab', 'Panel', 'Plate',
  ];
  final levels = <LevelData>[];
  for (var ri = 0; ri < rowsList.length; ri++) {
    final rows = rowsList[ri];
    for (var si = 0; si < typeSets[ri].length; si++) {
      final ts = typeSets[ri][si];
      levels.add(_makeLevel(names[ri * typeSets[ri].length + si],
          _buildGrid(rows, 10, (r, c) => ts[r % ts.length])));
    }
  }
  return levels;
}

List<LevelData> _genCheckers() {
  final names = [
    'Checkers', 'Plaid', 'Tartan', 'Gingham', 'Mosaic',
    'Patchwork', 'Quilt', 'Pixel', 'Dice', 'Houndstooth',
    'Tweed', 'Argyle',
  ];
  final configs = [
    [5, 10, 0, [1]],
    [6, 10, 1, [2]],
    [7, 10, 0, [3]],
    [8, 10, 1, [1, 2]],
    [5, 10, 0, [2, 3]],
    [6, 10, 1, [3, 4]],
    [7, 10, 0, [4, 5]],
    [8, 10, 1, [1, 3]],
    [5, 10, 0, [2, 4]],
    [6, 10, 1, [3, 5]],
    [7, 10, 0, [1, 5]],
    [8, 10, 1, [2, 3, 4]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final c = configs[i];
    final rows = c[0] as int;
    final cols = c[1] as int;
    final phase = c[2] as int;
    final types = c[3] as List<int>;
    levels.add(_makeLevel(names[i],
        _buildGrid(rows, cols, (r, c) => ((r + c + phase) % 2 == 0) ? types[(r + c + phase) % types.length] : 0)));
  }
  return levels;
}

List<LevelData> _genStripesH() {
  final names = ['Horizon', 'Sunset', 'Barcode', 'Pinstripe', 'Terrace', 'Ribbon'];
  final configs = [
    [5, 10, 1, [1, 2]], [6, 10, 2, [2, 3]], [7, 10, 1, [3, 4]],
    [8, 10, 2, [4, 5]], [5, 10, 1, [1, 3]], [6, 10, 3, [2, 4]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final thick = configs[i][2] as int;
    final types = configs[i][3] as List<int>;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) => types[(r ~/ thick) % types.length])));
  }
  return levels;
}

List<LevelData> _genStripesV() {
  final names = ['Columns', 'Pillars', 'Palings', 'Picket', 'Vertical', 'Upright'];
  final configs = [
    [5, 10, 1, [1, 2]], [6, 10, 2, [2, 3]], [7, 10, 3, [3, 4]],
    [8, 10, 1, [4, 5]], [5, 10, 2, [1, 3]], [6, 10, 1, [2, 4]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final thick = configs[i][2] as int;
    final types = configs[i][3] as List<int>;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) => types[(c ~/ thick) % types.length])));
  }
  return levels;
}

List<LevelData> _genStripesD() {
  final names = ['Diagonal', 'Slant', 'Rake', 'Bevel', 'Tilt', 'Bias'];
  final configs = [
    [5, 10, 1, [1, 2]], [6, 10, 1, [2, 3]], [7, 10, 2, [3, 4]],
    [8, 10, 2, [4, 5]], [5, 10, 1, [1, 3]], [6, 10, 2, [2, 4]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final thick = configs[i][2] as int;
    final types = configs[i][3] as List<int>;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) => types[((r + c) ~/ thick) % types.length])));
  }
  return levels;
}

List<LevelData> _genDiamonds() {
  final names = [
    'Diamond', 'Gem', 'Crystal', 'Jewel', 'Rhombus',
    'Lozenge', 'Sparkle', 'Shine', 'Prism', 'Optic', 'Facet', 'Corundum',
  ];
  final configs = [
    [5, 10, 0.4, [1, 2]], [5, 10, 0.5, [2, 3]], [6, 10, 0.35, [3, 4]],
    [6, 10, 0.45, [4, 5]], [7, 10, 0.4, [1, 3]], [7, 10, 0.5, [2, 4]],
    [8, 10, 0.35, [3, 5]], [8, 10, 0.45, [1, 4]], [5, 10, 0.55, [2, 5]],
    [6, 10, 0.4, [1, 2, 3]], [7, 10, 0.5, [2, 3, 4]], [8, 10, 0.4, [3, 4, 5]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final size = configs[i][2] as double;
    final types = configs[i][3] as List<int>;
    final cx = cols / 2;
    final cy = rows / 2;
    final limit = min(rows, cols) * size;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) {
      if ((r - cy).abs() + (c - cx).abs() <= limit) {
        return types[(r + c) % types.length];
      }
      return 0;
    })));
  }
  return levels;
}

List<LevelData> _genPyramids() {
  final names = [
    'Pyramid', 'Ziggurat', 'Temple', 'Summit', 'Apex',
    'Peak', 'Cone', 'Triangle', 'Delta', 'Wedge', 'Gable', 'Roof',
  ];
  final configs = [
    [5, 10, 0, [1, 2]], [6, 10, 0, [2, 3]], [6, 10, 1, [3, 4]],
    [7, 10, 0, [4, 5]], [7, 10, 1, [1, 3]], [8, 10, 0, [2, 4]],
    [8, 10, 1, [3, 5]], [5, 10, 0, [1, 4]], [6, 10, 1, [2, 5]],
    [7, 10, 0, [1, 5]], [8, 10, 1, [2, 3, 4]], [8, 10, 0, [3, 4, 5]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final invert = configs[i][2] as int;
    final types = configs[i][3] as List<int>;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) {
      if (invert == 1) {
        return ((c - 4.5).abs() <= r) ? types[r % types.length] : 0;
      } else {
        return ((c - 4.5).abs() <= (rows - 1 - r)) ? types[r % types.length] : 0;
      }
    })));
  }
  return levels;
}

List<LevelData> _genFrames() {
  final names = [
    'Frame', 'Window', 'Portal', 'Gateway', 'Hollow',
    'Ring', 'Donut', 'Torus', 'Circle', 'Aperture', 'Void', 'Cavern',
  ];
  final configs = [
    [6, 10, 1, [1]], [7, 10, 1, [2]], [8, 10, 1, [3]], [9, 10, 1, [4]],
    [6, 10, 2, [5]], [7, 10, 2, [1, 2]], [8, 10, 2, [2, 3]], [9, 10, 2, [3, 4]],
    [6, 10, 1, [4, 5]], [7, 10, 1, [1, 3]], [8, 10, 1, [2, 4]], [9, 10, 1, [3, 5]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final thick = configs[i][2] as int;
    final types = configs[i][3] as List<int>;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) {
      if ((r < thick || r >= rows - thick || c < thick || c >= cols - thick) && (r + c) % 5 < 2) return 6;
      if (thick < r && r < rows - thick - 1 && thick < c && c < cols - thick - 1 && (r + c) % 2 == 0) {
        return types[(r + c) % types.length];
      }
      return 0;
    })));
  }
  return levels;
}

List<LevelData> _genWaves() {
  final names = [
    'Wave', 'Ripple', 'Surge', 'Undulate', 'Sinusoid',
    'Oscillate', 'Vibration', 'Pulse', 'Frequency', 'Resonance',
    'Harmonic', 'Tide', 'Breaker', 'Tsunami',
  ];
  final configs = [
    [5, 10, 2, [1, 2]], [5, 10, 3, [2, 3]], [6, 10, 2, [3, 4]],
    [6, 10, 4, [4, 5]], [7, 10, 2, [1, 3]], [7, 10, 3, [2, 4]],
    [8, 10, 2, [3, 5]], [8, 10, 4, [1, 4]], [5, 10, 3, [2, 5]],
    [6, 10, 2, [1, 2, 3]], [7, 10, 3, [2, 3, 4]], [8, 10, 4, [3, 4, 5]],
    [6, 10, 3, [4, 1]], [7, 10, 2, [5, 2]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final period = configs[i][2] as int;
    final types = configs[i][3] as List<int>;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) {
      return ((c + r * 2) % period != 0 && (c + r) % 3 != 1) ? types[r % types.length] : 0;
    })));
  }
  return levels;
}

List<LevelData> _genTargets() {
  final names = [
    'Target', 'Bullseye', 'Concentric', 'Archery', 'Ring',
    'Aim', 'Crosshair', 'Marksman', 'Precision',
  ];
  final configs = [
    [5, 10, 2, [1, 2]], [6, 10, 2, [2, 3]], [7, 10, 2, [3, 4]],
    [8, 10, 2, [4, 5]], [7, 10, 3, [1, 2, 3]], [8, 10, 3, [2, 3, 4]],
    [8, 10, 4, [3, 4, 5]], [5, 10, 2, [1, 5]], [6, 10, 3, [1, 3, 5]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final rings = configs[i][2] as int;
    final types = configs[i][3] as List<int>;
    final cx = cols / 2;
    final cy = rows / 2;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) {
      final dist = (r - cy).abs() + (c - cx).abs();
      if (dist < rings) return types[dist.toInt() % types.length];
      return 0;
    })));
  }
  return levels;
}

List<LevelData> _genScattered() {
  final names = [
    'Nebula', 'Cosmos', 'Stellar', 'Galaxy', 'Cluster',
    'Asterism', 'Orion', 'Andromeda', 'Sirius', 'Vega',
    'Rigel', 'Polaris', 'Comet', 'Meteor',
  ];
  final configs = [
    [5, 10, 3, [1]], [5, 10, 4, [2]], [6, 10, 3, [3]],
    [6, 10, 4, [4]], [7, 10, 3, [5]], [7, 10, 4, [1, 2]],
    [8, 10, 3, [2, 3]], [8, 10, 4, [3, 4]], [9, 10, 3, [4, 5]],
    [9, 10, 4, [1, 3]], [8, 10, 3, [2, 4]], [5, 10, 4, [3, 5]],
    [6, 10, 5, [1, 4]], [7, 10, 5, [2, 5]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final mod = configs[i][2] as int;
    final types = configs[i][3] as List<int>;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) {
      return ((r * c) % mod != 0 && (r + c) % 3 != 1) ? types[(r * c) % types.length] : 0;
    })));
  }
  return levels;
}

List<LevelData> _genStaggered() {
  final names = [
    'Brickwork', 'Masonry', 'Herringbone', 'Stagger', 'Offset',
    'Bond', 'Flemish', 'English', 'Running', 'Stack', 'Weave', 'Basket',
  ];
  final configs = [
    [5, 10, 0, [1]], [5, 10, 1, [2]], [6, 10, 0, [3]],
    [6, 10, 1, [4]], [7, 10, 0, [5]], [7, 10, 1, [1, 2]],
    [8, 10, 0, [2, 3]], [8, 10, 1, [3, 4]], [5, 10, 0, [4, 5]],
    [6, 10, 1, [1, 3]], [7, 10, 0, [2, 4]], [8, 10, 1, [3, 5]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final shift = configs[i][2] as int;
    final types = configs[i][3] as List<int>;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) {
      return (c >= (shift * r) % 2) ? types[r % types.length] : 0;
    })));
  }
  return levels;
}

List<LevelData> _genArrows() {
  final names = [
    'Arrow', 'Compass', 'Pointer', 'Vector', 'North',
    'Southpaw', 'Eastward', 'Westward', 'Direction',
  ];
  final configs = [
    [6, 10, [1, 2]], [7, 10, [2, 3]], [8, 10, [3, 4]],
    [6, 10, [4, 5]], [7, 10, [1, 3]], [8, 10, [2, 4]],
    [6, 10, [3, 5]], [7, 10, [1, 5]], [8, 10, [2, 3, 4]],
  ];
  final levels = <LevelData>[];
  final mid = 4.5;
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final types = configs[i][2] as List<int>;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) {
      return ((c - mid).abs() <= r ~/ 2) ? types[(r + c) % types.length] : 0;
    })));
  }
  return levels;
}

List<LevelData> _genZigzags() {
  final names = [
    'Zigzag', 'Lightning', 'Zap', 'Fork', 'Serpentine',
    'Wiggle', 'Slinky', 'Switchback', 'Meander',
  ];
  final configs = [
    [5, 10, 2, [1, 2]], [5, 10, 3, [2, 3]], [6, 10, 2, [3, 4]],
    [6, 10, 3, [4, 5]], [7, 10, 2, [1, 3]], [7, 10, 3, [2, 4]],
    [8, 10, 2, [3, 5]], [8, 10, 3, [1, 4]], [5, 10, 2, [2, 5]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final per = configs[i][2] as int;
    final types = configs[i][3] as List<int>;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) {
      final cMod = c % (per * 2);
      if (cMod < (per - r % (per * 2)).abs() + 1 || cMod >= per * 2 - (per - r % (per * 2)).abs() - 1) {
        return types[r % types.length];
      }
      return 0;
    })));
  }
  return levels;
}

List<LevelData> _genBorders() {
  final names = [
    'Border', 'Edge', 'Margin', 'Rim', 'Outline',
    'Perimeter', 'Enclosure', 'Fence', 'Wall',
  ];
  final configs = [
    [5, 10, 1, [1]], [5, 10, 2, [2]], [6, 10, 1, [3]],
    [6, 10, 2, [4]], [7, 10, 1, [5]], [7, 10, 2, [1, 2]],
    [8, 10, 1, [2, 3]], [8, 10, 2, [3, 4]], [9, 10, 1, [4, 5]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final depth = configs[i][2] as int;
    final types = configs[i][3] as List<int>;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) {
      if ((r < depth || r >= rows - depth || c < depth || c >= cols - depth) && (r + c) % 5 < 2) {
        return 6;
      }
      return ((r * c) % 4 != 0) ? types[(r + c) % types.length] : 0;
    })));
  }
  return levels;
}

List<LevelData> _genCrosses() {
  final names = [
    'Cross', 'Crux', 'Intersect', 'Plus', 'X Marks',
    'Crosshair', 'Center', 'Midpoint', 'Centered',
  ];
  final configs = [
    [5, 10, 1, [1]], [6, 10, 1, [2]], [7, 10, 1, [3]],
    [8, 10, 1, [4]], [5, 10, 2, [5]], [6, 10, 2, [1, 2]],
    [7, 10, 2, [2, 3]], [8, 10, 2, [3, 4]], [9, 10, 1, [4, 5]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final arm = configs[i][2] as int;
    final types = configs[i][3] as List<int>;
    final cr = rows ~/ 2;
    final cc = cols ~/ 2;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) {
      if ((r == cr && (c - cc).abs() <= arm) || (c == cc && (r - cr).abs() <= arm)) return 6;
      if ((r - cr).abs() <= arm && (c - cc).abs() <= arm && (r + c) % 3 != 0) {
        return types[(r + c) % types.length];
      }
      return 0;
    })));
  }
  return levels;
}

List<LevelData> _genStairs() {
  final names = [
    'Stairs', 'Steps', 'Ascent', 'Ladder', 'Climb',
    'Rise', 'Escalator', 'Stepping', 'Gradient',
  ];
  final configs = [
    [7, 10, 0, [1]], [8, 10, 1, [2]], [7, 10, 0, [3]],
    [8, 10, 1, [4]], [7, 10, 0, [5]], [8, 10, 1, [1, 2]],
    [7, 10, 0, [2, 3]], [8, 10, 1, [3, 4]], [7, 10, 0, [4, 5]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final direction = configs[i][2] as int;
    final types = configs[i][3] as List<int>;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) {
      if (direction == 0) {
        if (c >= cols - 1 - r && c % 2 == 0) return 6;
        return (c >= cols - 2 - r && c % 3 != 0) ? types[0] : 0;
      } else {
        if (c <= r && c % 2 == 0) return 6;
        return (c <= r + 1 && c % 3 != 0) ? types[0] : 0;
      }
    })));
  }
  return levels;
}

List<LevelData> _genHourglasses() {
  final names = [
    'Hourglass', 'Infinity', 'Loop', 'Ouroboros', 'Cycle',
    'Eternal', 'Recurve', 'Bilbo', 'Waist',
  ];
  final configs = [
    [6, 10, [1]], [6, 10, [2]], [7, 10, [3]],
    [7, 10, [4]], [8, 10, [5]], [8, 10, [1, 2]],
    [6, 10, [2, 3]], [7, 10, [3, 4]], [8, 10, [4, 5]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final types = configs[i][2] as List<int>;
    final cx = cols / 2;
    final cy = rows / 2;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) {
      return ((c - cx).abs() <= (r - cy).abs()) ? types[r % types.length] : 0;
    })));
  }
  return levels;
}

List<LevelData> _genWings() {
  final names = [
    'Butterfly', 'Moth', 'Wing', 'Phoenix', 'Angel',
    'Harpy', 'Icarus', 'Pegasus', 'Griffin',
  ];
  final configs = [
    [6, 10, [1]], [6, 10, [2]], [7, 10, [3]],
    [7, 10, [4]], [8, 10, [5]], [8, 10, [1, 2]],
    [6, 10, [2, 3]], [7, 10, [3, 4]], [8, 10, [4, 5]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final types = configs[i][2] as List<int>;
    final cx = cols / 2;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) {
      if (c < cx - (r - rows / 2).abs() || c > cx - 1 + (r - rows / 2).abs()) {
        return types[r % types.length];
      }
      return 0;
    })));
  }
  return levels;
}

List<LevelData> _genForts() {
  final names = [
    'Fortress', 'Castle', 'Keep', 'Citadel', 'Bastion',
    'Rampart', 'Redoubt', 'Stronghold', 'Bulwark',
  ];
  final configs = [
    [7, 10, 1, 1, [1]], [8, 10, 2, 2, [2]], [9, 10, 2, 3, [3]],
    [7, 10, 1, 2, [4]], [8, 10, 2, 3, [5]], [9, 10, 1, 2, [1, 2]],
    [7, 10, 2, 1, [2, 3]], [8, 10, 1, 3, [3, 4]], [9, 10, 2, 2, [4, 5]],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0] as int;
    final cols = configs[i][1] as int;
    final tt = configs[i][2] as int;
    final tsd = configs[i][3] as int;
    final types = configs[i][4] as List<int>;
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) {
      if ((r < tt || r >= rows - tt || c < tsd || c >= cols - tsd) && (r + c) % 5 < 2) {
        return 6;
      }
      return ((r + c) % 3 != 0) ? types[(r + c) % types.length] : 0;
    })));
  }
  return levels;
}

List<LevelData> _genMisc() {
  final names = [
    'Spiral', 'Vortex', 'Whirlpool', 'Tornado', 'Swirl',
    'Helix', 'Coil', 'Twist', 'Eddy', 'Maestro',
    'Crescendo', 'Sonata', 'Rhapsody', 'Mirage', 'Zenith',
    'Barricade', 'Fortress II', 'Stronghold', 'Bulwark II',
  ];
  final levels = <LevelData>[];
  levels.add(_makeLevel(names[0], _buildGrid(7, 10, (r, c) => ((c - 4.5).abs() <= r % 4) ? (r + 1) % 5 + 1 : 0)));
  levels.add(_makeLevel(names[1], _buildGrid(8, 10, (r, c) => (r > 1 && r < 7 && c > 0 && c < 9) ? (c + 1) % 5 + 1 : 0)));
  levels.add(_makeLevel(names[2], _buildGrid(6, 10, (r, c) => ((r + c) % 3 != 0) ? (r * c) % 5 + 1 : 0)));
  levels.add(_makeLevel(names[3], _buildGrid(8, 10, (r, c) => (r % 3 != 1) ? (c + r * 2) % 5 + 1 : 0)));
  levels.add(_makeLevel(names[4], _buildGrid(5, 10, (r, c) => ((r + c) % 4 < 3) ? min(5, r + c + 1) : 0)));
  levels.add(_makeLevel(names[5], _buildGrid(7, 10, (r, c) => (c % 4 < (r % 3) + 1) ? (r % 5) + 1 : 0)));
  levels.add(_makeLevel(names[6], _buildGrid(8, 10, (r, c) => ((r * c) % 6 >= 2) ? (r * c * 3) % 5 + 1 : 0)));
  levels.add(_makeLevel(names[7], _buildGrid(9, 10, (r, c) => ((c - 4.5).abs() > (r - 4).abs() * 0.8) ? (r + 1) % 5 + 1 : 0)));
  levels.add(_makeLevel(names[8], _buildGrid(6, 10, (r, c) => (r < 2 || r >= 4 || c % 4 < 2) ? (c % 5) + 1 : 0)));
  levels.add(_makeLevel(names[9], _buildGrid(7, 10, (r, c) => (r > 1 && r < 6) ? (r + c) % 5 + 1 : 0)));
  levels.add(_makeLevel(names[10], _buildGrid(8, 10, (r, c) => (r % 4 != c % 4) ? (c + 1) % 5 + 1 : 0)));
  levels.add(_makeLevel(names[11], _buildGrid(5, 10, (r, c) => (r <= c) ? (r + c) % 5 + 1 : 0)));
  levels.add(_makeLevel(names[12], _buildGrid(7, 10, (r, c) => (r % 2 == c % 2) ? (r + 3) % 5 + 1 : 0)));
  levels.add(_makeLevel(names[13], _buildGrid(8, 10, (r, c) => (r >= c - 2 && r <= c + 2) ? (r + c * 2) % 5 + 1 : 0)));
  levels.add(_makeLevel(names[14], _buildGrid(7, 10, (r, c) {
    if ((r == 0 || r == 6) && (r + c) % 5 < 2) return 6;
    return (r > 0 && r < 6 && (c - 4.5).abs() <= 3 && r % 2 != c % 2) ? (c % 4) + 1 : 0;
  })));
  levels.add(_makeLevel(names[15], _buildGrid(8, 10, (r, c) {
    if (c == 0 || c == 9) return 6;
    return (c > 0 && c < 9 && (r + c) % 3 != 0) ? (r + 1) % 4 + 1 : 0;
  })));
  levels.add(_makeLevel(names[16], _buildGrid(9, 10, (r, c) {
    if ((r == 0 || r == 8 || c == 0 || c == 9) && (r + c) % 5 < 2) return 6;
    return (r > 0 && r < 8 && c > 0 && c < 9 && r % 3 != c % 3) ? (r * c) % 5 + 1 : 0;
  })));
  levels.add(_makeLevel(names[17], _buildGrid(6, 10, (r, c) {
    if ((c == 4 || c == 5) && r < 5) return 6;
    return ((c == 2 || c == 7) && r < 4) ? (r + 2) % 4 + 1 : 0;
  })));
  return levels;
}

int _rng(int seed, int lo, int hi) {
  final state = (seed * 1103515245 + 12345) & 0x7fffffff;
  return lo + (state % (hi - lo));
}

List<LevelData> _genSeeded() {
  final names = [
    'Prism', 'Aurora', 'Monolith', 'Obelisk', 'Cascade',
    'Fractal', 'Mosaic', 'Tessellate', 'Filigree', 'Mandrake',
    'Chimera', 'Phantom', 'Oracle', 'Sphinx', 'Golem',
    'Titan', 'Colossus', 'Behemoth', 'Leviathan', 'Juggernaut',
    'Sentinel', 'Paladin', 'Vanguard', 'Champion', 'Warden',
    'Seeker', 'Nomad', 'Voyager', 'Pioneer', 'Odyssey',
  ];
  final configs = [
    [7, 10, 0], [8, 10, 1], [6, 10, 2], [9, 10, 3], [5, 10, 4],
    [7, 10, 5], [8, 10, 6], [6, 10, 7], [9, 10, 8], [5, 10, 9],
    [7, 10, 10], [8, 10, 11], [6, 10, 12], [9, 10, 13], [5, 10, 14],
    [7, 10, 15], [8, 10, 16], [6, 10, 17], [9, 10, 18], [5, 10, 19],
    [7, 10, 20], [8, 10, 21], [6, 10, 23], [5, 10, 22],
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < configs.length; i++) {
    final rows = configs[i][0];
    final cols = configs[i][1];
    final seed = configs[i][2];
    final offsets = List.generate(rows, (ri) => _rng(seed + ri * 3, 0, 3));
    final densities = List.generate(rows, (ri) => _rng(seed + ri * 7, 3, 9));
    final bases = List.generate(rows, (ri) => _rng(seed + ri * 11, 1, 4));
    levels.add(_makeLevel(names[i], _buildGrid(rows, cols, (r, c) {
      final col = c;
      return (col >= offsets[r] && col < offsets[r] + densities[r])
          ? bases[r] + ((r * col * 7 + seed * 3) % 3).clamp(0, 2)
          : 0;
    })));
  }
  return levels;
}

int _creativeFn(int seed, int r, int c) {
  const mid = 4.5;
  switch (seed) {
    case 0: return ((c - mid).abs() <= 2 - r ~/ 4 && r < 5 && (r != 4 || (c - mid).abs() <= 1)) ? 1 : 0;
    case 1: return ((r < 2 && c > 1 && c < 8) || (r == 2 && c > 0 && c < 9) || (r > 2 && c > 1 && c < 8 && c % 3 != 1)) ? (r % 3) + 1 : 0;
    case 2: return (c <= (r - 1) % 5 + 2 || c >= 9 - ((r - 1) % 5 + 2)) ? (r % 3) + 2 : 0;
    case 3: return ((c - mid).abs() <= (2 + (r * 7 + seed) % 3) && (r + c + seed) % 4 > 0) ? (r % 3) + 1 : 0;
    case 4: return ((c - mid).abs() <= 1 && r > 1 && r < 6) || ((c - mid).abs() <= 3 && (r == 1 || r == 5)) || ((c - mid).abs() <= 4 && (r == 2 || r == 4)) ? (r % 3) + 1 : 0;
    case 5: return ((c - mid).abs() <= (4 - r % 2) || r % 3 == 0) ? (c % 3) + 2 : 0;
    case 6: final lim = [5, 4, 3, 2, 1, 0, 0, 0]; return ((c - mid).abs() <= (r < lim.length ? lim[r] : 0).toDouble()) ? (r + c) % 3 + 2 : 0;
    case 7: return ((c - mid).abs() <= min(r, 7 - r).toDouble()) ? (r % 3) + 2 : 0;
    case 8: return ((c - mid).abs() >= (r - 3.5).abs() * 1.2 && (c - mid).abs() <= 4) ? (r + c) % 4 + 1 : 0;
    case 9: return (c >= (r - 3).abs() && c <= 9 - (r - 3).abs()) ? (r % 3) + 1 : 0;
    case 10: return ((c - mid).abs() <= (3 - (r - 4).abs() * 0.4) || (r + c) % 5 == 0) ? (r + c) % 3 + 2 : 0;
    case 11: return ((c - mid).abs() <= (2 + (r - 4).abs() ~/ 2).toDouble() && (r + c + r ~/ 2) % 3 != 0) ? (r % 3) + 2 : 0;
    case 12: return ((c - mid).abs() <= 2 + (3.5 - (r - 3.5).abs()) / 2) ? (r + c) % 4 + 1 : 0;
    case 13: return ((r < 2 && c > 0 && c < 9) || (r >= 2 && r < 5 && c > 1 && c < 8) || (r >= 5 && c > 2 && c < 7)) ? c % 4 + 1 : 0;
    case 14: return ((c - mid).abs() <= 4 - r ~/ 2 && (r + c) % 3 > 0) ? (r + c) % 4 + 1 : 0;
    case 15: return (r % 2 == c % 2 && (r < 2 || r > 5 || (c - mid).abs() > 1)) ? c % 4 + 1 : 0;
    case 16: return ((c - mid).abs() > (r - 4).abs() * 0.5 && (c - mid).abs() < 5 - r * 0.2) ? (r % 4) + 1 : 0;
    case 17: return ((r + c) % 4 > 1 && (c - mid).abs() <= (3 - r ~/ 3).toDouble()) ? (r % 3) + 1 : 0;
    case 18: return ((c - mid).abs() <= ((7 - r) / 1.5) && r % 3 != c % 3) ? (c % 4) + 1 : 0;
    case 19: return ((r * c) % 6 > (r + c) % 4) ? (r % 3) + 1 : 0;
    case 20: return ((c - mid).abs() <= (3 - r % 3).toDouble()) ? (c % 3) + 2 : 0;
    case 21: return ((c - mid).abs() <= 3 && r > 0 && r < 7) ? (r + c) % 4 + 1 : 0;
    case 22: return ((c - mid).abs() <= 1 && r < 6) ? 6 : ((c - mid).abs() <= (3 - r ~/ 3).toDouble() && r % 2 == 0) ? (r % 3) + 1 : 0;
    case 23: return ((r == 0 || r == 7) && (c - mid).abs() <= 4) ? 6 : (r > 1 && r < 6 && (c - mid).abs() <= 2 && (r + c) % 2 == 0) ? (c % 3) + 1 : 0;
    case 24: return (r == 3 && (c - mid).abs() <= 3) ? 6 : ((r - 3.5).abs() + (c - mid).abs() <= 5 && (r * c) % 3 != 0) ? (r + c) % 3 + 1 : 0;
    case 25: return ((c == 0 || c == 9 || c == 4 || c == 5) && r % 2 == 0 && r < 6) ? 6 : (c > 1 && c < 8 && r < 5) ? (c % 4) + 1 : 0;
    case 26: return (r == 2 && (c - mid).abs() <= 3) ? 6 : (((c - mid).abs() <= (2 - r ~/ 4).toDouble() || (c - mid).abs() >= 5 - r ~/ 2) && r < 7 && (r + c) % 3 != 0) ? (r + 1) % 4 + 1 : 0;
    case 27: return ((r == 0 || r == 7) && c % 3 == 0) ? 6 : (r > 1 && r < 6 && (c - mid).abs() <= (2 + r % 2).toDouble()) ? (c % 3) + 2 : 0;
    case 28: return ((c - mid).abs() <= 1 && r < 7 && r % 2 == 0) ? 6 : ((c - mid).abs() <= 4 - r ~/ 2 && (r + c) % 4 > 1) ? (r % 4) + 1 : 0;
    case 29: return (r % 3 == 0 && c % 4 == 0) ? 6 : ((c - mid).abs() <= 4 - r ~/ 3 && (r + c) % 3 != 1) ? (r * c) % 5 + 1 : 0;
    default: return ((r + c * r) % 5 > 1 && (c - mid).abs() <= 4) ? (r % 3) + 1 : 0;
  }
}

List<LevelData> _genCreative() {
  final names = [
    'Spaceship', 'Castle', 'Mountain', 'Spiral', 'Heart',
    'Sunburst', 'Bulls Eye', 'Pyramid II', 'DNA', 'Chevron',
    'Vortex', 'Pinwheel', 'Shield', 'Crown', 'Lantern',
    'Lattice', 'Mask', 'Monolith', 'Starburst', 'Fractal',
    'Obelisk', 'Sentinel', 'Citadel', 'Wall Grid', 'Diamond Wall',
    'Cross Wall', 'Palisade', 'Fortified', 'Barbican', 'Bunker',
  ];
  final levels = <LevelData>[];
  for (var i = 0; i < 30; i++) {
    final s = i;
    levels.add(_makeLevel(names[i], _buildGrid(8, 10, (r, c) => _creativeFn(s, r, c))));
  }
  return levels;
}

List<LevelData> allLevels() {
  final generators = <List<LevelData> Function()>[
    _genGrids, _genDiamonds, _genCheckers, _genPyramids,
    _genStripesH, _genFrames, _genStripesV, _genWaves,
    _genStripesD, _genTargets, _genScattered, _genStaggered,
    _genArrows, _genZigzags, _genBorders, _genCrosses,
    _genStairs, _genHourglasses, _genWings, _genForts,
    _genMisc, _genCreative, _genSeeded,
  ];

  final levelLists = generators.map((g) => g()).toList();
  final result = <LevelData>[];
  var done = false;
  while (!done) {
    done = true;
    for (var i = 0; i < levelLists.length; i++) {
      if (levelLists[i].isNotEmpty) {
        done = false;
        result.add(levelLists[i].removeAt(0));
      }
    }
  }
  return result;
}
