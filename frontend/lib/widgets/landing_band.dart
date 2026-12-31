import '../constants/app_colors.dart';

import 'package:flutter/material.dart';
import 'package:mobile/app/workspace_sidebar.dart';

class LandingBand extends StatelessWidget {
  const LandingBand({super.key, required this.builder});
  final Widget Function(bool wide) builder;
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return DecoratedBox(
      decoration: WorkspaceAppearance.background(context.landing.light),
      child: Stack(
        children: [
          const ShoreFade(top: true),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: width >= 1200
                  ? 48
                  : width >= 600
                  ? 32
                  : 20,
              vertical: width >= 900 ? 60 : 40,
            ),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: LayoutBuilder(
                  builder: (context, box) => builder(
                    box.maxWidth >=
                        880 * MediaQuery.textScalerOf(context).scale(16) / 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Match both sides of the seam between the hero photo and the wave pattern.
class ShoreFade extends StatelessWidget {
  const ShoreFade({super.key, required this.top});
  final bool top;
  @override
  Widget build(BuildContext context) => Positioned(
    left: 0,
    right: 0,
    top: top ? 0 : null,
    bottom: top ? null : 0,
    height: top ? 58 : 126,
    child: IgnorePointer(
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => LinearGradient(
          begin: top ? Alignment.topCenter : Alignment.bottomCenter,
          end: top ? Alignment.bottomCenter : Alignment.topCenter,
          colors: const [Colors.white, Colors.transparent],
        ).createShader(rect),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [context.landing.shore, context.landing.sea],
            ),
          ),
        ),
      ),
    ),
  );
}
