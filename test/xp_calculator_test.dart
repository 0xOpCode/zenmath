import 'package:flutter_test/flutter_test.dart';
import 'package:zenmath/core/models/xp_calculator.dart';

void main() {
  group('XpCalculator.difficultyMultiplier', () {
    test('returns expected multipliers for known difficulties and default', () {
      expect(XpCalculator.difficultyMultiplier('easy'), 1.0);
      expect(XpCalculator.difficultyMultiplier('Medium'), 1.5);
      expect(XpCalculator.difficultyMultiplier('HARD'), 2.2);
      expect(XpCalculator.difficultyMultiplier('unknown'), 1.0);
    });
  });

  group('XpCalculator.topicWeight', () {
    test('returns expected weights for all topic tiers', () {
      expect(XpCalculator.topicWeight('Addition'), 1.0);
      expect(XpCalculator.topicWeight('Subtraction'), 1.0);
      expect(XpCalculator.topicWeight('Multiplication'), 1.0);
      expect(XpCalculator.topicWeight('Division'), 1.0);
      expect(XpCalculator.topicWeight('Percentages'), 1.15);
      expect(XpCalculator.topicWeight('Decimals'), 1.15);
      expect(XpCalculator.topicWeight('Mixed'), 1.15);
      expect(XpCalculator.topicWeight('Fractions'), 1.20);
      expect(XpCalculator.topicWeight('Powers'), 1.20);
      expect(XpCalculator.topicWeight('Algebra'), 1.25);
      expect(XpCalculator.topicWeight('Other'), 1.0);
    });
  });

  group('XpCalculator.calculateBreakdown', () {
    test('anti-spam floor returns 0 XP when score <= 0', () {
      final breakdown = XpCalculator.calculateBreakdown(
        topic: 'Algebra',
        difficulty: 'hard',
        score: 0,
        totalQuestions: 10,
        durationSeconds: 30,
        mode: 'standard',
        bestStreak: 5,
        awardDailyBonus: true,
      );
      expect(breakdown.totalXp, 0);
      expect(breakdown.baseXp, 0);
      expect(breakdown.dailyBonus, 0);
    });

    test('anti-spam floor awards minimal XP and no bonuses for < 3 questions', () {
      final breakdown = XpCalculator.calculateBreakdown(
        topic: 'Algebra',
        difficulty: 'hard',
        score: 2,
        totalQuestions: 2,
        durationSeconds: 5,
        mode: 'daily',
        bestStreak: 2,
        awardDailyBonus: true,
      );
      expect(breakdown.baseXp, 6);
      expect(breakdown.accuracyBonus, 0);
      expect(breakdown.streakBonus, 0);
      expect(breakdown.paceBonus, 0);
      expect(breakdown.dailyBonus, 0);
      expect(breakdown.totalXp, 6);
    });

    test('computes base, 100% accuracy, streak, pace, and daily bonuses', () {
      // 10/10, medium (1.5), Algebra (1.25) -> base = (100 * 1.5 * 1.25).round() = 188
      // accuracy 1.0 -> (188 * 0.30).round() = 56
      // bestStreak 10 -> (10 * 2 * 1.5).round() = 30
      // avgSec 50/10 = 5.0 <= 6.0 -> (188 * 0.10).round() = 19
      // dailyBonus = 50
      final breakdown = XpCalculator.calculateBreakdown(
        topic: 'Algebra',
        difficulty: 'medium',
        score: 10,
        totalQuestions: 10,
        durationSeconds: 50,
        mode: 'daily',
        bestStreak: 10,
        awardDailyBonus: true,
      );
      expect(breakdown.baseXp, 188);
      expect(breakdown.accuracyBonus, 56);
      expect(breakdown.streakBonus, 30);
      expect(breakdown.paceBonus, 19);
      expect(breakdown.dailyBonus, 50);
      expect(breakdown.totalXp, 188 + 56 + 30 + 19 + 50);
    });

    test('computes 80% accuracy tier and 6-10s pace tier', () {
      // 8/10, easy (1.0), Addition (1.0) -> base = (8*10 + 2*2) = 84
      // accuracy 0.80 -> (84 * 0.15).round() = 13
      // bestStreak 2 (<3) -> 0
      // avgSec 80/10 = 8.0 (<= 10.0) -> (84 * 0.05).round() = 4
      final breakdown = XpCalculator.calculateBreakdown(
        topic: 'Addition',
        difficulty: 'easy',
        score: 8,
        totalQuestions: 10,
        durationSeconds: 80,
        mode: 'standard',
        bestStreak: 2,
      );
      expect(breakdown.baseXp, 84);
      expect(breakdown.accuracyBonus, 13);
      expect(breakdown.streakBonus, 0);
      expect(breakdown.paceBonus, 4);
      expect(breakdown.dailyBonus, 0);
      expect(breakdown.totalXp, 101);
    });

    test('caps streak bonus at 80 and skips pace bonus when accuracy < 70%', () {
      // 6/10, hard (2.2), Addition (1.0) -> base = ((60 + 8) * 2.2).round() = 150
      // accuracy 0.60 -> accuracyBonus = 0, paceBonus = 0
      // bestStreak 25 -> (25 * 2 * 2.2).round() = 110 -> clamped to 80
      final breakdown = XpCalculator.calculateBreakdown(
        topic: 'Addition',
        difficulty: 'hard',
        score: 6,
        totalQuestions: 10,
        durationSeconds: 20,
        mode: 'standard',
        bestStreak: 25,
      );
      expect(breakdown.accuracyBonus, 0);
      expect(breakdown.paceBonus, 0);
      expect(breakdown.streakBonus, 80);
      expect(
        XpCalculator.calculateSessionXp(
          topic: 'Addition',
          difficulty: 'hard',
          score: 6,
          totalQuestions: 10,
          durationSeconds: 20,
          mode: 'standard',
          bestStreak: 25,
        ),
        breakdown.totalXp,
      );
    });
  });

  group('XpCalculator.xpForLevel & levelFromTotalXp', () {
    test('xpForLevel follows non-linear curve', () {
      expect(XpCalculator.xpForLevel(0), 500);
      expect(XpCalculator.xpForLevel(1), 500);
      expect(XpCalculator.xpForLevel(2), 1150);
      expect(XpCalculator.xpForLevel(3), 2100);
      expect(XpCalculator.xpForLevel(4), 3350);
    });

    test('levelFromTotalXp handles boundaries and negative values', () {
      final neg = XpCalculator.levelFromTotalXp(-100);
      expect(neg.level, 1);
      expect(neg.totalXp, 0);
      expect(neg.currentLevelXp, 0);
      expect(neg.nextLevelXp, 500);
      expect(neg.xpToNextLevel, 500);
      expect(neg.progressRatio, 0.0);

      final zero = XpCalculator.levelFromTotalXp(0);
      expect(zero.level, 1);
      expect(zero.currentLevelXp, 0);

      final l1Edge = XpCalculator.levelFromTotalXp(499);
      expect(l1Edge.level, 1);
      expect(l1Edge.currentLevelXp, 499);
      expect(l1Edge.nextLevelXp, 500);
      expect(l1Edge.xpToNextLevel, 1);

      final l2Start = XpCalculator.levelFromTotalXp(500);
      expect(l2Start.level, 2);
      expect(l2Start.currentLevelXp, 0);
      expect(l2Start.nextLevelXp, 1150);

      final l2Edge = XpCalculator.levelFromTotalXp(1649);
      expect(l2Edge.level, 2);
      expect(l2Edge.currentLevelXp, 1149);
      expect(l2Edge.xpToNextLevel, 1);

      final l3Start = XpCalculator.levelFromTotalXp(1650);
      expect(l3Start.level, 3);
      expect(l3Start.currentLevelXp, 0);
      expect(l3Start.nextLevelXp, 2100);
    });
  });
}
