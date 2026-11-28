import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/models/question_item.dart';
import '../../core/theme/zen_design_tokens.dart';
import '../../core/theme/zen_spacing.dart';
import '../../core/theme/zen_typography.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/zen_bottom_sheet.dart';
import '../../core/widgets/zen_button.dart';
import '../../core/widgets/zen_card.dart';
import '../../core/widgets/zen_progress_line.dart';
import '../../core/widgets/zen_segmented_control.dart';
import '../../data/models/topic_stats.dart';
import '../../providers/progress_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/streak_provider.dart';

class PlayScreen extends ConsumerWidget {
  const PlayScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _getEditionEyebrow() {
    final now = DateTime.now();
    return '${DateFormat('EEEE, MMM d').format(now).toUpperCase()} · STUDIO';
  }

  String _pickFocusTopic(List<TopicStats> stats) {
    final Map<String, TopicStats> byTopic = {
      for (final s in stats) s.topic: s,
    };
    String? unplayed;
    String? lowestTopic;
    double lowestAccuracy = 2.0;

    for (final t in QuestionGenerator.topics) {
      final name = t['name'] ?? '';
      final stat = byTopic[name];
      if (stat == null || stat.totalPlayed == 0) {
        unplayed ??= name;
      } else {
        final acc = stat.totalCorrect / stat.totalPlayed;
        if (acc < lowestAccuracy) {
          lowestAccuracy = acc;
          lowestTopic = name;
        }
      }
    }

    if (lowestTopic != null && lowestAccuracy < 0.85) {
      return lowestTopic;
    }
    return unplayed ?? lowestTopic ?? 'Addition';
  }

  void _showDifficultySheet(BuildContext context, WidgetRef ref, String topic) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    String selectedDifficulty = ref.read(settingsProvider).defaultDifficulty;

