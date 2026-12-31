import 'package:mobile/widgets/fish_mark.dart';
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// FishCon's reusable wordmark for navigation and authentication forms.
class FishConBrand extends StatelessWidget {
  const FishConBrand({
    super.key,
    this.fontSize = 28,
    this.showTagline = false,
    this.onTap,
  }) : assert(fontSize > 0);

  final double fontSize;
  final bool showTagline;

  /// Supply a callback when the brand should return visitors to Home.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final light = Theme.of(context).brightness == Brightness.light;
    final brand = Semantics(
      label: showTagline ? 'FishCon. Fresh Catch, Better Market.' : 'FishCon',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(
                size: Size(fontSize * 1.5, fontSize),
                painter: const FishMarkPainter(AppColors.primary),
              ),
              SizedBox(width: fontSize * 0.25),
              Text.rich(
                TextSpan(
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: fontSize,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    letterSpacing: -0.5,
                  ),
                  children: [
                    TextSpan(
                      text: 'Fish',
                      style: TextStyle(
                        color: light
                            ? const Color(0xff12344a)
                            : AppColors.textPrimary,
                      ),
                    ),
                    TextSpan(
                      text: 'Con',
                      style: TextStyle(
                        color: light
                            ? const Color(0xff007696)
                            : AppColors.primary,
                      ),
                    ),
                  ],
                ),
                softWrap: false,
              ),
            ],
          ),
          if (showTagline) ...[
            const SizedBox(height: 6),
            Text(
              'Fresh Catch, Better Market.',
              style: TextStyle(
                fontFamily: 'Roboto',
                color: context.landing.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) {
      return brand;
    }

    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        alignment: Alignment.centerLeft,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: brand,
    );
  }
}
