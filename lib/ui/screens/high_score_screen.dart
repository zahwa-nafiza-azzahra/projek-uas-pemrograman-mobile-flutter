import 'package:flutter/material.dart';
import '../../data/quiz_data.dart';
import '../../data/score_repository.dart';
import '../../models/score_entry.dart';
import '../../services/local_storage_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../components/math_quiz_branding.dart';

/// High Score & Global Leaderboard screen powered by Hive (local) + Supabase (cloud).
class HighScoreScreen extends StatefulWidget {
  const HighScoreScreen({
    super.key,
    required this.onBackClick,
    this.scoreRepository,
  });

  final VoidCallback onBackClick;
  final ScoreRepository? scoreRepository;

  @override
  State<HighScoreScreen> createState() => _HighScoreScreenState();
}

class _HighScoreScreenState extends State<HighScoreScreen> {
  int _selectedTab = 0; // 0 = Local Hive, 1 = Cloud Supabase
  int? _levelFilter; // null = All, 1 = Easy, 2 = Medium, 3 = Hard

  bool _isSyncing = false;
  bool _loadingCloud = false;
  LeaderboardFetchResult? _cloudResult;

  ScoreRepository get _repo => widget.scoreRepository ?? ScoreRepository.instance;

  @override
  void initState() {
    super.initState();
    _loadCloudLeaderboard();
  }

  Future<void> _loadCloudLeaderboard() async {
    setState(() => _loadingCloud = true);
    final res = await _repo.fetchCloudLeaderboard(level: _levelFilter);
    if (!mounted) return;
    setState(() {
      _cloudResult = res;
      _loadingCloud = false;
    });
  }

  Future<void> _syncNow() async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);
    final res = await _repo.syncPendingScores();
    if (!mounted) return;
    setState(() => _isSyncing = false);

    final msg = !res.isConfigured
        ? 'Supabase belum dikonfigurasi. Skor tetap tersimpan di Hive.'
        : res.attempted == 0
            ? 'Semua skor sudah sinkron ke Supabase.'
            : '${res.synced} dari ${res.attempted} skor berhasil disinkronkan.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    await _loadCloudLeaderboard();
  }

  Future<void> _editPlayerName() async {
    final controller = TextEditingController(text: _repo.playerName);
    final nextName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Edit Player Name',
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
            hintText: 'Nama pemain',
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
    if (nextName != null && nextName.isNotEmpty) {
      await _repo.updatePlayerName(nextName);
      if (mounted) setState(() {});
    }
  }

  Future<void> _confirmClearLocal() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Hapus Riwayat Lokal?'),
        content: const Text(
          'Semua skor yang tersimpan di Hive pada perangkat ini akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.quizRed),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _repo.clearLocalScores();
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _repo,
      builder: (context, _) {
        final localScores = _repo.getLocalScores(level: _levelFilter);
        final bestByLevel = _repo.getPersonalBestsByLevel();
        final pendingSync = _repo.pendingSyncCount;

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: Image.asset('assets/images/settings_bg.png', fit: BoxFit.fill),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Column(
                    children: [
                      const SizedBox(height: 6),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: BackButtonAnimated(onTap: widget.onBackClick),
                          ),
                          const Text(
                            'High Score',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: AppColors.quizTextNavy,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _PlayerStatusBanner(
                        playerName: _repo.playerName,
                        isSupabaseReady: _repo.isSupabaseConfigured,
                        pendingSyncCount: pendingSync,
                        isSyncing: _isSyncing,
                        onEditName: _editPlayerName,
                        onSync: _syncNow,
                      ),
                      const SizedBox(height: 12),
                      _TabSwitcher(
                        selectedTab: _selectedTab,
                        onChanged: (tab) {
                          setState(() => _selectedTab = tab);
                          if (tab == 1) _loadCloudLeaderboard();
                        },
                      ),
                      const SizedBox(height: 10),
                      _LevelFilterBar(
                        selectedLevel: _levelFilter,
                        onSelect: (level) {
                          setState(() => _levelFilter = level);
                          if (_selectedTab == 1) _loadCloudLeaderboard();
                        },
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: _selectedTab == 0
                            ? _LocalHiveScoresView(
                                bestByLevel: bestByLevel,
                                entries: localScores,
                                onDeleteEntry: (id) async {
                                  await _repo.deleteLocalScore(id);
                                  if (mounted) setState(() {});
                                },
                                onClearAll: localScores.isEmpty ? null : _confirmClearLocal,
                              )
                            : _CloudLeaderboardView(
                                isLoading: _loadingCloud,
                                result: _cloudResult,
                                currentDeviceId: LocalStorageService.instance.deviceId,
                                onRefresh: _loadCloudLeaderboard,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PlayerStatusBanner extends StatelessWidget {
  const _PlayerStatusBanner({
    required this.playerName,
    required this.isSupabaseReady,
    required this.pendingSyncCount,
    required this.isSyncing,
    required this.onEditName,
    required this.onSync,
  });

  final String playerName;
  final bool isSupabaseReady;
  final int pendingSyncCount;
  final bool isSyncing;
  final VoidCallback onEditName;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFDBEAFE),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Image.asset('assets/images/piala.png', width: 28, height: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: onEditName,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          playerName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.quizTextNavy,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.edit_rounded, size: 15, color: AppColors.quizBlue),
                    ],
                  ),
                ),
                Text(
                  isSupabaseReady
                      ? (pendingSyncCount > 0
                          ? '$pendingSyncCount skor menunggu sinkronisasi'
                          : 'Hive & Supabase terhubung')
                      : 'Mode offline (Hive aktif)',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    color: AppColors.quizTextMuted,
                  ),
                ),
              ],
            ),
          ),
          if (isSupabaseReady && pendingSyncCount > 0)
            FilledButton.tonalIcon(
              onPressed: isSyncing ? null : onSync,
              icon: isSyncing
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload_rounded, size: 16),
              label: const Text('Sync'),
            ),
        ],
      ),
    );
  }
}

