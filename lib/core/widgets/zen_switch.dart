import 'package:flutter/material.dart';
import '../theme/zen_design_tokens.dart';
import '../theme/zen_spacing.dart';
import '../utils/animations.dart';
import '../utils/haptics.dart';

class ZenSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const ZenSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final reduceMotion = ZenAnimations.shouldReduceMotion(context);
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 180);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        ZenHaptics.selection();
        onChanged(!value);
      },
      child: AnimatedContainer(
        duration: duration,
        curve: ZenAnimations.easeOutEditorial,
        width: 46,
        height: 26,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? tokens.primary : tokens.surfaceVariant,
          borderRadius: ZenRadii.fullRadius,
          border: Border.all(
            color: value ? tokens.primary : tokens.borderStrong,
            width: 1.0,
          ),
        ),
        child: AnimatedAlign(
          duration: duration,
          curve: ZenAnimations.easeOutEditorial,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: value ? tokens.background : tokens.textSecondary,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
