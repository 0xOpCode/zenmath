import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/platform_bridge.dart';
import '../../core/services/update_service.dart';
import '../../core/theme/zen_design_tokens.dart';
import '../../core/theme/zen_spacing.dart';
import '../../core/theme/zen_typography.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/update_prompt_sheet.dart';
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
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _ThemePreviewCard(
                          title: 'Warm Paper',
                          subtitle: 'Light',
                          previewBg: const Color(0xFFFAF9F5),
                          previewInk: const Color(0xFF141413),
                          previewMuted: const Color(0xFF6B6A65),
                          previewBorder: const Color(0xFFE6E4DC),
                          isSelected: !isDark,
                          tokens: tokens,
                          onTap: () {
                            if (isDark) {
                              ZenHaptics.selection();
                              ref.read(themeModeProvider.notifier).toggleTheme();
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: ZenSpacing.md),
                      Expanded(
                        child: _ThemePreviewCard(
                          title: 'Warm Charcoal',
                          subtitle: 'Dark',
                          previewBg: const Color(0xFF141413),
                          previewInk: const Color(0xFFFAF9F5),
                          previewMuted: const Color(0xFFA3A199),
                          previewBorder: const Color(0xFF2B2A27),
                          isSelected: isDark,
                          tokens: tokens,
                          onTap: () {
                            if (!isDark) {
                              ZenHaptics.selection();
                              ref.read(themeModeProvider.notifier).toggleTheme();
                            }
                          },
                        ),
                      ),
                    ],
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
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          ZenHaptics.light();
                          _showAboutSheet(context, tokens);
                        },
                        child: Padding(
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
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        '1.0.11 · Offline',
                                        textAlign: TextAlign.right,
                                        overflow: TextOverflow.ellipsis,
                                        style: ZenTypography.monoEyebrow(
                                          tokens.textSecondary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: ZenSpacing.xs),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: tokens.textSecondary,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: ZenSpacing.xxl),

                // UPDATES
                _sectionEyebrow(tokens, 'UPDATES'),
                ZenCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ZenSpacing.lg,
                    vertical: ZenSpacing.sm,
                  ),
                  child: Column(
                    children: [
                      _SwitchRow(
                        title: 'Auto-Check for Updates',
                        subtitle: 'Check GitHub Releases on launch',
                        value: settings.autoCheckUpdates,
                        tokens: tokens,
                        onChanged: (val) => ref
                            .read(settingsProvider.notifier)
                            .updateAutoCheckUpdates(val),
                      ),
                      Divider(height: 1, color: tokens.border),
                      _SwitchRow(
                        title: 'Silent Auto-Updates (Android 12+)',
                        subtitle: 'Download and install in background',
                        value: settings.silentAutoUpdate,
                        tokens: tokens,
                        onChanged: (val) async {
                          if (!val) {
                            await ref
                                .read(settingsProvider.notifier)
                                .updateSilentAutoUpdate(false);
                            return;
                          }
                          final canInstall =
                              await PlatformBridge.canRequestPackageInstalls();
                          if (!canInstall) {
                            if (context.mounted) {
                              await UpdatePromptSheet.showPermissionSheet(
                                context,
                              );
                            }
                            return;
                          }
                          await ref
                              .read(settingsProvider.notifier)
                              .updateSilentAutoUpdate(true);
                        },
                      ),
                      Divider(height: 1, color: tokens.border),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () async {
                          ZenHaptics.light();
                          try {
                            final info = await PlatformBridge.getAppInfo();
                            final release = await UpdateService.checkForUpdate(
                              currentVersion: info.versionName,
                            );
                            if (!context.mounted) return;
                            if (release != null) {
                              await UpdatePromptSheet.show(
                                context,
                                release: release,
                                ref: ref,
                              );
                            } else {
                              ZenToast.show(
                                context,
                                'You are on the latest version',
                              );
                            }
                          } catch (_) {
                            if (context.mounted) {
                              ZenToast.show(
                                context,
                                'Could not check for updates',
                              );
                            }
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: ZenSpacing.md,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Check for Updates',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(color: tokens.textPrimary),
                              ),
                              const SizedBox(width: ZenSpacing.md),
                              FutureBuilder<
                                  ({
                                    String versionName,
                                    int versionCode,
                                    int sdkInt,
                                    bool isSelfInstaller
                                  })>(
                                future: PlatformBridge.getAppInfo(),
                                builder: (context, snapshot) {
                                  final versionText = snapshot.hasData
                                      ? 'v${snapshot.data!.versionName}'
                                      : 'v1.0.x';
                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        versionText,
                                        style: ZenTypography.monoEyebrow(
                                          tokens.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(width: ZenSpacing.xs),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        color: tokens.textSecondary,
                                        size: 18,
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: ZenSpacing.xxl),

                // DEVELOPER
                _sectionEyebrow(tokens, 'DEVELOPER'),
                ZenCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ZenSpacing.lg,
                    vertical: ZenSpacing.sm,
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: ZenSpacing.md,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Akashdeep',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: tokens.textPrimary),
                            ),
                            Text(
                              "B.Tech CSE '30",
                              style: ZenTypography.monoEyebrow(
                                tokens.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(height: 1, color: tokens.border),
                      _DeveloperLinkRow(
                        label: 'Email',
                        value: 'liebert080@gmail.com',
                        tokens: tokens,
                        onTap: () => _openExternalUrl(
                          context,
                          'mailto:liebert080@gmail.com',
                        ),
                      ),
                      Divider(height: 1, color: tokens.border),
                      _DeveloperLinkRow(
                        label: 'GitHub',
                        value: '0xOpCode',
                        tokens: tokens,
                        onTap: () => _openExternalUrl(
                          context,
                          'https://github.com/0xOpCode',
                        ),
                      ),
                      Divider(height: 1, color: tokens.border),
                      _DeveloperLinkRow(
                        label: 'Repository',
                        value: '0xOpCode/zenmath',
                        tokens: tokens,
                        onTap: () => _openExternalUrl(
                          context,
                          'https://github.com/0xOpCode/zenmath',
                        ),
                      ),
                      Divider(height: 1, color: tokens.border),
                      _DeveloperLinkRow(
                        label: 'Instagram',
                        value: '@akashiverse',
                        tokens: tokens,
                        onTap: () => _openExternalUrl(
                          context,
                          'https://instagram.com/akashiverse',
                        ),
                      ),
                      Divider(height: 1, color: tokens.border),
                      _DeveloperLinkRow(
                        label: 'LinkedIn',
                        value: 'akashdeepv',
                        tokens: tokens,
                        onTap: () => _openExternalUrl(
                          context,
                          'https://www.linkedin.com/in/akashdeepv/',
                        ),
                      ),
                      Divider(height: 1, color: tokens.border),
                      _DeveloperLinkRow(
                        label: 'Telegram',
                        value: '@justliebertjohan',
                        tokens: tokens,
                        onTap: () => _openExternalUrl(
                          context,
                          'https://t.me/justliebertjohan',
                        ),
                      ),
                      Divider(height: 1, color: tokens.border),
                      _DeveloperLinkRow(
                        label: 'Discord',
                        value: '@justliebertjohan',
                        tokens: tokens,
                        onTap: () async {
                          ZenHaptics.light();
                          await Clipboard.setData(
                            const ClipboardData(text: '@justliebertjohan'),
                          );
                          if (context.mounted) {
                            ZenToast.show(context, 'Discord handle copied');
                          }
                        },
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

  Future<void> _openExternalUrl(BuildContext context, String url) async {
    ZenHaptics.light();
    final opened = await PlatformBridge.openUrl(url);
    if (!opened && context.mounted) {
      ZenToast.show(context, 'Could not open link');
    }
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

  void _showAboutSheet(BuildContext context, ZenDesignTokens tokens) {
    ZenBottomSheet.show(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ABOUT & ENGINE REFERENCE',
            style: ZenTypography.monoEyebrow(tokens.textSecondary),
          ),
          const SizedBox(height: ZenSpacing.xs),
          Text(
            'ZenMath 1.0.11',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: tokens.textPrimary,
                ),
          ),
          const SizedBox(height: ZenSpacing.md),
          _AboutItem(
            label: 'QuestionSessionEngine',
            description:
                'Adaptive progression tracks your rolling accuracy and response time, stepping difficulty up or down and scheduling missed items for spaced retry.',
            tokens: tokens,
          ),
          const SizedBox(height: ZenSpacing.md),
          _AboutItem(
            label: 'XpCalculator',
            description:
                'Rewards sustained focus with base XP per correct answer, streak multipliers, and speed-accuracy bonuses.',
            tokens: tokens,
          ),
          const SizedBox(height: ZenSpacing.md),
          _AboutItem(
            label: '100% Offline Storage',
            description:
                'All sessions, daily goals, and topic mastery are stored locally in Isar on your device. Zero accounts, zero telemetry.',
            tokens: tokens,
          ),
          const SizedBox(height: ZenSpacing.xl),
          SizedBox(
            width: double.infinity,
            child: ZenButton(
              label: 'Close',
              variant: ZenButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutItem extends StatelessWidget {
  final String label;
  final String description;
  final ZenDesignTokens tokens;

  const _AboutItem({
    required this.label,
    required this.description,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: ZenTypography.monoEyebrow(tokens.primary),
        ),
        const SizedBox(height: ZenSpacing.xxs),
        Text(
          description,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: tokens.textSecondary,
              ),
        ),
      ],
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color previewBg;
  final Color previewInk;
  final Color previewMuted;
  final Color previewBorder;
  final bool isSelected;
  final ZenDesignTokens tokens;
  final VoidCallback onTap;

  const _ThemePreviewCard({
    required this.title,
    required this.subtitle,
    required this.previewBg,
    required this.previewInk,
    required this.previewMuted,
    required this.previewBorder,
    required this.isSelected,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(ZenSpacing.md),
        decoration: BoxDecoration(
          color: tokens.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? tokens.primary : tokens.border,
            width: 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(ZenSpacing.md),
              decoration: BoxDecoration(
                color: previewBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: previewBorder, width: 1.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '14 + 27',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: previewInk,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'MENTAL',
                    style: ZenTypography.monoEyebrow(previewMuted),
                  ),
                ],
              ),
            ),
            const Spacer(),
            const SizedBox(height: ZenSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: tokens.textPrimary,
                            ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: tokens.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  size: 18,
                  color: isSelected ? tokens.primary : tokens.textSecondary,
                ),
              ],
            ),
          ],
        ),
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

class _DeveloperLinkRow extends StatelessWidget {
  final String label;
  final String value;
  final ZenDesignTokens tokens;
  final VoidCallback onTap;

  const _DeveloperLinkRow({
    required this.label,
    required this.value,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ZenSpacing.md),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: tokens.textPrimary,
                  ),
            ),
            const SizedBox(width: ZenSpacing.md),
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      value,
                      textAlign: TextAlign.right,
                      overflow: TextOverflow.ellipsis,
                      style: ZenTypography.monoEyebrow(tokens.textSecondary),
                    ),
                  ),
                  const SizedBox(width: ZenSpacing.xs),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: tokens.textSecondary,
                    size: 18,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
