import 'package:flutter/material.dart';

/// 按压缩放卡片：按下缩小、松开恢复，同时触发 onTap
class PressableCard extends StatefulWidget {
  final VoidCallback onTap;
  final Widget child;

  const PressableCard({
    super.key,
    required this.onTap,
    required this.child,
  });

  @override
  State<PressableCard> createState() => _PressableCardState();
}

class _PressableCardState extends State<PressableCard> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.95),
      onTapUp: (_) {
        setState(() => _scale = 1.0);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        child: widget.child,
      ),
    );
  }
}
