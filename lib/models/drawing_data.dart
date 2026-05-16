import 'dart:ui';

// 绘图工具类型
enum DrawTool { pen, arrow, rect, circle, text, eraser }

// 画笔笔触
class DrawingStroke {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;
  final DrawTool tool;

  DrawingStroke({
    required this.points,
    required this.color,
    required this.strokeWidth,
    this.tool = DrawTool.pen,
  });
}

// 文字标注
class TextAnnotation {
  Offset position;
  String text;
  Color color;
  double fontSize;

  TextAnnotation({
    required this.position,
    required this.text,
    this.color = const Color(0xFFFFFFFF),
    this.fontSize = 18,
  });
}

// 形状类型
enum ShapeType { rect, circle, arrow }

// 形状标注
class ShapeAnnotation {
  final ShapeType type;
  final Offset start;
  final Offset end;
  final Color color;
  final double strokeWidth;

  ShapeAnnotation({
    required this.type,
    required this.start,
    required this.end,
    required this.color,
    required this.strokeWidth,
  });
}
