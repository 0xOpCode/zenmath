import 'dart:math';

class QuestionItem {
  final String topic;
  final String prompt;
  final int answer;
  final String hint;

  const QuestionItem({
    required this.topic,
    required this.prompt,
    required this.answer,
    required this.hint,
  });
}

class SessionQuestionResult {
  final String topic;
  final String prompt;
  final int correctAnswer;
  final int? userAnswer;
  final bool isCorrect;
  final int elapsedMs;

  const SessionQuestionResult({
    required this.topic,
    required this.prompt,
    required this.correctAnswer,
    required this.userAnswer,
    required this.isCorrect,
    required this.elapsedMs,
  });
}

class QuestionGenerator {
  static const List<Map<String, String>> topics = [
    {
      'code': '01',
      'name': 'Addition',
      'glyph': '+',
      'subtitle': 'Mental sums & carrying',
    },
    {
      'code': '02',
      'name': 'Subtraction',
      'glyph': '−',
      'subtitle': 'Differences & complements',
    },
    {
      'code': '03',
      'name': 'Multiplication',
      'glyph': '×',
      'subtitle': 'Products & splitting',
    },
    {
      'code': '04',
      'name': 'Division',
      'glyph': '÷',
      'subtitle': 'Exact quotients & factors',
    },
    {
      'code': '05',
      'name': 'Percentages',
      'glyph': '%',
      'subtitle': 'Proportions & scaling',
    },
    {
      'code': '06',
      'name': 'Fractions',
      'glyph': '⅟',
      'subtitle': 'Parts of a whole',
    },
    {
      'code': '07',
      'name': 'Decimals',
      'glyph': '.',
      'subtitle': 'Decimal-to-integer products',
    },
    {
      'code': '08',
      'name': 'Algebra',
      'glyph': 'x',
      'subtitle': 'Linear equations',
    },
    {
      'code': '09',
      'name': 'Powers & Roots',
      'glyph': 'x²',
      'subtitle': 'Squares, cubes & roots',
    },
    {
      'code': '10',
      'name': 'Speed Tables',
      'glyph': '12×',
      'subtitle': 'Extended times tables',
    },
  ];

  static QuestionItem generate({
    required String topic,
    required String difficulty,
    Random? random,
  }) {
    final rng = random ?? Random();

    String activeTopic = topic;
    if (topic == 'Mixed') {
      final index = rng.nextInt(topics.length);
      activeTopic = topics[index]['name']!;
    }

    switch (activeTopic) {
      case 'Addition':
        return _genAddition(difficulty, rng);
      case 'Subtraction':
        return _genSubtraction(difficulty, rng);
      case 'Multiplication':
        return _genMultiplication(difficulty, rng);
      case 'Division':
        return _genDivision(difficulty, rng);
      case 'Percentages':
        return _genPercentages(difficulty, rng);
      case 'Fractions':
        return _genFractions(difficulty, rng);
      case 'Decimals':
        return _genDecimals(difficulty, rng);
      case 'Algebra':
        return _genAlgebra(difficulty, rng);
      case 'Powers & Roots':
        return _genPowersAndRoots(difficulty, rng);
      case 'Speed Tables':
        return _genSpeedTables(difficulty, rng);
      default:
        return _genAddition(difficulty, rng);
    }
  }

  static List<QuestionItem> generateDailyChallenge(
    DateTime date, {
    int count = 10,
  }) {
    final seed = date.year * 10000 + date.month * 100 + date.day;
    final rng = Random(seed);
    final difficulties = ['easy', 'medium', 'hard'];
    return List.generate(count, (i) {
      final diff = difficulties[(i ~/ 4).clamp(0, 2)];
      return generate(topic: 'Mixed', difficulty: diff, random: rng);
    });
  }

  static QuestionItem _genAddition(String difficulty, Random rng) {
    final int a;
    final int b;
    if (difficulty == 'easy') {
      a = rng.nextInt(19) + 2;
      b = rng.nextInt(19) + 2;
    } else if (difficulty == 'medium') {
      a = rng.nextInt(85) + 15;
      b = rng.nextInt(85) + 15;
    } else {
      a = rng.nextInt(430) + 120;
      b = rng.nextInt(430) + 120;
    }
    final tensA = (a ~/ 10) * 10;
    final tensB = (b ~/ 10) * 10;
    final onesSum = (a % 10) + (b % 10);
    return QuestionItem(
      topic: 'Addition',
      prompt: '$a + $b',
      answer: a + b,
      hint: 'Add tens ($tensA + $tensB = ${tensA + tensB}), then add ones ($onesSum).',
    );
  }

