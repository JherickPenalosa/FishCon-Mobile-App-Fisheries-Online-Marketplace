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
    final brand = Semantics(
      label: showTagline
          ? 'FishCon. Fresh Catch, Better Market.'
          : 'FishCon',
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
                painter: const _FishMarkPainter(),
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
                  children: const [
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
                softWrap: false,
              ),
            ],
          ),
          if (showTagline) ...[
            const SizedBox(height: 6),
            const Text(
              'Fresh Catch, Better Market.',
              style: TextStyle(
                fontFamily: 'Roboto',
                color: AppColors.textSecondary,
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
        padding: const EdgeInsets.symmetric(
          horizontal: 6,
          vertical: 8,
        ),
        alignment: Alignment.centerLeft,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: brand,
    );
  }
}

/// Draws a small vector mark without image assets or extra packages.
class _FishMarkPainter extends CustomPainter {
  const _FishMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    final outlinePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = height * 0.07
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final body = Path()
      ..moveTo(width * 0.26, height * 0.5)
      ..cubicTo(
        width * 0.45,
        height * 0.08,
        width * 0.74,
        height * 0.08,
        width * 0.95,
        height * 0.5,
      )
      ..cubicTo(
        width * 0.74,
        height * 0.92,
        width * 0.45,
        height * 0.92,
        width * 0.26,
        height * 0.5,
      )
      ..close();

    final tail = Path()
      ..moveTo(width * 0.26, height * 0.5)
      ..lineTo(width * 0.06, height * 0.22)
      ..lineTo(width * 0.06, height * 0.78)
      ..close();

    canvas.drawPath(body, outlinePaint);
    canvas.drawPath(tail, outlinePaint);

    final eyePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(width * 0.79, height * 0.43),
      height * 0.045,
      eyePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _FishMarkPainter oldDelegate) {
    return false;
  }
}