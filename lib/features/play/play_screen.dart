import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/models/question_item.dart';
import '../../core/models/xp_calculator.dart';
import '../../core/services/platform_bridge.dart';
import '../../core/services/update_service.dart';
import '../../core/theme/zen_design_tokens.dart';
import '../../core/theme/zen_spacing.dart';
import '../../core/theme/zen_typography.dart';
import '../../core/utils/animations.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/update_prompt_sheet.dart';
import '../../core/widgets/zen_bottom_sheet.dart';
import '../../core/widgets/zen_button.dart';
import '../../core/widgets/zen_card.dart';
import '../../core/widgets/zen_chip_row.dart';
import '../../core/widgets/zen_progress_line.dart';
import '../../core/widgets/zen_segmented_control.dart';
import '../../data/models/topic_stats.dart';
import '../../providers/progress_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/streak_provider.dart';

class PlayScreen extends ConsumerStatefulWidget {
  const PlayScreen({super.key});

  @override
  ConsumerState<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends ConsumerState<PlayScreen> {
  static bool _checkedUpdateThisSession = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkForUpdatesOnLaunch();
    });
  }

  Future<void> _checkForUpdatesOnLaunch() async {
    if (_checkedUpdateThisSession) return;
    final settings = ref.read(settingsProvider);
    if (!settings.autoCheckUpdates) return;

    final snoozedUntil = settings.updateSnoozedUntilMs;
    if (snoozedUntil != null &&
        DateTime.now().millisecondsSinceEpoch < snoozedUntil) {
      return;
    }

    _checkedUpdateThisSession = true;

    try {
      final appInfo = await PlatformBridge.getAppInfo();
      final release = await UpdateService.checkForUpdate(
        currentVersion: appInfo.versionName,
      );
      if (release != null &&
          release.tagName != settings.skippedUpdateTag &&
          mounted) {
        if (settings.silentAutoUpdate &&
            appInfo.sdkInt >= 31 &&
            appInfo.isSelfInstaller &&
            await PlatformBridge.canRequestPackageInstalls()) {
          final path = await UpdateService.downloadApk(release.apkDownloadUrl);
          await PlatformBridge.installApk(path, commitOnStop: true);
        } else if (mounted) {
          await UpdatePromptSheet.show(
            context,
            release: release,
            ref: ref,
          );
        }
      }
    } catch (_) {
      // Silent failure on background launch check
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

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

  void _showDifficultySheet(
    BuildContext context,
    WidgetRef ref,
    String topic, {
    List<TopicStats> stats = const [],
  }) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final settings = ref.read(settingsProvider);
    String selectedDifficulty = settings.defaultDifficulty;
    int selectedCount = settings.questionCount;
    bool isTimed = false;
    String tableFocus = 'all';

    final stat = stats.cast<TopicStats?>().firstWhere(
          (s) => s?.topic == topic,
          orElse: () => null,
        );
    final hasPlayed = stat != null && stat.totalPlayed > 0;
    final accuracyPct = hasPlayed
        ? ((stat.totalCorrect / stat.totalPlayed) * 100).round()
        : 0;
    final showTableFocus =
        topic == 'Speed Tables' || topic == 'Multiplication';

    ZenBottomSheet.show(
      context,
      child: StatefulBuilder(
        builder: (context, setSheetState) {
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
              if (hasPlayed) ...[
                const SizedBox(height: ZenSpacing.xxs),
                Text(
                  '$accuracyPct% accuracy · ${stat.totalPlayed} solved',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: tokens.textSecondary,
                      ),
                ),
              ],
              const SizedBox(height: ZenSpacing.lg),
              Text(
                'Select difficulty',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tokens.textSoft,
                    ),
              ),
              const SizedBox(height: ZenSpacing.sm),
              ZenSegmentedControl<String>(
                groupValue: selectedDifficulty,
                onValueChanged: (val) =>
                    setSheetState(() => selectedDifficulty = val),
                values: const ['easy', 'medium', 'hard'],
                labels: const ['Easy', 'Medium', 'Hard'],
              ),
              const SizedBox(height: ZenSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isTimed ? 'Timed Sprint' : 'Question Count',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: tokens.textSoft,
                        ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      ZenHaptics.selection();
                      setSheetState(() => isTimed = !isTimed);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ZenSpacing.sm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isTimed
                            ? tokens.bandBackground
                            : tokens.surfaceWarm,
                        borderRadius: ZenRadii.smRadius,
                        border: Border.all(
                          color: isTimed
                              ? tokens.bandBackground
                              : tokens.border,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '60s Sprint',
                        style: ZenTypography.monoEyebrow(
                          isTimed ? tokens.bandText : tokens.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (!isTimed) ...[
                const SizedBox(height: ZenSpacing.sm),
                ZenChipRow<int>(
                  value: selectedCount,
                  options: const [5, 10, 15, 20],
                  labelBuilder: (c) => '$c Qs',
                  onChanged: (val) =>
                      setSheetState(() => selectedCount = val),
                ),
              ],
              if (showTableFocus) ...[
                const SizedBox(height: ZenSpacing.lg),
                Text(
                  'Table Focus',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: tokens.textSoft,
                      ),
                ),
                const SizedBox(height: ZenSpacing.sm),
                ZenChipRow<String>(
                  value: tableFocus,
                  options: const ['all', '12x', '13_15', '16_20', 'squares'],
                  labelBuilder: (f) {
                    switch (f) {
                      case '12x':
                        return 'Up to 12x';
                      case '13_15':
                        return '13-15';
                      case '16_20':
                        return '16-20';
                      case 'squares':
                        return 'Squares';
                      default:
                        return 'All';
                    }
                  },
                  onChanged: (val) => setSheetState(() => tableFocus = val),
                ),
              ],
              const SizedBox(height: ZenSpacing.xl),
              ZenButton(
                label: isTimed ? 'Start 60s Sprint' : 'Begin Session',
                variant: ZenButtonVariant.primary,
                onPressed: () {
                  Navigator.pop(context);
                  context.push(
                    '/practice',
                    extra: {
                      'topic': topic,
                      'difficulty': selectedDifficulty,
                      'isTimed': isTimed,
                      'mode': isTimed ? 'timed' : 'standard',
                      'questionCountOverride': isTimed ? null : selectedCount,
                      'timedDurationSeconds': isTimed ? 60 : null,
                      'tableFocus': showTableFocus ? tableFocus : null,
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

  void _showStreakSheet(BuildContext context, WidgetRef ref, int streak) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    ZenBottomSheet.show(
      context,
      child: Consumer(
        builder: (context, ref, _) {
          final bestAsync = ref.watch(bestStreakProvider);
          final best = bestAsync.valueOrNull ?? streak;
          final clampedDots = streak.clamp(0, 7);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'CONSISTENCY',
                style: ZenTypography.monoEyebrow(tokens.textSecondary),
              ),
              const SizedBox(height: ZenSpacing.xs),
              Text(
                '$streak ${streak == 1 ? 'Day' : 'Days'} Streak',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: tokens.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: ZenSpacing.sm),
              Text(
                'Longest streak: $best ${best == 1 ? 'day' : 'days'}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tokens.textSecondary,
                    ),
              ),
              const SizedBox(height: ZenSpacing.lg),
              Text(
                'LAST 7 DAYS',
                style: ZenTypography.monoEyebrow(tokens.textSecondary),
              ),
              const SizedBox(height: ZenSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(7, (index) {
                  final isActive = index >= (7 - clampedDots);
                  return Expanded(
                    child: Container(
                      height: 8,
                      margin: EdgeInsets.only(right: index < 6 ? 6 : 0),
                      decoration: BoxDecoration(
                        color: isActive ? tokens.primary : tokens.surfaceWarm,
                        borderRadius: ZenRadii.xsRadius,
                        border: Border.all(
                          color: isActive ? tokens.primary : tokens.border,
                          width: 1,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: ZenSpacing.lg),
              Text(
                'Complete at least one practice session or Daily Challenge each day to keep your streak alive.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: tokens.textSoft,
                    ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDailyGoalSheet(
    BuildContext context,
    WidgetRef ref,
    int answered,
    int goal,
  ) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    int selectedGoal = goal;
    ZenBottomSheet.show(
      context,
      child: StatefulBuilder(
        builder: (context, setSheetState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'DAILY TARGET',
                style: ZenTypography.monoEyebrow(tokens.textSecondary),
              ),
              const SizedBox(height: ZenSpacing.xs),
              Text(
                '$answered / $selectedGoal questions today',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: tokens.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: ZenSpacing.lg),
              Text(
                'Adjust daily goal',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tokens.textSoft,
                    ),
              ),
              const SizedBox(height: ZenSpacing.sm),
              ZenChipRow<int>(
                value: selectedGoal,
                options: const [10, 20, 30, 50],
                labelBuilder: (g) => '$g Qs',
                onChanged: (val) {
                  setSheetState(() => selectedGoal = val);
                  ref.read(settingsProvider.notifier).updateDailyGoal(val);
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void _showLevelSheet(
    BuildContext context,
    Map<String, int> xpData,
  ) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final totalXp = xpData['totalXp'] ?? 0;
    final lp = XpCalculator.levelFromTotalXp(totalXp);
    final remaining = (lp.nextLevelXp - lp.currentLevelXp).clamp(0, lp.nextLevelXp);

    ZenBottomSheet.show(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'EXPERIENCE',
            style: ZenTypography.monoEyebrow(tokens.textSecondary),
          ),
          const SizedBox(height: ZenSpacing.xs),
          Text(
            'Level ${lp.level}',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: ZenSpacing.sm),
          Text(
            '$totalXp total XP · $remaining XP to Level ${lp.level + 1}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tokens.textSecondary,
                ),
          ),
          const SizedBox(height: ZenSpacing.lg),
          Text(
            'XP SCALING',
            style: ZenTypography.monoEyebrow(tokens.textSecondary),
          ),
          const SizedBox(height: ZenSpacing.xs),
          Text(
            '+10 XP per correct answer · +20 XP accuracy bonus (80%+) · +50 XP Daily Challenge bonus',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: tokens.textSoft,
                ),
          ),
        ],
      ),
    );
  }

  void _showDailyChallengeSheet(
    BuildContext context,
    WidgetRef ref,
    bool isDone,
    AppSettings settings,
  ) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    ZenBottomSheet.show(
      context,
      child: Consumer(
        builder: (context, ref, _) {
          final todaySessionAsync = ref.watch(dailyChallengeTodaySessionProvider);
          final session = todaySessionAsync.valueOrNull;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'DAILY CHALLENGE',
                style: ZenTypography.monoEyebrow(tokens.textSecondary),
              ),
              const SizedBox(height: ZenSpacing.xs),
              Text(
                isDone ? 'Completed Today' : '+50 XP Daily Bonus',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: tokens.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: ZenSpacing.sm),
              if (isDone && session != null)
                Text(
                  'Score: ${session.score} / ${session.totalQuestions} · Time: ${session.durationSeconds}s',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: tokens.textSecondary,
                      ),
                )
              else
                Text(
                  'Complete today\'s 10-question mixed set to earn a +50 XP bonus. Resets at midnight.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: tokens.textSoft,
                      ),
                ),
              const SizedBox(height: ZenSpacing.xl),
              ZenButton(
                label: isDone ? 'Replay Challenge' : 'Play Daily Challenge',
                variant: ZenButtonVariant.primary,
                onPressed: () {
                  Navigator.pop(context);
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
              ),
            ],
          );
        },
      ),
    );
  }

  void _showCustomDrillSheet(BuildContext context, WidgetRef ref) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final settings = ref.read(settingsProvider);
    final allTopics =
        QuestionGenerator.topics.map((t) => t['name'] ?? '').where((n) => n.isNotEmpty).toList();
    final Set<String> selectedTopics = {allTopics.first, allTopics[1]};
    String selectedDifficulty = settings.defaultDifficulty;
    String selectedFormat = '10 Qs';

    ZenBottomSheet.show(
      context,
      child: StatefulBuilder(
        builder: (context, setSheetState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'CUSTOM DRILL',
                style: ZenTypography.monoEyebrow(tokens.textSecondary),
              ),
              const SizedBox(height: ZenSpacing.xs),
              Text(
                'Build your own set',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: tokens.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: ZenSpacing.lg),
              Text(
                'Topics (${selectedTopics.length} selected)',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tokens.textSoft,
                    ),
              ),
              const SizedBox(height: ZenSpacing.sm),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: allTopics.map((topicName) {
                  final isSelected = selectedTopics.contains(topicName);
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      ZenHaptics.selection();
                      setSheetState(() {
                        if (isSelected && selectedTopics.length > 1) {
                          selectedTopics.remove(topicName);
                        } else {
                          selectedTopics.add(topicName);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? tokens.bandBackground
                            : tokens.surfaceWarm,
                        borderRadius: ZenRadii.smRadius,
                        border: Border.all(
                          color: isSelected
                              ? tokens.bandBackground
                              : tokens.border,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        topicName,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? tokens.bandText
                                  : tokens.textPrimary,
                            ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: ZenSpacing.lg),
              Text(
                'Difficulty',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tokens.textSoft,
                    ),
              ),
              const SizedBox(height: ZenSpacing.sm),
              ZenSegmentedControl<String>(
                groupValue: selectedDifficulty,
                onValueChanged: (val) =>
                    setSheetState(() => selectedDifficulty = val),
                values: const ['easy', 'medium', 'hard'],
                labels: const ['Easy', 'Medium', 'Hard'],
              ),
              const SizedBox(height: ZenSpacing.lg),
              Text(
                'Format',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tokens.textSoft,
                    ),
              ),
              const SizedBox(height: ZenSpacing.sm),
              ZenChipRow<String>(
                value: selectedFormat,
                options: const ['10 Qs', '20 Qs', '60s', '120s'],
                labelBuilder: (f) => f,
                onChanged: (val) => setSheetState(() => selectedFormat = val),
              ),
              const SizedBox(height: ZenSpacing.xl),
              ZenButton(
                label: 'Start Custom Drill',
                variant: ZenButtonVariant.primary,
                onPressed: () {
                  Navigator.pop(context);
                  final isTimed =
                      selectedFormat == '60s' || selectedFormat == '120s';
                  final int? qCount = selectedFormat == '10 Qs'
                      ? 10
                      : (selectedFormat == '20 Qs' ? 20 : null);
                  final int? timedSec = selectedFormat == '60s'
                      ? 60
                      : (selectedFormat == '120s' ? 120 : null);
                  final topicList = selectedTopics.toList();
                  context.push(
                    '/practice',
                    extra: {
                      'topic':
                          topicList.length == 1 ? topicList.first : 'Mixed',
                      'topics': topicList,
                      'difficulty': selectedDifficulty,
                      'isTimed': isTimed,
                      'mode': 'custom',
                      'questionCountOverride': qCount,
                      'timedDurationSeconds': timedSec,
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
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final streakAsync = ref.watch(streakProvider);
    final xpAsync = ref.watch(xpProvider);
    final dailyGoalAsync = ref.watch(dailyGoalProgressProvider);
    final dailyDoneAsync = ref.watch(dailyChallengeCompletedProvider);
    final masteryAsync = ref.watch(topicMasteryProvider);
    final settings = ref.watch(settingsProvider);
    final bottomClearance = 108.0 + MediaQuery.paddingOf(context).bottom;

    ref.listen<({int tabIndex, int nonce})>(activeTabReselectProvider,
        (prev, next) {
      if (next.tabIndex == 0 && _scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 280),
          curve: ZenAnimations.easeOutEditorial,
        );
      }
    });

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              controller: _scrollController,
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
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              ZenHaptics.selection();
                              _showStreakSheet(
                                context,
                                ref,
                                streakAsync.valueOrNull ?? 0,
                              );
                            },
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
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              ZenHaptics.selection();
                              final goalData = dailyGoalAsync.valueOrNull;
                              _showDailyGoalSheet(
                                context,
                                ref,
                                goalData?['answered'] ?? 0,
                                goalData?['goal'] ?? settings.dailyGoal,
                              );
                            },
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
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              ZenHaptics.selection();
                              final xpData = xpAsync.valueOrNull;
                              if (xpData != null) {
                                _showLevelSheet(context, xpData);
                              }
                            },
                            child: xpAsync.when(
                            data: (xpData) {
                              final level = xpData['level'] ?? 1;
                              final currentLevelXp = xpData['currentLevelXp'] ?? 0;
                              final nextLevelXp = xpData['nextLevelXp'] ?? 100;
                              final double levelProgress = nextLevelXp > 0
                                  ? (currentLevelXp / nextLevelXp).clamp(0.0, 1.0)
                                  : 0.0;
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
                                    '$currentLevelXp / $nextLevelXp XP',
                                    style: ZenTypography.tabular(
                                      ZenTypography.monoEyebrow(
                                          tokens.textSecondary),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  ZenProgressLine(
                                    progress: levelProgress,
                                    height: 2.0,
                                  ),
                                ],
                              );
                            },
                            loading: () => const SizedBox(height: 36),
                            error: (_, __) => const SizedBox.shrink(),
                          ),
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
                                    'TODAY',
                                    style: ZenTypography.monoEyebrow(
                                      tokens.bandText.withValues(alpha: 0.72),
                                    ),
                                  ),
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {
                                      ZenHaptics.selection();
                                      _showDailyChallengeSheet(
                                        context,
                                        ref,
                                        isDone,
                                        settings,
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: ZenSpacing.sm,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDone
                                            ? const Color(0xFF5E7245)
                                            : const Color(0xFFC96442),
                                        borderRadius: ZenRadii.xsRadius,
                                        border: Border.all(
                                          color: isDone
                                              ? const Color(0xFF788C5D)
                                              : tokens.primary,
                                          width: 1.0,
                                        ),
                                      ),
                                      child: Text(
                                        isDone ? 'COMPLETED' : '+50 XP',
                                        style: ZenTypography.monoEyebrow(
                                          const Color(0xFFFAF9F5),
                                        ),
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
                                '10 mixed questions · resets at midnight',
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
                                        isDone ? 'Replay' : 'Play',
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
                                    'Start',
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
                          ? 'Not practiced yet'
                          : '${((stat.totalCorrect / stat.totalPlayed) * 100).round()}% accuracy · ${stat.totalPlayed} solved';

                      return Column(
                        children: [
                          ZenCard(
                            backgroundColor: tokens.surfaceWarm,
                            padding: const EdgeInsets.all(ZenSpacing.lg),
                            onTap: () {
                              ZenHaptics.selection();
                              _showDifficultySheet(
                                context,
                                ref,
                                focusTopic,
                                stats: stats,
                              );
                            },
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'SUGGESTED',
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
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    ZenHaptics.selection();
                                    context.push(
                                      '/practice',
                                      extra: {
                                        'topic': focusTopic,
                                        'difficulty': settings.defaultDifficulty,
                                        'isTimed': false,
                                        'mode': 'warmup',
                                        'questionCountOverride': 5,
                                      },
                                    );
                                  },
                                  child: Container(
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
                                          'Warmup (5 Qs)',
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
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: ZenSpacing.md),
                          ZenCard(
                            backgroundColor: tokens.surface,
                            padding: const EdgeInsets.symmetric(
                              horizontal: ZenSpacing.lg,
                              vertical: ZenSpacing.md,
                            ),
                            onTap: () {
                              ZenHaptics.selection();
                              _showCustomDrillSheet(context, ref);
                            },
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'CUSTOM DRILL',
                                        style: ZenTypography.monoEyebrow(
                                            tokens.textSecondary),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Combine topics & format',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              color: tokens.textPrimary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.tune_rounded,
                                  size: 18,
                                  color: tokens.primary,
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
          'BASICS',
          style: ZenTypography.monoEyebrow(tokens.textSecondary),
        ),
        const SizedBox(height: ZenSpacing.sm),
        _buildTopicGroupCard(context, ref, tokens, coreTopics, byTopic),
        const SizedBox(height: ZenSpacing.xl),
        Text(
          'FURTHER PRACTICE',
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
        _showDifficultySheet(
          context,
          ref,
          name,
          stats: byTopic.values.toList(),
        );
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
