import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/models/xp_calculator.dart';
import '../data/models/daily_progress.dart';
import '../data/models/session_score.dart';
import '../data/models/topic_stats.dart';
import 'db_provider.dart';
import 'settings_provider.dart';
import 'streak_provider.dart';

const _dailyChallengeKey = 'dailyChallengeCompletedDate';

String _dateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

final historyTopicFilterProvider = StateProvider<String?>((ref) => null);

final activeTabReselectProvider =
    StateProvider<({int tabIndex, int nonce})>((ref) => (tabIndex: -1, nonce: 0));

final dailyDetailProvider =
    FutureProvider.autoDispose.family<Map<String, dynamic>, DateTime>((ref, day) async {
  final isarService = ref.watch(dbProvider);
  final isar = await isarService.db;
  final normalizedDay = DateTime(day.year, day.month, day.day);

  final allProgress = await isar.collection<DailyProgress>().where().findAll();
  int questionsAnswered = 0;
  int correctAnswers = 0;
  int xpEarned = 0;
  for (final p in allProgress) {
    if (p.date.year == normalizedDay.year &&
        p.date.month == normalizedDay.month &&
        p.date.day == normalizedDay.day) {
      questionsAnswered += p.questionsAnswered;
      correctAnswers += p.correctAnswers;
      xpEarned += p.xpEarned;
    }
  }

  final allSessions =
      await isar.collection<SessionScore>().where().sortByTimestampDesc().findAll();
  final sessions = allSessions
      .where(
        (s) =>
            s.timestamp.year == normalizedDay.year &&
            s.timestamp.month == normalizedDay.month &&
            s.timestamp.day == normalizedDay.day,
      )
      .toList();

  return {
    'date': normalizedDay,
    'questionsAnswered': questionsAnswered,
    'correctAnswers': correctAnswers,
    'xpEarned': xpEarned,
    'sessions': sessions,
  };
});

final dailyChallengeTodaySessionProvider =
    FutureProvider.autoDispose<SessionScore?>((ref) async {
  final isarService = ref.watch(dbProvider);
  final isar = await isarService.db;
  final now = DateTime.now();
  final allSessions =
      await isar.collection<SessionScore>().where().sortByTimestampDesc().findAll();
  for (final s in allSessions) {
    if (s.mode == 'daily' &&
        s.timestamp.year == now.year &&
        s.timestamp.month == now.month &&
        s.timestamp.day == now.day) {
      return s;
    }
  }
  return null;
});

final progressProvider = Provider((ref) => ProgressService(ref));

final weeklyProgressProvider = FutureProvider.autoDispose<List<DailyProgress>>((ref) async {
  final isarService = ref.watch(dbProvider);
  final isar = await isarService.db;

  final now = DateTime.now();
  final weekAgo = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));

  final allProgress = await isar.collection<DailyProgress>().where().findAll();

  final weekly = allProgress.where((p) => !p.date.isBefore(weekAgo)).toList();
  weekly.sort((a, b) => a.date.compareTo(b.date));

  return weekly;
});

final xpProvider = FutureProvider.autoDispose<Map<String, int>>((ref) async {
  final isarService = ref.watch(dbProvider);
  final isar = await isarService.db;
  final allProgress = await isar.collection<DailyProgress>().where().findAll();

  int totalXp = 0;
  for (final p in allProgress) {
    totalXp += p.xpEarned;
  }

  final progress = XpCalculator.levelFromTotalXp(totalXp);

  return {
    'totalXp': progress.totalXp,
    'level': progress.level,
    'currentLevelXp': progress.currentLevelXp,
    'nextLevelXp': progress.nextLevelXp,
  };
});

final sessionsProvider = FutureProvider.autoDispose<List<SessionScore>>((ref) async {
  final isarService = ref.watch(dbProvider);
  final isar = await isarService.db;
  return await isar.collection<SessionScore>().where().sortByTimestampDesc().findAll();
});

final dailyChallengeCompletedProvider = FutureProvider.autoDispose<bool>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString(_dailyChallengeKey);
  return saved == _dateKey(DateTime.now());
});

