import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../components/math_quiz_branding.dart';

/// About screen ported from AboutScreen.kt.
class AboutScreen extends StatefulWidget {
  const AboutScreen({
    super.key,
    required this.onBackClick,
  });

  final VoidCallback onBackClick;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/settings_bg.png', fit: BoxFit.fill),
          ),
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _floatController,
              builder: (context, _) {
                final f1 = (_floatController.value - 0.5) * 12;
                final f2 = -f1;
                return SafeArea(
                  child: Stack(
                    children: [
                      Positioned(
                        left: 18,
                        top: 120 + f2,
                        child: Transform.rotate(
                          angle: -12 * math.pi / 180,
                          child: Text(
                            '+',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 48,
                              fontWeight: FontWeight.w700,
                              color: AppColors.quizBlueLight.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 22,
                        top: 95 + f1,
                        child: Text(
                          '×',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 42,
                            fontWeight: FontWeight.w700,
                            color: AppColors.quizYellow.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 24,
                        top: 290 + f1,
                        child: Transform.rotate(
                          angle: 8 * math.pi / 180,
                          child: Text(
                            '÷',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 44,
                              fontWeight: FontWeight.w700,
                              color: AppColors.quizCoral.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              child: Column(
                children: [
                  const SizedBox(height: 14),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: BackButtonAnimated(onTap: widget.onBackClick),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 52),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'About',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: AppColors.quizTextNavy,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  AnimatedBuilder(
                    animation: _floatController,
                    builder: (context, child) {
                      final dy = (_floatController.value - 0.5) * 4;
                      return Transform.translate(offset: Offset(0, dy), child: child);
                    },
                    child: Image.asset(
                      'assets/images/buku.png',
                      width: 96,
                      height: 96,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Math Quiz',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.quizTextNavy,
                    ),
                  ),
                  const Text(
                    'Make Math More Fun!✨',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.quizBlue,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const _AboutCard(
                    child: Text(
                      'Math Quiz adalah aplikasi kuis matematika interaktif yang dirancang untuk membantu pengguna melatih kemampuan berhitung dengan cara yang sederhana, menyenangkan, dan tidak membosankan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.quizTextDark,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _AboutCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionHeader(
                          emoji: '✨',
                          iconBgColor: Color(0xFFFEF08A),
                          title: 'Features',
                        ),
                        SizedBox(height: 12),
                        _FeatureItem(
                          emoji: '📐',
                          title: 'Practice Math',
                          description: 'Latihan soal matematika dengan berbagai tingkat kesulitan.',
                        ),
                        _FeatureDivider(),
                        _FeatureItem(
                          emoji: '🎯',
                          title: 'Choose Your Level',
                          description: 'Tersedia Level 1, Level 2, dan Level 3 dengan tingkat kesulitan berbeda.',
                        ),
                        _FeatureDivider(),
                        _FeatureItem(
                          emoji: '⏱️',
                          title: 'Beat the Timer',
                          description: 'Setiap soal memiliki batas waktu untuk dijawab.',
                        ),
                        _FeatureDivider(),
                        _FeatureItem(
                          emoji: '🏆',
                          title: 'High Score & Leaderboard',
                          description: 'Skor tersimpan offline di Hive dan sinkron ke Supabase Leaderboard.',
                        ),
                        _FeatureDivider(),
                        _FeatureItem(
                          emoji: '🎵',
                          title: 'Sound & Music',
                          description: 'Tersedia sound effects dan background music.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _AboutCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionHeader(
                          emoji: '📊',
                          iconBgColor: Color(0xFFDBEAFE),
                          title: 'Difficulty Levels',
                        ),
                        SizedBox(height: 12),
                        _LevelInfoItem(
                          badgeText: 'Level 1',
                          badgeColor: AppColors.quizGreen,
                          title: 'Easy',
                          description: 'Soal dasar sebagai pemanasan (15s per soal).',
                        ),
                        _FeatureDivider(),
                        _LevelInfoItem(
                          badgeText: 'Level 2',
                          badgeColor: AppColors.quizYellowDark,
                          title: 'Medium',
                          description: 'Soal dengan tantangan perkalian & pembagian (13s per soal).',
                        ),
                        _FeatureDivider(),
                        _LevelInfoItem(
                          badgeText: 'Level 3',
                          badgeColor: AppColors.quizRed,
                          title: 'Hard',
                          description: 'Soal yang membutuhkan kecepatan berhitung tinggi (10s per soal).',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _AboutCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionHeader(
                          emoji: 'ℹ️',
                          iconBgColor: Color(0xFFDCFCE7),
                          title: 'App Information',
                        ),
                        SizedBox(height: 12),
                        _InfoRow(label: 'App Name', value: 'Math Quiz'),
                        _FeatureDivider(),
                        _InfoRow(label: 'Version', value: '1.0.0'),
                        _FeatureDivider(),
                        _InfoRow(label: 'Platform', value: 'Flutter'),
                        _FeatureDivider(),
                        _InfoRow(label: 'Database', value: 'Hive + Supabase'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.quizBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'Have fun with math! ✨',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.quizBlueDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.emoji,
    required this.iconBgColor,
    required this.title,
  });

  final String emoji;
  final Color iconBgColor;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconBgColor,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(emoji, style: const TextStyle(fontSize: 18)),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.quizTextNavy,
          ),
        ),
      ],
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.emoji,
    required this.title,
    required this.description,
  });

  final String emoji;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.quizTextNavy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12,
                  color: AppColors.quizTextMuted,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LevelInfoItem extends StatelessWidget {
  const _LevelInfoItem({
    required this.badgeText,
    required this.badgeColor,
    required this.title,
    required this.description,
  });

  final String badgeText;
  final Color badgeColor;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: badgeColor,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            badgeText,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.quizTextNavy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12,
                  color: AppColors.quizTextMuted,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.quizTextMuted,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.quizTextNavy,
          ),
        ),
      ],
    );
  }
}

class _FeatureDivider extends StatelessWidget {
  const _FeatureDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Divider(height: 1, thickness: 0.8, color: Color(0xFFF1F5F9)),
    );
  }
}
