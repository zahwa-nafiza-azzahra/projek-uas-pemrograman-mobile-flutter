import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import 'bounce_tap.dart';

/// Cute blue book mascot inside a warm yellow halo with corner sparks.
class BookMascotWithHalo extends StatelessWidget {
  const BookMascotWithHalo({
    super.key,
    this.boxSize = 230,
    this.haloSize = 190,
    this.imageSize = 160,
  });

  final double boxSize;
  final double haloSize;
  final double imageSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: boxSize,
      height: boxSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: haloSize,
            height: haloSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.quizYellowHalo,
                  AppColors.quizYellowHalo.withValues(alpha: 0.85),
                  AppColors.quizYellow.withValues(alpha: 0.15),
                ],
              ),
            ),
          ),
          CustomPaint(
            size: Size(boxSize, boxSize),
            painter: _MascotSparksPainter(),
          ),
          Image.asset(
            'assets/images/buku.png',
            width: imageSize,
            height: imageSize,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}

class _MascotSparksPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.quizYellow;
    final cx = size.width / 2;
    final cy = size.height / 2;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + size.width * 0.16, cy - size.height * 0.40, 6, 16),
        const Radius.circular(3),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + size.width * 0.25, cy - size.height * 0.33, 6, 13),
        const Radius.circular(3),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Curved "Math Quiz" title with thick white sticker outline, drop shadow, and sparks.
class MathQuizStickerTitle extends StatelessWidget {
  const MathQuizStickerTitle({
    super.key,
    this.fontSize = 54,
  });

  final double fontSize;

  Widget _buildLayer({
    required _StickerLayerKind kind,
    required double strokeWidth,
  }) {
    const title = 'Math Quiz';
    const middle = (title.length - 1) / 2.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Transform.translate(
          offset: const Offset(0, -10),
          child: Transform.rotate(
            angle: -15 * math.pi / 180,
            child: Opacity(
              opacity: kind == _StickerLayerKind.fill ? 1.0 : 0.0,
              child: CustomPaint(
                size: const Size(12, 18),
                painter: _SideSparksPainter(isLeft: true),
              ),
            ),
          ),
        ),
        SizedBox(width: fontSize * 0.14),
        ...List.generate(title.length, (index) {
          final char = title[index];
          if (char == ' ') {
            return SizedBox(width: fontSize * 0.24);
          }
          final isMath = index < 4;
          final color = isMath ? AppColors.quizBlue : AppColors.quizOrange;
          final diff = index - middle;
          final angleRad = (diff * 1.4) * math.pi / 180;
          final yOffset = diff * diff * 0.35;

          final TextStyle style = switch (kind) {
            _StickerLayerKind.shadow => TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = strokeWidth
                  ..strokeJoin = StrokeJoin.round
                  ..color = Colors.black.withValues(alpha: 0.15),
              ),
            _StickerLayerKind.outline => TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = strokeWidth
                  ..strokeJoin = StrokeJoin.round
                  ..color = Colors.white,
              ),
            _StickerLayerKind.fill => TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: color,
              ),
          };

          final letter = Padding(
            padding: EdgeInsets.symmetric(horizontal: fontSize * 0.035),
            child: Transform.translate(
              offset: Offset(0, yOffset),
              child: Transform.rotate(
                angle: angleRad,
                child: Text(char, style: style),
              ),
            ),
          );

          if (kind == _StickerLayerKind.shadow) {
            return Transform.translate(
              offset: const Offset(0, 5),
              child: letter,
            );
          }
          return letter;
        }),
        SizedBox(width: fontSize * 0.14),
        Transform.translate(
          offset: const Offset(0, -10),
          child: Transform.rotate(
            angle: 15 * math.pi / 180,
            child: Opacity(
              opacity: kind == _StickerLayerKind.fill ? 1.0 : 0.0,
              child: CustomPaint(
                size: const Size(12, 18),
                painter: _SideSparksPainter(isLeft: false),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final strokeWidth = fontSize * 0.22;
    final horizontalBleed = strokeWidth * 0.55;
    final verticalBleed = strokeWidth * 0.55 + 6;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalBleed,
        vertical: verticalBleed * 0.5,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          _buildLayer(kind: _StickerLayerKind.shadow, strokeWidth: strokeWidth),
          _buildLayer(kind: _StickerLayerKind.outline, strokeWidth: strokeWidth),
          _buildLayer(kind: _StickerLayerKind.fill, strokeWidth: strokeWidth),
        ],
      ),
    );
  }
}

enum _StickerLayerKind { shadow, outline, fill }

class _SideSparksPainter extends CustomPainter {
  _SideSparksPainter({required this.isLeft});

  final bool isLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.quizYellow;
    if (isLeft) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(0, 6, 4, 10), const Radius.circular(2)),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(8, 0, 4, 18), const Radius.circular(2)),
        paint,
      );
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(8, 6, 4, 10), const Radius.circular(2)),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 4, 18), const Radius.circular(2)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Animated Back button using `assets/images/back.png`.
class BackButtonAnimated extends StatelessWidget {
  const BackButtonAnimated({
    super.key,
    required this.onTap,
    this.size = 44,
  });

  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return BounceTap(
      pressedScale: 0.88,
      onTap: onTap,
      child: Image.asset(
        'assets/images/back.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
      ),
    );
  }
}
