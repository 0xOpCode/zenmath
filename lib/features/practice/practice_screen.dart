import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/models/question_item.dart';
import '../../core/models/question_session_engine.dart';
import '../../core/theme/zen_design_tokens.dart';
import '../../core/theme/zen_spacing.dart';
import '../../core/theme/zen_typography.dart';
import '../../core/utils/animations.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/zen_bottom_sheet.dart';
import '../../core/widgets/zen_button.dart';
import '../../core/widgets/zen_numpad.dart';
import '../../core/widgets/zen_progress_line.dart';
import '../../core/widgets/zen_scaffold.dart';
import '../../providers/progress_provider.dart';
import '../../providers/settings_provider.dart';

class PracticeScreen extends ConsumerStatefulWidget {
  final String topic;
  final String difficulty;
  final bool isTimed;
  final String mode;
  final List<String>? topics;
  final int? questionCountOverride;
  final int? timedDurationSeconds;
  final String? tableFocus;
  final List<QuestionItem>? initialQuestions;

  const PracticeScreen({
    super.key,
    required this.topic,
    required this.difficulty,
    this.isTimed = false,
    this.mode = 'standard',
    this.topics,
    this.questionCountOverride,
    this.timedDurationSeconds,
    this.tableFocus,
    this.initialQuestions,
  });

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen>
    with TickerProviderStateMixin {
  final Stopwatch _sessionStopwatch = Stopwatch();
  final Stopwatch _questionStopwatch = Stopwatch();

  late final QuestionSessionEngine _sessionEngine;
  late List<QuestionItem> _dailyQuestions;
  late QuestionItem _currentQuestion;
  final List<SessionQuestionResult> _results = [];

  String _userInput = '';
  int _currentQuestionIndex = 0;
  int _score = 0;
  int _questionsAttempted = 0;
  int _consecutiveCorrect = 0;
  int _consecutiveWrong = 0;
  int _bestStreak = 0;
  int _adaptiveFastStreak = 0;
  late int _totalQuestions;

  bool _isPaused = false;
  bool _showHint = false;
  int _hintStepIndex = 0;
  bool _isEvaluating = false;
  bool? _lastCorrect;

  Timer? _timer;
  late int _totalDurationSeconds;
  int _timeLeft = 60;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _totalDurationSeconds = widget.timedDurationSeconds ?? 60;
    _timeLeft = _totalDurationSeconds;
    if (widget.initialQuestions != null &&
        widget.initialQuestions!.isNotEmpty) {
      _totalQuestions = widget.initialQuestions!.length;
    } else if (widget.questionCountOverride != null) {
      _totalQuestions = widget.questionCountOverride!;
    } else {
      _totalQuestions =
          widget.mode == 'daily' ? 10 : settings.questionCount;
    }

    _sessionEngine = QuestionSessionEngine(
      topic: widget.topic,
      difficulty: widget.difficulty,
      topics: widget.topics,
      tableFocus: widget.tableFocus,
    );

    if (widget.mode == 'daily') {
      _dailyQuestions = QuestionGenerator.generateDailyChallenge(
        DateTime.now(),
        count: 10,
      );
    } else {
      _dailyQuestions = const [];
    }

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: -8.0)
            .chain(CurveTween(curve: ZenAnimations.easeOutEditorial)),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -8.0, end: 8.0),
        weight: 2,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 8.0, end: -4.0),
        weight: 2,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -4.0, end: 0.0)
            .chain(CurveTween(curve: ZenAnimations.easeOutEditorial)),
        weight: 1,
      ),
    ]).animate(_shakeController);

    _loadNextQuestion();
    _sessionStopwatch.start();
    if (widget.isTimed) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPaused) return;
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        _timer?.cancel();
        _finishSession();
      }
    });
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _sessionStopwatch.stop();
        _questionStopwatch.stop();
      } else {
        _sessionStopwatch.start();
        _questionStopwatch.start();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shakeController.dispose();
    _sessionStopwatch.stop();
    _questionStopwatch.stop();
    super.dispose();
  }

  void _loadNextQuestion() {
    if (widget.initialQuestions != null &&
        widget.initialQuestions!.isNotEmpty &&
        _currentQuestionIndex < widget.initialQuestions!.length) {
      _currentQuestion = widget.initialQuestions![_currentQuestionIndex];
    } else if (widget.mode == 'daily' &&
        _currentQuestionIndex < _dailyQuestions.length) {
      _currentQuestion = _dailyQuestions[_currentQuestionIndex];
    } else {
      _currentQuestion = _sessionEngine.nextAdaptiveQuestion(
        questionIndex: _currentQuestionIndex,
        totalQuestions: widget.isTimed ? 20 : _totalQuestions,
        consecutiveCorrect: _adaptiveFastStreak,
        consecutiveWrong: _consecutiveWrong,
      );
    }
    _userInput = '';
    _lastCorrect = null;
    _isEvaluating = false;
    _showHint = false;
    _hintStepIndex = 0;
    _questionStopwatch
      ..reset()
      ..start();
  }

  String _adaptiveTierLabel() {
    if (widget.initialQuestions != null &&
        widget.initialQuestions!.isNotEmpty) {
      return 'RETRY';
    }
    if (_consecutiveWrong >= 2) return 'WARMUP';
    if (_adaptiveFastStreak >= 3) return 'STRETCH';
    if (_currentQuestionIndex < 2 && _totalQuestions >= 5) return 'WARMUP';
    return 'CORE';
  }

  void _showTelemetrySheet() {
    if (!_isPaused) {
      _togglePause();
    }
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final accuracy = _questionsAttempted > 0
        ? ((_score / _questionsAttempted) * 100).round()
        : 0;
    final avgPace = _results.isEmpty
        ? '0.0s'
        : '${(_results.fold<int>(0, (s, r) => s + r.elapsedMs) / _results.length / 1000).toStringAsFixed(1)}s';

    ZenBottomSheet.show(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'LIVE TELEMETRY',
            style: ZenTypography.monoEyebrow(tokens.textSecondary),
          ),
          const SizedBox(height: ZenSpacing.xs),
          Text(
            widget.topic,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: ZenSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ACCURACY',
                      style: ZenTypography.monoEyebrow(tokens.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$accuracy%',
                      style: ZenTypography.tabular(
                        Theme.of(context).textTheme.titleLarge!.copyWith(
                              color: tokens.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AVG PACE',
                      style: ZenTypography.monoEyebrow(tokens.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      avgPace,
                      style: ZenTypography.tabular(
                        Theme.of(context).textTheme.titleLarge!.copyWith(
                              color: tokens.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STREAK',
                      style: ZenTypography.monoEyebrow(tokens.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$_consecutiveCorrect',
                      style: ZenTypography.tabular(
                        Theme.of(context).textTheme.titleLarge!.copyWith(
                              color: tokens.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: ZenSpacing.md),
          Text(
            'Adaptive tier: ${_adaptiveTierLabel()}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tokens.textSecondary,
                ),
          ),
          const SizedBox(height: ZenSpacing.xl),
          ZenButton(
            label: 'Resume Session',
            variant: ZenButtonVariant.primary,
            onPressed: () {
              Navigator.pop(context);
              if (_isPaused) {
                _togglePause();
              }
            },
          ),
        ],
      ),
    );
  }

  void _showTierExplanationSheet() {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    ZenBottomSheet.show(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'ADAPTIVE PACING',
            style: ZenTypography.monoEyebrow(tokens.textSecondary),
          ),
          const SizedBox(height: ZenSpacing.xs),
          Text(
            'Current tier: ${_adaptiveTierLabel()}',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: ZenSpacing.sm),
          Text(
            'WARMUP eases you in or steps down after misses. CORE matches your selected difficulty. STRETCH steps up when you answer 3+ quickly.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tokens.textSoft,
                ),
          ),
        ],
      ),
    );
  }

  void _onNumber(int num) {
    if (_isPaused || _isEvaluating) return;
    if (_userInput.length >= 6) return;

    setState(() {
      _userInput += num.toString();
    });

    final autoAdvance = ref.read(settingsProvider).autoAdvanceOnCorrect;
    if (autoAdvance && _userInput == _currentQuestion.answer.toString()) {
      _submitAnswer();
    }
  }

  void _onDelete() {
    if (_isPaused || _isEvaluating) return;
    if (_userInput.isNotEmpty) {
      setState(() {
        _userInput = _userInput.substring(0, _userInput.length - 1);
      });
    }
  }

  void _submitAnswer({bool skipped = false}) {
    if (_isPaused || _isEvaluating) return;
    if (!skipped && _userInput.isEmpty) return;

    _questionStopwatch.stop();
    final elapsedMs = _questionStopwatch.elapsedMilliseconds;
    final int? parsed = skipped ? null : int.tryParse(_userInput);
    final bool isCorrect = !skipped && parsed == _currentQuestion.answer;

    setState(() {
      _isEvaluating = true;
      _lastCorrect = isCorrect;
      _questionsAttempted++;
      if (isCorrect) {
        _score++;
        _consecutiveCorrect++;
        _consecutiveWrong = 0;
        if (_consecutiveCorrect > _bestStreak) {
          _bestStreak = _consecutiveCorrect;
        }
        if (elapsedMs <= 8000) {
          _adaptiveFastStreak++;
        } else if (_consecutiveCorrect % 4 == 0 && _adaptiveFastStreak < 3) {
          _adaptiveFastStreak = 3;
        }
      } else {
        _consecutiveCorrect = 0;
        _consecutiveWrong++;
        _adaptiveFastStreak = 0;
      }
      _results.add(
        SessionQuestionResult(
          topic: _currentQuestion.topic,
          prompt: _currentQuestion.prompt,
          correctAnswer: _currentQuestion.answer,
          userAnswer: parsed,
          isCorrect: isCorrect,
          elapsedMs: elapsedMs,
        ),
      );
    });

    if (isCorrect) {
      ZenHaptics.medium();
    } else {
      ZenHaptics.heavy();
      final reduceMotion = ZenAnimations.shouldReduceMotion(
        context,
        animationsEnabled: ref.read(settingsProvider).animationsEnabled,
      );
      if (!reduceMotion) {
        _shakeController.forward(from: 0);
      }
    }

    final delayMs = isCorrect ? 280 : 650;
    Future.delayed(Duration(milliseconds: delayMs), () {
      if (!mounted) return;
      _currentQuestionIndex++;
      if (!widget.isTimed && _currentQuestionIndex >= _totalQuestions) {
        _finishSession();
      } else {
        setState(() {
          _loadNextQuestion();
        });
      }
    });
  }

  Future<void> _finishSession() async {
    _timer?.cancel();
    _sessionStopwatch.stop();
    _questionStopwatch.stop();

    final attempted = _questionsAttempted;
    final durationSeconds = (_sessionStopwatch.elapsedMilliseconds / 1000).round();
    final progressService = ref.read(progressProvider);

    final xpEarned = await progressService.saveSession(
      widget.topic,
      widget.difficulty,
      _score,
      attempted,
      durationSeconds: durationSeconds,
      mode: widget.mode,
      bestStreak: _bestStreak,
    );

    if (widget.mode == 'daily') {
      await progressService.markDailyChallengeCompleted(DateTime.now());
    }

    if (!mounted) return;
    context.go(
      '/results',
      extra: {
        'topic': widget.topic,
        'difficulty': widget.difficulty,
        'score': _score,
        'totalQuestions': attempted,
        'durationSeconds': durationSeconds,
        'mode': widget.mode,
        'resultsList': _results,
        'xpEarned': xpEarned,
        'bestStreak': _bestStreak,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final double progress = widget.isTimed
        ? (_timeLeft / _totalDurationSeconds).clamp(0.0, 1.0)
        : (_totalQuestions > 0
            ? (_currentQuestionIndex / _totalQuestions).clamp(0.0, 1.0)
            : 0.0);

    final Color underlineColor = _lastCorrect == null
        ? tokens.borderStrong
        : (_lastCorrect! ? tokens.success : tokens.error);

    final double underlineThickness = _lastCorrect == null ? 1.0 : 2.0;

    return ZenScaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Top 2px terracotta progress rule
                ZenProgressLine(
                  progress: progress,
                  height: 2.0,
                ),
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ZenSpacing.lg,
                    vertical: ZenSpacing.sm,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: Icon(Icons.close_rounded, color: tokens.textSecondary),
                        tooltip: 'Close',
                      ),
                      // Mono status pill
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          ZenHaptics.selection();
                          _showTelemetrySheet();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: ZenSpacing.md,
                            vertical: ZenSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.surface,
                            borderRadius: ZenRadii.fullRadius,
                            border: Border.all(color: tokens.border, width: 1),
                          ),
                          child: Text(
                            widget.isTimed
                                ? '${_timeLeft}S  ·  SCORE $_score'
                                : '${(_currentQuestionIndex + 1).clamp(1, _totalQuestions).toString().padLeft(2, '0')} / ${_totalQuestions.toString().padLeft(2, '0')}  ·  $_score',
                            style: ZenTypography.tabular(
                              ZenTypography.monoEyebrow(tokens.textPrimary),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () {
                              setState(() => _showHint = !_showHint);
                            },
                            icon: Icon(
                              _showHint
                                  ? Icons.lightbulb_rounded
                                  : Icons.lightbulb_outline_rounded,
                              color: _showHint ? tokens.primary : tokens.textSecondary,
                            ),
                            tooltip: 'Hint',
                          ),
                          IconButton(
                            onPressed: _togglePause,
                            icon: Icon(
                              Icons.pause_rounded,
                              color: tokens.textSecondary,
                            ),
                            tooltip: 'Pause',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Center Stage
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: ZenSpacing.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              ZenHaptics.selection();
                              _showTierExplanationSheet();
                            },
                            child: Text(
                              '${_currentQuestion.topic.toUpperCase()}  ·  ${widget.difficulty.toUpperCase()}  ·  ${_adaptiveTierLabel()}',
                              style: ZenTypography.monoEyebrow(tokens.textSecondary),
                            ),
                          ),
                          const SizedBox(height: ZenSpacing.lg),
                          AnimatedBuilder(
                            animation: _shakeAnimation,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: Offset(_shakeAnimation.value, 0),
                                child: child,
                              );
                            },
                            child: Text(
                              _currentQuestion.prompt,
                              textAlign: TextAlign.center,
                              style: ZenTypography.displayHero(tokens.textPrimary),
                            ),
                          ),
                          const SizedBox(height: ZenSpacing.lg),
                          // Answer underline display
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (_userInput.isNotEmpty &&
                                  !_isPaused &&
                                  !_isEvaluating) {
                                ZenHaptics.light();
                                setState(() => _userInput = '');
                              }
                            },
                            onLongPress: () {
                              ZenHaptics.selection();
                              setState(() => _showHint = !_showHint);
                            },
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: ZenSpacing.lg,
                                vertical: ZenSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: underlineColor,
                                    width: underlineThickness,
                                  ),
                                ),
                              ),
                              child: Text(
                                _userInput.isEmpty ? ' ' : _userInput,
                                textAlign: TextAlign.center,
                                style: ZenTypography.tabular(
                                  Theme.of(context)
                                      .textTheme
                                      .displayMedium!
                                      .copyWith(
                                        color: _lastCorrect == null
                                            ? tokens.textPrimary
                                            : (_lastCorrect!
                                                ? tokens.success
                                                : tokens.error),
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ),
                            ),
                          ),
                          if (_lastCorrect == false) ...[
                            const SizedBox(height: ZenSpacing.sm),
                            Text(
                              '= ${_currentQuestion.answer}',
                              style: ZenTypography.tabular(
                                ZenTypography.monoEyebrow(tokens.success),
                              ),
                            ),
                          ],
                          if (_showHint) ...[
                            const SizedBox(height: ZenSpacing.lg),
                            Builder(
                              builder: (context) {
                                final steps = _currentQuestion.resolvedHintSteps;
                                final visibleCount = (_hintStepIndex + 1)
                                    .clamp(1, steps.length);
                                final hasMore = visibleCount < steps.length;
                                return Container(
                                  padding: const EdgeInsets.all(ZenSpacing.md),
                                  decoration: BoxDecoration(
                                    color: tokens.surface,
                                    borderRadius: ZenRadii.mdRadius,
                                    border: Border.all(
                                        color: tokens.border, width: 1),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (int i = 0; i < visibleCount; i++) ...[
                                        if (i > 0)
                                          const SizedBox(height: ZenSpacing.xs),
                                        Text(
                                          steps[i],
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(color: tokens.textSoft),
                                        ),
                                      ],
                                      if (hasMore) ...[
                                        const SizedBox(height: ZenSpacing.sm),
                                        GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () {
                                            ZenHaptics.selection();
                                            setState(() => _hintStepIndex++);
                                          },
                                          child: Text(
                                            'Next step (${visibleCount + 1}/${steps.length})',
                                            style: ZenTypography.monoEyebrow(
                                                tokens.primary),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                // Submit / Skip Action Row
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ZenSpacing.xl,
                    vertical: ZenSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: ZenButton(
                          label: 'Skip',
                          variant: ZenButtonVariant.secondary,
                          onPressed: () => _submitAnswer(skipped: true),
                        ),
                      ),
                      const SizedBox(width: ZenSpacing.md),
                      Expanded(
                        flex: 2,
                        child: ZenButton(
                          label: 'Submit',
                          variant: ZenButtonVariant.primary,
                          onPressed: _userInput.isEmpty
                              ? null
                              : () => _submitAnswer(),
                        ),
                      ),
                    ],
                  ),
                ),

                // Numpad
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ZenSpacing.lg,
                    ZenSpacing.xs,
                    ZenSpacing.lg,
                    ZenSpacing.md,
                  ),
                  child: ZenNumPad(
                    onNumber: _onNumber,
                    onDelete: _onDelete,
                  ),
                ),
              ],
            ),

            // Pause Overlay
            if (_isPaused)
              Positioned.fill(
                child: Container(
                  color: tokens.background.withOpacity(0.96),
                  padding: const EdgeInsets.all(ZenSpacing.xxl),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'SESSION PAUSED',
                            textAlign: TextAlign.center,
                            style: ZenTypography.monoEyebrow(tokens.textSecondary),
                          ),
                          const SizedBox(height: ZenSpacing.xs),
                          Text(
                            widget.topic,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(
                                  color: tokens.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                          const SizedBox(height: ZenSpacing.xxl),
                          ZenButton(
                            label: 'Resume',
                            variant: ZenButtonVariant.primary,
                            onPressed: _togglePause,
                          ),
                          const SizedBox(height: ZenSpacing.md),
                          ZenButton(
                            label: 'End Session',
                            variant: ZenButtonVariant.secondary,
                            onPressed: () => context.pop(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