final dailyGoalProgressProvider = FutureProvider.autoDispose<Map<String, int>>((ref) async {
  final isarService = ref.watch(dbProvider);
  final isar = await isarService.db;
  final goal = ref.watch(settingsProvider).dailyGoal;

  final now = DateTime.now();
  final todayStart = DateTime(now.year, now.month, now.day);
  final allProgress = await isar.collection<DailyProgress>().where().findAll();

  int answered = 0;
  for (final p in allProgress) {
    if (p.date.year == todayStart.year &&
        p.date.month == todayStart.month &&
        p.date.day == todayStart.day) {
      answered = p.questionsAnswered;
      break;
    }
  }

  return {'answered': answered, 'goal': goal};
});

final topicMasteryProvider = FutureProvider.autoDispose<List<TopicStats>>((ref) async {
  final isarService = ref.watch(dbProvider);
  final isar = await isarService.db;
  final stats = await isar.collection<TopicStats>().where().findAll();
  stats.sort((a, b) => a.averageAccuracy.compareTo(b.averageAccuracy));
  return stats;
});

final heatmapProvider = FutureProvider.autoDispose<Map<DateTime, int>>((ref) async {
  final isarService = ref.watch(dbProvider);
  final isar = await isarService.db;
  final allProgress = await isar.collection<DailyProgress>().where().findAll();

  final Map<DateTime, int> map = {};
  for (final p in allProgress) {
    final day = DateTime(p.date.year, p.date.month, p.date.day);
    map[day] = (map[day] ?? 0) + p.questionsAnswered;
  }
  return map;
});

final bestStreakProvider = FutureProvider.autoDispose<int>((ref) async {
  final isarService = ref.watch(dbProvider);
  final isar = await isarService.db;
  final allProgress = await isar.collection<DailyProgress>().where().findAll();
  if (allProgress.isEmpty) return 0;

  final days = allProgress
      .where((p) => p.questionsAnswered > 0)
      .map((p) => DateTime(p.date.year, p.date.month, p.date.day))
      .toSet()
      .toList()
    ..sort();

  if (days.isEmpty) return 0;

  int best = 1;
  int current = 1;
  for (int i = 1; i < days.length; i++) {
    final diff = days[i].difference(days[i - 1]).inDays;
    if (diff == 1) {
      current++;
      if (current > best) best = current;
    } else if (diff > 1) {
      current = 1;
    }
  }
  return best;
});

final statsProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, int>((ref, days) async {
  final isarService = ref.watch(dbProvider);
  final isar = await isarService.db;

  final now = DateTime.now();
  final cutoff = days > 0
      ? DateTime(now.year, now.month, now.day).subtract(Duration(days: days))
      : DateTime.fromMillisecondsSinceEpoch(0);

  final allSessions = await isar.collection<SessionScore>().where().sortByTimestamp().findAll();
  final allProgress = await isar.collection<DailyProgress>().where().sortByDate().findAll();

  final sessions = days > 0
      ? allSessions.where((s) => !s.timestamp.isBefore(cutoff)).toList()
      : allSessions;
  final progress = days > 0
      ? allProgress.where((p) => !p.date.isBefore(cutoff)).toList()
      : allProgress;

  final totalSessions = sessions.length;
  double avgAccuracy = 0;
  if (totalSessions > 0) {
    final totalAcc = sessions.fold(0.0, (sum, s) => sum + s.accuracy);
    avgAccuracy = totalAcc / totalSessions;
  }

  final totalXp = progress.fold(0, (sum, p) => sum + p.xpEarned);

  final Map<String, List<SessionScore>> byTopic = {};
  for (final s in sessions) {
    byTopic.putIfAbsent(s.topic, () => []).add(s);
  }

  final List<Map<String, dynamic>> topicStats = [];
  byTopic.forEach((topic, list) {
    final acc = list.fold(0.0, (sum, s) => sum + s.accuracy) / list.length;
    topicStats.add({'topic': topic, 'accuracy': acc, 'sessions': list.length});
  });
  topicStats.sort((a, b) => (b['sessions'] as int).compareTo(a['sessions'] as int));

  final Map<DateTime, double> dailyAcc = {};
  final Map<DateTime, int> dailyCount = {};
  for (final s in sessions) {
    final d = DateTime(s.timestamp.year, s.timestamp.month, s.timestamp.day);
    dailyAcc[d] = (dailyAcc[d] ?? 0.0) + s.accuracy;
    dailyCount[d] = (dailyCount[d] ?? 0) + 1;
  }

  final List<Map<String, dynamic>> chartData = [];
  dailyAcc.forEach((d, accSum) {
    chartData.add({
      'date': d,
      'accuracy': accSum / dailyCount[d]!,
    });
  });
  chartData.sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));

  return {
    'totalSessions': totalSessions,
    'avgAccuracy': avgAccuracy,
    'totalXp': totalXp,
    'topicStats': topicStats,
    'chartData': chartData,
  };
});

