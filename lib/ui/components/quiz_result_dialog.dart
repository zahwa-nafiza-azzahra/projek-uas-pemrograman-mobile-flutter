import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import 'bounce_tap.dart';

class _MathDeco {
  const _MathDeco(
    this.text,
    this.color,
    this.size,
    this.xFactor,
    this.y,
    this.initRotDeg,
  );

  final String text;
  final Color color;
  final double size;
  final double xFactor;
  final double y;
  final double initRotDeg;
}

const List<_MathDeco> _resultDecorations = [
  _MathDeco('3', Color(0xFF3B82F6), 34, 0.03, 95, -30),
  _MathDeco('×', Color(0xFFF97316), 26, 0.05, 185, 20),
  _MathDeco('+', Color(0xFF22C55E), 30, 0.02, 275, -18),
  _MathDeco('5', Color(0xFF10B981), 28, 0.04, 370, 25),
  _MathDeco('∞', Color(0xFF6366F1), 22, 0.03, 445, -12),
  _MathDeco('÷', Color(0xFFE11D48), 28, 0.88, 75, 22),
  _MathDeco('7', Color(0xFFFBBF24), 36, 0.86, 155, -28),
  _MathDeco('2', Color(0xFFF472B6), 26, 0.89, 240, 16),
  _MathDeco('9', Color(0xFFA855F7), 30, 0.87, 330, -20),
  _MathDeco('8', Color(0xFF0284C7), 24, 0.88, 415, 14),
];

/// Quiz completion dialog matching `QuizResultScreen.kt`, enhanced with Hive/Supabase sync badge.
class QuizResultDialog extends StatefulWidget {
  const QuizResultDialog({
    super.key,
    required this.score,
    required this.correctCount,
    required this.totalQuestions,
    this.isNewPersonalBest = false,
    this.syncedToCloud = false,
    this.isLastLevel = false,
    required this.onNextLevel,
    required this.onPlayAgain,
    required this.onHome,
    this.onViewHighScores,
  });

  final int score;
  final int correctCount;
  final int totalQuestions;
  final bool isNewPersonalBest;
  final bool syncedToCloud;
  final bool isLastLevel;
  final VoidCallback onNextLevel;
  final VoidCallback onPlayAgain;
  final VoidCallback onHome;
  final VoidCallback? onViewHighScores;

  @override
  State<QuizResultDialog> createState() => _QuizResultDialogState();
}

class _QuizResultDialogState extends State<QuizResultDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  (String, Color, Color) _performanceBadge(int score) {
    if (score >= 90) {
      return ('⭐ Perfect!', const Color(0xFFFEF9C3), const Color(0xFFCA8A04));
    }
    if (score >= 70) {
      return ('🎉 Great Job!', const Color(0xFFDCFCE7), const Color(0xFF16A34A));
    }
    if (score >= 50) {
      return ('👍 Good Job!', const Color(0xFFDBEAFE), const Color(0xFF1D4ED8));
    }
    return ('💪 Keep Trying!', const Color(0xFFFFE4E6), const Color(0xFFE11D48));
  }

  @override
  Widget build(BuildContext context) {
    final (pillText, pillBg, pillColor) = _performanceBadge(widget.score);
    final screenW = MediaQuery.sizeOf(context).width;
    final cardWidth = (screenW * 0.90).clamp(280.0, 390.0);

    return Container(
      color: Colors.black.withValues(alpha: 0.55),
      alignment: Alignment.center,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Container(
          width: cardWidth,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55000000),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      return Stack(
                        children: _resultDecorations.map((d) {
                          final wave = math.sin(_controller.value * math.pi);
                          final dy = (wave - 0.5) * 12;
                          final rot = (d.initRotDeg + (wave - 0.5) * 16) * math.pi / 180;
                          return Positioned(
                            left: cardWidth * d.xFactor,
                            top: d.y + dy,
                            child: Transform.rotate(
                              angle: rot,
                              child: Text(
                                d.text,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: d.size,
                                  fontWeight: FontWeight.w700,
                                  color: d.color.withValues(alpha: 0.48),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/piala.png',
                        width: 88,
                        height: 88,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Quiz Complete!',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppColors.quizTextNavy,
                        ),
                      ),
                      if (widget.isNewPersonalBest) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.quizYellowHalo,
                            borderRadius: BorderRadius.circular(50),
                            border: Border.all(color: AppColors.quizYellowDark.withValues(alpha: 0.4)),
                          ),
                          child: const Text(
                            '🏆 New Personal Best!',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.quizYellowDark,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      const Text(
                        'Score',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.quizTextMuted,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset('assets/images/kiri.png', width: 32, height: 32),
                          const SizedBox(width: 10),
                          Text(
                            '${widget.score}',
                            style: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 64,
                              fontWeight: FontWeight.w700,
                              color: AppColors.quizTextNavy,
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Image.asset('assets/images/kanan.png', width: 32, height: 32),
                        ],
                      ),
                      Text(
                        '${widget.correctCount}/${widget.totalQuestions} Correct Answers',
                        style: const TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.quizTextMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: pillBg,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Text(
                          pillText,
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: pillColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            widget.syncedToCloud ? Icons.cloud_done_rounded : Icons.save_rounded,
                            size: 15,
                            color: widget.syncedToCloud
                                ? AppColors.quizGreenDark
                                : AppColors.quizBlueDark,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            widget.syncedToCloud
                                ? 'Saved locally & synced online'
                                : 'Saved offline on device',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: widget.syncedToCloud
                                  ? AppColors.quizGreenDark
                                  : AppColors.quizBlueDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _ResultImageButton(
                        asset: 'assets/images/btn_next_level.png',
                        label: widget.isLastLevel ? 'CHOOSE LEVEL' : 'NEXT LEVEL',
                        onTap: widget.onNextLevel,
                      ),
                      const SizedBox(height: 6),
                      _ResultImageButton(
                        asset: 'assets/images/btn_play_again.png',
                        label: 'PLAY AGAIN',
                        onTap: widget.onPlayAgain,
                      ),
                      const SizedBox(height: 6),
                      _ResultImageButton(
                        asset: 'assets/images/btn_home.png',
                        label: 'HOME',
                        onTap: widget.onHome,
                      ),
                      if (widget.onViewHighScores != null) ...[
                        const SizedBox(height: 6),
                        TextButton.icon(
                          onPressed: widget.onViewHighScores,
                          icon: const Icon(Icons.leaderboard_rounded, size: 18),
                          label: const Text(
                            'View Leaderboard & High Scores',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultImageButton extends StatelessWidget {
  const _ResultImageButton({
    required this.asset,
    required this.label,
    required this.onTap,
  });

  final String asset;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BounceTap(
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        height: 60,
        child: Image.asset(
          asset,
          fit: BoxFit.contain,
          semanticLabel: label,
        ),
      ),
    );
  }
}
