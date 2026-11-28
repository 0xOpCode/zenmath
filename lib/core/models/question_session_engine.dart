import 'dart:math';
import 'question_item.dart';

class QuestionSessionEngine {
  final String topic;
  final String difficulty;
  final List<String>? topics;
  final String? tableFocus;
  final Random _rng;

  final Set<String> _usedPrompts = <String>{};
  final Set<String> _usedCanonicalKeys = <String>{};
  final Set<int> _usedAnswers = <int>{};
  final Map<int, int> _lastAnswerIndex = <int, int>{};
  int? _lastAnswer;
  String? _lastTopic;
  int _consecutiveTopicCount = 0;
  int _generatedCount = 0;

  QuestionSessionEngine({
    required this.topic,
    required this.difficulty,
    this.topics,
    this.tableFocus,
    int? seed,
  }) : _rng = Random(seed);

  List<QuestionItem> generateSession({required int count}) {
    final List<QuestionItem> items = <QuestionItem>[];
    for (int i = 0; i < count; i++) {
      items.add(
        nextAdaptiveQuestion(
          questionIndex: i,
          totalQuestions: count,
          consecutiveCorrect: 0,
          consecutiveWrong: 0,
        ),
      );
    }
    return items;
  }

  String effectiveDifficultyFor({
    required int questionIndex,
    required int totalQuestions,
    required int consecutiveCorrect,
    required int consecutiveWrong,
  }) {
    int tier = _tierIndex(difficulty);

    // Progressive intra-session curve: warm-up (~20%), core (~60%), stretch (~20%).
    if (totalQuestions >= 5) {
      final int warmupEnd = (totalQuestions * 0.2).ceil();
      final int stretchStart = (totalQuestions * 0.8).floor();
      if (questionIndex < warmupEnd) {
        tier = (tier - 1).clamp(0, 2);
      } else if (questionIndex >= stretchStart) {
        tier = (tier + 1).clamp(0, 2);
      }
    } else if (totalQuestions >= 3) {
      if (questionIndex == 0) {
        tier = (tier - 1).clamp(0, 2);
      } else if (questionIndex == totalQuestions - 1) {
        tier = (tier + 1).clamp(0, 2);
      }
    }

    // Adaptive modulation.
    if (consecutiveCorrect >= 3) {
      tier = (tier + 1).clamp(0, 2);
    } else if (consecutiveWrong >= 2) {
      tier = (tier - 1).clamp(0, 2);
    }

    return _tierName(tier);
  }

  QuestionItem nextAdaptiveQuestion({
    required int questionIndex,
    required int totalQuestions,
    required int consecutiveCorrect,
    required int consecutiveWrong,
  }) {
    final String activeDifficulty = effectiveDifficultyFor(
      questionIndex: questionIndex,
      totalQuestions: totalQuestions,
      consecutiveCorrect: consecutiveCorrect,
      consecutiveWrong: consecutiveWrong,
    );

    final bool strictSingleAnswer = totalQuestions <= 15;
    final String selectedTopic = _pickTopic();
    QuestionItem? fallbackCandidate;

    // Pass 1: enforce all guarantees (no duplicate prompt, no commutative mirror,
    // no consecutive answer, and answer diversity).
    for (int attempt = 0; attempt < 80; attempt++) {
      final QuestionItem candidate = QuestionGenerator.generate(
        topic: selectedTopic,
        difficulty: activeDifficulty,
        random: _rng,
        tableFocus: tableFocus,
      );

      final String normalizedPrompt = _normalizePrompt(candidate.prompt);
      if (_usedPrompts.contains(normalizedPrompt)) {
        continue;
      }

      final String canonicalKey = _canonicalPromptKey(candidate.prompt);
      if (_usedCanonicalKeys.contains(canonicalKey)) {
        continue;
      }

      if (_lastAnswer != null && candidate.answer == _lastAnswer) {
        fallbackCandidate ??= candidate;
        continue;
      }

      if (strictSingleAnswer) {
        if (_usedAnswers.contains(candidate.answer)) {
          fallbackCandidate ??= candidate;
          continue;
        }
      } else {
        final int? prevIndex = _lastAnswerIndex[candidate.answer];
        if (prevIndex != null && (_generatedCount - prevIndex) < 6) {
          fallbackCandidate ??= candidate;
          continue;
        }
      }

      return _record(candidate, normalizedPrompt, canonicalKey);
    }

    // Pass 2: relax answer-spacing if pool is narrow, still avoid consecutive answer
    // and duplicate/commutative prompts.
    for (int attempt = 0; attempt < 40; attempt++) {
      final QuestionItem candidate = QuestionGenerator.generate(
        topic: selectedTopic,
        difficulty: activeDifficulty,
        random: _rng,
        tableFocus: tableFocus,
      );
      final String normalizedPrompt = _normalizePrompt(candidate.prompt);
      final String canonicalKey = _canonicalPromptKey(candidate.prompt);
      if (!_usedPrompts.contains(normalizedPrompt) &&
          !_usedCanonicalKeys.contains(canonicalKey) &&
          (_lastAnswer == null || candidate.answer != _lastAnswer)) {
        return _record(candidate, normalizedPrompt, canonicalKey);
      }
    }

    final QuestionItem chosen = fallbackCandidate ??
        QuestionGenerator.generate(
          topic: selectedTopic,
          difficulty: activeDifficulty,
          random: _rng,
          tableFocus: tableFocus,
        );
    return _record(
      chosen,
      _normalizePrompt(chosen.prompt),
      _canonicalPromptKey(chosen.prompt),
    );
  }

