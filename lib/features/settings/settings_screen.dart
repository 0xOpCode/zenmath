import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/zen_design_tokens.dart';
import '../../core/theme/zen_spacing.dart';
import '../../core/theme/zen_typography.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/zen_bottom_sheet.dart';
import '../../core/widgets/zen_button.dart';
import '../../core/widgets/zen_card.dart';
import '../../core/widgets/zen_chip_row.dart';
import '../../core/widgets/zen_segmented_control.dart';
import '../../core/widgets/zen_switch.dart';
import '../../core/widgets/zen_toast.dart';
import '../../providers/progress_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final themeMode = ref.watch(themeModeProvider);
    final settings = ref.watch(settingsProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                ZenSpacing.xl,
                ZenSpacing.lg,
                ZenSpacing.xl,
                ZenSpacing.huge,
              ),
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        ZenHaptics.light();
                        context.pop();
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: tokens.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: tokens.border, width: 1),
                        ),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: tokens.textPrimary,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: ZenSpacing.md),
                    Text(
                      'PREFERENCES',
                      style: ZenTypography.monoEyebrow(tokens.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: ZenSpacing.sm),
                Text(
                  'Settings',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: tokens.textPrimary,
                      ),
                ),
                const SizedBox(height: ZenSpacing.xxl),

                // APPEARANCE
                _sectionEyebrow(tokens, 'APPEARANCE'),
                ZenCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ZenSpacing.lg,
                    vertical: ZenSpacing.xs,
                  ),
                  child: _SwitchRow(
                    title: 'Dark Mode',
                    subtitle: isDark ? 'Warm Charcoal' : 'Warm Paper',
                    value: isDark,
                    onChanged: (_) =>
                        ref.read(themeModeProvider.notifier).toggleTheme(),
                  ),
                ),

                const SizedBox(height: ZenSpacing.xxl),

                // PRACTICE DEFAULTS
                _sectionEyebrow(tokens, 'PRACTICE DEFAULTS'),
                ZenCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ZenSpacing.lg,
                    vertical: ZenSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Default Difficulty',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: tokens.textPrimary,
                            ),
                      ),
                      const SizedBox(height: ZenSpacing.xs),
                      Text(
                        'Used for quick start and sprints',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: tokens.textSecondary,
                            ),
                      ),
                      const SizedBox(height: ZenSpacing.md),
                      ZenSegmentedControl<String>(
                        groupValue: settings.defaultDifficulty,
                        values: const ['easy', 'medium', 'hard'],
                        labels: const ['Easy', 'Medium', 'Hard'],
                        onValueChanged: (v) => ref
                            .read(settingsProvider.notifier)
                            .updateDifficulty(v),
                      ),
                      const SizedBox(height: ZenSpacing.lg),
                      Divider(height: 1, thickness: 1, color: tokens.border),
                      const SizedBox(height: ZenSpacing.lg),
                      _ChipRowSetting<int>(
                        title: 'Questions per Session',
                        value: settings.questionCount,
                        options: const [10, 15, 20],
                        labelBuilder: (v) => '$v',
                        onChanged: (v) => ref
                            .read(settingsProvider.notifier)
                            .updateQuestionCount(v),
                      ),
                      const SizedBox(height: ZenSpacing.lg),
                      Divider(height: 1, thickness: 1, color: tokens.border),
                      const SizedBox(height: ZenSpacing.lg),
                      _ChipRowSetting<int>(
                        title: 'Daily Goal',
                        subtitle: 'Questions per day',
                        value: settings.dailyGoal,
                        options: const [10, 20, 30, 50],
                        labelBuilder: (v) => '$v Q',
                        onChanged: (v) => ref
                            .read(settingsProvider.notifier)
                            .updateDailyGoal(v),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: ZenSpacing.xxl),

                // ACCESSIBILITY & FEEDBACK
                _sectionEyebrow(tokens, 'ACCESSIBILITY & FEEDBACK'),
                ZenCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ZenSpacing.lg,
                    vertical: ZenSpacing.xs,
                  ),
                  child: Column(
                    children: [
                      _SwitchRow(
                        title: 'Auto-Advance on Correct',
                        subtitle: 'Next question automatically',
                        value: settings.autoAdvanceOnCorrect,
                        onChanged: (v) => ref
                            .read(settingsProvider.notifier)
                            .toggleAutoAdvance(v),
                      ),
                      Divider(height: 1, thickness: 1, color: tokens.border),
                      _SwitchRow(
                        title: 'Haptic Feedback',
                        subtitle: 'Vibrate on key press',
                        value: settings.hapticsEnabled,
                        onChanged: (v) => ref
                            .read(settingsProvider.notifier)
                            .toggleHaptics(v),
                      ),
                      Divider(height: 1, thickness: 1, color: tokens.border),
                      _SwitchRow(
                        title: 'Animations',
                        subtitle: 'Reduce screen transitions',
                        value: settings.animationsEnabled,
                        onChanged: (v) => ref
                            .read(settingsProvider.notifier)
                            .toggleAnimations(v),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: ZenSpacing.xxl),

                // DATA & ABOUT
                _sectionEyebrow(tokens, 'DATA & ABOUT'),
                ZenCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ZenSpacing.lg,
                    vertical: ZenSpacing.xs,
                  ),
                  child: Column(
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _confirmReset(context, ref, tokens),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: ZenSpacing.md,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Reset Local Progress',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(color: tokens.error),
                                    ),
                                    const SizedBox(height: ZenSpacing.xxs),
                                    Text(
                                      'Erase all sessions, streaks, and topic stats',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: tokens.textSecondary,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: tokens.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Divider(height: 1, thickness: 1, color: tokens.border),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: ZenSpacing.md,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Version',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: tokens.textPrimary),
                            ),
                            const SizedBox(width: ZenSpacing.md),
                            Flexible(
                              child: Text(
                                '1.0.6 · Offline',
                                textAlign: TextAlign.right,
                                overflow: TextOverflow.ellipsis,
                                style: ZenTypography.monoEyebrow(
                                  tokens.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionEyebrow(ZenDesignTokens tokens, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: ZenSpacing.sm),
      child: Text(
        title,
        style: ZenTypography.monoEyebrow(tokens.textSecondary),
      ),
    );
  }

  void _confirmReset(
    BuildContext context,
    WidgetRef ref,
    ZenDesignTokens tokens,
  ) {
    ZenBottomSheet.show(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CLEAR LOCAL DATA',
            style: ZenTypography.monoEyebrow(tokens.textSecondary),
          ),
          const SizedBox(height: ZenSpacing.xs),
          Text(
            'Reset all progress?',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: tokens.textPrimary,
                ),
          ),
          const SizedBox(height: ZenSpacing.sm),
          Text(
            'This permanently removes your session history, daily streaks, and topic mastery from this device.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tokens.textSecondary,
                ),
          ),
          const SizedBox(height: ZenSpacing.xl),
          Row(
            children: [
              Expanded(
                child: ZenButton(
                  label: 'Cancel',
                  variant: ZenButtonVariant.secondary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: ZenSpacing.md),
              Expanded(
                child: ZenButton(
                  label: 'Reset Data',
                  onPressed: () async {
                    await ref.read(progressProvider).clearAllData();
                    if (context.mounted) {
                      Navigator.of(context).pop();
                      ZenToast.show(context, 'Local progress cleared');
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ZenSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: tokens.textPrimary,
                      ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: ZenSpacing.xxs),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: tokens.textSecondary,
                        ),
                  ),
                ],
              ],
            ),
          ),
          ZenSwitch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _ChipRowSetting<T> extends StatelessWidget {
  final String title;
  final String? subtitle;
  final T value;
  final List<T> options;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onChanged;

  const _ChipRowSetting({
    required this.title,
    this.subtitle,
    required this.value,
    required this.options,
    required this.labelBuilder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: tokens.textPrimary,
              ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: ZenSpacing.xxs),
          Text(
            subtitle!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tokens.textSecondary,
                ),
          ),
        ],
        const SizedBox(height: ZenSpacing.md),
        ZenChipRow<T>(
          value: value,
          options: options,
          labelBuilder: labelBuilder,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
