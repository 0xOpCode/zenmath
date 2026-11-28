import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/zen_design_tokens.dart';
import '../../core/theme/zen_spacing.dart';
import '../../core/theme/zen_typography.dart';
import '../../core/widgets/zen_bottom_sheet.dart';
import '../../core/widgets/zen_button.dart';
import '../../core/widgets/zen_card.dart';
import '../../core/widgets/zen_progress_line.dart';
import '../../core/widgets/zen_segmented_control.dart';
import '../../core/widgets/zen_skeleton.dart';
import '../../data/models/session_score.dart';
import '../../data/models/topic_stats.dart';
import '../../providers/progress_provider.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  int _selectedDays = 7; // 7, 30, 0 (All Time)
  DateTime? _selectedDay;
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<({int tabIndex, int nonce})>(
      activeTabReselectProvider,
      (prev, next) {
        if (next.tabIndex == 2 && _scrollController.hasClients) {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
          );
        }
      },
    );

    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final statsAsync = ref.watch(statsProvider(_selectedDays));
    final heatmapAsync = ref.watch(heatmapProvider);
    final bestStreakAsync = ref.watch(bestStreakProvider);
    final masteryAsync = ref.watch(topicMasteryProvider);
    final bottomPad = 104.0 + MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    ZenSpacing.xl,
                    ZenSpacing.xl,
                    ZenSpacing.xl,
                    bottomPad,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Text(
                        'PROGRESS',
                        style: ZenTypography.monoEyebrow(tokens.textSecondary),
                      ),
                      const SizedBox(height: ZenSpacing.xs),
                      Text(
                        'Stats',
                        style:
                            Theme.of(context).textTheme.displayMedium?.copyWith(
                                  color: tokens.textPrimary,
                                ),
                      ),
                      const SizedBox(height: ZenSpacing.lg),
                      ZenSegmentedControl<int>(
                        groupValue: _selectedDays,
                        values: const [7, 30, 0],
                        labels: const ['7 Days', '30 Days', 'All Time'],
                        onValueChanged: (val) {
                          setState(() => _selectedDays = val);
                        },
                      ),
                      const SizedBox(height: ZenSpacing.xxl),

                      // Consistency Heatmap (28-day warm terracotta grid)
                      _buildHeatmapSection(context, tokens, heatmapAsync),
                      const SizedBox(height: ZenSpacing.xxl),

                      // Period Stats, Chart & KPIs
                      statsAsync.when(
                        data: (stats) {
                          if ((stats['totalSessions'] as int? ?? 0) == 0) {
                            return _buildEmptyPeriod(context, tokens);
                          }
                          return _buildStatsContent(
                            context,
                            tokens,
                            stats,
                            bestStreakAsync.valueOrNull ?? 0,
                          );
                        },
                        loading: () => _buildLoadingSkeletons(),
                        error: (e, _) => Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: ZenSpacing.xl,
                          ),
                          child: Text(
                            'Unable to load statistics.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: tokens.textSecondary),
                          ),
                        ),
                      ),

                      const SizedBox(height: ZenSpacing.xxl),

                      // Topic Mastery Breakdown
                      _buildTopicMasterySection(context, tokens, masteryAsync),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeatmapSection(
    BuildContext context,
    ZenDesignTokens tokens,
    AsyncValue<Map<DateTime, int>> heatmapAsync,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ACTIVITY',
          style: ZenTypography.monoEyebrow(tokens.textSecondary),
        ),
        const SizedBox(height: ZenSpacing.xs),
        Text(
          'Last 28 Days',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: tokens.textPrimary,
              ),
        ),
        const SizedBox(height: ZenSpacing.md),
        ZenCard(
          padding: const EdgeInsets.all(ZenSpacing.lg),
          child: heatmapAsync.when(
            data: (map) {
              final now = DateTime.now();
              final today = DateTime(now.year, now.month, now.day);
              // 4 weeks x 7 days = 28 days
              final days = List.generate(
                28,
                (i) => today.subtract(Duration(days: 27 - i)),
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      for (final label in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                        Expanded(
                          child: Center(
                            child: Text(
                              label,
                              style: ZenTypography.monoEyebrow(
                                tokens.textSecondary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: ZenSpacing.sm),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                      childAspectRatio: 1,
                    ),
                    itemCount: days.length,
                    itemBuilder: (context, index) {
                      final day = days[index];
                      final count = map[day] ?? 0;
                      final Color fill = _heatmapColor(context, count);
                      final bool isSelected = _selectedDay != null &&
                          _selectedDay!.year == day.year &&
                          _selectedDay!.month == day.month &&
                          _selectedDay!.day == day.day;
                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedDay = day);
                          _showDayDetailSheet(context, tokens, day);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: fill,
                            borderRadius: BorderRadius.circular(6),
                            border: isSelected
                                ? Border.all(
                                    color: tokens.primary,
                                    width: 1.5,
                                  )
                                : (count > 0
                                    ? null
                                    : Border.all(
                                        color: tokens.border,
                                        width: 0.5,
                                      )),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: ZenSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'LESS',
                        style: ZenTypography.monoEyebrow(tokens.textSecondary),
                      ),
                      const SizedBox(width: ZenSpacing.sm),
                      for (final c in [0, 5, 15, 25, 40]) ...[
                        Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsets.only(left: 4),
                          decoration: BoxDecoration(
                            color: _heatmapColor(context, c),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ],
                      const SizedBox(width: ZenSpacing.sm),
                      Text(
                        'MORE',
                        style: ZenTypography.monoEyebrow(tokens.textSecondary),
                      ),
                    ],
                  ),
                ],
              );
            },
            loading: () => const ZenSkeleton(
              width: double.infinity,
              height: 140,
              borderRadius: 12,
            ),
            error: (_, __) => Text(
              'Consistency data unavailable.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: tokens.textSecondary),
            ),
          ),
        ),
      ],
    );
  }

  Color _heatmapColor(BuildContext context, int count) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      if (count <= 0) return const Color(0xFF22211D);
      if (count < 10) return const Color(0xFF4A2D23);
      if (count < 20) return const Color(0xFF7C4432);
      if (count < 35) return const Color(0xFFC96442);
      return const Color(0xFFE38A6D);
    }
    if (count <= 0) return const Color(0xFFEAE7DC);
    if (count < 10) return const Color(0xFFEFD2C3);
    if (count < 20) return const Color(0xFFE5A98E);
    if (count < 35) return const Color(0xFFD97757);
    return const Color(0xFFB45232);
  }

  Widget _buildEmptyPeriod(BuildContext context, ZenDesignTokens tokens) {
    return ZenCard(
      padding: const EdgeInsets.all(ZenSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NO SESSIONS IN THIS WINDOW',
            style: ZenTypography.monoEyebrow(tokens.textSecondary),
          ),
          const SizedBox(height: ZenSpacing.sm),
          Text(
            'Complete a practice session to chart your accuracy and pace.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tokens.textSoft,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingSkeletons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ZenSkeleton(
          width: double.infinity,
          height: 220,
          borderRadius: 16,
        ),
        const SizedBox(height: ZenSpacing.xl),
        Row(
          children: const [
            Expanded(
              child: ZenSkeleton(
                width: double.infinity,
                height: 92,
                borderRadius: 16,
              ),
            ),
            SizedBox(width: ZenSpacing.md),
            Expanded(
              child: ZenSkeleton(
                width: double.infinity,
                height: 92,
                borderRadius: 16,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsContent(
    BuildContext context,
    ZenDesignTokens tokens,
    Map<String, dynamic> stats,
    int bestStreak,
  ) {
    final totalSessions = stats['totalSessions'] as int? ?? 0;
    final avgAccuracy = ((stats['avgAccuracy'] as double? ?? 0.0) * 100).round();
    final totalSolved = stats['totalQuestions'] as int? ??
        stats['totalSolved'] as int? ??
        totalSessions * 10;
    final chartData =
        (stats['chartData'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ACCURACY',
          style: ZenTypography.monoEyebrow(tokens.textSecondary),
        ),
        const SizedBox(height: ZenSpacing.xs),
        Text(
          'Recent Sessions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: tokens.textPrimary,
              ),
        ),
        const SizedBox(height: ZenSpacing.md),
        ZenCard(
          padding: const EdgeInsets.fromLTRB(
            ZenSpacing.md,
            ZenSpacing.xl,
            ZenSpacing.lg,
            ZenSpacing.md,
          ),
          child: SizedBox(
            height: 200,
            child: _buildChart(tokens, chartData),
          ),
        ),
        const SizedBox(height: ZenSpacing.xxl),

        // 2x2 Asymmetric KPI Ledger
        Text(
          'KEY FIGURES',
          style: ZenTypography.monoEyebrow(tokens.textSecondary),
        ),
        const SizedBox(height: ZenSpacing.md),
        Row(
          children: [
            Expanded(
              flex: 5,
              child: _buildKpiCard(
                context,
                tokens,
                label: 'SESSIONS',
                value: '$totalSessions',
                onTap: () => context.go('/history'),
              ),
            ),
            const SizedBox(width: ZenSpacing.md),
            Expanded(
              flex: 6,
              child: _buildKpiCard(
                context,
                tokens,
                label: 'AVG ACCURACY',
                value: '$avgAccuracy%',
                valueColor: avgAccuracy >= 80
                    ? tokens.success
                    : tokens.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: ZenSpacing.md),
        Row(
          children: [
            Expanded(
              flex: 6,
              child: _buildKpiCard(
                context,
                tokens,
                label: 'BEST STREAK',
                value: '$bestStreak d',
                valueColor: tokens.primary,
                onTap: () => _showStreakMilestonesSheet(
                  context,
                  tokens,
                  bestStreak,
                ),
              ),
            ),
            const SizedBox(width: ZenSpacing.md),
            Expanded(
              flex: 5,
              child: _buildKpiCard(
                context,
                tokens,
                label: 'TOTAL SOLVED',
                value: '$totalSolved',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKpiCard(
    BuildContext context,
    ZenDesignTokens tokens, {
    required String label,
    required String value,
    Color? valueColor,
    VoidCallback? onTap,
  }) {
    final card = ZenCard(
      padding: const EdgeInsets.all(ZenSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: ZenTypography.monoEyebrow(tokens.textSecondary)),
          const SizedBox(height: ZenSpacing.sm),
          Text(
            value,
            style: ZenTypography.tabular(
              Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: valueColor ?? tokens.textPrimary,
                  ) ??
                  TextStyle(
                    fontSize: 32,
                    color: valueColor ?? tokens.textPrimary,
                  ),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, child: card);
  }

  Widget _buildChart(
    ZenDesignTokens tokens,
    List<Map<String, dynamic>> chartData,
  ) {
    if (chartData.isEmpty) {
      return Center(
        child: Text(
          'Need at least 2 sessions to plot.',
          style: TextStyle(color: tokens.textSecondary),
        ),
      );
    }

    final spots = <FlSpot>[];
    for (int i = 0; i < chartData.length; i++) {
      final acc = (chartData[i]['accuracy'] as double? ?? 0.0) * 100.0;
      spots.add(FlSpot(i.toDouble(), acc.clamp(0, 100)));
    }

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 100,
        lineTouchData: LineTouchData(
          handleBuiltInTouches: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => tokens.surface,
            tooltipBorder: BorderSide(color: tokens.borderStrong, width: 1),
            tooltipRoundedRadius: ZenRadii.sm,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final idx = spot.spotIndex;
                String dateLabel = 'Session ${idx + 1}';
                if (idx >= 0 && idx < chartData.length) {
                  final rawTs = chartData[idx]['timestamp'] ?? chartData[idx]['date'];
                  if (rawTs is DateTime) {
                    dateLabel = DateFormat('MMM d').format(rawTs);
                  } else if (rawTs is String) {
                    final parsed = DateTime.tryParse(rawTs);
                    if (parsed != null) {
                      dateLabel = DateFormat('MMM d').format(parsed);
                    }
                  }
                }
                final pct = spot.y.round();
                return LineTooltipItem(
                  '$dateLabel: $pct%',
                  ZenTypography.tabular(
                    ZenTypography.monoEyebrow(tokens.textPrimary),
                  ),
                );
              }).toList();
            },
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 50,
          getDrawingHorizontalLine: (value) => FlLine(
            color: tokens.border,
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 38,
              interval: 50,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}%',
                  style: ZenTypography.tabular(
                    ZenTypography.monoEyebrow(tokens.textSecondary),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border(
            bottom: BorderSide(color: tokens.border, width: 1),
            left: BorderSide(color: tokens.border, width: 1),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.25,
            color: tokens.success,
            barWidth: 2.5,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: spots.length <= 14,
              getDotPainter: (spot, percent, barData, index) =>
                  FlDotCirclePainter(
                radius: 3.5,
                color: tokens.surface,
                strokeWidth: 2.0,
                strokeColor: tokens.success,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: tokens.success.withValues(alpha: 0.06),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicMasterySection(
    BuildContext context,
    ZenDesignTokens tokens,
    AsyncValue<List<TopicStats>> masteryAsync,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TOPIC MASTERY',
          style: ZenTypography.monoEyebrow(tokens.textSecondary),
        ),
        const SizedBox(height: ZenSpacing.xs),
        Text(
          'By Topic',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: tokens.textPrimary,
              ),
        ),
        const SizedBox(height: ZenSpacing.md),
        masteryAsync.when(
          data: (topics) {
            if (topics.isEmpty) {
              return ZenCard(
                padding: const EdgeInsets.all(ZenSpacing.lg),
                child: Text(
                  'Practice a topic to see accuracy here.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: tokens.textSecondary,
                      ),
                ),
              );
            }
            return Column(
              children: [
                Divider(height: 1, thickness: 1, color: tokens.border),
                for (final ts in topics) ...[
                  _TopicMasteryRow(
                    topicStats: ts,
                    onTap: () => _showTopicActionsSheet(context, tokens, ts),
                  ),
                  Divider(height: 1, thickness: 1, color: tokens.border),
                ],
              ],
            );
          },
          loading: () => const ZenSkeleton(
            width: double.infinity,
            height: 120,
            borderRadius: 12,
          ),
          error: (_, __) => Text(
            'Unable to load topic mastery.',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: tokens.textSecondary),
          ),
        ),
      ],
    );
  }
  void _showDayDetailSheet(
    BuildContext context,
    ZenDesignTokens tokens,
    DateTime day,
  ) {
    ZenBottomSheet.show(
      context,
      child: Consumer(
        builder: (context, ref, _) {
          final detailAsync = ref.watch(dailyDetailProvider(day));
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'DAILY LOG',
                style: ZenTypography.monoEyebrow(tokens.textSecondary),
              ),
              const SizedBox(height: ZenSpacing.xs),
              Text(
                DateFormat('EEEE, MMM d').format(day),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: tokens.textPrimary,
                    ),
              ),
              const SizedBox(height: ZenSpacing.lg),
              detailAsync.when(
                data: (detail) {
                  final qCount = detail['questionsAnswered'] as int? ?? 0;
                  final correct = detail['correctAnswers'] as int? ?? 0;
                  final xp = detail['xpEarned'] as int? ?? 0;
                  final sessions =
                      (detail['sessions'] as List?)?.cast<SessionScore>() ?? [];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ZenCard(
                        padding: const EdgeInsets.symmetric(
                          vertical: ZenSpacing.md,
                          horizontal: ZenSpacing.sm,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _SheetStat(
                                label: 'QUESTIONS',
                                value: '$qCount',
                                tokens: tokens,
                              ),
                            ),
                            Expanded(
                              child: _SheetStat(
                                label: 'CORRECT',
                                value: '$correct',
                                valueColor: tokens.success,
                                tokens: tokens,
                              ),
                            ),
                            Expanded(
                              child: _SheetStat(
                                label: 'XP EARNED',
                                value: '+$xp',
                                valueColor: tokens.primary,
                                tokens: tokens,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: ZenSpacing.md),
                      if (sessions.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: ZenSpacing.md,
                          ),
                          child: Text(
                            'No sessions recorded on this day.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: tokens.textSecondary),
                          ),
                        )
                      else
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 220),
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: sessions.length,
                            separatorBuilder: (_, __) => Divider(
                              height: 1,
                              thickness: 1,
                              color: tokens.border,
                            ),
                            itemBuilder: (context, i) {
                              final s = sessions[i];
                              final pct = (s.accuracy * 100).round();
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: ZenSpacing.sm,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            s.topic,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(
                                                  color: tokens.textPrimary,
                                                ),
                                          ),
                                          Text(
                                            '${s.difficulty.toUpperCase()} · ${DateFormat('HH:mm').format(s.timestamp)}',
                                            style: ZenTypography.monoEyebrow(
                                              tokens.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '$pct%',
                                      style: ZenTypography.tabular(
                                        Theme.of(context)
                                            .textTheme
                                            .titleMedium!
                                            .copyWith(
                                              color: pct >= 80
                                                  ? tokens.success
                                                  : tokens.textPrimary,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  );
                },
                loading: () => const ZenSkeleton(
                  width: double.infinity,
                  height: 100,
                  borderRadius: 12,
                ),
                error: (_, __) => Text(
                  'Unable to load daily details.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: tokens.textSecondary),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showStreakMilestonesSheet(
    BuildContext context,
    ZenDesignTokens tokens,
    int bestStreak,
  ) {
    const milestones = [7, 14, 30, 100];
    ZenBottomSheet.show(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'CONSISTENCY',
            style: ZenTypography.monoEyebrow(tokens.textSecondary),
          ),
          const SizedBox(height: ZenSpacing.xs),
          Text(
            'Streak Milestones',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: tokens.textPrimary,
                ),
          ),
          const SizedBox(height: ZenSpacing.lg),
          for (final target in milestones) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: ZenSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$target-Day Streak',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: tokens.textPrimary),
                      ),
                      Text(
                        bestStreak >= target
                            ? 'REACHED'
                            : '${bestStreak.clamp(0, target)} / $target d',
                        style: ZenTypography.tabular(
                          ZenTypography.monoEyebrow(
                            bestStreak >= target
                                ? tokens.success
                                : tokens.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: ZenSpacing.xs),
                  ZenProgressLine(
                    progress: (bestStreak / target).clamp(0.0, 1.0),
                    height: 2.0,
                    color: bestStreak >= target
                        ? tokens.success
                        : tokens.primary,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showTopicActionsSheet(
    BuildContext context,
    ZenDesignTokens tokens,
    TopicStats topicStats,
  ) {
    final pct = (topicStats.averageAccuracy.clamp(0.0, 1.0) * 100).round();
    ZenBottomSheet.show(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'TOPIC MASTERY',
            style: ZenTypography.monoEyebrow(tokens.textSecondary),
          ),
          const SizedBox(height: ZenSpacing.xs),
          Text(
            topicStats.topic,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: tokens.textPrimary,
                ),
          ),
          const SizedBox(height: ZenSpacing.xs),
          Text(
            '${topicStats.totalPlayed} questions · $pct% average accuracy',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: tokens.textSecondary),
          ),
          const SizedBox(height: ZenSpacing.xl),
          ZenButton(
            label: 'Practice ${topicStats.topic}',
            variant: ZenButtonVariant.primary,
            onPressed: () {
              Navigator.of(context).pop();
              context.go(
                '/practice',
                extra: {
                  'topic': topicStats.topic,
                  'difficulty': 'Medium',
                  'isTimed': false,
                  'mode': 'standard',
                },
              );
            },
          ),
          const SizedBox(height: ZenSpacing.sm),
          ZenButton(
            label: 'View ${topicStats.topic} History',
            variant: ZenButtonVariant.secondary,
            onPressed: () {
              ref.read(historyTopicFilterProvider.notifier).state =
                  topicStats.topic;
              Navigator.of(context).pop();
              context.go('/history');
            },
          ),
        ],
      ),
    );
  }
}

class _SheetStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final ZenDesignTokens tokens;

  const _SheetStat({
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
        Text(label, style: ZenTypography.monoEyebrow(tokens.textSecondary)),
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

class _TopicMasteryRow extends StatelessWidget {
  final TopicStats topicStats;
  final VoidCallback onTap;

  const _TopicMasteryRow({
    required this.topicStats,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final acc = topicStats.averageAccuracy.clamp(0.0, 1.0);
    final pct = (acc * 100).round();
    final barColor = acc >= 0.8 ? tokens.success : tokens.primary;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ZenSpacing.md),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  topicStats.topic,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: tokens.textPrimary,
                      ),
                ),
              ),
              Text(
                '${topicStats.totalPlayed} Q',
                style: ZenTypography.monoEyebrow(tokens.textSecondary),
              ),
              const SizedBox(width: ZenSpacing.md),
              Text(
                '$pct%',
                style: ZenTypography.tabular(
                  Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: acc >= 0.8 ? tokens.success : tokens.textPrimary,
                      ) ??
                      TextStyle(color: tokens.textPrimary, fontSize: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: ZenSpacing.sm),
          ZenProgressLine(
            progress: acc,
            height: 2.0,
            color: barColor,
          ),
        ],
      ),
    ),
    );
  }
}
