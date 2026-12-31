import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/workspace_sidebar.dart';

/// Measure the content area after the sidebar has taken its share.
class WorkspaceColumns extends StatelessWidget {
  const WorkspaceColumns({
    super.key,
    required this.children,
    this.allowThree = false,
  });
  final bool allowThree;
  final List<Widget> children;

  static bool desktop(BuildContext context) =>
      context.watch<WorkspaceAppearance?>() != null &&
      MediaQuery.sizeOf(context).width >= 900;

  @override
  Widget build(BuildContext context) {
    final web = desktop(context);
    return LayoutBuilder(
      builder: (context, bounds) {
        const gap = 24.0;
        final split =
            web &&
            bounds.maxWidth >= 820 &&
            MediaQuery.textScalerOf(context).scale(14) <= 19;
        final count = !split
            ? 1
            : allowThree &&
                  bounds.maxWidth >= 1020 &&
                  MediaQuery.textScalerOf(context).scale(14) <= 15
            ? 3
            : 2;
        final width = (bounds.maxWidth - gap * (count - 1)) / count;
        return Wrap(
          spacing: gap,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

/// Keep tabs mounted so searches, drafts and scroll positions survive switches.
class WorkspaceTabs extends StatefulWidget {
  const WorkspaceTabs({super.key, required this.index, required this.children});
  final int index;
  final List<Widget> children;
  @override
  State<WorkspaceTabs> createState() => _WorkspaceTabsState();
}

class _WorkspaceTabsState extends State<WorkspaceTabs>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
    value: 1,
  );
  @override
  void didUpdateWidget(WorkspaceTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index != oldWidget.index) _fade.forward(from: .65);
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: !MediaQuery.disableAnimationsOf(context)
        ? _fade
        : const AlwaysStoppedAnimation(1.0),
    child: IndexedStack(index: widget.index, children: widget.children),
  );
}