    ZenBottomSheet.show(
      context,
      child: StatefulBuilder(
        builder: (context, setState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'PRACTICE SETUP',
                style: ZenTypography.monoEyebrow(tokens.textSecondary),
              ),
              const SizedBox(height: ZenSpacing.xs),
              Text(
                topic,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: tokens.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: ZenSpacing.lg),
              Text(
                'Select difficulty',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tokens.textSoft,
                    ),
              ),
              const SizedBox(height: ZenSpacing.md),
              ZenSegmentedControl<String>(
                groupValue: selectedDifficulty,
                onValueChanged: (val) =>
                    setState(() => selectedDifficulty = val),
                values: const ['easy', 'medium', 'hard'],
                labels: const ['Easy', 'Medium', 'Hard'],
              ),
              const SizedBox(height: ZenSpacing.xl),
              ZenButton(
                label: 'Begin Session',
                variant: ZenButtonVariant.primary,
                onPressed: () {
                  Navigator.pop(context);
                  context.push(
                    '/practice',
                    extra: {
                      'topic': topic,
                      'difficulty': selectedDifficulty,
                      'isTimed': false,
                      'mode': 'standard',
                    },
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final streakAsync = ref.watch(streakProvider);
    final xpAsync = ref.watch(xpProvider);
    final dailyGoalAsync = ref.watch(dailyGoalProgressProvider);
    final dailyDoneAsync = ref.watch(dailyChallengeCompletedProvider);
    final masteryAsync = ref.watch(topicMasteryProvider);
    final settings = ref.watch(settingsProvider);
    final bottomClearance = 108.0 + MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                ZenSpacing.xl,
                ZenSpacing.lg,
                ZenSpacing.xl,
                bottomClearance,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Unboxed Editorial Masthead
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getEditionEyebrow(),
                              style:
                                  ZenTypography.monoEyebrow(tokens.textSecondary),
                            ),
                            const SizedBox(height: ZenSpacing.xs),
                            Text(
                              _getGreeting(),
                              style: Theme.of(context)
                                  .textTheme
                                  .displayMedium
                                  ?.copyWith(
                                    color: tokens.textPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            const SizedBox(height: ZenSpacing.xxs),
                            Text(
                              'Quiet mental arithmetic, one problem at a time.',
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
                      const SizedBox(width: ZenSpacing.md),
                      GestureDetector(
                        onTap: () {
                          ZenHaptics.light();
                          context.push('/settings');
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
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.tune_rounded,
                            size: 18,
                            color: tokens.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: ZenSpacing.lg),

                  // 2. Hairline Metric Ledger Strip
                  Container(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: tokens.border, width: 1),
                        bottom: BorderSide(color: tokens.border, width: 1),
                      ),
                    ),
                    padding:
                        const EdgeInsets.symmetric(vertical: ZenSpacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Col 1: STREAK
                        Expanded(
                          flex: 10,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'STREAK',
                                style: ZenTypography.monoEyebrow(
                                    tokens.textSecondary),
                              ),
                              const SizedBox(height: ZenSpacing.xxs),
                              streakAsync.when(
                                data: (streak) => Text(
                                  '$streak ${streak == 1 ? 'Day' : 'Days'}',
                                  style: ZenTypography.tabular(
                                    Theme.of(context)
                                        .textTheme
                                        .titleLarge!
                                        .copyWith(
                                          fontFamily: 'Newsreader',
                                          color: tokens.textPrimary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                ),
                                loading: () => Text(
                                  '0 Days',
                                  style: ZenTypography.tabular(
                                    Theme.of(context)
                                        .textTheme
                                        .titleLarge!
                                        .copyWith(
                                          fontFamily: 'Newsreader',
                                          color: tokens.textTertiary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                ),
                                error: (_, __) => const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 32,
                          color: tokens.border,
                          margin: const EdgeInsets.symmetric(
                              horizontal: ZenSpacing.md),
                        ),
                        // Col 2: DAILY GOAL
                        Expanded(
                          flex: 13,
                          child: dailyGoalAsync.when(
                            data: (goalData) {
                              final answered = goalData['answered'] ?? 0;
                              final goal =
                                  goalData['goal'] ?? settings.dailyGoal;
                              final progress = goal > 0
                                  ? (answered / goal).clamp(0.0, 1.0)
                                  : 0.0;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'DAILY GOAL',
                                    style: ZenTypography.monoEyebrow(
                                        tokens.textSecondary),
                                  ),
                                  const SizedBox(height: ZenSpacing.xxs),
                                  Text(
                                    '$answered / $goal',
                                    style: ZenTypography.tabular(
                                      Theme.of(context)
                                          .textTheme
                                          .titleLarge!
                                          .copyWith(
                                            fontFamily: 'Newsreader',
                                            color: tokens.textPrimary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  ZenProgressLine(
                                    progress: progress,
                                    height: 2.0,
                                  ),
                                ],
                              );
                            },
                            loading: () => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'DAILY GOAL',
                                  style: ZenTypography.monoEyebrow(
                                      tokens.textSecondary),
                                ),
                                const SizedBox(height: ZenSpacing.xxs),
                                Text(
                                  '0 / ${settings.dailyGoal}',
                                  style: ZenTypography.tabular(
                                    Theme.of(context)
                                        .textTheme
                                        .titleLarge!
                                        .copyWith(
                                          fontFamily: 'Newsreader',
                                          color: tokens.textTertiary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const ZenProgressLine(
                                  progress: 0.0,
                                  height: 2.0,
                                ),
                              ],
                            ),
                            error: (_, __) => const SizedBox.shrink(),
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 32,
                          color: tokens.border,
                          margin: const EdgeInsets.symmetric(
                              horizontal: ZenSpacing.md),
                        ),
                        // Col 3: LEVEL
                        Expanded(
                          flex: 9,
                          child: xpAsync.when(
                            data: (xpData) {
                              final level = xpData['level'] ?? 1;
                              final totalXp =
                                  xpData['totalXp'] ?? xpData['currentLevelXp'] ?? 0;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'LEVEL',
                                    style: ZenTypography.monoEyebrow(
                                        tokens.textSecondary),
                                  ),
                                  const SizedBox(height: ZenSpacing.xxs),
                                  Text(
                                    'Lv $level',
                                    style: ZenTypography.tabular(
                                      Theme.of(context)
                                          .textTheme
                                          .titleLarge!
                                          .copyWith(
                                            fontFamily: 'Newsreader',
                                            color: tokens.textPrimary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$totalXp XP',
                                    style: ZenTypography.tabular(
                                      ZenTypography.monoEyebrow(
                                          tokens.textSecondary),
                                    ),
                                  ),
                                ],
                              );
                            },
                            loading: () => const SizedBox(height: 36),
                            error: (_, __) => const SizedBox.shrink(),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: ZenSpacing.xl),

                  // 3. Hero Dark Editorial Band
                  Container(
                    decoration: BoxDecoration(
                      color: tokens.bandBackground,
                      borderRadius: ZenRadii.lgRadius,
                      border: Border.all(color: tokens.borderStrong, width: 1),
                    ),
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        dailyDoneAsync.when(
                          data: (isDone) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'DAILY EDITION',
                                    style: ZenTypography.monoEyebrow(
                                      tokens.bandText.withValues(alpha: 0.72),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: ZenSpacing.sm,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDone
                                          ? tokens.cactus.withValues(alpha: 0.2)
                                          : tokens.primary
                                              .withValues(alpha: 0.2),
                                      borderRadius: ZenRadii.xsRadius,
                                    ),
                                    child: Text(
                                      isDone ? 'COMPLETED' : '+50 XP',
                                      style: ZenTypography.monoEyebrow(
                                        isDone ? tokens.cactus : tokens.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: ZenSpacing.md),
                              Text(
                                'Daily Challenge',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color: tokens.bandText,
                                      fontWeight: FontWeight.w500,
                                    ),
                              ),
                              const SizedBox(height: ZenSpacing.xxs),
                              Text(
                                '10 deterministic mixed problems for today',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: tokens.bandText
                                          .withValues(alpha: 0.75),
                                    ),
                              ),
                              const SizedBox(height: ZenSpacing.lg),
                              GestureDetector(
                                onTap: () {
                                  ZenHaptics.selection();
                                  context.push(
                                    '/practice',
                                    extra: {
                                      'topic': 'Mixed',
                                      'difficulty': settings.defaultDifficulty,
                                      'isTimed': false,
                                      'mode': 'daily',
                                    },
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: ZenSpacing.lg,
                                    vertical: 11,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.bandText,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        isDone ? 'Review Daily' : 'Start Daily',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge
                                            ?.copyWith(
                                              color: tokens.bandBackground,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                      const SizedBox(width: ZenSpacing.xs),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 16,
                                        color: tokens.bandBackground,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          loading: () => const SizedBox(height: 120),
                          error: (_, __) => const SizedBox.shrink(),
                        ),
                        Divider(
                          height: ZenSpacing.xl,
                          thickness: 1,
                          color: tokens.bandText.withValues(alpha: 0.14),
                        ),
                        // Compact footer row for 60s Mixed Sprint
                        GestureDetector(
                          onTap: () {
                            ZenHaptics.selection();
                            context.push(
                              '/practice',
                              extra: {
                                'topic': 'Mixed',
                                'difficulty': settings.defaultDifficulty,
                                'isTimed': true,
                                'mode': 'timed',
                              },
                            );
                          },
                          behavior: HitTestBehavior.opaque,
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '60s Mixed Sprint',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: tokens.bandText,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Rapid arithmetic across all topics',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: tokens.bandText
                                                .withValues(alpha: 0.7),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Start 60s',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                          color: tokens.primary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                  const SizedBox(width: ZenSpacing.xxs),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 16,
                                    color: tokens.primary,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: ZenSpacing.lg),

                  // 4. Warm Adaptive Focus Callout
                  masteryAsync.when(
                    data: (stats) {
                      final focusTopic = _pickFocusTopic(stats);
                      final stat = stats.cast<TopicStats?>().firstWhere(
                            (s) => s?.topic == focusTopic,
                            orElse: () => null,
                          );
                      final subtitle = stat == null || stat.totalPlayed == 0
                          ? 'Unplayed topic. Build your baseline.'
                          : 'Accuracy ${((stat.totalCorrect / stat.totalPlayed) * 100).round()}% across ${stat.totalPlayed} problems.';

                      return Column(
                        children: [
                          ZenCard(
                            backgroundColor: tokens.surfaceWarm,
                            padding: const EdgeInsets.all(ZenSpacing.lg),
                            onTap: () {
                              ZenHaptics.selection();
                              _showDifficultySheet(context, ref, focusTopic);
                            },
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'FOCUS AREA',
                                        style: ZenTypography.monoEyebrow(
                                            tokens.primary),
                                      ),
                                      const SizedBox(height: ZenSpacing.xxs),
                                      Text(
                                        focusTopic,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                              color: tokens.textPrimary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                      const SizedBox(height: ZenSpacing.xxs),
                                      Text(
                                        subtitle,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                                color: tokens.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: ZenSpacing.md),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: ZenSpacing.md,
                                    vertical: ZenSpacing.xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.surface,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                        color: tokens.borderStrong, width: 1),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Practice',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(
                                              color: tokens.textPrimary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 14,
                                        color: tokens.textPrimary,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: ZenSpacing.xxl),
                        ],
                      );
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),

                  // 5. Curated Curriculum Index
                  masteryAsync.when(
                    data: (stats) =>
                        _buildCurriculumIndex(context, ref, tokens, stats),
                    loading: () => _buildCurriculumIndex(
                        context, ref, tokens, const []),
                    error: (_, __) => _buildCurriculumIndex(
                        context, ref, tokens, const []),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurriculumIndex(
    BuildContext context,
    WidgetRef ref,
    ZenDesignTokens tokens,
    List<TopicStats> stats,
  ) {
    final Map<String, TopicStats> byTopic = {
      for (final s in stats) s.topic: s,
    };

    final coreTopics = QuestionGenerator.topics.sublist(0, 4);
    final appliedTopics = QuestionGenerator.topics.sublist(4);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CORE OPERATIONS',
          style: ZenTypography.monoEyebrow(tokens.textSecondary),
        ),
        const SizedBox(height: ZenSpacing.sm),
        _buildTopicGroupCard(context, ref, tokens, coreTopics, byTopic),
        const SizedBox(height: ZenSpacing.xl),
        Text(
          'APPLIED & SPEED',
          style: ZenTypography.monoEyebrow(tokens.textSecondary),
        ),
        const SizedBox(height: ZenSpacing.sm),
        _buildTopicGroupCard(context, ref, tokens, appliedTopics, byTopic),
      ],
    );
  }

  Widget _buildTopicGroupCard(
    BuildContext context,
    WidgetRef ref,
    ZenDesignTokens tokens,
    List<Map<String, String>> topics,
    Map<String, TopicStats> byTopic,
  ) {
    return ZenCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (int i = 0; i < topics.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: tokens.border,
              ),
            _buildTopicRow(context, ref, tokens, topics[i], byTopic),
          ],
        ],
      ),
    );
  }

  Widget _buildTopicRow(
    BuildContext context,
    WidgetRef ref,
    ZenDesignTokens tokens,
    Map<String, String> item,
    Map<String, TopicStats> byTopic,
  ) {
    final name = item['name'] ?? '';
    final glyph = item['glyph'] ?? '';
    final subtitle = item['subtitle'] ?? '';
    final code = item['code'] ?? '';
    final stat = byTopic[name];
    final hasPlayed = stat != null && stat.totalPlayed > 0;
    final accuracy =
        hasPlayed ? ((stat.totalCorrect / stat.totalPlayed) * 100).round() : 0;
    final accuracyText = hasPlayed ? '$accuracy%' : 'NEW';
    final accuracyColor = !hasPlayed
        ? tokens.textSecondary
        : (accuracy >= 80 ? tokens.cactus : tokens.primary);

    return GestureDetector(
      onTap: () {
        ZenHaptics.selection();
        _showDifficultySheet(context, ref, name);
      },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ZenSpacing.lg,
          vertical: ZenSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: tokens.surfaceWarm,
                borderRadius: ZenRadii.smRadius,
                border: Border.all(color: tokens.border, width: 1),
              ),
              alignment: Alignment.center,
              child: Text(
                glyph,
                style: TextStyle(
                  fontFamily: 'Newsreader',
                  fontWeight: FontWeight.w500,
                  fontSize: glyph.length > 2 ? 14 : 18,
                  color: tokens.primary,
                ),
              ),
            ),
            const SizedBox(width: ZenSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: tokens.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: tokens.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: ZenSpacing.sm),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  code,
                  style: ZenTypography.tabular(
                    ZenTypography.monoEyebrow(tokens.textTertiary),
                  ),
                ),
                const SizedBox(width: ZenSpacing.sm),
                Text(
                  accuracyText,
                  style: ZenTypography.tabular(
                    ZenTypography.monoEyebrow(accuracyColor),
                  ),
                ),
                const SizedBox(width: ZenSpacing.xs),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: tokens.textTertiary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
