import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../components/math_quiz_branding.dart';

/// Level selection screen ported from LevelSelectionScreen.kt.
class LevelSelectionScreen extends StatefulWidget {
  const LevelSelectionScreen({
    super.key,
    required this.bestScoresByLevel,
    required this.onBackClick,
    required this.onEasyClick,
    required this.onMediumClick,
    required this.onHardClick,
  });

  final Map<int, int> bestScoresByLevel;
  final VoidCallback onBackClick;
  final VoidCallback onEasyClick;
  final VoidCallback onMediumClick;
  final VoidCallback onHardClick;

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.quizBgLight,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/settings_bg.png',
              fit: BoxFit.fill,
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final f1 = (_controller.value - 0.5) * 10;
                  final f2 = -f1;
                  return SafeArea(
                    child: Stack(
                      children: [
                        Positioned(
                          left: 16,
                          top: 124 + f1,
                          child: _DecorSymbol('+', 36, AppColors.quizBlueLight.withValues(alpha: 0.7), -12),
                        ),
                        Positioned(
                          right: 18,
                          top: 128 + f2,
                          child: _DecorSymbol('÷', 34, AppColors.quizPink.withValues(alpha: 0.65), 10),
                        ),
                        Positioned(
                          left: 14,
                          top: 235 + f2,
                          child: _DecorSymbol('2', 34, AppColors.quizYellow.withValues(alpha: 0.75), 8),
                        ),
                        Positioned(
                          right: 16,
                          top: 260 + f1,
                          child: _DecorSymbol('3', 34, AppColors.quizPurple.withValues(alpha: 0.55), -8),
                        ),
                        Positioned(
                          left: 18,
                          bottom: 130 - f1,
                          child: _DecorSymbol('1', 34, AppColors.quizCoral.withValues(alpha: 0.65), -10),
                        ),
                        Positioned(
                          right: 18,
                          bottom: 135 - f2,
                          child: _DecorSymbol('×', 34, AppColors.quizGreen.withValues(alpha: 0.65), 12),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BackButtonAnimated(
                        size: 44,
                        onTap: widget.onBackClick,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text.rich(
                                  const TextSpan(
                                    style: TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w700,
                                      height: 1.1,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Select ',
                                        style: TextStyle(color: AppColors.quizTextNavy),
                                      ),
                                      TextSpan(
                                        text: 'Level',
                                        style: TextStyle(color: AppColors.quizBlue),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'Choose your math challenge',
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.quizTextMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 52),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) {
                            final wave1 = math.sin(_controller.value * math.pi) * 6 - 3;
                            final wave2 = -wave1;
                            final glow = 0.20 + 0.35 * _controller.value;

                            return Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _LevelCardButton(
                                  asset: 'assets/images/btn_level_easy.png',
                                  label: 'Easy - Build your basics',
                                  bestScore: widget.bestScoresByLevel[1] ?? 0,
                                  floatOffset: wave1,
                                  glowAlpha: glow,
                                  shadowColor: const Color(0xFF2ECC71),
                                  onTap: widget.onEasyClick,
                                ),
                                const SizedBox(height: 18),
                                _LevelCardButton(
                                  asset: 'assets/images/btn_level_medium.png',
                                  label: 'Medium - A bigger challenge',
                                  bestScore: widget.bestScoresByLevel[2] ?? 0,
                                  floatOffset: wave2,
                                  glowAlpha: glow,
                                  shadowColor: const Color(0xFFF39C12),
                                  onTap: widget.onMediumClick,
                                ),
                                const SizedBox(height: 18),
                                _LevelCardButton(
                                  asset: 'assets/images/btn_level_hard.png',
                                  label: 'Hard - Test your skills',
                                  bestScore: widget.bestScoresByLevel[3] ?? 0,
                                  floatOffset: wave1,
                                  glowAlpha: glow,
                                  shadowColor: const Color(0xFFE74C3C),
                                  onTap: widget.onHardClick,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/buku.png',
                        width: 34,
                        height: 34,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 10),
                      const Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Small Steps, Big Minds!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.quizBlue,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Image.asset(
                        'assets/images/kalkulator.png',
                        width: 34,
                        height: 34,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorSymbol extends StatelessWidget {
  const _DecorSymbol(this.text, this.size, this.color, this.angleDeg);

  final String text;
  final double size;
  final Color color;
  final double angleDeg;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angleDeg * math.pi / 180,
      child: Text(
        text,
        style: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: size,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _LevelCardButton extends StatefulWidget {
  const _LevelCardButton({
    required this.asset,
    required this.label,
    required this.bestScore,
    required this.floatOffset,
    required this.glowAlpha,
    required this.shadowColor,
    required this.onTap,
  });

  final String asset;
  final String label;
  final int bestScore;
  final double floatOffset;
  final double glowAlpha;
  final Color shadowColor;
  final VoidCallback onTap;

  @override
  State<_LevelCardButton> createState() => _LevelCardButtonState();
}

class _LevelCardButtonState extends State<_LevelCardButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, widget.floatOffset),
      child: Column(
        children: [
          GestureDetector(
            onTapDown: (_) => setState(() => _isPressed = true),
            onTapUp: (_) => setState(() => _isPressed = false),
            onTapCancel: () => setState(() => _isPressed = false),
            onTap: widget.onTap,
            child: AnimatedScale(
              scale: _isPressed ? 0.91 : 1.0,
              duration: const Duration(milliseconds: 110),
              curve: Curves.easeOutBack,
              child: AnimatedRotation(
                turns: _isPressed ? -0.005 : 0.0,
                duration: const Duration(milliseconds: 110),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: widget.shadowColor.withValues(alpha: widget.glowAlpha),
                        blurRadius: _isPressed ? 4 : 16,
                        offset: Offset(0, _isPressed ? 2 : 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: Image.asset(
                      widget.asset,
                      width: double.infinity,
                      fit: BoxFit.fitWidth,
                      semanticLabel: widget.label,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (widget.bestScore > 0) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: widget.shadowColor.withValues(alpha: 0.4)),
              ),
              child: Text(
                '🏆 Best: ${widget.bestScore} pts',
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.quizTextNavy,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
