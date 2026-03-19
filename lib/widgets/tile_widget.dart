import 'package:flutter/material.dart';
import '../models/tile.dart';

/// 方块组件（带动画）
class TileWidget extends StatefulWidget {
  final Tile tile;
  final double cellSize;
  final double gap;

  const TileWidget({
    super.key,
    required this.tile,
    required this.cellSize,
    required this.gap,
  });

  @override
  State<TileWidget> createState() => _TileWidgetState();
}

class _TileWidgetState extends State<TileWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  int _lastValue = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    if (widget.tile.isNew) {
      _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
      );
      _controller.forward();
    } else {
      _scaleAnimation = AlwaysStoppedAnimation(1.0);
    }
    _lastValue = widget.tile.value;
  }

  @override
  void didUpdateWidget(TileWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // 检测合并：数值变化
    if (widget.tile.value != _lastValue) {
      _lastValue = widget.tile.value;

      // 播放合并放大动画
      _controller.reset();
      _scaleAnimation = Tween<double>(begin: 1.2, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOut),
      );
      _controller.forward();
    } else if (widget.tile.isNew && !oldWidget.tile.isNew) {
      // 新方块出现动画（防止重复播放）
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      left: widget.gap + widget.tile.x * (widget.cellSize + widget.gap),
      top: widget.gap + widget.tile.y * (widget.cellSize + widget.gap),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: widget.cellSize,
          height: widget.cellSize,
          decoration: BoxDecoration(
            color: Color(widget.tile.color),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              '${widget.tile.value}',
              style: TextStyle(
                color: Color(widget.tile.textColor),
                fontSize: widget.tile.fontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
