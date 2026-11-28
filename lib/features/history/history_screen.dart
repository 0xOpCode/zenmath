import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/models/xp_calculator.dart';
import '../../core/theme/zen_design_tokens.dart';
import '../../core/theme/zen_spacing.dart';
import '../../core/theme/zen_typography.dart';
import '../../core/utils/animations.dart';
import '../../core/widgets/zen_bottom_sheet.dart';
import '../../core/widgets/zen_button.dart';
import '../../core/widgets/zen_card.dart';
import '../../core/widgets/zen_skeleton.dart';
import '../../data/models/session_score.dart';
import '../../providers/progress_provider.dart';
import '../../providers/settings_provider.dart';

enum _HistoryFilter { all, timed, daily, needsReview }

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  _HistoryFilter _filter = _HistoryFilter.all;
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    ref.invalidate(sessionsProvider);
    await ref.read(sessionsProvider.future);
  }

  String _formatDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sessionDate = DateTime(date.year, date.month, date.day);

    if (sessionDate == today) return 'TODAY';
    if (sessionDate == today.subtract(const Duration(days: 1))) {
      return 'YESTERDAY';
    }
    if (now.difference(sessionDate).inDays < 7) {
      return DateFormat('EEEE').format(date).toUpperCase();
    }
    return DateFormat('MMM d, yyyy').format(date).toUpperCase();
  }

  List<SessionScore> _applyFilter(
    List<SessionScore> sessions,
    String? topicFilter,
  ) {
    var result = sessions;
    if (topicFilter != null && topicFilter.isNotEmpty) {
      result = result
          .where((s) => s.topic.toLowerCase() == topicFilter.toLowerCase())
          .toList();
    }
    switch (_filter) {
      case _HistoryFilter.all:
        return result;
      case _HistoryFilter.timed:
        return result.where((s) => s.mode == 'timed').toList();
      case _HistoryFilter.daily:
        return result.where((s) => s.mode == 'daily').toList();
      case _HistoryFilter.needsReview:
        return result.where((s) => s.accuracy < 0.8).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<({int tabIndex, int nonce})>(
      activeTabReselectProvider,
      (prev, next) {
        if (next.tabIndex == 1 && _scrollController.hasClients) {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
          );
        }
      },
    );

    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final sessionsAsync = ref.watch(sessionsProvider);
    final topicFilter = ref.watch(historyTopicFilterProvider);
    final settings = ref.watch(settingsProvider);
    final reduceMotion = ZenAnimations.shouldReduceMotion(
      context,
      animationsEnabled: settings.animationsEnabled,
    );
    final bottomPad = 104.0 + MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ZenSpacing.xl,
                    ZenSpacing.xl,
                    ZenSpacing.xl,
                    ZenSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SESSION LOG',
                        style: ZenTypography.monoEyebrow(tokens.textSecondary),
                      ),
                      const SizedBox(height: ZenSpacing.xs),
                      Text(
                        'History',
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              color: tokens.textPrimary,
                            ),
                      ),
                    ],
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: ZenSpacing.xl,
                    vertical: ZenSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'All',
                        selected: _filter == _HistoryFilter.all,
                        onTap: () => setState(() => _filter = _HistoryFilter.all),
                      ),
                      const SizedBox(width: ZenSpacing.sm),
                      _FilterChip(
                        label: 'Timed',
                        selected: _filter == _HistoryFilter.timed,
                        onTap: () =>
                            setState(() => _filter = _HistoryFilter.timed),
                      ),
                      const SizedBox(width: ZenSpacing.sm),
                      _FilterChip(
                        label: 'Daily',
                        selected: _filter == _HistoryFilter.daily,
                        onTap: () =>
                            setState(() => _filter = _HistoryFilter.daily),
                      ),
                      const SizedBox(width: ZenSpacing.sm),
                      _FilterChip(
                        label: 'Accuracy < 80%',
                        selected: _filter == _HistoryFilter.needsReview,
                        onTap: () => setState(
                          () => _filter = _HistoryFilter.needsReview,
                        ),
                      ),
                      if (topicFilter != null && topicFilter.isNotEmpty) ...[
                        const SizedBox(width: ZenSpacing.sm),
                        GestureDetector(
                          onTap: () {
                            ref.read(historyTopicFilterProvider.notifier).state =
                                null;
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: ZenSpacing.md,
                              vertical: ZenSpacing.xs + 2,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.primary.withValues(alpha: 0.12),
                              borderRadius: ZenRadii.fullRadius,
                              border: Border.all(
                                color: tokens.primary,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'Topic: $topicFilter  Clear',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: tokens.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Divider(height: 1, thickness: 1, color: tokens.border),
                Expanded(
                  child: sessionsAsync.when(
                    data: (sessions) {
                      if (sessions.isEmpty) {
                        return _buildEmptyState(
                          context,
                          tokens,
                          bottomPad,
                          isFiltered: false,
                        );
                      }

                      final filtered = _applyFilter(sessions, topicFilter);
                      if (filtered.isEmpty) {
                        return _buildEmptyState(
                          context,
                          tokens,
                          bottomPad,
                          isFiltered: true,
                        );
                      }

                      return RefreshIndicator(
                        onRefresh: _onRefresh,
                        color: tokens.primary,
                        backgroundColor: tokens.surface,
                        child: ListView.builder(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            ZenSpacing.xl,
                            ZenSpacing.lg,
                            ZenSpacing.xl,
                            bottomPad,
                          ),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final session = filtered[index];
                            final currDate = DateTime(
                              session.timestamp.year,
                              session.timestamp.month,
                              session.timestamp.day,
                            );
                            bool showHeader = index == 0;
                            if (index > 0) {
                              final prev = filtered[index - 1];
                              final prevDate = DateTime(
                                prev.timestamp.year,
                                prev.timestamp.month,
                                prev.timestamp.day,
                              );
                              showHeader = currDate != prevDate;
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (showHeader) ...[
                                  if (index != 0)
                                    const SizedBox(height: ZenSpacing.xl),
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: ZenSpacing.sm,
                                    ),
                                    child: Text(
                                      _formatDateHeader(session.timestamp),
                                      style: ZenTypography.monoEyebrow(
                                        tokens.textSecondary,
                                      ),
                                    ),
                                  ),
                                  Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: tokens.border,
                                  ),
                                ],
                                _SessionLedgerRow(
                                  session: session,
                                  index: index,
                                  reduceMotion: reduceMotion,
                                  onTap: () => _showSessionDetailSheet(
                                    context,
                                    tokens,
                                    session,
                                  ),
                                ),
                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: tokens.border,
                                ),
                              ],
                            );
                          },
                        ),
                      );
                    },
                    loading: () => Padding(
                      padding: EdgeInsets.fromLTRB(
                        ZenSpacing.xl,
                        ZenSpacing.lg,
                        ZenSpacing.xl,
                        bottomPad,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const ZenSkeleton(
                            width: 96,
                            height: 14,
                            borderRadius: 8,
                          ),
                          const SizedBox(height: ZenSpacing.md),
                          for (int i = 0; i < 5; i++) ...[
                            const ZenSkeleton(
                              width: double.infinity,
                              height: 64,
                              borderRadius: 12,
                            ),
                            const SizedBox(height: ZenSpacing.md),
                          ],
                        ],
                      ),
                    ),
                    error: (err, _) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(ZenSpacing.xl),
                        child: Text(
                          'Unable to load session history.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: tokens.textSecondary,
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    ZenDesignTokens tokens,
    double bottomPad, {
    required bool isFiltered,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        ZenSpacing.xl,
        ZenSpacing.xxl,
        ZenSpacing.xl,
        bottomPad,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 112,
              height: 112,
              child: CustomPaint(
                painter: _EditorialEmptyPainter(
                  inkColor: tokens.textPrimary,
                  ruleColor: tokens.borderStrong,
                  accentColor: tokens.primary,
                ),
              ),
            ),
            const SizedBox(height: ZenSpacing.xl),
            Text(
              isFiltered ? 'No matching sessions' : 'No sessions yet',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: tokens.textPrimary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: ZenSpacing.sm),
            Text(
              isFiltered
                  ? 'No sessions match this filter.'
                  : 'Finished sessions will show up here.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: tokens.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: ZenSpacing.xl),
            SizedBox(
              width: 200,
              child: ZenButton(
                label: isFiltered ? 'Show All' : 'Start Practicing',
                onPressed: () {
                  if (isFiltered) {
                    ref.read(historyTopicFilterProvider.notifier).state = null;
                    setState(() => _filter = _HistoryFilter.all);
                  } else {
                    context.go('/play');
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSessionDetailSheet(
    BuildContext context,
    ZenDesignTokens tokens,
    SessionScore session,
  ) {
    final pct = (session.accuracy * 100).round();
    final pace = session.totalQuestions > 0 && session.durationSeconds > 0
        ? '${(session.durationSeconds / session.totalQuestions).toStringAsFixed(1)}s/q'
        : '-';
    final breakdown = XpCalculator.calculateBreakdown(
      topic: session.topic,
      difficulty: session.difficulty,
      score: session.score,
      totalQuestions: session.totalQuestions,
      durationSeconds: session.durationSeconds,
      mode: session.mode,
    );

    ZenBottomSheet.show(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${session.difficulty.toUpperCase()} · ${session.mode.toUpperCase()}',
            style: ZenTypography.monoEyebrow(tokens.textSecondary),
          ),
          const SizedBox(height: ZenSpacing.xs),
          Text(
            session.topic,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: tokens.textPrimary,
                ),
          ),
          const SizedBox(height: ZenSpacing.xs),
          Text(
            DateFormat('MMM d, yyyy · HH:mm').format(session.timestamp),
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: tokens.textSecondary),
          ),
          const SizedBox(height: ZenSpacing.lg),
          ZenCard(
            padding: const EdgeInsets.symmetric(
              vertical: ZenSpacing.md,
              horizontal: ZenSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _HistorySheetStat(
                    label: 'SCORE',
                    value: '${session.score}/${session.totalQuestions}',
                    tokens: tokens,
                  ),
                ),
                Expanded(
                  child: _HistorySheetStat(
                    label: 'ACCURACY',
                    value: '$pct%',
                    valueColor: pct >= 80 ? tokens.success : tokens.textPrimary,
                    tokens: tokens,
                  ),
                ),
                Expanded(
                  child: _HistorySheetStat(
                    label: 'PACE',
                    value: pace,
                    tokens: tokens,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: ZenSpacing.md),
          ZenCard(
            padding: const EdgeInsets.all(ZenSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ESTIMATED XP',
                      style: ZenTypography.monoEyebrow(tokens.textSecondary),
                    ),
                    Text(
                      '+${breakdown.totalXp} XP',
                      style: ZenTypography.tabular(
                        ZenTypography.monoEyebrow(tokens.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: ZenSpacing.sm),
                _XpLine(
                  label: 'Base (${breakdown.difficultyMultiplier}x diff, ${breakdown.topicWeight}x topic)',
                  value: '+${breakdown.baseXp}',
                  tokens: tokens,
                ),
                if (breakdown.accuracyBonus > 0)
                  _XpLine(
                    label: 'Accuracy Bonus',
                    value: '+${breakdown.accuracyBonus}',
                    tokens: tokens,
                  ),
                if (breakdown.paceBonus > 0)
                  _XpLine(
                    label: 'Pace Bonus',
                    value: '+${breakdown.paceBonus}',
                    tokens: tokens,
                  ),
              ],
            ),
          ),
          const SizedBox(height: ZenSpacing.xl),
          ZenButton(
            label: 'Practice Again',
            variant: ZenButtonVariant.primary,
            onPressed: () {
              Navigator.of(context).pop();
              context.go(
                '/practice',
                extra: {
                  'topic': session.topic,
                  'difficulty': session.difficulty,
                  'isTimed': session.mode == 'timed',
                  'mode': session.mode,
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HistorySheetStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final ZenDesignTokens tokens;

  const _HistorySheetStat({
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

class _XpLine extends StatelessWidget {
  final String label;
  final String value;
  final ZenDesignTokens tokens;

  const _XpLine({
    required this.label,
    required this.value,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: tokens.textSecondary),
          ),
          Text(
            value,
            style: ZenTypography.tabular(
              Theme.of(context)
                  .textTheme
                  .bodySmall!
                  .copyWith(color: tokens.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: ZenAnimations.easeOutEditorial,
        padding: const EdgeInsets.symmetric(
          horizontal: ZenSpacing.md,
          vertical: ZenSpacing.xs + 2,
        ),
        decoration: BoxDecoration(
          color: selected ? tokens.surfaceVariant : tokens.surface,
          borderRadius: ZenRadii.fullRadius,
          border: Border.all(
            color: selected ? tokens.borderStrong : tokens.border,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: selected ? tokens.textPrimary : tokens.textSecondary,
                fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
              ),
        ),
      ),
    );
  }
}

class _SessionLedgerRow extends StatefulWidget {
  final SessionScore session;
  final int index;
  final bool reduceMotion;
  final VoidCallback onTap;

  const _SessionLedgerRow({
    required this.session,
    required this.index,
    required this.reduceMotion,
    required this.onTap,
  });

  @override
  State<_SessionLedgerRow> createState() => _SessionLedgerRowState();
}

class _SessionLedgerRowState extends State<_SessionLedgerRow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 260),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: ZenAnimations.easeOutEditorial,
      ),
    );
    _slideAnimation = Tween<Offset>(
      begin: widget.reduceMotion ? Offset.zero : const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: ZenAnimations.easeOutEditorial,
      ),
    );

    if (widget.reduceMotion) {
      _controller.value = 1.0;
    } else {
      Future.delayed(Duration(milliseconds: (widget.index % 8) * 35), () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatPace(SessionScore session) {
    if (session.durationSeconds <= 0 || session.totalQuestions <= 0) {
      return '${session.score}/${session.totalQuestions}';
    }
    final avg = session.durationSeconds / session.totalQuestions;
    return '${session.score}/${session.totalQuestions} · ${avg.toStringAsFixed(1)}s/q';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final accuracy = widget.session.accuracy;
    final accuracyPct = (accuracy * 100).round();
    final Color accuracyColor = accuracy >= 0.8
        ? tokens.success
        : (accuracy >= 0.5 ? tokens.textPrimary : tokens.error);

    final timeLabel = DateFormat('HH:mm').format(widget.session.timestamp);
    final modeLabel = widget.session.mode.toUpperCase();
    final diffLabel = widget.session.difficulty.toUpperCase();
    final meta = '$diffLabel · $modeLabel · $timeLabel · ${_formatPace(widget.session)}';

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: InkWell(
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: ZenSpacing.md),
            child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.session.topic,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: tokens.textPrimary,
                          ),
                    ),
                    const SizedBox(height: ZenSpacing.xxs),
                    Text(
                      meta,
                      style: ZenTypography.monoEyebrow(tokens.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: ZenSpacing.md),
              Text(
                '$accuracyPct%',
                style: ZenTypography.tabular(
                  Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: accuracyColor,
                      ) ??
                      TextStyle(color: accuracyColor, fontSize: 24),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _EditorialEmptyPainter extends CustomPainter {
  final Color inkColor;
  final Color ruleColor;
  final Color accentColor;

  _EditorialEmptyPainter({
    required this.inkColor,
    required this.ruleColor,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rulePaint = Paint()
      ..color = ruleColor
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final inkPaint = Paint()
      ..color = inkColor
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final accentPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    // Outer editorial frame
    final rect = Rect.fromLTWH(12, 12, size.width - 24, size.height - 24);
    canvas.drawRect(rect, rulePaint);

    // Horizontal ruled lines
    for (int i = 1; i <= 3; i++) {
      final y = 12 + (size.height - 24) * (i / 4);
      canvas.drawLine(
        Offset(22, y),
        Offset(size.width - 22, y),
        rulePaint,
      );
    }

    // Geometric ink circle + terracotta dot
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(center, 18, inkPaint);
    canvas.drawCircle(Offset(center.dx + 18, center.dy - 18), 3.5, accentPaint);
  }

  @override
  bool shouldRepaint(covariant _EditorialEmptyPainter oldDelegate) {
    return oldDelegate.inkColor != inkColor ||
        oldDelegate.ruleColor != ruleColor ||
        oldDelegate.accentColor != accentColor;
  }
}
