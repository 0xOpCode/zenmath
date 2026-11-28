import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:zenmath/core/models/question_item.dart';
import 'package:zenmath/core/models/question_session_engine.dart';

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

  group('QuestionSessionEngine', () {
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

    String canonicalKey(String prompt) {
      final norm = prompt
          .trim()
          .replaceAll(RegExp(r'\s+'), ' ')
          .replaceAll('×', '*')
          .replaceAll('−', '-')
          .replaceAll('÷', '/');
      final add = RegExp(r'^(\d+(?:\.\d+)?)\s*\+\s*(\d+(?:\.\d+)?)$').firstMatch(norm);
      if (add != null) {
        final pair = [add.group(1)!, add.group(2)!]..sort();
        return 'add:${pair[0]}:${pair[1]}';
      }
      final mul = RegExp(r'^(\d+(?:\.\d+)?)\s*\*\s*(\d+(?:\.\d+)?)$').firstMatch(norm);
      if (mul != null) {
        final pair = [mul.group(1)!, mul.group(2)!]..sort();
        return 'mul:${pair[0]}:${pair[1]}';
      }
      return norm;
    }

    for (final topic in allTopics) {
      test('generates 15 unique, non-mirrored, answer-diverse questions for $topic', () {
        final engine = QuestionSessionEngine(
          topic: topic,
          difficulty: 'medium',
          seed: 123,
        );
        final items = engine.generateSession(count: 15);
        expect(items.length, 15);

        final prompts = <String>{};
        final canonicals = <String>{};
        final answers = <int>{};
        int? prevAnswer;

        for (final item in items) {
          expect(prompts.add(item.prompt), isTrue, reason: 'Duplicate prompt: ${item.prompt}');
          expect(
            canonicals.add(canonicalKey(item.prompt)),
            isTrue,
            reason: 'Commutative mirror: ${item.prompt}',
          );
          if (prevAnswer != null) {
            expect(item.answer, isNot(equals(prevAnswer)), reason: 'Consecutive answer repeat');
          }
          expect(answers.add(item.answer), isTrue, reason: 'Repeated answer in <=15 session: ${item.answer}');
          prevAnswer = item.answer;
        }
      });
    }

    test('enforces >= 6 questions apart for repeated answers in >15 question sessions', () {
      final engine = QuestionSessionEngine(
        topic: 'Mixed',
        difficulty: 'medium',
        seed: 99,
      );
      final items = engine.generateSession(count: 30);
      expect(items.length, 30);

      final lastSeen = <int, int>{};
      for (int i = 0; i < items.length; i++) {
        final ans = items[i].answer;
        if (lastSeen.containsKey(ans)) {
          expect(i - lastSeen[ans]!, greaterThanOrEqualTo(6));
        }
        lastSeen[ans] = i;
      }
    });

    test('effectiveDifficultyFor applies progressive curve and adaptive modulation', () {
      final engine = QuestionSessionEngine(
        topic: 'Addition',
        difficulty: 'medium',
        seed: 7,
      );

      // Warm-up (index 0 of 10) -> easy
      expect(
        engine.effectiveDifficultyFor(
          questionIndex: 0,
          totalQuestions: 10,
          consecutiveCorrect: 0,
          consecutiveWrong: 0,
        ),
        'easy',
      );

      // Core (index 5 of 10) -> medium
      expect(
        engine.effectiveDifficultyFor(
          questionIndex: 5,
          totalQuestions: 10,
          consecutiveCorrect: 0,
          consecutiveWrong: 0,
        ),
        'medium',
      );

      // Stretch (index 9 of 10) -> hard
      expect(
        engine.effectiveDifficultyFor(
          questionIndex: 9,
          totalQuestions: 10,
          consecutiveCorrect: 0,
          consecutiveWrong: 0,
        ),
        'hard',
      );

      // Adaptive escalation on 3+ consecutive correct during core
      expect(
        engine.effectiveDifficultyFor(
          questionIndex: 5,
          totalQuestions: 10,
          consecutiveCorrect: 3,
          consecutiveWrong: 0,
        ),
        'hard',
      );

      // Adaptive easing on 2+ consecutive wrong during core
      expect(
        engine.effectiveDifficultyFor(
          questionIndex: 5,
          totalQuestions: 10,
          consecutiveCorrect: 0,
          consecutiveWrong: 2,
        ),
        'easy',
      );
    });

    test('Algebra generates varied equation forms across difficulties', () {
      final prompts = <String>[];
      for (final diff in ['easy', 'medium', 'hard']) {
        final engine = QuestionSessionEngine(
          topic: 'Algebra',
          difficulty: diff,
          seed: 42,
        );
        prompts.addAll(engine.generateSession(count: 10).map((q) => q.prompt));
      }

      expect(prompts.any((p) => p.contains('x + ')), isTrue);
      expect(prompts.any((p) => p.contains('x − ')), isTrue);
      expect(prompts.any((p) => p.contains(' − x =')), isTrue);
      expect(prompts.any((p) => RegExp(r'\dx =').hasMatch(p)), isTrue);
      expect(prompts.any((p) => p.contains('/ ')), isTrue);
    });

    test('hintSteps and resolvedHintSteps provide 2-step hints and fallback', () {
      const fallbackItem = QuestionItem(
        topic: 'Addition',
        prompt: '1 + 2',
        answer: 3,
        hint: 'Add 1 and 2.',
      );
      expect(fallbackItem.hintSteps, isEmpty);
      expect(fallbackItem.resolvedHintSteps, ['Add 1 and 2.']);

      for (final topic in allTopics) {
        final q = QuestionGenerator.generate(
          topic: topic,
          difficulty: 'medium',
          random: Random(17),
        );
        expect(q.hintSteps.length, 2, reason: 'Expected 2 hintSteps for $topic');
        expect(q.resolvedHintSteps.length, 2);
        expect(q.hintSteps[0].trim().isNotEmpty, isTrue);
        expect(q.hintSteps[1].trim().isNotEmpty, isTrue);
      }
    });

    test('tableFocus sub-pools constrain Speed Tables and Multiplication', () {
      final rng = Random(21);

      for (int i = 0; i < 15; i++) {
        final q12 = QuestionGenerator.generate(
          topic: 'Speed Tables',
          difficulty: 'medium',
          random: rng,
          tableFocus: '12x',
        );
        final parts = q12.prompt.split(' × ').map(int.parse).toList();
        expect(parts[0], inInclusiveRange(2, 12));
        expect(parts[1], inInclusiveRange(2, 12));

        final q1315 = QuestionGenerator.generate(
          topic: 'Speed Tables',
          difficulty: 'medium',
          random: rng,
          tableFocus: '13_15',
        );
        final parts1315 = q1315.prompt.split(' × ').map(int.parse).toList();
        expect(parts1315[0], inInclusiveRange(13, 15));

        final q1620 = QuestionGenerator.generate(
          topic: 'Multiplication',
          difficulty: 'hard',
          random: rng,
          tableFocus: '16_20',
        );
        final parts1620 = q1620.prompt.split(' × ').map(int.parse).toList();
        expect(parts1620[0], inInclusiveRange(16, 20));

        final qSq = QuestionGenerator.generate(
          topic: 'Speed Tables',
          difficulty: 'medium',
          random: rng,
          tableFocus: 'squares',
        );
        final partsSq = qSq.prompt.split(' × ').map(int.parse).toList();
        expect(partsSq[0], equals(partsSq[1]));
        expect(qSq.answer, equals(partsSq[0] * partsSq[0]));
      }
    });

    test('multi-topic QuestionSessionEngine rotates topics without >2 in a row', () {
      const selectedTopics = ['Addition', 'Multiplication', 'Percentages'];
      final engine = QuestionSessionEngine(
        topic: 'Mixed',
        difficulty: 'medium',
        topics: selectedTopics,
        seed: 55,
      );
      final items = engine.generateSession(count: 15);
      expect(items.length, 15);

      int consecutive = 0;
      String? prevTopic;
      final seenTopics = <String>{};
      for (final item in items) {
        expect(selectedTopics.contains(item.topic), isTrue);
        seenTopics.add(item.topic);
        if (item.topic == prevTopic) {
          consecutive++;
        } else {
          prevTopic = item.topic;
          consecutive = 1;
        }
        expect(consecutive, lessThanOrEqualTo(2));
      }
      expect(seenTopics.length, greaterThan(1));
    });
  });
}
