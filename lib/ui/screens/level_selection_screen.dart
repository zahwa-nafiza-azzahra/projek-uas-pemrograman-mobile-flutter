import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

/// Level selection screen using `assets/images/level_selection_bg.png`
/// (which already includes the back icon, header, side symbols, and footer art).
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
    final mediaPadding = MediaQuery.paddingOf(context);

    return Scaffold(
      backgroundColor: AppColors.quizBgLight,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          final isWide = w >= 600;

          // Match the single back button rendered inside level_selection_bg.png
          // (around x: 3.6%..16.4%, y: 3.3%..9.3%) without painting a duplicate icon.
          final backHitSize = (w * 0.14).clamp(46.0, 58.0);
          final backLeft = w * 0.032;
          final backTop = h * 0.031;

          // Keep the 3 level cards inside the clean white middle region of
          // level_selection_bg.png (below "Choose your math challenge" at ~20%
          // and above the bottom hill/mascot illustration starting at ~82%).
          final cardsTop = math.max(h * 0.22, backTop + backHitSize + 10);
          final cardsBottom = math.max(mediaPadding.bottom + 8, h * 0.185);
          final availableHeight = math.max(120.0, h - cardsTop - cardsBottom);

          final horizontalPadding = (w * 0.125).clamp(32.0, 96.0);
          final cardMaxWidth = math.min(
            isWide ? 400.0 : w - horizontalPadding * 2,
            (availableHeight * 0.72).clamp(210.0, 360.0),
          );
          final cardSpacing = (availableHeight * 0.028).clamp(12.0, 16.0);

          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/level_selection_bg.png',
                  fit: BoxFit.fill,
                ),
              ),
              Positioned(
                left: backLeft,
                top: backTop,
                width: backHitSize,
                height: backHitSize,
                child: Semantics(
                  button: true,
                  label: 'Back',
                  child: Material(
                    key: const Key('level_selection_back_button'),
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      splashColor: AppColors.quizBlueLight.withValues(alpha: 0.25),
                      highlightColor: AppColors.quizBlueLight.withValues(alpha: 0.12),
                      onTap: widget.onBackClick,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: cardsTop,
                bottom: cardsBottom,
                left: horizontalPadding,
                right: horizontalPadding,
                child: Center(
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: cardMaxWidth),
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) {
                          final glow = 0.20 + 0.30 * _controller.value;

                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _LevelCardButton(
                                asset: 'assets/images/btn_level_easy.png',
                                label: 'Easy - Build your basics',
                                aspectRatio: 3.12,
                                bestScore: widget.bestScoresByLevel[1] ?? 0,
                                floatOffset: 0.0,
                                glowAlpha: glow,
                                shadowColor: const Color(0xFF2ECC71),
                                onTap: widget.onEasyClick,
                              ),
                              SizedBox(height: cardSpacing),
                              _LevelCardButton(
                                asset: 'assets/images/btn_level_medium.png',
                                label: 'Medium - A bigger challenge',
                                aspectRatio: 3.12,
                                bestScore: widget.bestScoresByLevel[2] ?? 0,
                                floatOffset: 0.0,
                                glowAlpha: glow,
                                shadowColor: const Color(0xFFF39C12),
                                onTap: widget.onMediumClick,
                              ),
                              SizedBox(height: cardSpacing),
                              _LevelCardButton(
                                asset: 'assets/images/btn_level_hard.png',
                                label: 'Hard - Test your skills',
                                aspectRatio: 3.12,
                                bestScore: widget.bestScoresByLevel[3] ?? 0,
                                floatOffset: 0.0,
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
          );
        },
      ),
    );
  }
}

class _LevelCardButton extends StatefulWidget {
  const _LevelCardButton({
    required this.asset,
    required this.label,
    required this.aspectRatio,
    required this.bestScore,
    required this.floatOffset,
    required this.glowAlpha,
    required this.shadowColor,
    required this.onTap,
  });

  final String asset;
  final String label;
  final double aspectRatio;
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
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isPressed ? 0.93 : 1.0,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOutBack,
          child: AnimatedRotation(
            turns: _isPressed ? -0.005 : 0.0,
            duration: const Duration(milliseconds: 110),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: widget.shadowColor.withValues(alpha: widget.glowAlpha),
                    blurRadius: _isPressed ? 4 : 14,
                    offset: Offset(0, _isPressed ? 2 : 6),
                  ),
                ],
              ),
              child: AspectRatio(
                aspectRatio: widget.aspectRatio,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: Image.asset(
                    widget.asset,
                    width: double.infinity,
                    fit: BoxFit.fill,
                    semanticLabel: widget.label,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
