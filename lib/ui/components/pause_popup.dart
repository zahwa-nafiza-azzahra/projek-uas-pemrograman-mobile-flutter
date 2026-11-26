import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'bounce_tap.dart';

/// Pause overlay matching `PausePopup.kt`.
class PausePopup extends StatelessWidget {
  const PausePopup({
    super.key,
    required this.score,
    required this.onResume,
    required this.onRestart,
    required this.onExit,
  });

  final int score;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  static const Color _panelBg = Color(0xFFF9FAFC);
  static const Color _navy = Color(0xFF0B1F4D);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final panelWidth = (screenWidth * 0.86).clamp(260.0, 380.0);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: Container(
        color: const Color(0x99CBD5E1),
        alignment: Alignment.center,
        child: SizedBox(
          width: panelWidth,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _panelBg,
                    borderRadius: BorderRadius.circular(36),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 20,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(36),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _PausePanelDecorationsPainter(),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 64, bottom: 18),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Paused',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 42,
                                  color: _navy,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF4D6),
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.asset(
                                      'assets/images/piala.png',
                                      width: 24,
                                      height: 24,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Score: $score',
                                      style: const TextStyle(
                                        fontFamily: AppTheme.fontFamily,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 18,
                                        color: _navy,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              _PauseImageButton(
                                asset: 'assets/images/pause_btn_resume.png',
                                label: 'Resume',
                                aspectRatio: 560 / 150,
                                onTap: onResume,
                              ),
                              _PauseImageButton(
                                asset: 'assets/images/pause_btn_restart.png',
                                label: 'Restart',
                                aspectRatio: 560 / 145,
                                onTap: onRestart,
                              ),
                              _PauseImageButton(
                                asset: 'assets/images/pause_btn_exit.png',
                                label: 'Exit',
                                aspectRatio: 560 / 145,
                                onTap: onExit,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              CustomPaint(
                size: const Size(180, 120),
                painter: _PauseRaysPainter(),
              ),
              Image.asset(
                'assets/images/pause_icon.png',
                width: 112,
                height: 112,
                fit: BoxFit.contain,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PauseImageButton extends StatelessWidget {
  const _PauseImageButton({
    required this.asset,
    required this.label,
    required this.aspectRatio,
    required this.onTap,
  });

  final String asset;
  final String label;
  final double aspectRatio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
      child: BounceTap(
        pressedScale: 0.95,
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: Image.asset(
            asset,
            fit: BoxFit.fill,
            semanticLabel: label,
          ),
        ),
      ),
    );
  }
}

class _PauseRaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    const cy = 58.0;
    final paint = Paint()
      ..color = const Color(0xFFFFCC33)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;

    void ray(double x1, double y1, double x2, double y2) {
      canvas.drawLine(Offset(cx + x1, cy + y1), Offset(cx + x2, cy + y2), paint);
    }

    ray(-72, -8, -58, 0);
    ray(-72, 24, -58, 16);
    ray(72, -8, 58, 0);
    ray(72, 24, 58, 16);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PausePanelDecorationsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const stroke = 11.0;

    // Blue plus (top-left)
    final c1 = Offset(w * 0.12, h * 0.15);
    const a1 = 17.0;
    final p1 = Paint()
      ..color = const Color(0xFF93C5FD)
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(c1.dx - a1, c1.dy + 4), Offset(c1.dx + a1, c1.dy - 4), p1);
    canvas.drawLine(Offset(c1.dx - 4, c1.dy - a1), Offset(c1.dx + 4, c1.dy + a1), p1);

    // Yellow triangle (top-right)
    final c2 = Offset(w * 0.88, h * 0.13);
    const r2 = 18.0;
    final tri = Path()
      ..moveTo(c2.dx + r2, c2.dy - r2)
      ..lineTo(c2.dx + r2 * 0.9, c2.dy + r2)
      ..lineTo(c2.dx - r2, c2.dy + r2 * 0.1)
      ..close();
    canvas.drawPath(tri, Paint()..color = const Color(0xFFFDE7B0));

    // Pink minus (mid-left)
    final c3 = Offset(w * 0.13, h * 0.34);
    const a3 = 14.0;
    canvas.drawLine(
      Offset(c3.dx - a3, c3.dy + 6),
      Offset(c3.dx + a3, c3.dy - 6),
      Paint()
        ..color = const Color(0xFFF9C2D0)
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );

    // Green cross (mid-right)
    final c4 = Offset(w * 0.88, h * 0.335);
    const a4 = 13.0;
    final p4 = Paint()
      ..color = const Color(0xFFA7F3D0)
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(c4.dx - a4, c4.dy - a4), Offset(c4.dx + a4, c4.dy + a4), p4);
    canvas.drawLine(Offset(c4.dx + a4, c4.dy - a4), Offset(c4.dx - a4, c4.dy + a4), p4);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
