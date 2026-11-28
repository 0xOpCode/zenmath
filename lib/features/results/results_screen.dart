import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/models/question_item.dart';
import '../../core/models/xp_calculator.dart';
import '../../core/theme/zen_design_tokens.dart';
import '../../core/theme/zen_spacing.dart';
import '../../core/theme/zen_typography.dart';
import '../../core/widgets/zen_bottom_sheet.dart';
import '../../core/widgets/zen_button.dart';
import '../../core/widgets/zen_card.dart';
import '../../core/widgets/zen_progress_line.dart';
import '../../core/widgets/zen_progress_ring.dart';
import '../../core/widgets/zen_scaffold.dart';
import '../../providers/progress_provider.dart';

class ResultsScreen extends ConsumerStatefulWidget {
  final String topic;
  final String difficulty;
  final int score;
  final int totalQuestions;
  final int durationSeconds;
  final String mode;
  final List<SessionQuestionResult> resultsList;
  final int? xpEarned;
  final int? bestStreak;

  const ResultsScreen({
    super.key,
    required this.topic,
    required this.difficulty,
    required this.score,
    required this.totalQuestions,
    this.durationSeconds = 0,
    this.mode = 'standard',
    this.resultsList = const [],
    this.xpEarned,
    this.bestStreak,
  });

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  final Set<int> _expandedMissedIndices = {};

  String get topic => widget.topic;
  String get difficulty => widget.difficulty;
  int get score => widget.score;
  int get totalQuestions => widget.totalQuestions;
  int get durationSeconds => widget.durationSeconds;
  String get mode => widget.mode;
  List<SessionQuestionResult> get resultsList => widget.resultsList;
  int? get xpEarned => widget.xpEarned;
  int? get bestStreak => widget.bestStreak;

  int _computeBestStreak() {
    int best = 0;
    int current = 0;
    for (final r in resultsList) {
      if (r.isCorrect) {
        current++;
        if (current > best) best = current;
      } else {
        current = 0;
      }
    }
    return best;
  }

