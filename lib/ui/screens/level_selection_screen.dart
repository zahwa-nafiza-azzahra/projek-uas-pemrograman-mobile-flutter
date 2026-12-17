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
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;
                    final symbolScale = (w / 390).clamp(0.82, 1.15);
                    final sideInset = (w * 0.04).clamp(12.0, 28.0);

                    return AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        final f1 = (_controller.value - 0.5) * 10;
                        final f2 = -f1;
                        return Stack(
                          children: [
                            Positioned(
                              left: sideInset,
                              top: h * 0.20 + f1,
                              child: _DecorSymbol('+', 34 * symbolScale, AppColors.quizBlueLight.withValues(alpha: 0.7), -12),
                            ),
                            Positioned(
                              right: sideInset,
                              top: h * 0.21 + f2,
                              child: _DecorSymbol('÷', 32 * symbolScale, AppColors.quizPink.withValues(alpha: 0.65), 10),
                            ),
                            Positioned(
                              left: sideInset,
                              top: h * 0.44 + f2,
                              child: _DecorSymbol('2', 32 * symbolScale, AppColors.quizYellow.withValues(alpha: 0.75), 8),
                            ),
                            Positioned(
                              right: sideInset,
                              top: h * 0.48 + f1,
                              child: _DecorSymbol('3', 32 * symbolScale, AppColors.quizPurple.withValues(alpha: 0.55), -8),
                            ),
                            Positioned(
                              left: sideInset,
                              bottom: h * 0.14 - f1,
                              child: _DecorSymbol('1', 32 * symbolScale, AppColors.quizCoral.withValues(alpha: 0.65), -10),
                            ),
                            Positioned(
                              right: sideInset,
                              bottom: h * 0.15 - f2,
                              child: _DecorSymbol('×', 32 * symbolScale, AppColors.quizGreen.withValues(alpha: 0.65), 12),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                final isCompactHeight = h < 640;
                final isWide = w >= 600;
                final horizontalPadding = (w * 0.06).clamp(18.0, 40.0);
                final titleFontSize = isWide ? 42.0 : (w < 360 ? 32.0 : 36.0);
                final subtitleFontSize = isWide ? 16.0 : (w < 360 ? 13.5 : 14.5);
                final headerToCardsGap = isCompactHeight ? 10.0 : (h * 0.022).clamp(14.0, 22.0);
                final cardSpacing = isCompactHeight ? 12.0 : (h * 0.022).clamp(14.0, 20.0);
                final cardMaxWidth = isWide ? 460.0 : (isCompactHeight ? 360.0 : 410.0);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(16, isCompactHeight ? 8 : 12, 16, 2),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: BackButtonAnimated(
                          size: isCompactHeight ? 40 : 44,
                          onTap: widget.onBackClick,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 2, 20, 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text.rich(
                              TextSpan(
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: titleFontSize,
                                  fontWeight: FontWeight.w700,
                                  height: 1.1,
                                ),
                                children: const [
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
                          const SizedBox(height: 4),
                          Text(
                            'Choose your math challenge',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: subtitleFontSize,
                              fontWeight: FontWeight.w600,
                              color: AppColors.quizTextMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          headerToCardsGap,
                          horizontalPadding,
                          24,
                        ),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: cardMaxWidth),
                            child: AnimatedBuilder(
                              animation: _controller,
                              builder: (context, _) {
                                final wave1 = math.sin(_controller.value * math.pi) * 6 - 3;
                                final wave2 = -wave1;
                                final glow = 0.20 + 0.35 * _controller.value;

                                return Column(
                                  mainAxisSize: MainAxisSize.min,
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
                                    SizedBox(height: cardSpacing),
                                    _LevelCardButton(
                                      asset: 'assets/images/btn_level_medium.png',
                                      label: 'Medium - A bigger challenge',
                                      bestScore: widget.bestScoresByLevel[2] ?? 0,
                                      floatOffset: wave2,
                                      glowAlpha: glow,
                                      shadowColor: const Color(0xFFF39C12),
                                      onTap: widget.onMediumClick,
                                    ),
                                    SizedBox(height: cardSpacing),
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
                );
              },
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
        ],
      ),
    );
  }
}