  String _pickTopic() {
    if (topics == null || topics!.isEmpty) {
      return topic;
    }
    if (topics!.length == 1) {
      return topics!.first;
    }
    final candidates = topics!.where((t) {
      if (_lastTopic == t && _consecutiveTopicCount >= 2) {
        return false;
      }
      return true;
    }).toList();
    final pool = candidates.isNotEmpty ? candidates : topics!;
    return pool[_rng.nextInt(pool.length)];
  }

  QuestionItem _record(
    QuestionItem item,
    String normalizedPrompt,
    String canonicalKey,
  ) {
    _usedPrompts.add(normalizedPrompt);
    _usedCanonicalKeys.add(canonicalKey);
    _usedAnswers.add(item.answer);
    _lastAnswerIndex[item.answer] = _generatedCount;
    _lastAnswer = item.answer;
    if (_lastTopic == item.topic) {
      _consecutiveTopicCount++;
    } else {
      _lastTopic = item.topic;
      _consecutiveTopicCount = 1;
    }
    _generatedCount++;
    return item;
  }

  static int _tierIndex(String diff) {
    switch (diff) {
      case 'easy':
        return 0;
      case 'hard':
        return 2;
      case 'medium':
      default:
        return 1;
    }
  }

  static String _tierName(int index) {
    switch (index) {
      case 0:
        return 'easy';
      case 2:
        return 'hard';
      case 1:
      default:
        return 'medium';
    }
  }

  static String _normalizePrompt(String prompt) {
    return prompt
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll('×', '*')
        .replaceAll('−', '-')
        .replaceAll('÷', '/');
  }

  static String _canonicalPromptKey(String prompt) {
    final String norm = _normalizePrompt(prompt);
    final RegExp addMatch = RegExp(r'^(\d+(?:\.\d+)?)\s*\+\s*(\d+(?:\.\d+)?)$');
    final Match? add = addMatch.firstMatch(norm);
    if (add != null) {
      final String a = add.group(1)!;
      final String b = add.group(2)!;
      final List<String> pair = [a, b]..sort();
      return 'add:${pair[0]}:${pair[1]}';
    }

    final RegExp mulMatch = RegExp(r'^(\d+(?:\.\d+)?)\s*\*\s*(\d+(?:\.\d+)?)$');
    final Match? mul = mulMatch.firstMatch(norm);
    if (mul != null) {
      final String a = mul.group(1)!;
      final String b = mul.group(2)!;
      final List<String> pair = [a, b]..sort();
      return 'mul:${pair[0]}:${pair[1]}';
    }

    return norm;
  }
}
