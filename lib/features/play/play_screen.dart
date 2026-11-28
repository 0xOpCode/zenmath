import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/models/question_item.dart';
import '../../core/theme/zen_design_tokens.dart';
import '../../core/theme/zen_spacing.dart';
import '../../core/theme/zen_typography.dart';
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
    return DateFormat('EEEE, MMM d').format(now).toUpperCase();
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
      context: context,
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
                selectedValue: selectedDifficulty,
                onValueChanged: (val) => setState(() => selectedDifficulty = val),
                segments: const {
                  'easy': 'Easy',
                  'medium': 'Medium',
                  'hard': 'Hard',
                },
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
    final bottomClearance = 104.0 + MediaQuery.paddingOf(context).bottom;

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
                  // Editorial Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getEditionEyebrow(),
                              style: ZenTypography.monoEyebrow(tokens.textSecondary),
                            ),
                            const SizedBox(height: ZenSpacing.xs),
                            Text(
                              _getGreeting(),
                              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                    color: tokens.textPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => context.push('/settings'),
                        icon: Icon(
                          Icons.tune_rounded,
                          color: tokens.textSecondary,
                        ),
                        tooltip: 'Settings',
                      ),
                    ],
                  ),

                  const SizedBox(height: ZenSpacing.xl),

                  // Asymmetric KPI Row (2/3 Streak & Daily Goal + 1/3 Level & XP)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 2,
                          child: ZenCard(
                            padding: const EdgeInsets.all(ZenSpacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'DAY STREAK',
                                      style: ZenTypography.monoEyebrow(tokens.textSecondary),
                                    ),
                                    streakAsync.when(
                                      data: (streak) => Text(
                                        '$streak ${streak == 1 ? 'DAY' : 'DAYS'}',
                                        style: ZenTypography.tabular(
                                          ZenTypography.monoEyebrow(tokens.primary),
                                        ),
                                      ),
                                      loading: () => const SizedBox.shrink(),
                                      error: (_, __) => const SizedBox.shrink(),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: ZenSpacing.md),
                                dailyGoalAsync.when(
                                  data: (goalData) {
                                    final answered = goalData['answered'] ?? 0;
                                    final goal = goalData['goal'] ?? settings.dailyGoal;
                                    final progress = goal > 0
                                        ? (answered / goal).clamp(0.0, 1.0)
                                        : 0.0;
                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Daily Goal',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(color: tokens.textSoft),
                                            ),
                                            Text(
                                              '$answered / $goal',
                                              style: ZenTypography.tabular(
                                                Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium!
                                                    .copyWith(color: tokens.textPrimary),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: ZenSpacing.xs),
                                        ZenProgressLine(
                                          progress: progress,
                                          height: 2.0,
                                        ),
                                      ],
                                    );
                                  },
                                  loading: () => const ZenProgressLine(
                                    progress: 0.0,
                                    height: 2.0,
                                  ),
                                  error: (_, __) => const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: ZenSpacing.md),
                        Expanded(
                          flex: 1,
                          child: ZenCard(
                            padding: const EdgeInsets.all(ZenSpacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'LEVEL',
                                  style: ZenTypography.monoEyebrow(tokens.textSecondary),
                                ),
                                const SizedBox(height: ZenSpacing.xs),
                                xpAsync.when(
                                  data: (xpData) => Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${xpData['level']}',
                                        style: ZenTypography.tabular(
                                          Theme.of(context)
                                              .textTheme
                                              .displayMedium!
                                              .copyWith(
                                                color: tokens.textPrimary,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(height: ZenSpacing.xxs),
                                      Text(
                                        '${xpData['totalXp'] ?? xpData['currentLevelXp']} XP',
                                        style: ZenTypography.tabular(
                                          ZenTypography.monoEyebrow(tokens.textSecondary),
                                        ),
                                      ),
                                    ],
                                  ),
                                  loading: () => const SizedBox(height: 36),
                                  error: (_, __) => const SizedBox(height: 36),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: ZenSpacing.xl),

                  // Deliberate Dark Editorial Band: Daily Challenge & 60s Mixed Sprint
                  Container(
                    decoration: BoxDecoration(
                      color: tokens.bandBackground,
                      borderRadius: ZenRadii.lgRadius,
                      border: Border.all(color: tokens.borderStrong, width: 1),
                    ),
                    padding: const EdgeInsets.all(ZenSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FEATURED SESSIONS',
                          style: ZenTypography.monoEyebrow(
                            tokens.bandText.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: ZenSpacing.md),
                        // Daily Challenge
                        dailyDoneAsync.when(
                          data: (isDone) => InkWell(
                            borderRadius: ZenRadii.mdRadius,
                            onTap: () {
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
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: ZenSpacing.sm,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              'Daily Challenge',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleLarge
                                                  ?.copyWith(
                                                    color: tokens.bandText,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                            ),
                                            const SizedBox(width: ZenSpacing.sm),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: ZenSpacing.xs,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: isDone
                                                    ? tokens.success.withOpacity(0.2)
                                                    : tokens.primary.withOpacity(0.2),
                                                borderRadius: ZenRadii.xsRadius,
                                              ),
                                              child: Text(
                                                isDone ? 'COMPLETED TODAY' : '+50 XP',
                                                style: ZenTypography.monoEyebrow(
                                                  isDone ? tokens.cactus : tokens.primary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: ZenSpacing.xxs),
                                        Text(
                                          '10 deterministic mixed problems for today',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                color: tokens.bandText.withOpacity(0.75),
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    color: tokens.bandText,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          loading: () => const SizedBox(height: 48),
                          error: (_, __) => const SizedBox.shrink(),
                        ),
                        Divider(
                          height: ZenSpacing.lg,
                          thickness: 1,
                          color: tokens.bandText.withOpacity(0.15),
                        ),
                        // 60s Mixed Sprint
                        InkWell(
                          borderRadius: ZenRadii.mdRadius,
                          onTap: () {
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
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: ZenSpacing.sm,
                            ),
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
                                            .titleLarge
                                            ?.copyWith(
                                              color: tokens.bandText,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                      const SizedBox(height: ZenSpacing.xxs),
                                      Text(
                                        'Rapid arithmetic across all topics',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: tokens.bandText.withOpacity(0.75),
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.timer_outlined,
                                  color: tokens.primary,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: ZenSpacing.xl),

                  // Focus Area Recommendation Banner
                  masteryAsync.when(
                    data: (stats) {
                      final focusTopic = _pickFocusTopic(stats);
                      final stat = stats.cast<TopicStats?>().firstWhere(
                            (s) => s?.topic == focusTopic,
                            orElse: () => null,
                          );
                      final subtitle = stat == null || stat.totalPlayed == 0
                          ? 'Unplayed topic. Build your baseline.'
                          : 'Current accuracy: ${((stat.totalCorrect / stat.totalPlayed) * 100).round()}% across ${stat.totalPlayed} questions.';

                      return Column(
                        children: [
                          ZenCard(
                            backgroundColor: tokens.surfaceWarm,
                            padding: const EdgeInsets.all(ZenSpacing.lg),
                            onTap: () => _showDifficultySheet(context, ref, focusTopic),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'FOCUS AREA',
                                        style: ZenTypography.monoEyebrow(tokens.primary),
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
                                            ?.copyWith(color: tokens.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: ZenSpacing.md),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  color: tokens.textPrimary,
                                  size: 20,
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

                  // Topics Catalog
                  Text(
                    'CURRICULUM',
                    style: ZenTypography.monoEyebrow(tokens.textSecondary),
                  ),
                  const SizedBox(height: ZenSpacing.xs),
                  Text(
                    'Practice Topics',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: tokens.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(height: ZenSpacing.md),

                  masteryAsync.when(
                    data: (stats) => _buildTopicList(context, ref, tokens, stats),
                    loading: () => _buildTopicList(context, ref, tokens, const []),
                    error: (_, __) => _buildTopicList(context, ref, tokens, const []),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopicList(
    BuildContext context,
    WidgetRef ref,
    ZenDesignTokens tokens,
    List<TopicStats> stats,
  ) {
    final Map<String, TopicStats> byTopic = {
      for (final s in stats) s.topic: s,
    };

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: ZenSpacing.md,
        crossAxisSpacing: ZenSpacing.md,
        childAspectRatio: 1.25,
      ),
      itemCount: QuestionGenerator.topics.length,
      itemBuilder: (context, index) {
        final item = QuestionGenerator.topics[index];
        final name = item['name'] ?? '';
        final glyph = item['glyph'] ?? '';
        final code = item['code'] ?? '${index + 1}'.padLeft(2, '0');
        final stat = byTopic[name];
        final accuracyText = stat != null && stat.totalPlayed > 0
            ? '${((stat.totalCorrect / stat.totalPlayed) * 100).round()}%'
            : 'NEW';

        return ZenCard(
          padding: const EdgeInsets.all(ZenSpacing.md),
          onTap: () => _showDifficultySheet(context, ref, name),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    code,
                    style: ZenTypography.tabular(
                      ZenTypography.monoEyebrow(tokens.textSecondary),
                    ),
                  ),
                  Text(
                    glyph,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: tokens.primary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
              Column(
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
                    accuracyText,
                    style: ZenTypography.tabular(
                      ZenTypography.monoEyebrow(tokens.textSecondary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
