import 'dart:math';
import 'package:flutter/material.dart';
import '../models/drawing_data.dart';

class DrawingPainter extends CustomPainter {
  final List<DrawingStroke> strokes;
  final List<ShapeAnnotation> shapes;
  final List<TextAnnotation> texts;
  final DrawingStroke? activeStroke;
  final ShapeAnnotation? activeShape;
  final int? selectedTextIndex;

  DrawingPainter({
    required this.strokes,
    required this.shapes,
    required this.texts,
    this.activeStroke,
    this.activeShape,
    this.selectedTextIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 绘制所有已完成的笔触
    for (final stroke in strokes) {
      _drawStroke(canvas, stroke);
    }

    // 绘制正在画的笔触
    if (activeStroke != null) {
      _drawStroke(canvas, activeStroke!);
    }

    // 绘制所有已完成的形状
    for (final shape in shapes) {
      _drawShape(canvas, shape);
    }

    // 绘制正在画的形状
    if (activeShape != null) {
      _drawShape(canvas, activeShape!);
    }

    // 绘制文字标注
    for (int i = 0; i < texts.length; i++) {
      _drawText(canvas, texts[i]);
      // 选中的文字画虚线边框
      if (i == selectedTextIndex) {
        _drawTextSelection(canvas, texts[i]);
      }
    }
  }

  void _drawStroke(Canvas canvas, DrawingStroke stroke) {
    if (stroke.points.isEmpty) return;

    final paint = Paint()
      ..color = stroke.color
      ..strokeWidth = stroke.strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    if (stroke.tool == DrawTool.eraser) {
      paint.blendMode = BlendMode.clear;
    }

    if (stroke.points.length == 1) {
      // 单点画一个圆点
      paint.style = PaintingStyle.fill;
      canvas.drawCircle(stroke.points.first, stroke.strokeWidth / 2, paint);
      return;
    }

    final path = Path();
    path.moveTo(stroke.points.first.dx, stroke.points.first.dy);
    for (int i = 1; i < stroke.points.length; i++) {
      final prev = stroke.points[i - 1];
      final curr = stroke.points[i];
      // 用二次贝塞尔曲线平滑连接
      final mid = Offset((prev.dx + curr.dx) / 2, (prev.dy + curr.dy) / 2);
      path.quadraticBezierTo(prev.dx, prev.dy, mid.dx, mid.dy);
    }
    // 画到最后一个点
    final last = stroke.points.last;
    path.lineTo(last.dx, last.dy);

    canvas.drawPath(path, paint);
  }

  void _drawShape(Canvas canvas, ShapeAnnotation shape) {
    final paint = Paint()
      ..color = shape.color
      ..strokeWidth = shape.strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    switch (shape.type) {
      case ShapeType.rect:
        final rect = Rect.fromPoints(shape.start, shape.end);
        canvas.drawRect(rect, paint);
        break;

      case ShapeType.circle:
        final rect = Rect.fromPoints(shape.start, shape.end);
        canvas.drawOval(rect, paint);
        break;

      case ShapeType.arrow:
        _drawArrow(canvas, shape.start, shape.end, paint);
        break;
    }
  }

  void _drawArrow(Canvas canvas, Offset start, Offset end, Paint paint) {
    // 画线
    canvas.drawLine(start, end, paint);

    // 画箭头头部
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final angle = atan2(dy, dx);
    const arrowAngle = pi / 6; // 30度
    final arrowLength = max(paint.strokeWidth * 4, 16.0);

    final path = Path();
    path.moveTo(end.dx, end.dy);
    path.lineTo(
      end.dx - arrowLength * cos(angle - arrowAngle),
      end.dy - arrowLength * sin(angle - arrowAngle),
    );
    path.moveTo(end.dx, end.dy);
    path.lineTo(
      end.dx - arrowLength * cos(angle + arrowAngle),
      end.dy - arrowLength * sin(angle + arrowAngle),
    );
    canvas.drawPath(path, paint);
  }

  void _drawTextSelection(Canvas canvas, TextAnnotation text) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text.text,
        style: TextStyle(
          fontSize: text.fontSize,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    final rect = Rect.fromLTWH(
      text.position.dx - 6,
      text.position.dy - 6,
      textPainter.width + 12,
      textPainter.height + 12,
    );

    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // 绘制虚线边框
    _drawDashedRect(canvas, rect, paint);
  }

  void _drawDashedRect(Canvas canvas, Rect rect, Paint paint) {
    const dashWidth = 6.0;
    const dashSpace = 4.0;
    final path = Path();

    // 上边
    double x = rect.left;
    while (x < rect.right) {
      path.moveTo(x, rect.top);
      path.lineTo(x + dashWidth, rect.top);
      x += dashWidth + dashSpace;
    }
    // 下边
    x = rect.left;
    while (x < rect.right) {
      path.moveTo(x, rect.bottom);
      path.lineTo(x + dashWidth, rect.bottom);
      x += dashWidth + dashSpace;
    }
    // 左边
    double y = rect.top;
    while (y < rect.bottom) {
      path.moveTo(rect.left, y);
      path.lineTo(rect.left, y + dashWidth);
      y += dashWidth + dashSpace;
    }
    // 右边
    y = rect.top;
    while (y < rect.bottom) {
      path.moveTo(rect.right, y);
      path.lineTo(rect.right, y + dashWidth);
      y += dashWidth + dashSpace;
    }

    canvas.drawPath(path, paint);
  }

  void _drawText(Canvas canvas, TextAnnotation text) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text.text,
        style: TextStyle(
          color: text.color,
          fontSize: text.fontSize,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(color: Colors.black54, blurRadius: 3, offset: Offset(1, 1)),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, text.position);
  }

  @override
  bool shouldRepaint(covariant DrawingPainter oldDelegate) =>
      strokes != oldDelegate.strokes ||
      shapes != oldDelegate.shapes ||
      texts != oldDelegate.texts ||
      activeStroke != oldDelegate.activeStroke ||
      activeShape != oldDelegate.activeShape ||
      selectedTextIndex != oldDelegate.selectedTextIndex;
}
