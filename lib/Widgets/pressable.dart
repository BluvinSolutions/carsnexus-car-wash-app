import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:voyzo/Theme/colors.dart';

/// A small wrapper that provides press scale feedback and optional ripple.
/// Does not alter child's onTap handlers (uses translucent hit testing).
class Pressable extends StatefulWidget {
  final Widget child;
  final BorderRadius? borderRadius;
  final Color? splashColor;

  const Pressable({super.key, required this.child, this.borderRadius, this.splashColor});

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with SingleTickerProviderStateMixin {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails _) {
    setState(() => _scale = 0.97);
  }

  void _onTapUp(TapUpDetails _) {
    setState(() => _scale = 1.0);
  }

  void _onTapCancel() {
    setState(() => _scale = 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _scale,
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(borderRadius: widget.borderRadius),
            child: InkWell(
              borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
              splashColor: widget.splashColor ?? AppColors.primary.withOpacity(0.06),
              onTap: null, // do not intercept taps - child handles them
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
