import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/board.dart';

/// 游戏状态管理
class GameProvider extends ChangeNotifier {
  Board? _board;
  static const String _bestScoreKey = 'best_score';

  Board? get board => _board;
  int get bestScore => _board?.bestScore ?? 0;

  /// 加载最高分并初始化游戏
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final bestScore = prefs.getInt(_bestScoreKey) ?? 0;
    _board = Board(bestScore: bestScore);
    notifyListeners();
  }

  /// 保存最高分
  Future<void> _saveBestScore() async {
    if (_board == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_bestScoreKey, _board!.bestScore);
  }

  /// 移动方块
  Future<void> move(int dx, int dy) async {
    if (_board == null || _board!.gameOver) return;

    final moved = _board!.move(dx, dy);
    if (moved) {
      await _saveBestScore();
      notifyListeners();
    }
  }

  /// 重新开始游戏
  Future<void> restart() async {
    if (_board == null) return;
    _board!.restart();
    await _saveBestScore();
    notifyListeners();
  }

  /// 向上移动
  Future<void> moveUp() => move(0, -1);

  /// 向下移动
  Future<void> moveDown() => move(0, 1);

  /// 向左移动
  Future<void> moveLeft() => move(-1, 0);

  /// 向右移动
  Future<void> moveRight() => move(1, 0);
}
