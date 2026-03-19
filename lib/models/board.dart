import 'dart:math';
import 'tile.dart';

/// 游戏板核心逻辑
class Board {
  static const int size = 4;
  static final Random _random = Random();
  static int _idCounter = 0; // 用于生成唯一 ID

  List<Tile> tiles;      // 所有方块
  int score;             // 当前分数
  int bestScore;         // 最高分
  bool gameOver;         // 游戏结束标志

  Board({required this.bestScore})
      : tiles = [],
        score = 0,
        gameOver = false {
    _spawnTile();
    _spawnTile();
  }

  /// 深拷贝
  Board copy() {
    final copy = Board(bestScore: bestScore);
    copy.tiles = tiles.map((t) => t.copyWith()).toList();
    copy.score = score;
    copy.gameOver = gameOver;
    return copy;
  }

  /// 获取指定位置的方块
  Tile? getTileAt(int x, int y) {
    try {
      return tiles.firstWhere((t) => t.x == x && t.y == y);
    } catch (e) {
      return null;
    }
  }

  /// 检查位置是否为空
  bool isEmptyAt(int x, int y) => getTileAt(x, y) == null;

  /// 获取所有空位置
  List<MapEntry<int, int>> getEmptyPositions() {
    final empty = <MapEntry<int, int>>[];
    for (int y = 0; y < size; y++) {
      for (int x = 0; x < size; x++) {
        if (isEmptyAt(x, y)) {
          empty.add(MapEntry(x, y));
        }
      }
    }
    return empty;
  }

  /// 生成新方块
  void _spawnTile() {
    final empty = getEmptyPositions();
    if (empty.isEmpty) return;

    final pos = empty[_random.nextInt(empty.length)];
    final value = _random.nextDouble() < 0.9 ? 2 : 4;
    final id = ++_idCounter;

    tiles.add(Tile(id: id, value: value, x: pos.key, y: pos.value, isNew: true));
  }

  /// 移动方块
  /// 返回是否发生了有效移动
  bool move(int dx, int dy) {
    if (gameOver) return false;

    bool hasMoved = false;

    // 使用二维数组实时追踪方块位置状态
    final grid = List<List<Tile?>>.generate(
      size,
      (_) => List<Tile?>.filled(size, null),
    );

    // 初始化网格
    for (final tile in tiles) {
      grid[tile.y][tile.x] = tile;
    }

    // 记录已合并的位置（每回合每个位置只能合并一次）
    final mergedPositions = <String>{};
    final newTiles = <Tile>[];

    // 确定处理顺序
    List<int> xOrder, yOrder;
    if (dx > 0) {
      xOrder = [3, 2, 1, 0];
      yOrder = [0, 1, 2, 3];
    } else if (dx < 0) {
      xOrder = [0, 1, 2, 3];
      yOrder = [0, 1, 2, 3];
    } else if (dy > 0) {
      xOrder = [0, 1, 2, 3];
      yOrder = [3, 2, 1, 0];
    } else {
      xOrder = [0, 1, 2, 3];
      yOrder = [0, 1, 2, 3];
    }

    for (final y in yOrder) {
      for (final x in xOrder) {
        final tile = grid[y][x];
        if (tile == null) continue;

        int newX = x;
        int newY = y;

        // 尝试移动到最远位置
        while (true) {
          final nextX = newX + dx;
          final nextY = newY + dy;

          // 检查边界
          if (nextX < 0 || nextX >= size || nextY < 0 || nextY >= size) break;

          final other = grid[nextY][nextX];

          if (other == null) {
            // 空位，继续移动
            newX = nextX;
            newY = nextY;
          } else {
            // 有方块，检查是否可以合并
            final targetPos = '$nextX,$nextY';

            if (tile.value == other.value && !mergedPositions.contains(targetPos)) {
              // 可以合并
              newX = nextX;
              newY = nextY;
              mergedPositions.add(targetPos);
            }
            break;
          }
        }

        // 检查是否移动或合并
        if (newX != x || newY != y) {
          hasMoved = true;

          // 清除原位置
          grid[y][x] = null;

          // 检查是否是合并
          final existingTile = grid[newY][newX];
          if (existingTile != null) {
            // 合并：从 newTiles 移除被合并的方块，添加新合并方块
            newTiles.remove(existingTile);
            final mergedValue = tile.value * 2;
            final mergedTile = Tile(
              id: ++_idCounter,
              value: mergedValue,
              x: newX,
              y: newY,
              isMerged: true,
            );
            newTiles.add(mergedTile);
            grid[newY][newX] = mergedTile;
            score += mergedValue;
          } else {
            // 普通移动
            final movedTile = tile.copyWith(x: newX, y: newY);
            newTiles.add(movedTile);
            grid[newY][newX] = movedTile;
          }
        } else {
          // 没有移动，保持原位
          newTiles.add(tile.copyWith());
        }
      }
    }

    // 只有真正移动了才更新
    if (hasMoved) {
      tiles = newTiles;
      if (score > bestScore) {
        bestScore = score;
      }
      _spawnTile();
      gameOver = _checkGameOver();
    }

    return hasMoved;
  }

  /// 检查游戏是否结束
  bool _checkGameOver() {
    // 还有空位，游戏未结束
    if (getEmptyPositions().isNotEmpty) return false;

    // 检查是否有可合并的方块
    for (final tile in tiles) {
      // 检查右边
      if (tile.x < size - 1) {
        final right = getTileAt(tile.x + 1, tile.y);
        if (right != null && right.value == tile.value) {
          return false;
        }
      }
      // 检查下边
      if (tile.y < size - 1) {
        final below = getTileAt(tile.x, tile.y + 1);
        if (below != null && below.value == tile.value) {
          return false;
        }
      }
    }

    return true;
  }

  /// 重新开始游戏
  void restart() {
    tiles.clear();
    score = 0;
    gameOver = false;
    _spawnTile();
    _spawnTile();
  }
}