  static QuestionItem _genSubtraction(String difficulty, Random rng) {
    final int a;
    final int b;
    if (difficulty == 'easy') {
      a = rng.nextInt(25) + 8;
      b = rng.nextInt(a - 2) + 2;
    } else if (difficulty == 'medium') {
      a = rng.nextInt(90) + 30;
      b = rng.nextInt(a - 12) + 10;
    } else {
      a = rng.nextInt(450) + 150;
      b = rng.nextInt(a - 40) + 35;
    }
    return QuestionItem(
      topic: 'Subtraction',
      prompt: '$a − $b',
      answer: a - b,
      hint: 'Count up from $b to $a, or subtract ${b ~/ 10 * 10} then ${b % 10}.',
    );
  }

  static QuestionItem _genMultiplication(String difficulty, Random rng) {
    final int a;
    final int b;
    if (difficulty == 'easy') {
      a = rng.nextInt(9) + 2;
      b = rng.nextInt(9) + 2;
    } else if (difficulty == 'medium') {
      a = rng.nextInt(10) + 6;
      b = rng.nextInt(9) + 4;
    } else {
      a = rng.nextInt(14) + 12;
      b = rng.nextInt(13) + 6;
    }
    final hint = b >= 10
        ? 'Split $b into ${b ~/ 10 * 10} + ${b % 10}: ($a × ${b ~/ 10 * 10}) + ($a × ${b % 10}).'
        : 'Think of $a × $b as $b groups of $a.';
    return QuestionItem(
      topic: 'Multiplication',
      prompt: '$a × $b',
      answer: a * b,
      hint: hint,
    );
  }

  static QuestionItem _genDivision(String difficulty, Random rng) {
    final int divisor;
    final int quotient;
    if (difficulty == 'easy') {
      divisor = rng.nextInt(8) + 2;
      quotient = rng.nextInt(9) + 2;
    } else if (difficulty == 'medium') {
      divisor = rng.nextInt(10) + 3;
      quotient = rng.nextInt(11) + 5;
    } else {
      divisor = rng.nextInt(13) + 6;
      quotient = rng.nextInt(18) + 8;
    }
    final dividend = divisor * quotient;
    return QuestionItem(
      topic: 'Division',
      prompt: '$dividend ÷ $divisor',
      answer: quotient,
      hint: 'Ask: what number multiplied by $divisor equals $dividend?',
    );
  }

  static QuestionItem _genPercentages(String difficulty, Random rng) {
    final List<int> percents;
    final int base;
    if (difficulty == 'easy') {
      percents = [10, 20, 25, 50];
      base = (rng.nextInt(9) + 2) * 20;
    } else if (difficulty == 'medium') {
      percents = [5, 15, 30, 40, 75];
      base = (rng.nextInt(12) + 2) * 20;
    } else {
      percents = [12, 15, 35, 60, 80, 85];
      base = (rng.nextInt(10) + 2) * 100;
    }
    final p = percents[rng.nextInt(percents.length)];
    final ans = (p * base) ~/ 100;
    return QuestionItem(
      topic: 'Percentages',
      prompt: '$p% of $base',
      answer: ans,
      hint: 'Find 10% (${base ~/ 10}) or 1% (${base ~/ 100}) first, then scale to $p%.',
    );
  }

  static QuestionItem _genFractions(String difficulty, Random rng) {
    final List<List<int>> fracs;
    final int mult;
    if (difficulty == 'easy') {
      fracs = [
        [1, 2],
        [1, 3],
        [1, 4],
        [1, 5],
      ];
      mult = rng.nextInt(9) + 2;
    } else if (difficulty == 'medium') {
      fracs = [
        [2, 3],
        [3, 4],
        [2, 5],
        [3, 5],
        [1, 6],
      ];
      mult = rng.nextInt(10) + 3;
    } else {
      fracs = [
        [3, 8],
        [5, 8],
        [5, 6],
        [4, 7],
        [7, 10],
      ];
      mult = rng.nextInt(12) + 4;
    }
    final pair = fracs[rng.nextInt(fracs.length)];
    final num = pair[0];
    final den = pair[1];
    final whole = den * mult;
    final ans = num * mult;
    return QuestionItem(
      topic: 'Fractions',
      prompt: '$num/$den of $whole',
      answer: ans,
      hint: 'Divide $whole by $den (= $mult), then multiply by $num.',
    );
  }

