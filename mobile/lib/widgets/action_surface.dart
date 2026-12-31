import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'workspace_columns.dart';

/// Consistent pointer and keyboard feedback for clickable listing cards.
class ActionSurface extends StatefulWidget {
  const ActionSurface({
    super.key,
    required this.onTap,
    required this.child,
    this.radius = 16,
  });
  final VoidCallback onTap;
  final Widget child;
  final double radius;
  @override
  State<ActionSurface> createState() => _ActionSurfaceState();
}

class _ActionSurfaceState extends State<ActionSurface> {
  bool hovered = false, focused = false;
  @override
  Widget build(BuildContext context) {
    final desktop = WorkspaceColumns.desktop(context);
    final active = desktop && (hovered || focused);
    final c = context.fishColors;
    final highlight = c.light ? c.primary : const Color(0xff69dedf);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160);
    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, active ? -2 : 0, 0),
      child: Material(
        clipBehavior: Clip.antiAlias,
        animationDuration: duration,
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(widget.radius),
          side: BorderSide(
            color: active ? highlight : c.border,
            width: active ? 1.6 : 1,
          ),
        ),
        child: InkWell(
          onTap: widget.onTap,
          onHover: (value) => setState(() => hovered = value),
          onFocusChange: (value) => setState(() => focused = value),
          hoverColor: highlight.withValues(alpha: .08),
          focusColor: highlight.withValues(alpha: .13),
          child: widget.child,
        ),
      ),
    );
  }
}
