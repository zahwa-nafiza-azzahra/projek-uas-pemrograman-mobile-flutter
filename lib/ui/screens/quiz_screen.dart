import 'dart:async';
import 'package:flutter/material.dart';
import '../../audio/sound_manager.dart';
import '../../data/quiz_data.dart';
import '../../data/score_repository.dart';
import '../../models/quiz_question.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../components/bounce_tap.dart';
import '../components/math_quiz_branding.dart';
import '../components/pause_popup.dart';
import '../components/quiz_popups.dart';
import '../components/quiz_result_dialog.dart';

enum FeedbackType { none, correct, incorrect, timeUp }

/// Interactive Quiz screen ported from QuizScreen.kt, connected to Hive + Supabase.
class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.level,
    required this.onBackClick,
    required this.onNextLevel,
    required this.onHome,
    this.onViewHighScores,
    this.onResultDialogStateChanged,
    this.soundManager,
    this.scoreRepository,
    this.questionsOverride,
  });

  final int level;
  final VoidCallback onBackClick;
  final VoidCallback onNextLevel;
  final VoidCallback onHome;
  final VoidCallback? onViewHighScores;
  final ValueChanged<bool>? onResultDialogStateChanged;
  final SoundManager? soundManager;
  final ScoreRepository? scoreRepository;
  final List<QuizQuestion>? questionsOverride;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final ScrollController _scrollController = ScrollController();

  late List<QuizQuestion> _questions;
  late int _totalDuration;
  late int _timeLeft;

  int _currentIndex = 0;
  int _score = 0;
  int _correctCount = 0;
  int _elapsedSeconds = 0;
  String? _selectedOption;
  FeedbackType _feedbackType = FeedbackType.none;

  bool _isPaused = false;
  bool _showResultDialog = false;
  SaveScoreResult? _savedResult;

  Timer? _countdownTimer;
  Timer? _completionTimer;
  int _sessionToken = 0;

  SoundManager get _sound => widget.soundManager ?? SoundManager.instance;
  ScoreRepository get _scores => widget.scoreRepository ?? ScoreRepository.instance;

  @override
  void initState() {
    super.initState();
    _initLevelSession();
  }

  @override
  void didUpdateWidget(covariant QuizScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.level != widget.level) {
      _initLevelSession();
    }
  }

  void _initLevelSession() {
    _sessionToken++;
    _countdownTimer?.cancel();
    _completionTimer?.cancel();

    _questions = widget.questionsOverride ??
        QuizRepository.getQuestionsByLevel(widget.level);
    _totalDuration = QuizRepository.getLevelDuration(widget.level);
    _currentIndex = 0;
    _score = 0;
    _correctCount = 0;
    _elapsedSeconds = 0;
    _selectedOption = null;
    _feedbackType = FeedbackType.none;
    _timeLeft = _totalDuration;
    _isPaused = false;
    _showResultDialog = false;
    _savedResult = null;
    widget.onResultDialogStateChanged?.call(false);

    _startCountdown();
    _maybeRefreshRemoteQuestions();
  }

  Future<void> _maybeRefreshRemoteQuestions() async {
    if (widget.questionsOverride != null) return;
    final token = _sessionToken;
    final remote = await _scores.loadQuestionsForLevel(widget.level);
    if (!mounted || token != _sessionToken) return;
    // Only swap in remote questions if the player hasn't interacted with Q1 yet.
    if (_currentIndex == 0 && _feedbackType == FeedbackType.none && remote.isNotEmpty) {
      setState(() {
        _questions = remote;
      });
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_isPaused || _feedbackType != FeedbackType.none || _showResultDialog) {
        return;
      }
      if (_timeLeft > 1) {
        final nextTime = _timeLeft - 1;
        setState(() {
          _timeLeft = nextTime;
          _elapsedSeconds++;
        });
        if (nextTime <= 3 && nextTime >= 1) {
          _sound.playSfx(QuizSfx.warning);
        }
      } else {
        timer.cancel();
        setState(() {
          _timeLeft = 0;
          _elapsedSeconds++;
          _feedbackType = FeedbackType.timeUp;
        });
        _sound.playSfx(QuizSfx.timeUp);
        _onFeedbackShown();
      }
    });
  }

  void _onFeedbackShown() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });

    if (_currentIndex >= _questions.length - 1) {
      final token = _sessionToken;
      _completionTimer?.cancel();
      _completionTimer = Timer(const Duration(milliseconds: 1000), () {
        if (!mounted || token != _sessionToken) return;
        _completeQuiz();
      });
    }
  }

  Future<void> _completeQuiz() async {
    final token = _sessionToken;
    _countdownTimer?.cancel();
    setState(() {
      _showResultDialog = true;
    });
    widget.onResultDialogStateChanged?.call(true);

    try {
      final result = await _scores.saveQuizResult(
        level: widget.level,
        score: _score,
        correctCount: _correctCount,
        totalQuestions: _questions.length,
        durationSeconds: _elapsedSeconds,
      );
      if (!mounted || token != _sessionToken) return;
      setState(() {
        _savedResult = result;
      });
    } catch (e) {
      debugPrint('Failed saving quiz result: $e');
    }
  }

  void _onOptionSelected(String selected) {
    if (_feedbackType != FeedbackType.none || _isPaused) return;
    _countdownTimer?.cancel();

    final current = _questions[_currentIndex];
    final isCorrect = selected == current.correctAnswer;

    setState(() {
      _selectedOption = selected;
      if (isCorrect) {
        _score += 10;
        _correctCount++;
        _feedbackType = FeedbackType.correct;
      } else {
        _feedbackType = FeedbackType.incorrect;
      }
    });

    _sound.playSfx(isCorrect ? QuizSfx.correct : QuizSfx.incorrect);
    _onFeedbackShown();
  }

  void _nextQuestion() {
    if (_currentIndex >= _questions.length - 1) return;
    _sound.playSfx(QuizSfx.button);
    setState(() {
      _currentIndex++;
      _selectedOption = null;
      _feedbackType = FeedbackType.none;
      _timeLeft = _totalDuration;
    });
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
    _startCountdown();
  }

  void _togglePause() {
    if (_showResultDialog) return;
    _sound.playSfx(QuizSfx.button);
    setState(() {
      _isPaused = !_isPaused;
    });
  }

  void _restartQuiz() {
    _sound.playSfx(QuizSfx.button);
    _initLevelSession();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _completionTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = _questions[_currentIndex];
    final showNext =
        _feedbackType != FeedbackType.none && _currentIndex < _questions.length - 1;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _togglePause();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.quizBgLight,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned.fill(child: _QuizBackgroundDecorations()),
            SafeArea(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      children: [
                        _QuizTopBar(
                          level: widget.level,
                          questionNumber: _currentIndex + 1,
                          totalQuestions: _questions.length,
                          score: _score,
                          onBackClick: () {
                            _sound.playSfx(QuizSfx.button);
                            setState(() => _isPaused = true);
                          },
                        ),
                        const SizedBox(height: 22),
                        _QuizTimerBar(
                          timeLeft: _timeLeft,
                          totalDuration: _totalDuration,
                          isTimeUp: _feedbackType == FeedbackType.timeUp,
                        ),
                        const SizedBox(height: 20),
                        Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            _QuizQuestionCard(
                              questionText: currentQuestion.questionText,
                              feedbackType: _feedbackType,
                            ),
                            if (_feedbackType == FeedbackType.correct)
                              const Positioned(
                                bottom: 14,
                                child: CorrectPopupContent(pointsEarned: 10),
                              ),
                            if (_feedbackType == FeedbackType.incorrect)
                              Positioned(
                                bottom: 14,
                                child: IncorrectPopupContent(
                                  correctAnswer: currentQuestion.correctAnswer,
                                ),
                              ),
                            if (_feedbackType == FeedbackType.timeUp)
                              Positioned(
                                bottom: 10,
                                child: TimesUpPopupBanner(
                                  correctAnswer: currentQuestion.correctAnswer,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _QuizOptionsGrid(
                          options: currentQuestion.options,
                          selectedOption: _selectedOption,
                          correctAnswer: currentQuestion.correctAnswer,
                          feedbackType: _feedbackType,
                          onOptionSelected: _onOptionSelected,
                        ),
                        if (showNext) ...[
                          const SizedBox(height: 20),
                          FractionallySizedBox(
                            widthFactor: 0.56,
                            child: BounceTap(
                              pressedScale: 0.95,
                              onTap: _nextQuestion,
                              child: AspectRatio(
                                aspectRatio: 2170 / 725,
                                child: Image.asset(
                                  'assets/images/nextt.png',
                                  fit: BoxFit.contain,
                                  semanticLabel: 'Next',
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_isPaused)
              Positioned.fill(
                child: PausePopup(
                  score: _score,
                  onResume: () {
                    _sound.playSfx(QuizSfx.button);
                    setState(() => _isPaused = false);
                  },
                  onRestart: _restartQuiz,
                  onExit: () {
                    _sound.playSfx(QuizSfx.button);
                    setState(() => _isPaused = false);
                    widget.onBackClick();
                  },
                ),
              ),
            if (_showResultDialog)
              Positioned.fill(
                child: QuizResultDialog(
                  score: _score,
                  correctCount: _correctCount,
                  totalQuestions: _questions.length,
                  isNewPersonalBest: _savedResult?.isNewPersonalBest ?? false,
                  syncedToCloud: _savedResult?.syncedToCloud ?? false,
                  isLastLevel: widget.level >= 3,
                  onNextLevel: () {
                    _sound.playSfx(QuizSfx.button);
                    widget.onResultDialogStateChanged?.call(false);
                    widget.onNextLevel();
                  },
                  onPlayAgain: _restartQuiz,
                  onHome: () {
                    _sound.playSfx(QuizSfx.button);
                    widget.onResultDialogStateChanged?.call(false);
                    widget.onHome();
                  },
                  onViewHighScores: widget.onViewHighScores == null
                      ? null
                      : () {
                          _sound.playSfx(QuizSfx.button);
                          widget.onResultDialogStateChanged?.call(false);
                          widget.onViewHighScores!();
                        },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuizTopBar extends StatelessWidget {
  const _QuizTopBar({
    required this.level,
    required this.questionNumber,
    required this.totalQuestions,
    required this.score,
    required this.onBackClick,
  });

  final int level;
  final int questionNumber;
  final int totalQuestions;
  final int score;
  final VoidCallback onBackClick;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        BackButtonAnimated(size: 40, onTap: onBackClick),
        const SizedBox(width: 6),
        Flexible(
          child: _TopBadge(text: QuizRepository.getLevelName(level)),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: _TopBadge(text: '$questionNumber/$totalQuestions'),
        ),
        const SizedBox(width: 6),
        Flexible(
          flex: 2,
          child: _TopBadge(text: '🏆 Score: $score'),
        ),
      ],
    );
  }
}

class _TopBadge extends StatelessWidget {
  const _TopBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2FE),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: const Color(0xFF7DD3FC), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x307DD3FC),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        widthFactor: 1,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            maxLines: 1,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.quizBlueDark,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuizTimerBar extends StatefulWidget {
  const _QuizTimerBar({
    required this.timeLeft,
    required this.totalDuration,
    required this.isTimeUp,
  });

  final int timeLeft;
  final int totalDuration;
  final bool isTimeUp;

  @override
  State<_QuizTimerBar> createState() => _QuizTimerBarState();
}

class _QuizTimerBarState extends State<_QuizTimerBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _updatePulse();
  }

  @override
  void didUpdateWidget(covariant _QuizTimerBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.timeLeft != widget.timeLeft || oldWidget.isTimeUp != widget.isTimeUp) {
      _updatePulse();
    }
  }

  void _updatePulse() {
    if (widget.isTimeUp || widget.timeLeft > 2) {
      if (_pulseController.isAnimating) {
        _pulseController.stop();
        _pulseController.value = 1.0;
      }
    } else if (widget.timeLeft == 2) {
      _pulseController.duration = const Duration(milliseconds: 450);
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else if (widget.timeLeft == 1) {
      _pulseController.duration = const Duration(milliseconds: 250);
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.totalDuration > 0 && !widget.isTimeUp
        ? (widget.timeLeft / widget.totalDuration).clamp(0.0, 1.0)
        : 0.0;

    final LinearGradient gradient = switch (widget.timeLeft) {
      > 3 => const LinearGradient(
          colors: [AppColors.quizYellow, AppColors.quizOrange],
        ),
      3 => const LinearGradient(
          colors: [Color(0xFFF87171), Color(0xFFDC2626)],
        ),
      2 => const LinearGradient(
          colors: [Color(0xFFEF4444), Color(0xFFB91C1C)],
        ),
      _ => const LinearGradient(
          colors: [Color(0xFFFF2222), Color(0xFF990000)],
        ),
    };

    final isWarning = widget.timeLeft <= 3 && widget.timeLeft > 0 && !widget.isTimeUp;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: (widget.isTimeUp || isWarning)
                  ? const Color(0xFFFEE2E2)
                  : AppColors.quizYellow,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              widget.isTimeUp ? '⏰' : '⏱',
              style: const TextStyle(fontSize: 17),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${widget.timeLeft.toString().padLeft(2, '0')}s',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: (widget.isTimeUp || isWarning)
                  ? const Color(0xFFDC2626)
                  : AppColors.quizTextNavy,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Container(
                height: 18,
                color: const Color(0xFFCBD5E1).withValues(alpha: 0.5),
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: progress,
                  child: AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      final double opacity = widget.timeLeft == 1
                          ? 0.45 + 0.55 * _pulseController.value
                          : (widget.timeLeft == 2
                              ? 0.70 + 0.30 * _pulseController.value
                              : 1.0);

                      return Opacity(
                        opacity: opacity,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            gradient: gradient,
                            boxShadow: widget.timeLeft == 1
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFFDC2626).withValues(alpha: 0.8),
                                      blurRadius: 6,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizQuestionCard extends StatelessWidget {
  const _QuizQuestionCard({
    required this.questionText,
    required this.feedbackType,
  });

  final String questionText;
  final FeedbackType feedbackType;

  @override
  Widget build(BuildContext context) {
    final hasFeedback = feedbackType != FeedbackType.none;
    final cardHeight = switch (feedbackType) {
      FeedbackType.none => 220.0,
      FeedbackType.timeUp => 252.0,
      _ => 236.0,
    };
    final baseFontSize = switch (questionText.length) {
      > 14 => 30.0,
      > 11 => 34.0,
      > 8 => 40.0,
      _ => 44.0,
    };
    final fontSize = hasFeedback ? (baseFontSize - 4).clamp(26.0, 40.0) : baseFontSize;

    final parts = questionText.split(' ');

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      width: double.infinity,
      height: cardHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: const Color(0xFFE2E8F0).withValues(alpha: 0.7),
          width: 2.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 22,
            top: 20,
            child: Transform.rotate(
              angle: -0.21,
              child: Opacity(
                opacity: 0.85,
                child: CustomPaint(size: const Size(34, 34), painter: _CardPlusPainter()),
              ),
            ),
          ),
          Positioned(
            right: 24,
            top: 20,
            child: Transform.rotate(
              angle: -0.24,
              child: Opacity(
                opacity: 0.85,
                child: CustomPaint(size: const Size(34, 34), painter: _CardDividePainter()),
              ),
            ),
          ),
          Positioned(
            left: 24,
            bottom: 22,
            child: Transform.rotate(
              angle: -0.24,
              child: Opacity(
                opacity: 0.85,
                child: CustomPaint(size: const Size(34, 34), painter: _CardMinusPainter()),
              ),
            ),
          ),
          Positioned(
            right: 22,
            bottom: 22,
            child: Transform.rotate(
              angle: 0.24,
              child: Opacity(
                opacity: 0.85,
                child: CustomPaint(size: const Size(34, 34), painter: _CardMultiplyPainter()),
              ),
            ),
          ),
          AnimatedAlign(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            alignment: hasFeedback ? Alignment.topCenter : Alignment.center,
            child: Padding(
              padding: EdgeInsets.only(
                top: feedbackType == FeedbackType.timeUp
                    ? 20
                    : (hasFeedback ? 28 : 0),
                left: hasFeedback ? 52 : 24,
                right: hasFeedback ? 52 : 24,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w700,
                    ),
                    children: [
                      for (var i = 0; i < parts.length; i++) ...[
                        TextSpan(
                          text: parts[i],
                          style: TextStyle(
                            color: switch (parts[i]) {
                              '+' || '-' || '−' || '×' || '÷' => AppColors.quizBlue,
                              '?' => AppColors.quizCoral,
                              _ => AppColors.quizTextDark,
                            },
                          ),
                        ),
                        if (i < parts.length - 1) const TextSpan(text: ' '),
                      ],
                    ],
                  ),
                  maxLines: 1,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizOptionsGrid extends StatelessWidget {
  const _QuizOptionsGrid({
    required this.options,
    required this.selectedOption,
    required this.correctAnswer,
    required this.feedbackType,
    required this.onOptionSelected,
  });

  final List<String> options;
  final String? selectedOption;
  final String correctAnswer;
  final FeedbackType feedbackType;
  final ValueChanged<String> onOptionSelected;

  (Color, Color) _optionColors(String option) {
    if (feedbackType == FeedbackType.none) {
      return (Colors.white, const Color(0xFFCBD5E1));
    }
    if (feedbackType == FeedbackType.timeUp) {
      return option == correctAnswer
          ? (const Color(0xFF22C55E), const Color(0xFF16A34A))
          : (const Color(0xFF94A3B8), const Color(0xFF64748B));
    }
    if (option == correctAnswer) {
      return (const Color(0xFF22C55E), const Color(0xFF16A34A));
    }
    if (option == selectedOption) {
      return (const Color(0xFFEF4444), const Color(0xFFDC2626));
    }
    return (const Color(0xFF94A3B8), const Color(0xFF64748B));
  }

  Widget _buildOption(String opt) {
    final isAnswered = feedbackType != FeedbackType.none;
    final (btnColor, shadowColor) = _optionColors(opt);
    return Expanded(
      child: _QuizOptionButton(
        text: opt,
        buttonColor: btnColor,
        shadowColor: shadowColor,
        enabled: !isAnswered,
        isCorrect: isAnswered && opt == correctAnswer,
        isWrong: feedbackType == FeedbackType.incorrect &&
            opt == selectedOption &&
            opt != correctAnswer,
        onTap: () => onOptionSelected(opt),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (options.length < 4) return const SizedBox.shrink();
    return Column(
      children: [
        Row(
          children: [
            _buildOption(options[0]),
            const SizedBox(width: 16),
            _buildOption(options[1]),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildOption(options[2]),
            const SizedBox(width: 16),
            _buildOption(options[3]),
          ],
        ),
      ],
    );
  }
}

class _QuizOptionButton extends StatelessWidget {
  const _QuizOptionButton({
    required this.text,
    required this.buttonColor,
    required this.shadowColor,
    required this.enabled,
    required this.isCorrect,
    required this.isWrong,
    required this.onTap,
  });

  final String text;
  final Color buttonColor;
  final Color shadowColor;
  final bool enabled;
  final bool isCorrect;
  final bool isWrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isWhite = buttonColor == Colors.white;

    if (isWhite) {
      return BounceTap(
        enabled: enabled,
        pressedScale: 0.95,
        onTap: onTap,
        child: Container(
          height: 108,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x18000000),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 42,
              fontWeight: FontWeight.w700,
              color: AppColors.quizTextDark,
            ),
          ),
        ),
      );
    }

    final topColor = Color.lerp(buttonColor, Colors.white, 0.35)!;
    final botColor = Color.lerp(buttonColor, Colors.black, 0.32)!;

    return BounceTap(
      enabled: enabled,
      pressedScale: 0.95,
      onTap: onTap,
      child: Container(
        height: 108,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.5, 1.0],
            colors: [topColor, buttonColor, botColor],
          ),
          boxShadow: [
            BoxShadow(
              color: shadowColor.withValues(alpha: 0.5),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned(
                left: 16,
                right: 16,
                top: 8,
                height: 24,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.45),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Center(
                child: Text(
                  text,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 42,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        offset: const Offset(0, 3),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
              if (isCorrect || isWrong)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Color(0x28000000), blurRadius: 4),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      isCorrect ? '✓' : '✕',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: isCorrect
                            ? const Color(0xFF16A34A)
                            : const Color(0xFFDC2626),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuizBackgroundDecorations extends StatelessWidget {
  const _QuizBackgroundDecorations();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: _QuizBlobsPainter())),
        Positioned(
          left: 58,
          bottom: 58,
          child: Transform.rotate(
            angle: -0.26,
            child: Text(
              '1',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 72,
                fontWeight: FontWeight.w700,
                color: AppColors.quizBlueLight.withValues(alpha: 0.55),
              ),
            ),
          ),
        ),
        Positioned(
          right: 110,
          bottom: 20,
          child: Transform.rotate(
            angle: 0.18,
            child: Text(
              '3',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 80,
                fontWeight: FontWeight.w700,
                color: AppColors.quizGreenLight.withValues(alpha: 0.4),
              ),
            ),
          ),
        ),
        Positioned(
          left: 150,
          bottom: 16,
          child: Transform.rotate(
            angle: 0.42,
            child: Text(
              '+',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 48,
                fontWeight: FontWeight.w700,
                color: AppColors.quizYellowDark.withValues(alpha: 0.45),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuizBlobsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final tl = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.4, 0)
      ..cubicTo(w * 0.3, h * 0.05, w * 0.15, h * 0.15, 0, h * 0.12)
      ..close();
    canvas.drawPath(tl, Paint()..color = AppColors.blobBlue.withValues(alpha: 0.4));

    final tr = Path()
      ..moveTo(w, 0)
      ..lineTo(w * 0.6, 0)
      ..cubicTo(w * 0.7, h * 0.08, w * 0.85, h * 0.2, w, h * 0.15)
      ..close();
    canvas.drawPath(tr, Paint()..color = AppColors.blobBlue);

    final bl = Path()
      ..moveTo(0, h)
      ..lineTo(w * 0.6, h)
      ..cubicTo(w * 0.5, h * 0.85, w * 0.2, h * 0.75, 0, h * 0.8)
      ..close();
    canvas.drawPath(bl, Paint()..color = AppColors.blobYellow);

    final br = Path()
      ..moveTo(w, h)
      ..lineTo(w * 0.4, h)
      ..cubicTo(w * 0.6, h * 0.85, w * 0.9, h * 0.7, w, h * 0.8)
      ..close();
    canvas.drawPath(br, Paint()..color = AppColors.blobBlue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CardPlusPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.quizBlueLight
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    final c = Offset(size.width / 2, size.height / 2);
    final arm = size.width * 0.38;
    canvas.drawLine(Offset(c.dx - arm, c.dy), Offset(c.dx + arm, c.dy), p);
    canvas.drawLine(Offset(c.dx, c.dy - arm), Offset(c.dx, c.dy + arm), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CardDividePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.quizYellow
      ..strokeWidth = 7.5
      ..strokeCap = StrokeCap.round;
    final c = Offset(size.width / 2, size.height / 2);
    final arm = size.width * 0.38;
    canvas.drawLine(Offset(c.dx - arm, c.dy), Offset(c.dx + arm, c.dy), p);
    canvas.drawCircle(Offset(c.dx, c.dy - 10), 3.5, Paint()..color = AppColors.quizYellow);
    canvas.drawCircle(Offset(c.dx, c.dy + 10), 3.5, Paint()..color = AppColors.quizYellow);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CardMinusPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.quizPink
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    final c = Offset(size.width / 2, size.height / 2);
    final arm = size.width * 0.38;
    canvas.drawLine(Offset(c.dx - arm, c.dy), Offset(c.dx + arm, c.dy), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CardMultiplyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.quizGreenLight
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    final c = Offset(size.width / 2, size.height / 2);
    final arm = size.width * 0.34;
    canvas.drawLine(Offset(c.dx - arm, c.dy - arm), Offset(c.dx + arm, c.dy + arm), p);
    canvas.drawLine(Offset(c.dx + arm, c.dy - arm), Offset(c.dx - arm, c.dy + arm), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
