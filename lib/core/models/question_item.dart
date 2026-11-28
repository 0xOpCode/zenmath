import 'dart:math';
import 'question_session_engine.dart';

class QuestionItem {
  final String topic;
  final String prompt;
  final int answer;
  final String hint;
  final List<String> hintSteps;

  const QuestionItem({
    required this.topic,
    required this.prompt,
    required this.answer,
    required this.hint,
    this.hintSteps = const [],
  });

  List<String> get resolvedHintSteps =>
      hintSteps.isNotEmpty ? hintSteps : [hint];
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
      'subtitle': 'Sums & carrying',
    },
    {
      'code': '02',
      'name': 'Subtraction',
      'glyph': '−',
      'subtitle': 'Mental subtraction',
    },
    {
      'code': '03',
      'name': 'Multiplication',
      'glyph': '×',
      'subtitle': 'Two-digit products',
    },
    {
      'code': '04',
      'name': 'Division',
      'glyph': '÷',
      'subtitle': 'Exact division',
    },
    {
      'code': '05',
      'name': 'Percentages',
      'glyph': '%',
      'subtitle': 'Percent of a number',
    },
    {
      'code': '06',
      'name': 'Fractions',
      'glyph': '⅟',
      'subtitle': 'Fractions of a whole',
    },
    {
      'code': '07',
      'name': 'Decimals',
      'glyph': '.',
      'subtitle': 'Decimal multiplication',
    },
    {
      'code': '08',
      'name': 'Algebra',
      'glyph': 'x',
      'subtitle': 'Solve for x',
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
      'subtitle': 'Tables up to 20',
    },
  ];

  static QuestionItem generate({
    required String topic,
    required String difficulty,
    Random? random,
    String? tableFocus,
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
        return _genMultiplication(difficulty, rng, tableFocus: tableFocus);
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
        return _genSpeedTables(difficulty, rng, tableFocus: tableFocus);
      default:
        return _genAddition(difficulty, rng);
    }
  }

  static List<QuestionItem> generateDailyChallenge(
    DateTime date, {
    int count = 10,
  }) {
    final seed = date.year * 10000 + date.month * 100 + date.day;
    final engine = QuestionSessionEngine(
      topic: 'Mixed',
      difficulty: 'medium',
      seed: seed,
    );
    return engine.generateSession(count: count);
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
    final String hint;
    final List<String> hintSteps;
    if (b % 10 >= 8) {
      final rounded = ((b + 9) ~/ 10) * 10;
      final diff = rounded - b;
      hint = 'Round $b up to $rounded: ($a + $rounded = ${a + rounded}), then subtract $diff.';
      hintSteps = [
        'Round $b up to $rounded (+$diff).',
        'Compute $a + $rounded = ${a + rounded}, then subtract $diff.',
      ];
    } else if (a + b >= 90 && (a + b) <= 110) {
      hint = 'Use complement to 100: $a + ${100 - a} = 100, then adjust by ${(a + b) - 100}.';
      hintSteps = [
        'Bridge $a to 100 by adding ${100 - a}.',
        'Adjust from 100 by ${(a + b) - 100}.',
      ];
    } else {
      hint = 'Add tens ($tensA + $tensB = ${tensA + tensB}), then add ones ($onesSum).';
      hintSteps = [
        'Split into tens ($tensA + $tensB) and ones (${a % 10} + ${b % 10}).',
        'Combine ${tensA + tensB} + $onesSum.',
      ];
    }
    return QuestionItem(
      topic: 'Addition',
      prompt: '$a + $b',
      answer: a + b,
      hint: hint,
      hintSteps: hintSteps,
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
    final String hint;
    final List<String> hintSteps;
    if (b % 10 >= 7) {
      final rounded = ((b + 9) ~/ 10) * 10;
      final diff = rounded - b;
      hint = 'Subtract $rounded from $a (= ${a - rounded}), then add back $diff.';
      hintSteps = [
        'Round $b up to $rounded (+$diff).',
        'Compute $a − $rounded = ${a - rounded}, then add back $diff.',
      ];
    } else {
      final tensB = (b ~/ 10) * 10;
      final onesB = b % 10;
      hint = 'Count up from $b to $a, or subtract $tensB then $onesB.';
      hintSteps = [
        'Break $b into $tensB + $onesB.',
        'Subtract $tensB from $a (= ${a - tensB}), then subtract $onesB.',
      ];
    }
    return QuestionItem(
      topic: 'Subtraction',
      prompt: '$a − $b',
      answer: a - b,
      hint: hint,
      hintSteps: hintSteps,
    );
  }

  static QuestionItem _genMultiplication(
    String difficulty,
    Random rng, {
    String? tableFocus,
  }) {
    if (tableFocus == 'squares') {
      return _genSquareTable(difficulty, rng, topicName: 'Multiplication');
    }

    final int a;
    final int b;
    if (tableFocus == '12x') {
      a = rng.nextInt(11) + 2;
      b = rng.nextInt(11) + 2;
    } else if (tableFocus == '13_15') {
      a = rng.nextInt(3) + 13;
      b = difficulty == 'easy'
          ? rng.nextInt(8) + 2
          : (difficulty == 'medium' ? rng.nextInt(10) + 3 : rng.nextInt(12) + 4);
    } else if (tableFocus == '16_20') {
      a = rng.nextInt(5) + 16;
      b = difficulty == 'easy'
          ? rng.nextInt(8) + 2
          : (difficulty == 'medium' ? rng.nextInt(10) + 3 : rng.nextInt(12) + 4);
    } else if (difficulty == 'easy') {
      a = rng.nextInt(9) + 2;
      b = rng.nextInt(9) + 2;
    } else if (difficulty == 'medium') {
      a = rng.nextInt(10) + 6;
      b = rng.nextInt(9) + 4;
    } else {
      a = rng.nextInt(14) + 12;
      b = rng.nextInt(13) + 6;
    }
    final String hint;
    final List<String> hintSteps;
    if (b >= 10) {
      final tensB = (b ~/ 10) * 10;
      final onesB = b % 10;
      hint = 'Split $b into $tensB + $onesB: ($a × $tensB) + ($a × $onesB).';
      hintSteps = [
        'Decompose $b into $tensB + $onesB.',
        'Add ($a × $tensB = ${a * tensB}) and ($a × $onesB = ${a * onesB}).',
      ];
    } else if (a % 2 == 0 && b == 5) {
      hint = 'Halve $a (= ${a ~/ 2}) and multiply by 10.';
      hintSteps = [
        'Use 5 = 10 ÷ 2: halve $a first.',
        'Multiply ${a ~/ 2} × 10.',
      ];
    } else {
      hint = 'Think of $a × $b as $b groups of $a.';
      hintSteps = [
        'Use a nearby anchor: $a × ${b - 1} = ${a * (b - 1)}.',
        'Add one more $a to ${a * (b - 1)}.',
      ];
    }
    return QuestionItem(
      topic: 'Multiplication',
      prompt: '$a × $b',
      answer: a * b,
      hint: hint,
      hintSteps: hintSteps,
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
      hintSteps: [
        'Rewrite as $divisor × ? = $dividend.',
        'Test $divisor × 10 = ${divisor * 10} and adjust to reach $dividend.',
      ],
    );
  }

  static QuestionItem _genPercentages(String difficulty, Random rng) {
    final List<int> percents;
    final int base;
    if (difficulty == 'easy') {
      percents = [10, 20, 25, 50, 75];
      base = (rng.nextInt(14) + 2) * 20;
    } else if (difficulty == 'medium') {
      percents = [5, 15, 30, 40, 60, 75, 80];
      base = (rng.nextInt(18) + 2) * 20;
    } else {
      percents = [12, 15, 18, 24, 35, 45, 65, 85];
      base = (rng.nextInt(16) + 2) * 50;
    }
    final p = percents[rng.nextInt(percents.length)];
    final ans = (p * base) ~/ 100;
    return QuestionItem(
      topic: 'Percentages',
      prompt: '$p% of $base',
      answer: ans,
      hint: 'Find 10% (${base ~/ 10}) or 1% (${base ~/ 100}) first, then scale to $p%.',
      hintSteps: [
        'Find 10% of $base (= ${base ~/ 10}) or 1% (= ${base ~/ 100}).',
        'Scale that unit to $p%.',
      ],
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
        [1, 6],
        [1, 10],
      ];
      mult = rng.nextInt(14) + 2;
    } else if (difficulty == 'medium') {
      fracs = [
        [2, 3],
        [3, 4],
        [2, 5],
        [3, 5],
        [4, 5],
        [1, 6],
        [5, 6],
        [3, 8],
      ];
      mult = rng.nextInt(16) + 3;
    } else {
      fracs = [
        [3, 8],
        [5, 8],
        [7, 8],
        [5, 6],
        [4, 7],
        [5, 9],
        [7, 10],
        [7, 12],
      ];
      mult = rng.nextInt(18) + 4;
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
      hintSteps: [
        'Find 1/$den of $whole: $whole ÷ $den = $mult.',
        'Multiply $mult × $num.',
      ],
    );
  }

  static QuestionItem _genDecimals(String difficulty, Random rng) {
    final List<double> decimals;
    final int factor;
    if (difficulty == 'easy') {
      decimals = [0.5, 0.25, 0.2, 0.1, 0.4];
      factor = (rng.nextInt(12) + 1) * 20;
    } else if (difficulty == 'medium') {
      decimals = [0.5, 0.25, 0.75, 1.5, 2.5, 0.4, 0.6];
      factor = (rng.nextInt(15) + 2) * 10;
    } else {
      decimals = [0.15, 0.35, 0.45, 1.25, 1.5, 2.5, 3.5];
      factor = (rng.nextInt(14) + 2) * 20;
    }
    final d = decimals[rng.nextInt(decimals.length)];
    final ans = (d * factor).round();
    final scaled = (d * 100).round();
    return QuestionItem(
      topic: 'Decimals',
      prompt: '$d × $factor',
      answer: ans,
      hint: 'Convert $d to a simple fraction or multiply by 100 then divide.',
      hintSteps: [
        'Rewrite $d as $scaled / 100.',
        'Compute ($scaled × $factor) ÷ 100.',
      ],
    );
  }

  static QuestionItem _genAlgebra(String difficulty, Random rng) {
    if (difficulty == 'easy') {
      final form = rng.nextInt(4);
      final x = rng.nextInt(18) + 2;
      if (form == 0) {
        final a = rng.nextInt(18) + 3;
        final b = x + a;
        return QuestionItem(
          topic: 'Algebra',
          prompt: 'x + $a = $b',
          answer: x,
          hint: 'Subtract $a from both sides: x = $b − $a.',
          hintSteps: [
            'Isolate x by undoing + $a.',
            'Compute $b − $a.',
          ],
        );
      } else if (form == 1) {
        final a = rng.nextInt(15) + 3;
        final b = x + a;
        return QuestionItem(
          topic: 'Algebra',
          prompt: 'x − $a = ${b - 2 * a > 0 ? b - 2 * a : x}',
          answer: b - 2 * a > 0 ? b - a : x + a,
          hint: 'Add $a to both sides to isolate x.',
          hintSteps: [
            'Isolate x by undoing − $a.',
            'Add $a to ${b - 2 * a > 0 ? b - 2 * a : x}.',
          ],
        );
      } else if (form == 2) {
        final b = rng.nextInt(15) + 3;
        final a = x + b;
        return QuestionItem(
          topic: 'Algebra',
          prompt: '$a − x = $b',
          answer: x,
          hint: 'Subtract $b from $a: x = $a − $b.',
          hintSteps: [
            'Rearrange $a − x = $b to x = $a − $b.',
            'Compute $a − $b.',
          ],
        );
      } else {
        final a = rng.nextInt(7) + 2;
        final b = a * x;
        return QuestionItem(
          topic: 'Algebra',
          prompt: '${a}x = $b',
          answer: x,
          hint: 'Divide $b by $a.',
          hintSteps: [
            'Isolate x by dividing both sides by $a.',
            'Compute $b ÷ $a.',
          ],
        );
      }
    } else if (difficulty == 'medium') {
      final form = rng.nextInt(3);
      final x = rng.nextInt(14) + 2;
      final a = rng.nextInt(7) + 2;
      final b = rng.nextInt(14) + 2;
      if (form == 0) {
        final c = a * x + b;
        return QuestionItem(
          topic: 'Algebra',
          prompt: '${a}x + $b = $c',
          answer: x,
          hint: 'Subtract $b from $c (= ${c - b}), then divide by $a.',
          hintSteps: [
            'Subtract $b from $c to get ${a}x = ${c - b}.',
            'Divide ${c - b} by $a.',
          ],
        );
      } else if (form == 1) {
        final c = a * x - b;
        return QuestionItem(
          topic: 'Algebra',
          prompt: '${a}x − $b = $c',
          answer: x,
          hint: 'Add $b to $c (= ${c + b}), then divide by $a.',
          hintSteps: [
            'Add $b to $c to get ${a}x = ${c + b}.',
            'Divide ${c + b} by $a.',
          ],
        );
      } else {
        final prod = a * x;
        return QuestionItem(
          topic: 'Algebra',
          prompt: '${a}x = $prod',
          answer: x,
          hint: 'Divide $prod by $a.',
          hintSteps: [
            'Isolate x by dividing both sides by $a.',
            'Compute $prod ÷ $a.',
          ],
        );
      }
    } else {
      final form = rng.nextInt(3);
      final x = rng.nextInt(16) + 3;
      if (form == 0) {
        final a = rng.nextInt(9) + 3;
        final b = rng.nextInt(20) + 4;
        final c = a * x - b;
        return QuestionItem(
          topic: 'Algebra',
          prompt: '${a}x − $b = $c',
          answer: x,
          hint: 'Add $b to $c (= ${c + b}), then divide by $a.',
          hintSteps: [
            'Add $b to $c to get ${a}x = ${c + b}.',
            'Divide ${c + b} by $a.',
          ],
        );
      } else if (form == 1) {
        final a = rng.nextInt(9) + 3;
        final b = rng.nextInt(20) + 4;
        final c = a * x + b;
        return QuestionItem(
          topic: 'Algebra',
          prompt: '${a}x + $b = $c',
          answer: x,
          hint: 'Subtract $b from $c (= ${c - b}), then divide by $a.',
          hintSteps: [
            'Subtract $b from $c to get ${a}x = ${c - b}.',
            'Divide ${c - b} by $a.',
          ],
        );
      } else {
        final b = rng.nextInt(6) + 2;
        final c = rng.nextInt(10) + 3;
        final total = b * c;
        final a = rng.nextInt(total - 2) + 2;
        final ans = total - a;
        return QuestionItem(
          topic: 'Algebra',
          prompt: '(x + $a) / $b = $c',
          answer: ans,
          hint: 'Multiply $c × $b (= $total), then subtract $a.',
          hintSteps: [
            'Multiply both sides by $b: x + $a = $total.',
            'Subtract $a from $total.',
          ],
        );
      }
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
          hintSteps: [
            'Look for a number k where k × k = ${n * n}.',
            'Check the units digit of ${n * n} (${(n * n) % 10}) to narrow k.',
          ],
        );
      }
      return QuestionItem(
        topic: 'Powers & Roots',
        prompt: '$n²',
        answer: n * n,
        hint: 'Multiply $n × $n.',
        hintSteps: [
          'Square means multiplying $n by itself.',
          'Compute $n × $n.',
        ],
      );
    } else if (difficulty == 'medium') {
      final n = rng.nextInt(11) + 8;
      if (isRoot) {
        return QuestionItem(
          topic: 'Powers & Roots',
          prompt: '√${n * n}',
          answer: n,
          hint: 'Estimate between 10² (100) and 20² (400), check the last digit.',
          hintSteps: [
            'Bracket ${n * n} between 10² (100) and 20² (400).',
            'Match the units digit ${(n * n) % 10} to find the exact root.',
          ],
        );
      }
      return QuestionItem(
        topic: 'Powers & Roots',
        prompt: '$n²',
        answer: n * n,
        hint: 'Use (a + b)² or split $n × $n.',
        hintSteps: [
          'Use ($n − ${n % 10}) × ($n + ${n % 10}) + ${n % 10}².',
          'Compute ${(n - (n % 10)) * (n + (n % 10))} + ${(n % 10) * (n % 10)}.',
        ],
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
          hintSteps: [
            'First find $n² = ${n * n}.',
            'Multiply ${n * n} × $n.',
          ],
        );
      }
      final n = rng.nextInt(14) + 12;
      if (isRoot) {
        return QuestionItem(
          topic: 'Powers & Roots',
          prompt: '√${n * n}',
          answer: n,
          hint: 'Bracket between nearby tens and match the units digit.',
          hintSteps: [
            'Bracket ${n * n} between 10² (100) and 30² (900).',
            'Match the units digit ${(n * n) % 10}.',
          ],
        );
      }
      return QuestionItem(
        topic: 'Powers & Roots',
        prompt: '$n²',
        answer: n * n,
        hint: 'Compute ($n − ${n % 10}) × ($n + ${n % 10}) + ${n % 10}².',
        hintSteps: [
          'Use difference of squares: ($n − ${n % 10}) × ($n + ${n % 10}) + ${n % 10}².',
          'Add ${(n - (n % 10)) * (n + (n % 10))} + ${(n % 10) * (n % 10)}.',
        ],
      );
    }
  }

  static QuestionItem _genSquareTable(
    String difficulty,
    Random rng, {
    required String topicName,
  }) {
    final int n;
    if (difficulty == 'easy') {
      n = rng.nextInt(11) + 2;
    } else if (difficulty == 'medium') {
      n = rng.nextInt(10) + 6;
    } else {
      n = rng.nextInt(10) + 11;
    }
    final tens = (n ~/ 10) * 10;
    final ones = n % 10;
    final hint = tens > 0
        ? 'Use ($n − $ones) × ($n + $ones) + $ones².'
        : 'Recall the square of $n.';
    final hintSteps = tens > 0
        ? [
            'Use difference of squares: ($n − $ones) × ($n + $ones) + $ones².',
            'Add ${(n - ones) * (n + ones)} + ${ones * ones}.',
          ]
        : [
            'Square means multiplying $n by itself.',
            'Compute $n × $n.',
          ];
    return QuestionItem(
      topic: topicName,
      prompt: '$n × $n',
      answer: n * n,
      hint: hint,
      hintSteps: hintSteps,
    );
  }

  static QuestionItem _genSpeedTables(
    String difficulty,
    Random rng, {
    String? tableFocus,
  }) {
    if (tableFocus == 'squares') {
      return _genSquareTable(difficulty, rng, topicName: 'Speed Tables');
    }

    final int a;
    final int b;
    if (tableFocus == '12x') {
      a = rng.nextInt(11) + 2;
      b = rng.nextInt(11) + 2;
    } else if (tableFocus == '13_15') {
      a = rng.nextInt(3) + 13;
      b = difficulty == 'easy'
          ? rng.nextInt(8) + 2
          : (difficulty == 'medium' ? rng.nextInt(10) + 3 : rng.nextInt(12) + 4);
    } else if (tableFocus == '16_20') {
      a = rng.nextInt(5) + 16;
      b = difficulty == 'easy'
          ? rng.nextInt(8) + 2
          : (difficulty == 'medium' ? rng.nextInt(10) + 3 : rng.nextInt(12) + 4);
    } else if (difficulty == 'easy') {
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
    final hintSteps = tens > 0
        ? [
            'Decompose $a into $tens + $ones.',
            'Add ($tens × $b = ${tens * b}) and ($ones × $b = ${ones * b}).',
          ]
        : [
            'Use a nearby anchor: $a × ${b - 1} = ${a * (b - 1)}.',
            'Add one more $a to ${a * (b - 1)}.',
          ];
    return QuestionItem(
      topic: 'Speed Tables',
      prompt: '$a × $b',
      answer: a * b,
      hint: hint,
      hintSteps: hintSteps,
    );
  }
}
