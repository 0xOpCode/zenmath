import 'package:flutter/material.dart';
import '../theme/zen_design_tokens.dart';
import '../theme/zen_spacing.dart';
import '../theme/zen_typography.dart';
import '../utils/animations.dart';
import '../utils/haptics.dart';

class ZenChipRow<T> extends StatelessWidget {
  final T value;
  final List<T> options;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onChanged;

  const ZenChipRow({
    super.key,
    required this.value,
    required this.options,
    required this.labelBuilder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final reduceMotion = ZenAnimations.shouldReduceMotion(context);
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 160);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final isSelected = option == value;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (!isSelected) {
              ZenHaptics.selection();
              onChanged(option);
            }
          },
          child: AnimatedContainer(
            duration: duration,
            curve: ZenAnimations.easeOutEditorial,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: isSelected ? tokens.bandBackground : tokens.surfaceWarm,
              borderRadius: ZenRadii.smRadius,
              border: Border.all(
                color: isSelected ? tokens.bandBackground : tokens.border,
                width: 1.0,
              ),
            ),
            child: Text(
              labelBuilder(option),
              style: ZenTypography.tabular(
                Theme.of(context).textTheme.bodyMedium!.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? tokens.bandText : tokens.textPrimary,
                    ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
