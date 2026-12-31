import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class WorkspaceEmptyState extends StatelessWidget {
  const WorkspaceEmptyState({
    super.key,
    required this.title,
    required this.icon,
    required this.message,
    required this.action,
    required this.onPressed,
  });
  final IconData icon;
  final String title, message, action;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final colors = context.fishColors;
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 18),
      padding: compact
          ? const EdgeInsets.all(18)
          : const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
      decoration: BoxDecoration(
        color: colors.light ? colors.surface : const Color(0xff11293b),
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: compact ? 22 : 42,
            backgroundColor: colors.selectedBackground,
            child: Icon(icon, color: colors.primary, size: compact ? 24 : 40),
          ),
          SizedBox(width: compact ? 12 : 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: compact ? 18 : 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: TextStyle(color: colors.textSecondary, height: 1.5),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onPressed,
                  label: Text(action),
                  icon: const Icon(Icons.arrow_forward, size: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
