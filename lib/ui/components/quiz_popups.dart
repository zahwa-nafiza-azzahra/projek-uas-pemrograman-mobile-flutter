import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Shared capsule container used by both Correct! and Incorrect! popups.
class _FeedbackCapsule extends StatefulWidget {
  const _FeedbackCapsule({
    required this.gradientColors,
    required this.borderColor,
    required this.shadowColor,
    required this.icon,
    required this.title,
    required this.titleColor,
    required this.titleShadowColor,
    required this.subPillBorderColor,
    required this.subPillSpan,
  });

  final List<Color> gradientColors;
  final Color borderColor;
  final Color shadowColor;
  final Widget icon;
  final String title;
  final Color titleColor;
  final Color titleShadowColor;
  final Color subPillBorderColor;
  final InlineSpan subPillSpan;

  @override
  State<_FeedbackCapsule> createState() => _FeedbackCapsuleState();
}

class _FeedbackCapsuleState extends State<_FeedbackCapsule>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.55, end: 1.07).chain(CurveTween(curve: Curves.easeOut)),
        weight: 65,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.07, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 35,
      ),
    ]).animate(_controller);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(34),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: widget.gradientColors,
          ),
          border: Border.all(color: widget.borderColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: widget.shadowColor,
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  widget.icon,
                  const SizedBox(width: 8),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: widget.titleColor,
                      shadows: [
                        Shadow(
                          color: widget.titleShadowColor,
                          offset: const Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: widget.subPillBorderColor, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: widget.shadowColor.withValues(alpha: 0.15),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text.rich(
                widget.subPillSpan,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Correct popup matching `CorrectPopupDialog.kt`.
class CorrectPopupContent extends StatelessWidget {
  const CorrectPopupContent({
    super.key,
    this.pointsEarned = 10,
  });

  final int pointsEarned;

  @override
  Widget build(BuildContext context) {
    return _FeedbackCapsule(
      gradientColors: const [Color(0xFFF0FDF4), Color(0xFFDCFCE7)],
      borderColor: const Color(0xFFBBF7D0),
      shadowColor: const Color(0x4016A34A),
      icon: CustomPaint(
        size: const Size(42, 42),
        painter: _GreenCheckCirclePainter(),
      ),
      title: 'Correct!',
      titleColor: const Color(0xFF15803D),
      titleShadowColor: const Color(0x3014532D),
      subPillBorderColor: const Color(0xFFBBF7D0),
      subPillSpan: TextSpan(
        style: const TextStyle(fontFamily: AppTheme.fontFamily, fontSize: 15),
        children: [
          const TextSpan(
            text: '+',
            style: TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w700),
          ),
          TextSpan(
            text: '$pointsEarned poin',
            style: const TextStyle(color: Color(0xFF15803D), fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Incorrect popup matching `IncorrectPopupDialog.kt`.
class IncorrectPopupContent extends StatelessWidget {
  const IncorrectPopupContent({
    super.key,
    required this.correctAnswer,
  });

  final String correctAnswer;

  @override
  Widget build(BuildContext context) {
    return _FeedbackCapsule(
      gradientColors: const [Color(0xFFFFF1F2), Color(0xFFFFE4E6)],
      borderColor: const Color(0xFFFECDD3),
      shadowColor: const Color(0x40E11D48),
      icon: CustomPaint(
        size: const Size(42, 42),
        painter: _RedCrossCirclePainter(),
      ),
      title: 'Incorrect!',
      titleColor: const Color(0xFFE11D48),
      titleShadowColor: const Color(0x30BE123C),
      subPillBorderColor: const Color(0xFFFECDD3),
      subPillSpan: TextSpan(
        style: const TextStyle(fontFamily: AppTheme.fontFamily, fontSize: 15),
        children: [
          const TextSpan(
            text: 'Answer: ',
            style: TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w700),
          ),
          TextSpan(
            text: correctAnswer,
            style: const TextStyle(color: Color(0xFFE11D48), fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _GreenCheckCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final center = Offset(r, r);

    canvas.drawCircle(center, r, Paint()..color = const Color(0xFF14532D));
    canvas.drawCircle(
      center,
      r * 0.90,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4ADE80), Color(0xFF15803D)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
    canvas.drawCircle(
      center,
      r * 0.82,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x88FFFFFF), Color(0x00FFFFFF)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, r * 0.8)),
    );

    final path = Path()
      ..moveTo(size.width * 0.27, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.68)
      ..lineTo(size.width * 0.72, size.height * 0.36);

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.22
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RedCrossCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final center = Offset(r, r);

    canvas.drawCircle(center, r, Paint()..color = const Color(0xFF9F1239));
    canvas.drawCircle(
      center,
      r * 0.90,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFB7185), Color(0xFFE11D48)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
    canvas.drawCircle(
      center,
      r * 0.82,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x88FFFFFF), Color(0x00FFFFFF)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, r * 0.8)),
    );

    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = r * 0.22
      ..strokeCap = StrokeCap.round;
    final off = r * 0.32;
    canvas.drawLine(Offset(r - off, r - off), Offset(r + off, r + off), paint);
    canvas.drawLine(Offset(r + off, r - off), Offset(r - off, r + off), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Time's Up banner matching `TimesUpPopupBanner` in `QuizScreen.kt`.
class TimesUpPopupBanner extends StatefulWidget {
  const TimesUpPopupBanner({
    super.key,
    required this.correctAnswer,
  });

  final String correctAnswer;

  @override
  State<TimesUpPopupBanner> createState() => _TimesUpPopupBannerState();
}

class _TimesUpPopupBannerState extends State<TimesUpPopupBanner>
    with TickerProviderStateMixin {
  late final AnimationController _popController;
  late final Animation<double> _popScale;
  late final AnimationController _loopController;

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _popScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.5, end: 1.08).chain(CurveTween(curve: Curves.easeOut)),
        weight: 65,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.08, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 35,
      ),
    ]).animate(_popController);
    _popController.forward();

    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _popController.dispose();
    _loopController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _popScale,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: _loopController,
            builder: (context, _) => CustomPaint(
              size: const Size(240, 175),
              painter: _TimesUpSparksPainter(rotationDeg: _loopController.value * 360),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _loopController,
                builder: (context, child) {
                  final pulse = 0.94 + 0.12 * (0.5 + 0.5 * math.sin(_loopController.value * 4 * math.pi));
                  return Transform.scale(scale: pulse, child: child);
                },
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFF6B6B), Color(0xFFEF4444)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x80EF4444),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: CustomPaint(
                    size: const Size(38, 38),
                    painter: _AlarmFacePainter(),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFE4E4), Color(0xFFFFC8C8)],
                  ),
                  border: Border.all(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.5),
                    width: 2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x60EF4444),
                      blurRadius: 12,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Time's Up!",
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        color: Color(0xFFDC2626),
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        shadows: [
                          Shadow(
                            color: Color(0x50991B1B),
                            offset: Offset(0, 2),
                            blurRadius: 5,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF43F5E),
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x40E11D48),
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        'Answer: ${widget.correctAnswer}',
                        style: const TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimesUpSparksPainter extends CustomPainter {
  _TimesUpSparksPainter({required this.rotationDeg});

  final double rotationDeg;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.24;
    const offsets = [
      Offset(-48, -32),
      Offset(48, -32),
      Offset(-64, 0),
      Offset(64, 0),
      Offset(-42, 26),
      Offset(42, 26),
    ];
    const colors = [
      Color(0xFFEF4444),
      Color(0xFFFBBF24),
      Color(0xFFEF4444),
      Color(0xFFFBBF24),
      Color(0xFFFCA5A5),
      Color(0xFFFDE68A),
    ];

    for (var i = 0; i < offsets.length; i++) {
      final p = Offset(cx + offsets[i].dx, cy + offsets[i].dy);
      final baseAngle = (rotationDeg + i * 60) * math.pi / 180;
      final linePaint = Paint()
        ..color = colors[i].withValues(alpha: 0.75)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;

      for (var j = 0; j < 4; j++) {
        final a = baseAngle + j * math.pi / 2;
        canvas.drawLine(
          p,
          Offset(p.dx + 6.5 * math.cos(a), p.dy + 6.5 * math.sin(a)),
          linePaint,
        );
      }
      canvas.drawCircle(p, 3, Paint()..color = colors[i].withValues(alpha: 0.9));
    }
  }

  @override
  bool shouldRepaint(covariant _TimesUpSparksPainter oldDelegate) =>
      oldDelegate.rotationDeg != rotationDeg;
}

class _AlarmFacePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final center = Offset(r, r + 2);

    canvas.drawCircle(center, r * 0.85, Paint()..color = Colors.white);

    final dotPaint = Paint()..color = const Color(0xFFEF4444);
    for (final deg in const [0.0, 90.0, 180.0, 270.0]) {
      final rad = (deg - 90) * math.pi / 180;
      canvas.drawCircle(
        Offset(center.dx + r * 0.65 * math.cos(rad), center.dy + r * 0.65 * math.sin(rad)),
        2.3,
        dotPaint,
      );
    }

    final hourAngle = -60 * math.pi / 180;
    canvas.drawLine(
      center,
      Offset(center.dx + r * 0.40 * math.cos(hourAngle), center.dy + r * 0.40 * math.sin(hourAngle)),
      Paint()
        ..color = const Color(0xFF1E293B)
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    final minAngle = -90 * math.pi / 180;
    canvas.drawLine(
      center,
      Offset(center.dx + r * 0.56 * math.cos(minAngle), center.dy + r * 0.56 * math.sin(minAngle)),
      Paint()
        ..color = const Color(0xFF1E293B)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(center, 2.8, dotPaint);

    final bellPaint = Paint()
      ..color = const Color(0xFFEF4444)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromLTWH(center.dx - r * 0.88, center.dy - r * 1.05, r * 0.50, r * 0.50),
      200 * math.pi / 180,
      80 * math.pi / 180,
      false,
      bellPaint,
    );
    canvas.drawArc(
      Rect.fromLTWH(center.dx + r * 0.38, center.dy - r * 1.05, r * 0.50, r * 0.50),
      260 * math.pi / 180,
      80 * math.pi / 180,
      false,
      bellPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
