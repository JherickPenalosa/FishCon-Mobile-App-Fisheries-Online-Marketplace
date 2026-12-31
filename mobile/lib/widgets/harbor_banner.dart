import 'package:flutter/material.dart';

/// The page title stays in the toolbar. This section introduces the task.
class HarborBanner extends StatelessWidget {
  const HarborBanner({
    super.key,
    required this.heading,
    required this.description,
    required this.symbol,
    required this.actions,
    this.leading,
  });

  final Widget? leading;
  final String heading, description;
  final IconData symbol;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final light = Theme.of(context).brightness == Brightness.light;
    final ink = light ? const Color(0xff093651) : Colors.white;
    final accent = light ? const Color(0xff006585) : const Color(0xff74e3e4);
    final phone = MediaQuery.sizeOf(context).width < 720;
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: EdgeInsets.all(phone ? 16 : 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: light
              ? const [Color(0xffe5f9f6), Color(0xffb4e9ea), Color(0xff99d7ec)]
              : const [Color(0xff0d4553), Color(0xff10394e), Color(0xff102e46)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, bounds) {
          final small =
              bounds.maxWidth < 720 ||
              MediaQuery.textScalerOf(context).scale(14) > 18;
          final compact = bounds.maxWidth < 480;
          final illustration = ExcludeSemantics(
            child: SizedBox(
              width: compact
                  ? 84
                  : small
                  ? 128
                  : 210,
              child: FittedBox(
                child: CustomPaint(
                  painter: _FishingBoat(light),
                  child: SizedBox(
                    width: 210,
                    height: 120,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 102,
                          top: 45,
                          child: Icon(
                            symbol,
                            size: 29,
                            color: const Color(0xff07516b),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          final buttons = FilledButtonTheme(
            data: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: light ? Colors.white : const Color(0xff06334b),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 16),
                minimumSize: Size(0, compact ? 44 : 40),
              ),
            ),
            child: OutlinedButtonTheme(
              data: OutlinedButtonThemeData(
                style: OutlinedButton.styleFrom(
                  foregroundColor: ink,
                  side: BorderSide(color: ink.withValues(alpha: .45)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 16),
                  minimumSize: Size(0, compact ? 44 : 40),
                ),
              ),
              child: Wrap(spacing: 10, runSpacing: 8, children: actions),
            ),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (leading != null) ...[
                    leading!,
                    SizedBox(width: compact ? 12 : 20),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            heading,
                            style: TextStyle(
                              color: ink,
                              fontSize: compact ? 20 : 25,
                              height: 1.15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          description,
                          style: TextStyle(
                            color: light
                                ? const Color(0xff255266)
                                : const Color(0xffcde9ef),
                            height: 1.4,
                            fontSize: compact ? 13 : 14,
                          ),
                        ),
                        if (!compact && actions.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          buttons,
                        ],
                      ],
                    ),
                  ),
                  if ((!compact && (leading == null || !small)) ||
                      (compact &&
                          bounds.maxWidth >= 265 &&
                          leading == null &&
                          MediaQuery.textScalerOf(context).scale(14) < 19)) ...[
                    const SizedBox(width: 10),
                    illustration,
                  ],
                ],
              ),
              if (compact && actions.isNotEmpty) ...[
                const SizedBox(height: 10),
                buttons,
              ],
            ],
          );
        },
      ),
    );
  }
}

/// A small illustrated outrigger with the page emblem printed on its sail.
class _FishingBoat extends CustomPainter {
  const _FishingBoat(this.light);
  final bool light;
  @override
  void paint(Canvas canvas, Size size) {
    const navy = Color(0xff07364c),
        cream = Color(0xfffffae9),
        teal = Color(0xff19bcb6),
        coral = Color(0xffff7956);
    final water = light ? const Color(0xff138da9) : const Color(0xff66dce4);
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void fill(Path path, Color color) => canvas.drawPath(
      path,
      paint
        ..style = PaintingStyle.fill
        ..color = color,
    );
    void line(
      double x,
      double y,
      double endX,
      double endY,
      Color color, [
      double width = 2,
    ]) => canvas.drawLine(
      Offset(x, y),
      Offset(endX, endY),
      paint
        ..color = color
        ..strokeWidth = width
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(
      const Offset(147, 52),
      37,
      paint..color = const Color(0xffffcd68),
    );
    for (final bird in const [
      Offset(25, 40),
      Offset(54, 22),
      Offset(178, 17),
    ]) {
      final x = bird.dx, y = bird.dy;
      canvas.drawPath(
        Path()
          ..moveTo(x - 8, y)
          ..quadraticBezierTo(x - 3, y, x, y + 5)
          ..quadraticBezierTo(x + 3, y, x + 8, y - 1),
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.3
          ..color = (light ? navy : cream),
      );
    }
    for (final i in [0, 1, 2]) {
      final y = 94.0 + i * 8;
      line(10 + i * 18, y, 188 - i * 12, y, water, 3);
      line(196 - i * 12, y, 202 - i * 12, y, water, 3);
    }
    line(96, 8, 96, 88, navy, 4);
    fill(
      Path()
        ..moveTo(94, 7)
        ..lineTo(67, 11)
        ..lineTo(94, 19)
        ..close(),
      coral,
    );
    fill(
      Path()
        ..moveTo(89, 24)
        ..lineTo(89, 77)
        ..lineTo(38, 77)
        ..quadraticBezierTo(73, 54, 89, 24),
      teal,
    );
    fill(
      Path()
        ..moveTo(89, 56)
        ..lineTo(89, 64)
        ..lineTo(57, 64)
        ..lineTo(66, 56)
        ..close(),
      cream,
    );
    fill(
      Path()
        ..moveTo(100, 12)
        ..quadraticBezierTo(145, 37, 153, 78)
        ..lineTo(100, 78)
        ..close(),
      cream,
    );
    fill(
      Path()
        ..moveTo(100, 12)
        ..quadraticBezierTo(145, 37, 153, 78)
        ..lineTo(143, 78)
        ..quadraticBezierTo(138, 44, 100, 12),
      const Color(0xffffab58),
    );
    fill(
      Path()
        ..moveTo(31, 82)
        ..lineTo(175, 82)
        ..lineTo(153, 102)
        ..lineTo(58, 102)
        ..close(),
      navy,
    );
    fill(
      Path()
        ..moveTo(31, 82)
        ..lineTo(175, 82)
        ..lineTo(165, 91)
        ..lineTo(43, 91)
        ..close(),
      coral,
    );
    line(32, 82, 174, 82, cream, 3);
    line(60, 93, 48, 104, cream);
    line(118, 93, 106, 104, cream);
    line(32, 105, 137, 105, navy, 5);
    line(32, 103, 137, 103, teal, 3);
    line(80, 116, 118, 116, water, 3);
  }

  @override
  bool shouldRepaint(_FishingBoat old) => old.light != light;
}
