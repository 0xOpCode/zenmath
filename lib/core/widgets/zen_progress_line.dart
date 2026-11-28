import 'package:flutter/material.dart';
import '../theme/zen_design_tokens.dart';
import '../utils/animations.dart';

class ZenProgressLine extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final double height;
  final Color? color;
  final Color? trackColor;

  const ZenProgressLine({
    super.key,
    required this.progress,
    this.height = 2.0,
    this.color,
    this.trackColor,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final clamped = progress.clamp(0.0, 1.0);
    final reduceMotion = ZenAnimations.shouldReduceMotion(context);

    return Container(
      height: height,
      width: double.infinity,
      color: trackColor ?? tokens.border,
      alignment: Alignment.centerLeft,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return AnimatedContainer(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 250),
            curve: ZenAnimations.easeOutEditorial,
            height: height,
            width: constraints.maxWidth * clamped,
            color: color ?? tokens.primary,
          );
        },
      ),
    );
  }
}
