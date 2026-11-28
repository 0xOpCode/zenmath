import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:zenmath/core/models/question_item.dart';

void main() {
  group('QuestionGenerator', () {
    const allTopics = [
      'Addition',
      'Subtraction',
      'Multiplication',
      'Division',
      'Percentages',
      'Fractions',
      'Decimals',
      'Algebra',
      'Powers & Roots',
      'Speed Tables',
      'Mixed',
    ];

    test('contains 10 defined topics', () {
      expect(QuestionGenerator.topics.length, 10);
    });

    for (final topic in allTopics) {
      for (final difficulty in ['easy', 'medium', 'hard']) {
        test('generates valid question and hint for $topic ($difficulty)', () {
          final q = QuestionGenerator.generate(
            topic: topic,
            difficulty: difficulty,
            random: Random(42),
          );
          expect(q.prompt.trim().isNotEmpty, isTrue);
          expect(q.hint.trim().isNotEmpty, isTrue);
          expect(q.topic.trim().isNotEmpty, isTrue);
        });
      }
    }

    test('generateDailyChallenge is deterministic for a given date', () {
      final date = DateTime(2026, 11, 29);
      final first = QuestionGenerator.generateDailyChallenge(date, count: 10);
      final second = QuestionGenerator.generateDailyChallenge(date, count: 10);

      expect(first.length, 10);
      expect(second.length, 10);

      for (int i = 0; i < 10; i++) {
        expect(first[i].topic, second[i].topic);
        expect(first[i].prompt, second[i].prompt);
        expect(first[i].answer, second[i].answer);
        expect(first[i].hint, second[i].hint);
      }
    });

    test('generateDailyChallenge varies across different dates', () {
      final day1 = QuestionGenerator.generateDailyChallenge(
        DateTime(2026, 11, 29),
        count: 10,
      );
      final day2 = QuestionGenerator.generateDailyChallenge(
        DateTime(2026, 11, 30),
        count: 10,
      );

      final prompts1 = day1.map((q) => q.prompt).toList();
      final prompts2 = day2.map((q) => q.prompt).toList();
      expect(prompts1, isNot(equals(prompts2)));
    });
  });
}
