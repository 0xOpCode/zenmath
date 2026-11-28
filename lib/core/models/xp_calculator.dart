class LevelProgress {
  final int level;
  final int totalXp;
  final int currentLevelXp;
  final int nextLevelXp;
  final double progressRatio;

  const LevelProgress({
    required this.level,
    required this.totalXp,
    required this.currentLevelXp,
    required this.nextLevelXp,
    required this.progressRatio,
  });

  int get xpToNextLevel => (nextLevelXp - currentLevelXp).clamp(0, nextLevelXp);
}

class SessionXpBreakdown {
  final int totalXp;
  final int baseXp;
  final int accuracyBonus;
  final int streakBonus;
  final int paceBonus;
  final int dailyBonus;
  final double difficultyMultiplier;
  final double topicWeight;

  const SessionXpBreakdown({
    required this.totalXp,
    required this.baseXp,
    required this.accuracyBonus,
    required this.streakBonus,
    required this.paceBonus,
    required this.dailyBonus,
    required this.difficultyMultiplier,
    required this.topicWeight,
  });
}

class XpCalculator {
  static double difficultyMultiplier(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return 1.0;
      case 'medium':
        return 1.5;
      case 'hard':
        return 2.2;
      default:
        return 1.0;
    }
  }

  static double topicWeight(String topic) {
    switch (topic.toLowerCase()) {
      case 'addition':
      case 'subtraction':
      case 'multiplication':
      case 'division':
        return 1.0;
      case 'percentages':
      case 'decimals':
      case 'mixed':
        return 1.15;
      case 'fractions':
      case 'powers':
        return 1.20;
      case 'algebra':
        return 1.25;
      default:
        return 1.0;
    }
  }

  static SessionXpBreakdown calculateBreakdown({
    required String topic,
    required String difficulty,
    required int score,
    required int totalQuestions,
    required int durationSeconds,
    required String mode,
    int bestStreak = 0,
    bool awardDailyBonus = false,
  }) {
    final diffMult = difficultyMultiplier(difficulty);
    final topicW = topicWeight(topic);

    if (score <= 0) {
      return SessionXpBreakdown(
        totalXp: 0,
        baseXp: 0,
        accuracyBonus: 0,
        streakBonus: 0,
        paceBonus: 0,
        dailyBonus: 0,
        difficultyMultiplier: diffMult,
        topicWeight: topicW,
      );
    }

    if (totalQuestions < 3) {
      final baseXp = score * 3;
      return SessionXpBreakdown(
        totalXp: baseXp,
        baseXp: baseXp,
        accuracyBonus: 0,
        streakBonus: 0,
        paceBonus: 0,
        dailyBonus: 0,
        difficultyMultiplier: diffMult,
        topicWeight: topicW,
      );
    }

    final wrongCount = (totalQuestions - score).clamp(0, totalQuestions);
    final baseXp = ((score * 10 + wrongCount * 2) * diffMult * topicW).round();

    final accuracy = score / totalQuestions;
    final int accuracyBonus;
    if (accuracy == 1.0) {
      accuracyBonus = (baseXp * 0.30).round();
    } else if (accuracy >= 0.80) {
      accuracyBonus = (baseXp * 0.15).round();
    } else {
      accuracyBonus = 0;
    }

    final int streakBonus = bestStreak >= 3
        ? (bestStreak * 2 * diffMult).round().clamp(0, 80)
        : 0;

    int paceBonus = 0;
    if (durationSeconds > 0 && accuracy >= 0.70) {
      final avgSec = durationSeconds / totalQuestions;
      if (avgSec <= 6.0) {
        paceBonus = (baseXp * 0.10).round();
      } else if (avgSec <= 10.0) {
        paceBonus = (baseXp * 0.05).round();
      }
    }

    final dailyBonus = awardDailyBonus ? 50 : 0;
    final totalXp = baseXp + accuracyBonus + streakBonus + paceBonus + dailyBonus;

    return SessionXpBreakdown(
      totalXp: totalXp,
      baseXp: baseXp,
      accuracyBonus: accuracyBonus,
      streakBonus: streakBonus,
      paceBonus: paceBonus,
      dailyBonus: dailyBonus,
      difficultyMultiplier: diffMult,
      topicWeight: topicW,
    );
  }

  static int calculateSessionXp({
    required String topic,
    required String difficulty,
    required int score,
    required int totalQuestions,
    required int durationSeconds,
    required String mode,
    int bestStreak = 0,
    bool awardDailyBonus = false,
  }) {
    return calculateBreakdown(
      topic: topic,
      difficulty: difficulty,
      score: score,
      totalQuestions: totalQuestions,
      durationSeconds: durationSeconds,
      mode: mode,
      bestStreak: bestStreak,
      awardDailyBonus: awardDailyBonus,
    ).totalXp;
  }

  static int xpForLevel(int level) {
    final l = level < 1 ? 1 : level;
    return 500 * l + 150 * (l - 1) * (l - 1);
  }

  static LevelProgress levelFromTotalXp(int totalXp) {
    final clampedTotal = totalXp < 0 ? 0 : totalXp;
    int level = 1;
    int remaining = clampedTotal;

    while (true) {
      final needed = xpForLevel(level);
      if (remaining < needed) {
        final ratio = (remaining / needed).clamp(0.0, 1.0);
        return LevelProgress(
          level: level,
          totalXp: clampedTotal,
          currentLevelXp: remaining,
          nextLevelXp: needed,
          progressRatio: ratio,
        );
      }
      remaining -= needed;
      level++;
    }
  }
}
