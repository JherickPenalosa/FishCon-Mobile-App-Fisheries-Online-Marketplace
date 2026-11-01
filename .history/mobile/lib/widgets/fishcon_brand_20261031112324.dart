import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Displays FishCon's text branding consistently across screens.
class FishConBrand extends StatelessWidget {
  const FishConBrand({
    super.key,
    this.fontSize = 42,
    this.taglineFontSize = 14,
    this.showTagline = true,
    this.alignment = CrossAxisAlignment.center,
  });

  final double fontSize;
  final double taglineFontSize;
  final bool showTagline;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final textAlign = switch (alignment) {
      CrossAxisAlignment.start => TextAlign.start,
      CrossAxisAlignment.end => TextAlign.end,
      _ => TextAlign.center,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment,
      children: [
        Semantics(
          label: 'FishCon',
          excludeSemantics: true,
          child: Text.rich(
            const TextSpan(
              children: [
                TextSpan(
                  text: 'Fish',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                  ),
                ),
                TextSpan(
                  text: 'Con',
                  style: TextStyle(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            textAlign: textAlign,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: -1,
              height: 1.2,
            ),
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 8),
          Text(
            'Fresh Catch, Better Market',
            textAlign: textAlign,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: taglineFontSize,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ],
    );
  }
}