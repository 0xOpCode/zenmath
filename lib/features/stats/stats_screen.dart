import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/zen_design_tokens.dart';
import '../../core/theme/zen_spacing.dart';
import '../../core/theme/zen_typography.dart';
import '../../core/widgets/zen_card.dart';
import '../../core/widgets/zen_progress_line.dart';
import '../../core/widgets/zen_segmented_control.dart';
import '../../core/widgets/zen_skeleton.dart';
import '../../data/models/topic_stats.dart';
import '../../providers/progress_provider.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  int _selectedDays = 7; // 7, 30, 0 (All Time)

  @override
  Widget build(BuildContext context) {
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
                        'ANALYTICS',
                        style: ZenTypography.monoEyebrow(tokens.textSecondary),
                      ),
                      const SizedBox(height: ZenSpacing.xs),
                      Text(
                        'Statistics',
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
          'CONSISTENCY',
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
                      return Tooltip(
                        message:
                            '${DateFormat('MMM d').format(day)}: $count questions',
                        child: Container(
                          decoration: BoxDecoration(
                            color: fill,
                            borderRadius: BorderRadius.circular(6),
                            border: count > 0
                                ? null
                                : Border.all(
                                    color: tokens.border,
                                    width: 0.5,
                                  ),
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
          'ACCURACY TREND',
          style: ZenTypography.monoEyebrow(tokens.textSecondary),
        ),
        const SizedBox(height: ZenSpacing.xs),
        Text(
          'Session Precision',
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
  }) {
    return ZenCard(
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
  }

  Widget _buildChart(
    ZenDesignTokens tokens,
    List<Map<String, dynamic>> chartData,
  ) {
    if (chartData.isEmpty) {
      return Center(
        child: Text(
          'Not enough points to plot.',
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
          'By Discipline',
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
                  'Topic mastery will appear after your first completed session.',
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
                  _TopicMasteryRow(topicStats: ts),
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
}

class _TopicMasteryRow extends StatelessWidget {
  final TopicStats topicStats;

  const _TopicMasteryRow({required this.topicStats});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final acc = topicStats.averageAccuracy.clamp(0.0, 1.0);
    final pct = (acc * 100).round();
    final barColor = acc >= 0.8 ? tokens.success : tokens.primary;

    return Padding(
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
    );
  }
}
