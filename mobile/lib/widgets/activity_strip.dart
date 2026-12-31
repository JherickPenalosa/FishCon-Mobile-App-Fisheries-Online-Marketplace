import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Responsive summary of the data in the current workspace.
class ActivityStrip extends StatelessWidget {
  const ActivityStrip(this.items, {super.key});
  final List<(IconData, String, String)> items;

  @override
  Widget build(BuildContext context) {
    final c = context.fishColors;
    return LayoutBuilder(
      builder: (context, bounds) {
        final compact = bounds.maxWidth < 520;
        final gap = compact ? 8.0 : 12.0;
        final minWidth =
            MediaQuery.textScalerOf(context).scale(14) * (compact ? 9 : 14);
        final columns = bounds.maxWidth >= items.length * minWidth
            ? items.length
            : bounds.maxWidth >= 2 * minWidth
            ? 2
            : 1;
        final width = (bounds.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (icon, label, value) in items)
              Container(
                width: width,
                padding: EdgeInsets.all(compact ? 10 : 16),
                decoration: BoxDecoration(
                  color: c.light ? Colors.white : const Color(0xff11293b),
                  border: Border.all(
                    color: c.light ? c.border : const Color(0xff29475b),
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: compact
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(icon, size: 18, color: c.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  value,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.25,
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: c.selectedBackground,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(icon, size: 21, color: c.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  value,
                                  style: TextStyle(
                                    fontSize: 22,
                                    height: 1.2,
                                    fontWeight: FontWeight.w700,
                                    color: c.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
          ],
        );
      },
    );
  }
}
