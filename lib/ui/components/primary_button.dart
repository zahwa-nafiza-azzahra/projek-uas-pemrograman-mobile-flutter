import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import 'bounce_tap.dart';

/// Reusable 3D button supporting image assets (e.g. `btn_play.png`) and gradient pill fallback.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.text,
    required this.onTap,
    this.imageAsset = 'assets/images/btn_play.png',
    this.height = 82,
    this.fontSize = 30,
    this.gradientColors = const [
      AppColors.quizGreenLight,
      AppColors.quizGreen,
      AppColors.quizGreenDark,
    ],
    this.shadowColor = AppColors.quizGreenDark,
    this.enabled = true,
  });

  final String text;
  final VoidCallback onTap;
  final String? imageAsset;
  final double height;
  final double fontSize;
  final List<Color> gradientColors;
  final Color shadowColor;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (imageAsset != null) {
      return BounceTap(
        enabled: enabled,
        onTap: onTap,
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: Image.asset(
            imageAsset!,
            fit: BoxFit.contain,
            semanticLabel: text,
          ),
        ),
      );
    }

    return BounceTap(
      enabled: enabled,
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 28),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height / 2),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradientColors,
          ),
          boxShadow: [
            BoxShadow(
              color: shadowColor.withValues(alpha: 0.45),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.25),
            width: 2,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            color: Colors.white,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
