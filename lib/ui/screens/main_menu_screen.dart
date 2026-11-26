import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../components/bounce_tap.dart';
import '../components/math_quiz_branding.dart';
import '../components/primary_button.dart';

/// Screen 2: MainMenuScreen ported from MainMenuScreen.kt + High Score button from assets.
class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({
    super.key,
    required this.playerName,
    required this.bestScore,
    required this.currentLevel,
    required this.onPlayClick,
    required this.onHighScoreClick,
    required this.onSettingsClick,
  });

  final String playerName;
  final int bestScore;
  final int currentLevel;
  final VoidCallback onPlayClick;
  final VoidCallback onHighScoreClick;
  final VoidCallback onSettingsClick;

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with TickerProviderStateMixin {
  late final AnimationController _floatController;
  late final AnimationController _playPulseController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _playPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    _playPulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.quizBgLight,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;

          final decorFontLg = (w * 0.11).clamp(32.0, 48.0);
          final decorFontMd = (w * 0.095).clamp(28.0, 40.0);
          final decorFontSm = (w * 0.085).clamp(24.0, 36.0);

          final mascotBoxSize = (w * 0.56).clamp(160.0, 240.0);
          final haloSize = mascotBoxSize * 0.87;
          final mascotImgSize = mascotBoxSize * 0.78;
          final titleFontSize = (w * 0.132).clamp(36.0, 56.0);
          final taglineFontSize = (w * 0.052).clamp(16.0, 22.0);
          final playBtnHeight = (h * 0.112).clamp(72.0, 102.0);

          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/main_menu_bg.png',
                  fit: BoxFit.cover,
                ),
              ),
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _floatController,
                  builder: (context, _) {
                    final f1 = (_floatController.value - 0.5) * 14;
                    final f2 = -f1;
                    final f3 = math.sin(_floatController.value * math.pi) * 10 - 5;
                    return SafeArea(
                      child: Stack(
                        children: [
                          Positioned(
                            left: w * 0.072,
                            top: h * 0.07 + f1,
                            child: _FloatingSymbol('3', decorFontLg, AppColors.quizBlue.withValues(alpha: 0.85), -10),
                          ),
                          Positioned(
                            right: w * 0.077,
                            top: h * 0.10 + f2,
                            child: _FloatingSymbol('5', decorFontLg, AppColors.quizGreen.withValues(alpha: 0.85), 8),
                          ),
                          Positioned(
                            left: w * 0.18,
                            top: h * 0.04 + f2,
                            child: _FloatingSymbol('÷', decorFontSm, AppColors.quizPurple.withValues(alpha: 0.75), 12),
                          ),
                          Positioned(
                            right: w * 0.185,
                            top: h * 0.05 + f3,
                            child: _FloatingSymbol('7', decorFontMd, AppColors.quizCoral.withValues(alpha: 0.75), -12),
                          ),
                          Positioned(
                            left: w * 0.056,
                            top: h * 0.45 + f3,
                            child: _FloatingSymbol('+', decorFontMd, AppColors.quizCoral.withValues(alpha: 0.80), 0),
                          ),
                          Positioned(
                            right: w * 0.056,
                            top: h * 0.48 + f2,
                            child: _FloatingSymbol('×', decorFontMd, AppColors.quizOrange.withValues(alpha: 0.80), -8),
                          ),
                          Positioned(
                            left: w * 0.067,
                            bottom: h * 0.09 - f1,
                            child: _FloatingSymbol('2', decorFontLg, AppColors.quizGreen.withValues(alpha: 0.80), 10),
                          ),
                          Positioned(
                            right: w * 0.072,
                            bottom: h * 0.10 - f2,
                            child: _FloatingSymbol('−', decorFontLg, AppColors.quizBlue.withValues(alpha: 0.80), -10),
                          ),
                          Positioned(
                            right: w * 0.18,
                            bottom: h * 0.045 - f2,
                            child: _FloatingSymbol('9', decorFontSm, AppColors.quizOrange.withValues(alpha: 0.70), 8),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: (w * 0.06).clamp(16.0, 28.0),
                      vertical: 16,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(height: h * 0.04),
                          AnimatedBuilder(
                            animation: _floatController,
                            builder: (context, child) {
                              final dy = (_floatController.value - 0.5) * 6;
                              return Transform.translate(offset: Offset(0, dy), child: child);
                            },
                            child: BookMascotWithHalo(
                              boxSize: mascotBoxSize,
                              haloSize: haloSize,
                              imageSize: mascotImgSize,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: MathQuizStickerTitle(fontSize: titleFontSize),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Test your math skills!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: taglineFontSize,
                              fontWeight: FontWeight.w700,
                              color: AppColors.quizTextDark.withValues(alpha: 0.85),
                            ),
                          ),
                          SizedBox(height: h * 0.025),
                          AnimatedBuilder(
                            animation: _playPulseController,
                            builder: (context, child) {
                              final bounce = -5.0 * _playPulseController.value;
                              final scale = 1.0 + 0.025 * _playPulseController.value;
                              return Transform.translate(
                                offset: Offset(0, bounce),
                                child: Transform.scale(scale: scale, child: child),
                              );
                            },
                            child: FractionallySizedBox(
                              widthFactor: 0.92,
                              child: PrimaryButton(
                                text: 'PLAY',
                                imageAsset: 'assets/images/btn_play.png',
                                height: playBtnHeight,
                                onTap: widget.onPlayClick,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          AnimatedBuilder(
                            animation: _playPulseController,
                            builder: (context, child) {
                              final dy = (_playPulseController.value - 0.5) * 5;
                              return Transform.translate(offset: Offset(0, dy), child: child);
                            },
                            child: Row(
                              children: [
                                Expanded(
                                  child: BounceTap(
                                    pressedScale: 0.93,
                                    onTap: widget.onHighScoreClick,
                                    child: AspectRatio(
                                      aspectRatio: 2.83,
                                      child: Image.asset(
                                        'assets/images/btn_high_score.png',
                                        fit: BoxFit.fill,
                                        semanticLabel: 'HIGH SCORE',
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: BounceTap(
                                    pressedScale: 0.93,
                                    onTap: widget.onSettingsClick,
                                    child: AspectRatio(
                                      aspectRatio: 2.83,
                                      child: Image.asset(
                                        'assets/images/btn_settings.png',
                                        fit: BoxFit.fill,
                                        semanticLabel: 'SETTINGS',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          BounceTap(
                            onTap: widget.onHighScoreClick,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(50),
                                border: Border.all(
                                  color: AppColors.quizBlueLight.withValues(alpha: 0.45),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.person_rounded, size: 18, color: AppColors.quizBlue),
                                  const SizedBox(width: 6),
                                  Text(
                                    widget.playerName,
                                    style: const TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.quizTextNavy,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    width: 1.5,
                                    height: 14,
                                    color: AppColors.quizTextMuted.withValues(alpha: 0.35),
                                  ),
                                  const SizedBox(width: 10),
                                  const Text('🏆', style: TextStyle(fontSize: 14)),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Best: ${widget.bestScore}',
                                    style: const TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.quizOrangeDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],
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

class _FloatingSymbol extends StatelessWidget {
  const _FloatingSymbol(this.text, this.size, this.color, this.angleDeg);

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