  static QuestionItem _genDecimals(String difficulty, Random rng) {
    final List<double> decimals;
    final int factor;
    if (difficulty == 'easy') {
      decimals = [0.5, 0.25, 0.2, 0.1];
      factor = (rng.nextInt(8) + 1) * 20;
    } else if (difficulty == 'medium') {
      decimals = [0.5, 0.25, 0.75, 1.5, 2.5];
      factor = (rng.nextInt(10) + 2) * 4;
    } else {
      decimals = [0.15, 0.35, 1.25, 1.5, 2.5];
      factor = (rng.nextInt(9) + 2) * 20;
    }
    final d = decimals[rng.nextInt(decimals.length)];
    final ans = (d * factor).round();
    return QuestionItem(
      topic: 'Decimals',
      prompt: '$d × $factor',
      answer: ans,
      hint: 'Convert $d to a simple fraction or multiply by 100 then divide.',
    );
  }

  static QuestionItem _genAlgebra(String difficulty, Random rng) {
    if (difficulty == 'easy') {
      final x = rng.nextInt(18) + 2;
      final a = rng.nextInt(15) + 3;
      final b = x + a;
      return QuestionItem(
        topic: 'Algebra',
        prompt: 'x + $a = $b',
        answer: x,
        hint: 'Subtract $a from both sides: x = $b − $a.',
      );
    } else if (difficulty == 'medium') {
      final x = rng.nextInt(12) + 2;
      final a = rng.nextInt(6) + 2;
      final b = rng.nextInt(12) + 2;
      final c = a * x + b;
      return QuestionItem(
        topic: 'Algebra',
        prompt: '${a}x + $b = $c',
        answer: x,
        hint: 'Subtract $b from $c (= ${c - b}), then divide by $a.',
      );
    } else {
      final x = rng.nextInt(15) + 3;
      final a = rng.nextInt(8) + 3;
      final b = rng.nextInt(18) + 4;
      final c = a * x - b;
      return QuestionItem(
        topic: 'Algebra',
        prompt: '${a}x − $b = $c',
        answer: x,
        hint: 'Add $b to $c (= ${c + b}), then divide by $a.',
      );
    }
  }

  static QuestionItem _genPowersAndRoots(String difficulty, Random rng) {
    final bool isRoot = rng.nextBool();
    if (difficulty == 'easy') {
      final n = rng.nextInt(11) + 2;
      if (isRoot) {
        return QuestionItem(
          topic: 'Powers & Roots',
          prompt: '√${n * n}',
          answer: n,
          hint: 'Find the number that multiplies by itself to make ${n * n}.',
        );
      }
      return QuestionItem(
        topic: 'Powers & Roots',
        prompt: '$n²',
        answer: n * n,
        hint: 'Multiply $n × $n.',
      );
    } else if (difficulty == 'medium') {
      final n = rng.nextInt(11) + 8;
      if (isRoot) {
        return QuestionItem(
          topic: 'Powers & Roots',
          prompt: '√${n * n}',
          answer: n,
          hint: 'Estimate between 10² (100) and 20² (400), check the last digit.',
        );
      }
      return QuestionItem(
        topic: 'Powers & Roots',
        prompt: '$n²',
        answer: n * n,
        hint: 'Use (a + b)² or split $n × $n.',
      );
    } else {
      final useCube = rng.nextInt(3) == 0;
      if (useCube) {
        final n = rng.nextInt(5) + 2;
        return QuestionItem(
          topic: 'Powers & Roots',
          prompt: '$n³',
          answer: n * n * n,
          hint: 'Compute $n × $n (= ${n * n}), then multiply by $n again.',
        );
      }
      final n = rng.nextInt(14) + 12;
      if (isRoot) {
        return QuestionItem(
          topic: 'Powers & Roots',
          prompt: '√${n * n}',
          answer: n,
          hint: 'Bracket between nearby tens and match the units digit.',
        );
      }
      return QuestionItem(
        topic: 'Powers & Roots',
        prompt: '$n²',
        answer: n * n,
        hint: 'Compute ($n − ${n % 10}) × ($n + ${n % 10}) + ${n % 10}².',
      );
    }
  }

  static QuestionItem _genSpeedTables(String difficulty, Random rng) {
    final int a;
    final int b;
    if (difficulty == 'easy') {
      a = rng.nextInt(8) + 2;
      b = rng.nextInt(11) + 2;
    } else if (difficulty == 'medium') {
      a = rng.nextInt(5) + 11;
      b = rng.nextInt(10) + 3;
    } else {
      a = rng.nextInt(8) + 12;
      b = rng.nextInt(12) + 4;
    }
    final tens = (a ~/ 10) * 10;
    final ones = a % 10;
    final hint = tens > 0
        ? 'Break $a × $b into ($tens × $b) + ($ones × $b).'
        : 'Recall the $a times table.';
    return QuestionItem(
      topic: 'Speed Tables',
      prompt: '$a × $b',
      answer: a * b,
      hint: hint,
    );
  }
}
