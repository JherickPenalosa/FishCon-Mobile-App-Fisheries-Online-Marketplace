import 'package:flutter/material.dart';

/// Draws a small vector mark without image assets or extra packages.
class FishMarkPainter extends CustomPainter {
  const FishMarkPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    final outlinePaint = Paint()
      ..color = color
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
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(width * 0.79, height * 0.43),
      height * 0.045,
      eyePaint,
    );
  }

  @override
  bool shouldRepaint(covariant FishMarkPainter oldDelegate) {
    return color != oldDelegate.color;
  }
}
