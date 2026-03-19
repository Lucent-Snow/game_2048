import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../widgets/board_widget.dart';

/// 主游戏页面
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  double _startX = 0;
  double _startY = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffaf8ef),
      appBar: AppBar(
        title: const Text('2048'),
        centerTitle: true,
        backgroundColor: const Color(0xff776e65),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<GameProvider>(
        builder: (context, gameProvider, child) {
          final board = gameProvider.board;
          if (board == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return SafeArea(
            child: GestureDetector(
              onPanStart: (details) {
                _startX = details.globalPosition.dx;
                _startY = details.globalPosition.dy;
              },
              onPanEnd: (details) {
                final endX = details.globalPosition.dx;
                final endY = details.globalPosition.dy;
                final diffX = endX - _startX;
                final diffY = endY - _startY;

                // 判断滑动方向
                if (diffX.abs() > diffY.abs()) {
                  // 水平滑动
                  if (diffX.abs() > 30) {
                    if (diffX > 0) {
                      gameProvider.moveRight();
                    } else {
                      gameProvider.moveLeft();
                    }
                  }
                } else {
                  // 垂直滑动
                  if (diffY.abs() > 30) {
                    if (diffY > 0) {
                      gameProvider.moveDown();
                    } else {
                      gameProvider.moveUp();
                    }
                  }
                }
              },
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    // 分数面板
                    _buildScorePanel(gameProvider),
                    const SizedBox(height: 20),
                    // 游戏板
                    const BoardWidget(),
                    const SizedBox(height: 20),
                    // 新游戏按钮
                    ElevatedButton(
                      onPressed: () => gameProvider.restart(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff8f7a66),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 15,
                        ),
                      ),
                      child: const Text(
                        '新游戏',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 30),
                    // 游戏结束提示
                    if (board.gameOver) _buildGameOverOverlay(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// 构建分数面板
  Widget _buildScorePanel(GameProvider gameProvider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildScoreBox('分数', gameProvider.board!.score),
        _buildScoreBox('最高分', gameProvider.bestScore),
      ],
    );
  }

  /// 构建分数框
  Widget _buildScoreBox(String label, int score) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xffbbada0),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xffeee4da),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '$score',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// 构建游戏结束覆盖层
  Widget _buildGameOverOverlay() {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xff776e65).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Text(
        '游戏结束!',
        style: TextStyle(
          color: Colors.white,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