  String _computeAvgPace() {
    if (resultsList.isEmpty) {
      if (totalQuestions > 0 && durationSeconds > 0) {
        return '${(durationSeconds / totalQuestions).toStringAsFixed(1)}s';
      }
      return '0.0s';
    }
    final totalMs = resultsList.fold<int>(0, (sum, r) => sum + r.elapsedMs);
    final avgSec = (totalMs / resultsList.length) / 1000.0;
    return '${avgSec.toStringAsFixed(1)}s';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final accuracy = totalQuestions > 0 ? score / totalQuestions : 0.0;
    final accuracyPct = (accuracy * 100).round();

    final Color resultColor = accuracy >= 0.8
        ? tokens.success
        : (accuracy >= 0.5 ? tokens.primary : tokens.error);

    final String avgPace = _computeAvgPace();
    final int resolvedBestStreak = bestStreak ?? _computeBestStreak();
    final int resolvedXpEarned = xpEarned ??
        XpCalculator.calculateSessionXp(
          topic: topic,
          difficulty: difficulty,
          score: score,
          totalQuestions: totalQuestions,
          durationSeconds: durationSeconds,
          mode: mode,
          bestStreak: resolvedBestStreak,
          awardDailyBonus: false,
        );
    final xpAsync = ref.watch(xpProvider);

    return ZenScaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ZenSpacing.xl,
                      vertical: ZenSpacing.xl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Mono Eyebrow
                        Text(
                          'SESSION COMPLETE  ·  ${topic.toUpperCase()}',
                          textAlign: TextAlign.center,
                          style: ZenTypography.monoEyebrow(tokens.textSecondary),
                        ),
                        const SizedBox(height: ZenSpacing.xl),

                        // Flat ZenProgressRing with Newsreader w500 tabular %
                        Center(
                          child: ZenProgressRing(
                            progress: accuracy,
                            size: 168,
                            strokeWidth: 6,
                            activeColor: resultColor,
                            centerChild: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '$accuracyPct%',
                                  style: ZenTypography.tabular(
                                    Theme.of(context)
                                        .textTheme
                                        .displayLarge!
                                        .copyWith(
                                          color: tokens.textPrimary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                ),
                                Text(
                                  'ACCURACY',
                                  style: ZenTypography.monoEyebrow(
                                    tokens.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: ZenSpacing.xl),

                        // 3-column hairline KPI strip
                        ZenCard(
                          padding: const EdgeInsets.symmetric(
                            vertical: ZenSpacing.md,
                            horizontal: ZenSpacing.sm,
                          ),
                          child: IntrinsicHeight(
                            child: Row(
                              children: [
                                Expanded(
                                  child: _KpiColumn(
                                    label: 'SCORE',
                                    value: '$score / $totalQuestions',
                                    tokens: tokens,
                                  ),
                                ),
                                VerticalDivider(
                                  width: 1,
                                  thickness: 1,
                                  color: tokens.border,
                                ),
                                Expanded(
                                  child: _KpiColumn(
                                    label: 'AVG PACE',
                                    value: avgPace,
                                    tokens: tokens,
                                  ),
                                ),
                                VerticalDivider(
                                  width: 1,
                                  thickness: 1,
                                  color: tokens.border,
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _showXpBreakdownSheet(
                                      context,
                                      tokens,
                                      resolvedBestStreak,
                                      resolvedXpEarned,
                                    ),
                                    child: _KpiColumn(
                                      label: 'XP EARNED',
                                      value: '+$resolvedXpEarned',
                                      valueColor: tokens.primary,
                                      tokens: tokens,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        if (resolvedBestStreak > 1) ...[
                          const SizedBox(height: ZenSpacing.md),
                          Text(
                            'BEST STREAK: $resolvedBestStreak',
                            textAlign: TextAlign.center,
                            style: ZenTypography.tabular(
                              ZenTypography.monoEyebrow(tokens.textSecondary),
                            ),
                          ),
                        ],

                        xpAsync.when(
                          data: (xpData) {
                            final level = xpData['level'] ?? 1;
                            final currentLevelXp = xpData['currentLevelXp'] ?? 0;
                            final nextLevelXp = xpData['nextLevelXp'] ?? 100;
                            final double levelProgress = nextLevelXp > 0
                                ? (currentLevelXp / nextLevelXp).clamp(0.0, 1.0)
                                : 0.0;
                            return Padding(
                              padding: const EdgeInsets.only(top: ZenSpacing.md),
                              child: GestureDetector(
                                onTap: () => _showXpBreakdownSheet(
                                  context,
                                  tokens,
                                  resolvedBestStreak,
                                  resolvedXpEarned,
                                ),
                                child: ZenCard(
                                  padding: const EdgeInsets.all(ZenSpacing.md),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'LVL $level',
                                          style: ZenTypography.tabular(
                                            ZenTypography.monoEyebrow(tokens.textPrimary),
                                          ),
                                        ),
                                        Text(
                                          '$currentLevelXp / $nextLevelXp XP',
                                          style: ZenTypography.tabular(
                                            ZenTypography.monoEyebrow(tokens.textSecondary),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: ZenSpacing.sm),
                                    ZenProgressLine(
                                      progress: levelProgress,
                                      height: 2.0,
                                    ),
                                  ],
                                ),
                              ),
                              ),
                            );
                          },
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                        ),

                        if (resultsList.isNotEmpty) ...[
                          const SizedBox(height: ZenSpacing.xxl),
                          Text(
                            'QUESTIONS',
                            style: ZenTypography.monoEyebrow(tokens.textSecondary),
                          ),
                          const SizedBox(height: ZenSpacing.sm),
                          Container(
                            decoration: BoxDecoration(
                              color: tokens.surface,
                              borderRadius: ZenRadii.mdRadius,
                              border: Border.all(color: tokens.border, width: 1),
                            ),
                            child: ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: resultsList.length,
                              separatorBuilder: (_, __) => Divider(
                                height: 1,
                                thickness: 1,
                                color: tokens.border,
                              ),
                              itemBuilder: (context, index) {
                                final item = resultsList[index];
                                final sec = (item.elapsedMs / 1000.0)
                                    .toStringAsFixed(1);
                                final userStr = item.userAnswer?.toString() ?? 'SKIP';
                                final isExpanded =
                                    !item.isCorrect &&
                                    _expandedMissedIndices.contains(index);
                                return InkWell(
                                  onTap: item.isCorrect
                                      ? null
                                      : () {
                                          setState(() {
                                            if (_expandedMissedIndices
                                                .contains(index)) {
                                              _expandedMissedIndices
                                                  .remove(index);
                                            } else {
                                              _expandedMissedIndices.add(index);
                                            }
                                          });
                                        },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: ZenSpacing.md,
                                      vertical: ZenSpacing.sm,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Row(
                                          children: [
                                            SizedBox(
                                              width: 28,
                                              child: Text(
                                                '${index + 1}'.padLeft(2, '0'),
                                                style: ZenTypography.tabular(
                                                  ZenTypography.monoEyebrow(
                                                    tokens.textSecondary,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                item.prompt,
                                                style: ZenTypography.tabular(
                                                  Theme.of(context)
                                                      .textTheme
                                                      .titleMedium!
                                                      .copyWith(
                                                        color:
                                                            tokens.textPrimary,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                ),
                                              ),
                                            ),
                                            Text(
                                              item.isCorrect
                                                  ? '${item.correctAnswer}'
                                                  : '$userStr -> ${item.correctAnswer}',
                                              style: ZenTypography.tabular(
                                                Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium!
                                                    .copyWith(
                                                      color: item.isCorrect
                                                          ? tokens.success
                                                          : tokens.error,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(width: ZenSpacing.md),
                                            SizedBox(
                                              width: 44,
                                              child: Text(
                                                '${sec}s',
                                                textAlign: TextAlign.right,
                                                style: ZenTypography.tabular(
                                                  ZenTypography.monoEyebrow(
                                                    tokens.textSecondary,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (isExpanded) ...[
                                          const SizedBox(height: ZenSpacing.sm),
                                          Container(
                                            padding: const EdgeInsets.all(
                                              ZenSpacing.sm,
                                            ),
                                            decoration: BoxDecoration(
                                              color: tokens.background,
                                              borderRadius: ZenRadii.smRadius,
                                              border: Border.all(
                                                color: tokens.border,
                                                width: 1,
                                              ),
                                            ),
                                            child: Text(
                                              _buildHint(item),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: tokens.textSecondary,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Bottom Actions
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ZenSpacing.xl,
                    ZenSpacing.sm,
                    ZenSpacing.xl,
                    ZenSpacing.lg,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (resultsList.any((r) => !r.isCorrect)) ...[
                        ZenButton(
                          label:
                              'Retry Missed (${resultsList.where((r) => !r.isCorrect).length})',
                          variant: ZenButtonVariant.secondary,
                          onPressed: () {
                            final missed = resultsList
                                .where((r) => !r.isCorrect)
                                .map(
                                  (r) => QuestionItem(
                                    topic: r.topic,
                                    prompt: r.prompt,
                                    answer: r.correctAnswer,
                                    hint: _buildHint(r),
                                  ),
                                )
                                .toList();
                            context.go(
                              '/practice',
                              extra: {
                                'topic': topic,
                                'difficulty': difficulty,
                                'isTimed': false,
                                'mode': 'retry',
                                'initialQuestions': missed,
                              },
                            );
                          },
                        ),
                        const SizedBox(height: ZenSpacing.sm),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: ZenButton(
                              label: 'Home',
                              variant: ZenButtonVariant.secondary,
                              onPressed: () => context.go('/play'),
                            ),
                          ),
                          const SizedBox(width: ZenSpacing.md),
                          Expanded(
                            child: ZenButton(
                              label: 'Practice Again',
                              variant: ZenButtonVariant.primary,
                              onPressed: () {
                                context.go(
                                  '/practice',
                                  extra: {
                                    'topic': topic,
                                    'difficulty': difficulty,
                                    'isTimed': mode == 'timed',
                                    'mode': mode,
                                  },
                                );
                              },
                            ),
                          ),
                        ],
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

  String _buildHint(SessionQuestionResult item) {
    final t = item.topic.toLowerCase();
    if (t.contains('percent')) {
      return 'Break percentages into 10%, 5%, or 1% chunks. Answer: ${item.correctAnswer}.';
    }
    if (t.contains('mult')) {
      return 'Split one factor into tens and ones, then add partial products. Answer: ${item.correctAnswer}.';
    }
    if (t.contains('div')) {
      return 'Think of the inverse multiplication fact. Answer: ${item.correctAnswer}.';
    }
    if (t.contains('sub')) {
      return 'Count up from the smaller number or round to the nearest ten. Answer: ${item.correctAnswer}.';
    }
    if (t.contains('add')) {
      return 'Add tens first, then units, or round and adjust. Answer: ${item.correctAnswer}.';
    }
    return 'Check ${item.prompt} step by step. Correct answer: ${item.correctAnswer}.';
  }

  void _showXpBreakdownSheet(
    BuildContext context,
    ZenDesignTokens tokens,
    int resolvedBestStreak,
    int resolvedXpEarned,
  ) {
    final breakdown = XpCalculator.calculateBreakdown(
      topic: topic,
      difficulty: difficulty,
      score: score,
      totalQuestions: totalQuestions,
      durationSeconds: durationSeconds,
      mode: mode,
      bestStreak: resolvedBestStreak,
      awardDailyBonus: mode == 'daily',
    );

    ZenBottomSheet.show(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'XP BREAKDOWN',
            style: ZenTypography.monoEyebrow(tokens.textSecondary),
          ),
          const SizedBox(height: ZenSpacing.xs),
          Text(
            '+$resolvedXpEarned XP',
            style: ZenTypography.tabular(
              Theme.of(context).textTheme.displayMedium!.copyWith(
                    color: tokens.primary,
                  ),
            ),
          ),
          const SizedBox(height: ZenSpacing.xs),
          Text(
            '${difficulty.toUpperCase()} (${breakdown.difficultyMultiplier}x) · ${topic.toUpperCase()} (${breakdown.topicWeight}x)',
            style: ZenTypography.monoEyebrow(tokens.textSecondary),
          ),
          const SizedBox(height: ZenSpacing.lg),
          ZenCard(
            padding: const EdgeInsets.all(ZenSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _XpBreakdownRow(
                  label: 'Base XP',
                  value: '+${breakdown.baseXp}',
                  tokens: tokens,
                ),
                _XpBreakdownRow(
                  label: 'Accuracy Bonus',
                  value: '+${breakdown.accuracyBonus}',
                  tokens: tokens,
                ),
                _XpBreakdownRow(
                  label: 'Streak Bonus',
                  value: '+${breakdown.streakBonus}',
                  tokens: tokens,
                ),
                _XpBreakdownRow(
                  label: 'Pace Bonus',
                  value: '+${breakdown.paceBonus}',
                  tokens: tokens,
                ),
                if (breakdown.dailyBonus > 0)
                  _XpBreakdownRow(
                    label: 'Daily Bonus',
                    value: '+${breakdown.dailyBonus}',
                    tokens: tokens,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _XpBreakdownRow extends StatelessWidget {
  final String label;
  final String value;
  final ZenDesignTokens tokens;

  const _XpBreakdownRow({
    required this.label,
    required this.value,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ZenSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: tokens.textSecondary),
          ),
          Text(
            value,
            style: ZenTypography.tabular(
              Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final ZenDesignTokens tokens;

  const _KpiColumn({
    required this.label,
    required this.value,
    this.valueColor,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: ZenTypography.monoEyebrow(tokens.textSecondary),
        ),
        const SizedBox(height: ZenSpacing.xxs),
        Text(
          value,
          style: ZenTypography.tabular(
            Theme.of(context).textTheme.titleLarge!.copyWith(
                  color: valueColor ?? tokens.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ],
    );
  }
}
