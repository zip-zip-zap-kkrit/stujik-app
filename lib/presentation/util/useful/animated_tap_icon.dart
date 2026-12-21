import 'package:flutter/material.dart';

class AnimatedTapIcon extends StatefulWidget {
  final Widget icon;
  final VoidCallback onTap;
  final EdgeInsetsGeometry padding;
  final double pressedScale;

  const AnimatedTapIcon({
    super.key,
    required this.icon,
    required this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 10.0),
    this.pressedScale = 0.85,
  });

  @override
  State<AnimatedTapIcon> createState() => _AnimatedTapIconState();
}

class _AnimatedTapIconState extends State<AnimatedTapIcon> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior
          .opaque, // Чтобы кликалась вся область с учетом padding
      onTapDown: (_) => setState(() => _scale = widget.pressedScale),
      onTapUp: (_) async {
        widget.onTap();
        await Future.delayed(Duration(milliseconds: 100));
        setState(() => _scale = 1.0);
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: Padding(
        padding: widget.padding,
        child: AnimatedScale(
          curve: Curves.easeOut,
          scale: _scale,
          duration: const Duration(milliseconds: 500),
          child: widget.icon,
        ),
      ),
    );
  }
}
