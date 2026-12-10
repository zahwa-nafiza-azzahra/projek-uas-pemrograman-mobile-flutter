import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../components/math_quiz_branding.dart';

/// Screen 1: SplashScreen ported from SplashScreen.kt.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onTimeout,
    this.duration = const Duration(milliseconds: 2500),
    this.isReady = true,
  });

  final VoidCallback onTimeout;
  final Duration duration;
  final bool isReady;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  Timer? _timer;
  bool _timerElapsed = false;
  bool _didNavigate = false;
  late final AnimationController _floatController;
  late final AnimationController _dotsController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();

    // Start splash countdown after the first frame is actually painted so
    // cold-start shader/asset init never consumes the splash duration.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _timer = Timer(widget.duration, () {
        if (!mounted) return;
        _timerElapsed = true;
        _tryFinish();
      });
    });
  }

  @override
  void didUpdateWidget(covariant SplashScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isReady && !oldWidget.isReady && _timerElapsed && !_didNavigate) {
      // Never notify the parent during the active build phase (causes
      // "setState() or markNeedsBuild() called during build" on cold start).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _tryFinish();
        }
      });
    }
  }

  void _tryFinish() {
    if (_didNavigate || !_timerElapsed || !widget.isReady) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _tryFinish();
        }
      });
      return;
    }
    _didNavigate = true;
    widget.onTimeout();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _floatController.dispose();
    _dotsController.dispose();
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
            child: CustomPaint(painter: _SplashPastelBlobsPainter()),
          ),
          SafeArea(
            child: Stack(
              fit: StackFit.expand,
              children: [
            AnimatedBuilder(
              animation: _floatController,
              builder: (context, _) {
                final f1 = (_floatController.value - 0.5) * 16;
                final f2 = -f1;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned(
                      left: 42,
                      top: 64 + f1,
                      child: const Text(
                        '1',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 56,
                          fontWeight: FontWeight.w700,
                          color: AppColors.quizCoral,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 24,
                      top: 230 + f2,
                      child: Transform.rotate(
                        angle: -10 * math.pi / 180,
                        child: const Text(
                          '+',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 50,
                            fontWeight: FontWeight.w700,
                            color: AppColors.quizBlueLight,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 85,
                      top: 90 + f2,
                      child: const Text(
                        '+',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: AppColors.quizYellow,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 36,
                      top: 190 + f1,
                      child: Transform.rotate(
                        angle: 8 * math.pi / 180,
                        child: const Text(
                          '2',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 54,
                            fontWeight: FontWeight.w700,
                            color: AppColors.quizGreen,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 140,
                      top: 75,
                      child: _DecorativeDot(
                        color: AppColors.quizPurple.withValues(alpha: 0.4),
                        size: 14,
                      ),
                    ),
                    Positioned(
                      right: 45,
                      top: 320,
                      child: _DecorativeDot(
                        color: AppColors.quizPurple.withValues(alpha: 0.35),
                        size: 16,
                      ),
                    ),
                    Positioned(
                      left: 40,
                      bottom: 155 - f1,
                      child: CustomPaint(
                        size: const Size(44, 44),
                        painter: _PlayfulTrianglePainter(),
                      ),
                    ),
                    Positioned(
                      left: 145,
                      bottom: 105 - f2,
                      child: Text(
                        '+',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: AppColors.quizYellow.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 28,
                      bottom: 240,
                      child: _DecorativeDot(
                        color: AppColors.quizPink.withValues(alpha: 0.5),
                        size: 12,
                      ),
                    ),
                    Positioned(
                      right: 50,
                      bottom: 190 - f2,
                      child: Transform.rotate(
                        angle: 18 * math.pi / 180,
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.quizPurple.withValues(alpha: 0.75),
                                AppColors.quizPurple,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.quizPurple.withValues(alpha: 0.4),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 65,
                      bottom: 80 - f1,
                      child: Transform.rotate(
                        angle: -6 * math.pi / 180,
                        child: const Text(
                          '3',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 60,
                            fontWeight: FontWeight.w700,
                            color: AppColors.quizPurple,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 140,
                      bottom: 155,
                      child: _DecorativeDot(
                        color: AppColors.quizBlueLight.withValues(alpha: 0.6),
                        size: 14,
                      ),
                    ),
                  ],
                );
              },
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _floatController,
                      builder: (context, child) {
                        final dy = (_floatController.value - 0.5) * 8;
                        return Transform.translate(offset: Offset(0, dy), child: child);
                      },
                      child: const BookMascotWithHalo(
                        boxSize: 220,
                        haloSize: 185,
                        imageSize: 155,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: MathQuizStickerTitle(fontSize: 52),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Test your math skills!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: AppColors.quizTextDark.withValues(alpha: 0.85),
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 44),
                    _SplashLoadingDots(controller: _dotsController),
                  ],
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

class _SplashPastelBlobsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawCircle(
      Offset(w * 0.05, h * 0.02),
      w * 0.42,
      Paint()..color = AppColors.blobBlue.withValues(alpha: 0.65),
    );
    canvas.drawCircle(
      Offset(w * 0.95, h * 0.04),
      w * 0.46,
      Paint()..color = AppColors.blobYellow.withValues(alpha: 0.7),
    );
    canvas.drawCircle(
      Offset(w * 0.02, h * 0.96),
      w * 0.48,
      Paint()..color = AppColors.blobPink.withValues(alpha: 0.7),
    );
    canvas.drawCircle(
      Offset(w * 0.98, h * 0.97),
      w * 0.46,
      Paint()..color = AppColors.blobPurple.withValues(alpha: 0.65),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PlayfulTrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.5, h * 0.12)
      ..lineTo(w * 0.92, h * 0.88)
      ..lineTo(w * 0.08, h * 0.88)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.quizYellow
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DecorativeDot extends StatelessWidget {
  const _DecorativeDot({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _SplashLoadingDots extends StatelessWidget {
  const _SplashLoadingDots({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    const colors = [AppColors.quizBlue, AppColors.quizGreen, AppColors.quizOrange];
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final phase = (controller.value - index * 0.18) * 2 * math.pi;
            final dy = -6.0 * (0.5 + 0.5 * math.sin(phase));
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Transform.translate(
                offset: Offset(0, dy),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: colors[index],
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
