import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import 'tile_widget.dart';

/// 游戏板组件
class BoardWidget extends StatelessWidget {
  const BoardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final board = gameProvider.board;
        if (board == null) {
          return const SizedBox.shrink();
        }

        // 计算布局参数
        const gap = 12.0;
        const boardSize = 340.0;
        final cellSize = (boardSize - gap * 5) / 4;

        return Container(
          width: boardSize,
          height: boardSize,
          decoration: BoxDecoration(
            color: const Color(0xffbbada0),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Stack(
            children: [
              // 背景网格
              ...List.generate(16, (i) {
                final x = i % 4;
                final y = i ~/ 4;
                return Positioned(
                  left: gap + x * (cellSize + gap),
                  top: gap + y * (cellSize + gap),
                  child: Container(
                    width: cellSize,
                    height: cellSize,
                    decoration: BoxDecoration(
                      color: const Color(0xffcdc1b4),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                );
              }),
              // 方块
              ...board.tiles.map((tile) => TileWidget(
                key: ValueKey(tile.id),  // 使用方块 ID 作为 Key
                tile: tile,
                cellSize: cellSize,
                gap: gap,
              )),
            ],
          ),
        );
      },
    );
  }
}
