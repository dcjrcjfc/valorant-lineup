import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../models/drawing_data.dart';
import '../utils/constants.dart';
import 'drawing_painter.dart';

class ImageEditorScreen extends StatefulWidget {
  final Uint8List imageBytes;

  const ImageEditorScreen({super.key, required this.imageBytes});

  @override
  State<ImageEditorScreen> createState() => _ImageEditorScreenState();
}

class _ImageEditorScreenState extends State<ImageEditorScreen> {
  // 绘图数据
  final List<DrawingStroke> _strokes = [];
  final List<ShapeAnnotation> _shapes = [];
  final List<TextAnnotation> _texts = [];

  // 当前正在画的
  DrawingStroke? _activeStroke;
  ShapeAnnotation? _activeShape;

  // 工具状态
  DrawTool _currentTool = DrawTool.pen;
  Color _currentColor = Colors.red;
  double _currentStrokeWidth = 4.0;
  double _currentFontSize = 20.0; // 文字大小独立于线宽

  // 选中的文字（可拖动）
  int? _selectedTextIndex;

  // 图片尺寸（用于坐标映射）
  ui.Image? _uiImage;
  Size _canvasSize = Size.zero;

  // 撤销栈（存储实际添加的项，撤销时从列表末尾移除）
  final List<_HistoryType> _history = [];

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    final codec = await ui.instantiateImageCodec(widget.imageBytes);
    final frame = await codec.getNextFrame();
    setState(() => _uiImage = frame.image);
  }

  // 检查点击位置是否在某个文字标注上
  int? _hitTestText(Offset pos) {
    for (int i = _texts.length - 1; i >= 0; i--) {
      final t = _texts[i];
      // 粗略判断：文字区域（向右向下扩展）
      final rect = Rect.fromLTWH(
        t.position.dx - 8,
        t.position.dy - 8,
        t.text.length * t.fontSize * 0.6 + 16,
        t.fontSize + 16,
      );
      if (rect.contains(pos)) return i;
    }
    return null;
  }

  // 手势开始
  void _onPanStart(DragStartDetails details) {
    final pos = details.localPosition;

    if (_currentTool == DrawTool.text) {
      // 先检查是否点到了已有文字
      final hitIndex = _hitTestText(pos);
      if (hitIndex != null) {
        setState(() => _selectedTextIndex = hitIndex);
        return;
      }
      // 点了空白区域，取消选中，弹出输入框
      setState(() => _selectedTextIndex = null);
      _showTextInput(pos);
      return;
    }

    if (_currentTool == DrawTool.pen || _currentTool == DrawTool.eraser) {
      _activeStroke = DrawingStroke(
        points: [pos],
        color: _currentTool == DrawTool.eraser ? Colors.transparent : _currentColor,
        strokeWidth: _currentTool == DrawTool.eraser
            ? _currentStrokeWidth * 3
            : _currentStrokeWidth,
        tool: _currentTool,
      );
    } else {
      // 形状工具
      ShapeType type;
      switch (_currentTool) {
        case DrawTool.arrow:
          type = ShapeType.arrow;
          break;
        case DrawTool.rect:
          type = ShapeType.rect;
          break;
        case DrawTool.circle:
          type = ShapeType.circle;
          break;
        default:
          type = ShapeType.rect;
      }
      _activeShape = ShapeAnnotation(
        type: type,
        start: pos,
        end: pos,
        color: _currentColor,
        strokeWidth: _currentStrokeWidth,
      );
    }
    setState(() {});
  }

  // 手势移动
  void _onPanUpdate(DragUpdateDetails details) {
    final pos = details.localPosition;

    // 拖动选中的文字
    if (_currentTool == DrawTool.text && _selectedTextIndex != null) {
      setState(() {
        _texts[_selectedTextIndex!].position = pos;
      });
      return;
    }

    if (_activeStroke != null) {
      _activeStroke = DrawingStroke(
        points: [..._activeStroke!.points, pos],
        color: _activeStroke!.color,
        strokeWidth: _activeStroke!.strokeWidth,
        tool: _activeStroke!.tool,
      );
    } else if (_activeShape != null) {
      _activeShape = ShapeAnnotation(
        type: _activeShape!.type,
        start: _activeShape!.start,
        end: pos,
        color: _activeShape!.color,
        strokeWidth: _activeShape!.strokeWidth,
      );
    }
    setState(() {});
  }

  // 手势结束
  void _onPanEnd(DragEndDetails details) {
    // 文字拖动结束，取消选中
    if (_currentTool == DrawTool.text && _selectedTextIndex != null) {
      setState(() => _selectedTextIndex = null);
      return;
    }

    if (_activeStroke != null) {
      _strokes.add(_activeStroke!);
      _history.add(_HistoryType.stroke);
      _activeStroke = null;
    } else if (_activeShape != null) {
      // 检查是否拖拽了足够距离
      final dx = (_activeShape!.end.dx - _activeShape!.start.dx).abs();
      final dy = (_activeShape!.end.dy - _activeShape!.start.dy).abs();
      if (dx > 5 || dy > 5) {
        _shapes.add(_activeShape!);
        _history.add(_HistoryType.shape);
      }
      _activeShape = null;
    }
    setState(() {});
  }

  // 文字输入
  void _showTextInput(Offset position) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('添加文字', style: TextStyle(color: AppColors.text)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppColors.text),
          decoration: InputDecoration(
            hintText: '输入标注文字',
            hintStyle: const TextStyle(color: AppColors.textSecondary),
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.textSecondary),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                setState(() {
                  _texts.add(TextAnnotation(
                    position: position,
                    text: controller.text,
                    color: _currentColor,
                    fontSize: _currentFontSize,
                  ));
                  _history.add(_HistoryType.text);
                });
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('确定', style: TextStyle(color: AppColors.text)),
          ),
        ],
      ),
    );
  }

  // 撤销（从各列表末尾移除最后添加的项）
  void _undo() {
    if (_history.isEmpty) return;
    final type = _history.removeLast();
    setState(() {
      switch (type) {
        case _HistoryType.stroke:
          if (_strokes.isNotEmpty) _strokes.removeLast();
          break;
        case _HistoryType.shape:
          if (_shapes.isNotEmpty) _shapes.removeLast();
          break;
        case _HistoryType.text:
          if (_texts.isNotEmpty) _texts.removeLast();
          break;
      }
    });
  }

  // 清空
  void _clear() {
    setState(() {
      _strokes.clear();
      _shapes.clear();
      _texts.clear();
      _history.clear();
    });
  }

  // 合成图片并返回
  Future<void> _confirm() async {
    if (_uiImage == null) return;

    final width = _uiImage!.width;
    final height = _uiImage!.height;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // 画原图
    canvas.drawImage(_uiImage!, Offset.zero, Paint());

    // 计算缩放比例（画布坐标 → 图片坐标）
    if (_canvasSize == Size.zero) return;
    final scaleX = width / _canvasSize.width;
    final scaleY = height / _canvasSize.height;

    // 将标注坐标从画布空间转换到图片空间
    final scaledStrokes = _strokes.map((s) => DrawingStroke(
      points: s.points.map((p) => Offset(p.dx * scaleX, p.dy * scaleY)).toList(),
      color: s.color,
      strokeWidth: s.strokeWidth * scaleX,
      tool: s.tool,
    )).toList();

    final scaledShapes = _shapes.map((s) => ShapeAnnotation(
      type: s.type,
      start: Offset(s.start.dx * scaleX, s.start.dy * scaleY),
      end: Offset(s.end.dx * scaleX, s.end.dy * scaleY),
      color: s.color,
      strokeWidth: s.strokeWidth * scaleX,
    )).toList();

    final scaledTexts = _texts.map((t) => TextAnnotation(
      position: Offset(t.position.dx * scaleX, t.position.dy * scaleY),
      text: t.text,
      color: t.color,
      fontSize: t.fontSize * scaleX,
    )).toList();

    // 用图片尺寸绘制标注
    final painter = DrawingPainter(
      strokes: scaledStrokes,
      shapes: scaledShapes,
      texts: scaledTexts,
    );
    final imgSize = Size(width.toDouble(), height.toDouble());
    painter.paint(canvas, imgSize);

    final picture = recorder.endRecording();
    final img = await picture.toImage(width, height);
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);

    if (byteData != null && mounted) {
      Navigator.pop(context, byteData.buffer.asUint8List());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('编辑图片'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.undo), onPressed: _undo, tooltip: '撤销'),
          IconButton(icon: const Icon(Icons.delete_outline), onPressed: _clear, tooltip: '清空'),
          TextButton(
            onPressed: _confirm,
            child: const Text('完成', style: TextStyle(
              color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 16,
            )),
          ),
        ],
      ),
      body: Column(
        children: [
          // 画布区域
          Expanded(
            child: _uiImage == null
                ? const Center(child: CircularProgressIndicator())
                : LayoutBuilder(
                    builder: (context, constraints) {
                      // 计算图片在画布中的实际显示尺寸（保持比例）
                      final imgW = _uiImage!.width.toDouble();
                      final imgH = _uiImage!.height.toDouble();
                      final ratio = imgW / imgH;
                      double displayW = constraints.maxWidth;
                      double displayH = displayW / ratio;
                      if (displayH > constraints.maxHeight) {
                        displayH = constraints.maxHeight;
                        displayW = displayH * ratio;
                      }
                      _canvasSize = Size(displayW, displayH);

                      return Center(
                        child: GestureDetector(
                          onPanStart: _onPanStart,
                          onPanUpdate: _onPanUpdate,
                          onPanEnd: _onPanEnd,
                          child: SizedBox(
                            width: displayW,
                            height: displayH,
                            child: Stack(
                              children: [
                                // 底层：原图
                                Image.memory(
                                  widget.imageBytes,
                                  width: displayW,
                                  height: displayH,
                                  fit: BoxFit.fill,
                                ),
                                // 上层：绘图层
                                CustomPaint(
                                  size: Size(displayW, displayH),
                                  painter: DrawingPainter(
                                    strokes: _strokes,
                                    shapes: _shapes,
                                    texts: _texts,
                                    activeStroke: _activeStroke,
                                    activeShape: _activeShape,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          // 工具栏
          _buildToolbar(),
        ],
      ),
    );
  }

  Widget _buildToolbar() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 工具按钮行
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ToolButton(
                  icon: Icons.edit,
                  label: '画笔',
                  isActive: _currentTool == DrawTool.pen,
                  onTap: () => setState(() => _currentTool = DrawTool.pen),
                ),
                _ToolButton(
                  icon: Icons.arrow_right_alt,
                  label: '箭头',
                  isActive: _currentTool == DrawTool.arrow,
                  onTap: () => setState(() => _currentTool = DrawTool.arrow),
                ),
                _ToolButton(
                  icon: Icons.crop_square,
                  label: '矩形',
                  isActive: _currentTool == DrawTool.rect,
                  onTap: () => setState(() => _currentTool = DrawTool.rect),
                ),
                _ToolButton(
                  icon: Icons.circle_outlined,
                  label: '圆形',
                  isActive: _currentTool == DrawTool.circle,
                  onTap: () => setState(() => _currentTool = DrawTool.circle),
                ),
                _ToolButton(
                  icon: Icons.text_fields,
                  label: '文字',
                  isActive: _currentTool == DrawTool.text,
                  onTap: () => setState(() => _currentTool = DrawTool.text),
                ),
                _ToolButton(
                  icon: Icons.auto_fix_high,
                  label: '橡皮',
                  isActive: _currentTool == DrawTool.eraser,
                  onTap: () => setState(() => _currentTool = DrawTool.eraser),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // 颜色 + 线宽行
            Row(
              children: [
                // 颜色选择
                ...AppColors.drawingColors.map((c) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _currentColor = c),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _currentColor == c ? AppColors.text : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                )),
                const Spacer(),
                // 文字工具显示字号选择，其他工具显示线宽选择
                if (_currentTool == DrawTool.text) ...[
                  const Text('字号：', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ...([14.0, 20.0, 28.0].map((s) => Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _currentFontSize = s),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: _currentFontSize == s ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Center(
                          child: Text('A', style: TextStyle(
                            color: AppColors.text,
                            fontSize: s * 0.5,
                            fontWeight: FontWeight.bold,
                          )),
                        ),
                      ),
                    ),
                  ))),
                ] else ...[
                  const Text('粗细：', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ...([2.0, 4.0, 8.0].map((w) => Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _currentStrokeWidth = w),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: _currentStrokeWidth == w ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Center(
                          child: Container(
                            width: w * 3,
                            height: w * 3,
                            decoration: BoxDecoration(
                              color: AppColors.text,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ))),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// 工具按钮
class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _ToolButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: AppColors.text),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: AppColors.text, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}


// 撤销历史类型
enum _HistoryType { stroke, shape, text }
