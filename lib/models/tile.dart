/// 方块数据模型
class Tile {
  final int id;      // 唯一标识，用于动画追踪
  final int value;   // 方块数值 (2, 4, 8, ...)
  final int x;       // 列坐标 (0-3)
  final int y;       // 行坐标 (0-3)
  final bool isNew;  // 是否新生成的方块
  final bool isMerged; // 是否是由合并产生的方块

  const Tile({
    required this.id,
    required this.value,
    required this.x,
    required this.y,
    this.isNew = false,
    this.isMerged = false,
  });

  /// 创建副本并更新位置
  Tile copyWith({int? x, int? y, int? value, bool? isNew, bool? isMerged}) {
    return Tile(
      id: id,
      value: value ?? this.value,
      x: x ?? this.x,
      y: y ?? this.y,
      isNew: isNew ?? this.isNew,
      isMerged: isMerged ?? this.isMerged,
    );
  }

  /// 获取方块颜色
  int get color {
    switch (value) {
      case 2:
        return 0xffeee4da;
      case 4:
        return 0xffede0c8;
      case 8:
        return 0xfff2b179;
      case 16:
        return 0xfff59563;
      case 32:
        return 0xfff67c5f;
      case 64:
        return 0xfff65e3b;
      case 128:
        return 0xffedcf72;
      case 256:
        return 0xffedcc61;
      case 512:
        return 0xffedc850;
      case 1024:
        return 0xffedc53f;
      case 2048:
        return 0xffedc22e;
      default:
        return 0xff3c3a32; // 超过 2048 的颜色
    }
  }

  /// 获取文字颜色
  int get textColor => value <= 4 ? 0xff776e65 : 0xfff9f6f2;

  /// 获取字体大小
  double get fontSize {
    if (value < 100) return 55.0;
    if (value < 1000) return 45.0;
    if (value < 10000) return 35.0;
    return 30.0;
  }
}