class _TabSwitcher extends StatelessWidget {
  const _TabSwitcher({required this.selectedTab, required this.onChanged});

  final int selectedTab;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          _TabPill(
            label: 'My Scores (Hive)',
            selected: selectedTab == 0,
            onTap: () => onChanged(0),
          ),
          _TabPill(
            label: 'Leaderboard (Supabase)',
            selected: selectedTab == 1,
            onTap: () => onChanged(1),
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.quizBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.quizTextMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelFilterBar extends StatelessWidget {
  const _LevelFilterBar({
    required this.selectedLevel,
    required this.onSelect,
  });

  final int? selectedLevel;
  final ValueChanged<int?> onSelect;

  @override
  Widget build(BuildContext context) {
    final options = <(int?, String)>[
      (null, 'All'),
      (1, 'Easy'),
      (2, 'Medium'),
      (3, 'Hard'),
    ];
    return Row(
      children: options.map((item) {
        final (levelVal, title) = item;
        final isSelected = selectedLevel == levelVal;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: GestureDetector(
              onTap: () => onSelect(levelVal),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.quizTextNavy : Colors.white,
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(
                    color: isSelected ? AppColors.quizTextNavy : const Color(0xFFCBD5E1),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : AppColors.quizTextMuted,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _LocalHiveScoresView extends StatelessWidget {
  const _LocalHiveScoresView({
    required this.bestByLevel,
    required this.entries,
    required this.onDeleteEntry,
    required this.onClearAll,
  });

  final Map<int, int> bestByLevel;
  final List<ScoreEntry> entries;
  final ValueChanged<String> onDeleteEntry;
  final VoidCallback? onClearAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            _BestSummaryCard(
              label: 'Easy',
              score: bestByLevel[1] ?? 0,
              color: AppColors.quizGreen,
            ),
            const SizedBox(width: 8),
            _BestSummaryCard(
              label: 'Medium',
              score: bestByLevel[2] ?? 0,
              color: AppColors.quizYellowDark,
            ),
            const SizedBox(width: 8),
            _BestSummaryCard(
              label: 'Hard',
              score: bestByLevel[3] ?? 0,
              color: AppColors.quizRed,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Riwayat Lokal (${entries.length})',
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.quizTextNavy,
              ),
            ),
            if (onClearAll != null)
              TextButton.icon(
                onPressed: onClearAll,
                icon: const Icon(Icons.delete_sweep_rounded, size: 18, color: AppColors.quizRed),
                label: const Text(
                  'Clear',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    color: AppColors.quizRed,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        Expanded(
          child: entries.isEmpty
              ? Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('🏆', style: TextStyle(fontSize: 40)),
                        SizedBox(height: 8),
                        Text(
                          'Belum ada skor tersimpan',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.quizTextNavy,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Mainkan kuis dan selesaikan 15 soal untuk mencatat skor terbaikmu di Hive.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 13,
                            color: AppColors.quizTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = entries[index];
                    return _ScoreRowCard(
                      rank: index + 1,
                      entry: item,
                      isCurrentUser: true,
                      onDelete: () => onDeleteEntry(item.id),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _BestSummaryCard extends StatelessWidget {
  const _BestSummaryCard({
    required this.label,
    required this.score,
    required this.color,
  });

  final String label;
  final int score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
          boxShadow: const [
            BoxShadow(color: Color(0x0D000000), blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$score',
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.quizTextNavy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CloudLeaderboardView extends StatelessWidget {
  const _CloudLeaderboardView({
    required this.isLoading,
    required this.result,
    required this.currentDeviceId,
    required this.onRefresh,
  });

  final bool isLoading;
  final LeaderboardFetchResult? result;
  final String currentDeviceId;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final status = result?.status ?? LeaderboardStatus.notConfigured;
    if (status == LeaderboardStatus.notConfigured) {
      return Center(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 3)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded, size: 44, color: AppColors.quizBlue),
                const SizedBox(height: 10),
                const Text(
                  'Supabase Belum Dikonfigurasi',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.quizTextNavy,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Skor Anda tetap aman tersimpan secara lokal di Hive.\n'
                  'Untuk mengaktifkan Leaderboard Cloud:\n'
                  '1. Jalankan supabase_schema.sql di SQL Editor Supabase.\n'
                  '2. Isi SUPABASE_URL & SUPABASE_ANON_KEY di lib/config/supabase_config.dart atau lewat --dart-define.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12.5,
                    color: AppColors.quizTextMuted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Cek Koneksi'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (status == LeaderboardStatus.offlineOrError) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 42, color: AppColors.quizOrange),
              const SizedBox(height: 8),
              const Text(
                'Gagal Memuat Leaderboard',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.quizTextNavy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                result?.errorMessage ?? 'Periksa koneksi internet Anda.',
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12,
                  color: AppColors.quizTextMuted,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final entries = result?.entries ?? const <ScoreEntry>[];
    if (entries.isEmpty) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🌐', style: TextStyle(fontSize: 38)),
              const SizedBox(height: 8),
              const Text(
                'Leaderboard masih kosong',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.quizTextNavy,
                ),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Refresh'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView.separated(
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final entry = entries[index];
          return _ScoreRowCard(
            rank: index + 1,
            entry: entry,
            isCurrentUser:
                currentDeviceId.isNotEmpty && entry.deviceId == currentDeviceId,
          );
        },
      ),
    );
  }
}

class _ScoreRowCard extends StatelessWidget {
  const _ScoreRowCard({
    required this.rank,
    required this.entry,
    required this.isCurrentUser,
    this.onDelete,
  });

  final int rank;
  final ScoreEntry entry;
  final bool isCurrentUser;
  final VoidCallback? onDelete;

  Color _levelColor(int level) => switch (level) {
        1 => AppColors.quizGreen,
        2 => AppColors.quizYellowDark,
        3 => AppColors.quizRed,
        _ => AppColors.quizBlue,
      };

  String _rankLabel(int r) => switch (r) {
        1 => '🥇',
        2 => '🥈',
        3 => '🥉',
        _ => '#$r',
      };

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$d/$m $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final levelColor = _levelColor(entry.level);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: isCurrentUser ? const Color(0xFFF0F9FF) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isCurrentUser ? AppColors.quizBlueLight : const Color(0xFFE2E8F0),
          width: isCurrentUser ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Text(
              _rankLabel(rank),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: rank <= 3 ? 22 : 14,
                fontWeight: FontWeight.w700,
                color: AppColors.quizTextNavy,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        entry.playerName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.quizTextNavy,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: levelColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        QuizRepository.getLevelName(entry.level),
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: levelColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${entry.correctCount}/${entry.totalQuestions} benar • ${_formatDate(entry.createdAt)}',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11.5,
                    color: AppColors.quizTextMuted,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.score}',
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.quizTextNavy,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    entry.syncedToCloud
                        ? Icons.cloud_done_rounded
                        : Icons.save_rounded,
                    size: 13,
                    color: entry.syncedToCloud
                        ? AppColors.quizGreenDark
                        : AppColors.quizTextMuted,
                  ),
                  if (onDelete != null) ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: onDelete,
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        size: 16,
                        color: AppColors.quizRed,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