class ProgressService {
  final Ref ref;
  ProgressService(this.ref);

  Future<int> saveSession(
    String topic,
    String difficulty,
    int score,
    int totalQuestions, {
    int durationSeconds = 0,
    String mode = 'standard',
    int bestStreak = 0,
  }) async {
    final isarService = ref.read(dbProvider);
    final isar = await isarService.db;

    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

    bool awardDailyBonus = false;
    if (mode == 'daily') {
      final prefs = await SharedPreferences.getInstance();
      final key = _dateKey(now);
      if (prefs.getString(_dailyChallengeKey) != key) {
        awardDailyBonus = true;
        await prefs.setString(_dailyChallengeKey, key);
      }
    }

    final xpEarned = XpCalculator.calculateSessionXp(
      topic: topic,
      difficulty: difficulty,
      score: score,
      totalQuestions: totalQuestions,
      durationSeconds: durationSeconds,
      mode: mode,
      bestStreak: bestStreak,
      awardDailyBonus: awardDailyBonus,
    );

    final session = SessionScore()
      ..topic = topic
      ..difficulty = difficulty
      ..score = score
      ..totalQuestions = totalQuestions
      ..timestamp = now
      ..durationSeconds = durationSeconds
      ..mode = mode;

    await isar.writeTxn(() async {
      await isar.collection<SessionScore>().put(session);

      // Upsert TopicStats
      final existingTopic = await isar
          .collection<TopicStats>()
          .filter()
          .topicEqualTo(topic)
          .findFirst();

      final topicStat = existingTopic ??
          (TopicStats()
            ..topic = topic
            ..totalPlayed = 0
            ..totalCorrect = 0);

      topicStat.totalPlayed += totalQuestions;
      topicStat.totalCorrect += score;
      await isar.collection<TopicStats>().put(topicStat);

      // Upsert DailyProgress
      final existingProgress = await isar.collection<DailyProgress>().where().findAll();
      DailyProgress todayProgress;
      try {
        todayProgress = existingProgress.firstWhere((p) => p.date == todayStart);
      } catch (_) {
        todayProgress = DailyProgress()
          ..date = todayStart
          ..questionsAnswered = 0
          ..correctAnswers = 0
          ..xpEarned = 0;
      }

      todayProgress.questionsAnswered += totalQuestions;
      todayProgress.correctAnswers += score;
      todayProgress.xpEarned += xpEarned;

      await isar.collection<DailyProgress>().put(todayProgress);
    });

    _invalidateAll();
    return xpEarned;
  }

  Future<void> markDailyChallengeCompleted(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dailyChallengeKey, _dateKey(date));
    ref.invalidate(dailyChallengeCompletedProvider);
  }

  Future<void> clearAllData() async {
    final isarService = ref.read(dbProvider);
    await isarService.clearAllData();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_dailyChallengeKey);
    _invalidateAll();
  }

  void _invalidateAll() {
    ref.invalidate(weeklyProgressProvider);
    ref.invalidate(xpProvider);
    ref.invalidate(sessionsProvider);
    ref.invalidate(statsProvider);
    ref.invalidate(dailyChallengeCompletedProvider);
    ref.invalidate(dailyChallengeTodaySessionProvider);
    ref.invalidate(dailyDetailProvider);
    ref.invalidate(dailyGoalProgressProvider);
    ref.invalidate(topicMasteryProvider);
    ref.invalidate(heatmapProvider);
    ref.invalidate(bestStreakProvider);
    ref.invalidate(streakProvider);
  }
}
