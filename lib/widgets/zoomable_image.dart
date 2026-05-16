import 'package:flutter/material.dart';
import '../utils/constants.dart';

class ZoomableImage extends StatefulWidget {
  final ImageProvider imageProvider;

  const ZoomableImage({super.key, required this.imageProvider});

  @override
  State<ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<ZoomableImage>
    with SingleTickerProviderStateMixin {
  final _controller = TransformationController();
  late final AnimationController _animController;
  Animation<Matrix4>? _currentAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _onDoubleTap() {
    // 双击在 1x 和 2x 之间切换
    final currentScale = _controller.value.getMaxScaleOnAxis();
    final targetScale = currentScale > 1.0 ? 1.0 : 2.0;

    // 移除旧动画的监听器
    _currentAnimation?.removeListener(_onAnimationTick);

    _currentAnimation = Matrix4Tween(
      begin: _controller.value,
      end: Matrix4.diagonal3Values(targetScale, targetScale, 1),
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    ));

    _animController.reset();
    _currentAnimation!.addListener(_onAnimationTick);
    _animController.forward();
  }

  void _onAnimationTick() {
    if (_currentAnimation != null) {
      _controller.value = _currentAnimation!.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: _onDoubleTap,
      child: InteractiveViewer(
        transformationController: _controller,
        minScale: 0.5,
        maxScale: 4.0,
        panEnabled: false,
        scaleEnabled: false,
        child: Image(
          image: widget.imageProvider,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child:
                  Icon(Icons.broken_image, size: 48, color: AppColors.textSecondary),
            );
          },
        ),
      ),
    );
  }
}
