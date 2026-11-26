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
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/level_selection_bg.png',
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 16, top: 14),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: BackButtonAnimated(
                      size: 48,
                      onTap: widget.onBackClick,
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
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
                                const SizedBox(height: 22),
                                _LevelCardButton(
                                  asset: 'assets/images/btn_level_medium.png',
                                  label: 'Medium - A bigger challenge',
                                  bestScore: widget.bestScoresByLevel[2] ?? 0,
                                  floatOffset: wave2,
                                  glowAlpha: glow,
                                  shadowColor: const Color(0xFFF39C12),
                                  onTap: widget.onMediumClick,
                                ),
                                const SizedBox(height: 22),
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
              ],
            ),
          ),
        ],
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
