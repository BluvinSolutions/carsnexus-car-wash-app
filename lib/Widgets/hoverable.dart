import 'package:flutter/material.dart';
import 'package:voyzo/Theme/theme.dart';

/// Hoverable adds mouse hover elevation for desktop/web while remaining
/// inert on mobile platforms.
class Hoverable extends StatefulWidget {
  final Widget child;
  final BorderRadius? borderRadius;
  final List<BoxShadow>? baseShadow;
  final List<BoxShadow>? hoverShadow;

  const Hoverable({super.key, required this.child, this.borderRadius, this.baseShadow, this.hoverShadow});

  @override
  State<Hoverable> createState() => _HoverableState();
}

class _HoverableState extends State<Hoverable> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          boxShadow: _hover ? (widget.hoverShadow ?? AppShadows.shadow3) : (widget.baseShadow ?? AppShadows.shadow1),
          borderRadius: widget.borderRadius,
        ),
        child: widget.child,
      ),
    );
  }
}
