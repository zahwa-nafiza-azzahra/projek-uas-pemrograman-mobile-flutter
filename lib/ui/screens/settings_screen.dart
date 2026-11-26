import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../components/bounce_tap.dart';
import '../components/math_quiz_branding.dart';

/// Settings screen ported from SettingsScreen.kt + Player Name editing persisted in Hive.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.onBackClick,
    required this.onAboutClick,
    required this.soundEffectsEnabled,
    required this.onSoundEffectsChange,
    required this.musicEnabled,
    required this.onMusicChange,
    required this.playerName,
    required this.onPlayerNameChange,
  });

  final VoidCallback onBackClick;
  final VoidCallback onAboutClick;
  final bool soundEffectsEnabled;
  final ValueChanged<bool> onSoundEffectsChange;
  final bool musicEnabled;
  final ValueChanged<bool> onMusicChange;
  final String playerName;
  final ValueChanged<String> onPlayerNameChange;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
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

  Future<void> _showEditNameDialog() async {
    final controller = TextEditingController(text: widget.playerName);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Player Name',
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontWeight: FontWeight.w700,
            color: AppColors.quizTextNavy,
          ),
        ),
        content: TextField(
          controller: controller,
          maxLength: 24,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Masukkan nama pemain',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updated != null && updated.isNotEmpty) {
      widget.onPlayerNameChange(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                        top: 140 + f2,
                        child: Transform.rotate(
                          angle: -10 * math.pi / 180,
                          child: Text(
                            '+',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 52,
                              fontWeight: FontWeight.w700,
                              color: AppColors.quizBlueLight.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 24,
                        top: 265 + f1,
                        child: Transform.rotate(
                          angle: 8 * math.pi / 180,
                          child: Text(
                            '1',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 56,
                              fontWeight: FontWeight.w700,
                              color: AppColors.quizCoral.withValues(alpha: 0.55),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 22,
                        top: 110 + f1,
                        child: Text(
                          '÷',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 44,
                            fontWeight: FontWeight.w700,
                            color: AppColors.quizYellow.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 28,
                        top: 235 + f2,
                        child: Transform.rotate(
                          angle: -8 * math.pi / 180,
                          child: Text(
                            '2',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 56,
                              fontWeight: FontWeight.w700,
                              color: AppColors.quizGreen.withValues(alpha: 0.55),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 80,
                        top: 165,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: AppColors.quizPink.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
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
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.sizeOf(context).height - 80,
                ),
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
                        const Text(
                          'Settings',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: AppColors.quizTextNavy,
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
                      child: const BookMascotWithHalo(
                        boxSize: 165,
                        haloSize: 148,
                        imageSize: 118,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Customize your quiz experience',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.quizTextMuted,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _SettingsCard(
                      onTap: _showEditNameDialog,
                      child: Row(
                        children: [
                          const _SettingsIconBox(
                            backgroundColor: Color(0xFFDBEAFE),
                            emoji: '👤',
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Player Name',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.quizTextNavy,
                                  ),
                                ),
                                Text(
                                  widget.playerName,
                                  style: const TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.quizBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.edit_rounded, size: 20, color: AppColors.quizTextMuted),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SettingsCard(
                      child: Row(
                        children: [
                          const _SettingsIconBox(
                            backgroundColor: Color(0xFFDCFCE7),
                            emoji: '🔊',
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sound Effects',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.quizTextNavy,
                                  ),
                                ),
                                Text(
                                  'Play sounds for a better experience',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 12,
                                    color: AppColors.quizTextMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: widget.soundEffectsEnabled,
                            onChanged: widget.onSoundEffectsChange,
                            activeThumbColor: Colors.white,
                            activeTrackColor: AppColors.quizGreen,
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: const Color(0xFFCBD5E1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SettingsCard(
                      child: Row(
                        children: [
                          const _SettingsIconBox(
                            backgroundColor: Color(0xFFFFE4E6),
                            emoji: '🎵',
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Music',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.quizTextNavy,
                                  ),
                                ),
                                Text(
                                  'Play background music',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 12,
                                    color: AppColors.quizTextMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: widget.musicEnabled,
                            onChanged: widget.onMusicChange,
                            activeThumbColor: Colors.white,
                            activeTrackColor: AppColors.quizGreen,
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: const Color(0xFFCBD5E1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SettingsCard(
                      onTap: widget.onAboutClick,
                      child: const Row(
                        children: [
                          _SettingsIconBox(
                            backgroundColor: Color(0xFFFEF9C3),
                            emoji: 'ℹ️',
                          ),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'About',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.quizTextNavy,
                                  ),
                                ),
                                Text(
                                  'Learn more about Math Quiz',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 12,
                                    color: AppColors.quizTextMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '›',
                            style: TextStyle(
                              fontSize: 26,
                              color: AppColors.quizTextMuted,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 36),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _FooterLines(),
                        const SizedBox(width: 10),
                        Text(
                          'Make Math\nMore Fun!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.quizBlueLight.withValues(alpha: 0.75),
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(width: 10),
                        _FooterLines(),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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

    if (onTap == null) return card;
    return BounceTap(pressedScale: 0.97, onTap: onTap, child: card);
  }
}

class _SettingsIconBox extends StatelessWidget {
  const _SettingsIconBox({required this.backgroundColor, required this.emoji});

  final Color backgroundColor;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: const TextStyle(fontSize: 22)),
    );
  }
}

class _FooterLines extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        2,
        (_) => Container(
          margin: const EdgeInsets.symmetric(vertical: 2),
          width: 20,
          height: 3,
          decoration: BoxDecoration(
            color: AppColors.quizBlueLight.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}
