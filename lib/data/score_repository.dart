import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/quiz_question.dart';
import '../models/score_entry.dart';
import '../services/local_storage_service.dart';
import '../services/supabase_service.dart';
import 'quiz_data.dart';

enum LeaderboardStatus {
  loaded,
  notConfigured,
  offlineOrError,
}

class LeaderboardFetchResult {
  const LeaderboardFetchResult({
    required this.entries,
    required this.status,
    this.errorMessage,
  });

  final List<ScoreEntry> entries;
  final LeaderboardStatus status;
  final String? errorMessage;
}

class SaveScoreResult {
  const SaveScoreResult({
    required this.entry,
    required this.isNewPersonalBest,
    required this.syncedToCloud,
  });

  final ScoreEntry entry;
  final bool isNewPersonalBest;
  final bool syncedToCloud;
}

class SyncResult {
  const SyncResult({
    required this.attempted,
    required this.synced,
    required this.isConfigured,
  });

  final int attempted;
  final int synced;
  final bool isConfigured;
}

/// Coordinates Hive local storage and Supabase cloud sync for scores & questions.
class ScoreRepository extends ChangeNotifier {
  ScoreRepository._({
    LocalStorageService? localStorage,
    SupabaseService? supabase,
  })  : _local = localStorage ?? LocalStorageService.instance,
        _supabase = supabase ?? SupabaseService.instance;

  static final ScoreRepository instance = ScoreRepository._();

  @visibleForTesting
  factory ScoreRepository.forTest({
    LocalStorageService? localStorage,
    SupabaseService? supabase,
  }) =>
      ScoreRepository._(localStorage: localStorage, supabase: supabase);

  final LocalStorageService _local;
  final SupabaseService _supabase;
  final Uuid _uuid = const Uuid();

  bool get isSupabaseConfigured => _supabase.isAvailable;
  String get playerName => _local.playerName;
  int get lastPlayedLevel => _local.lastPlayedLevel;
  int get pendingSyncCount => _local.getPendingSyncScores().length;

  Future<void> updatePlayerName(String name) async {
    await _local.setPlayerName(name);
    notifyListeners();
  }

  Future<void> updateLastPlayedLevel(int level) async {
    await _local.setLastPlayedLevel(level);
    notifyListeners();
  }

  List<ScoreEntry> getLocalScores({int? level, bool sortByScore = true}) =>
      _local.getAllScores(level: level, sortByScore: sortByScore);

  int getPersonalBest({int? level}) => _local.getBestScore(level: level);

  Map<int, int> getPersonalBestsByLevel() => _local.getBestScoresByLevel();

  Future<SaveScoreResult> saveQuizResult({
    required int level,
    required int score,
    required int correctCount,
    required int totalQuestions,
    required int durationSeconds,
  }) async {
    final previousBest = _local.getBestScore(level: level);
    final isNewBest = score > 0 && score > previousBest;

    var entry = ScoreEntry(
      id: _uuid.v4(),
      playerName: _local.playerName,
      level: level,
      score: score,
      correctCount: correctCount,
      totalQuestions: totalQuestions,
      durationSeconds: durationSeconds,
      createdAt: DateTime.now(),
      syncedToCloud: false,
      deviceId: _local.deviceId,
    );

    await _local.saveScore(entry);
    await _local.setLastPlayedLevel(level);

    final synced = await _supabase.submitScore(entry);
    if (synced) {
      await _local.markScoreSynced(entry.id);
      entry = entry.copyWith(syncedToCloud: true);
    }

    notifyListeners();
    return SaveScoreResult(
      entry: entry,
      isNewPersonalBest: isNewBest,
      syncedToCloud: synced,
    );
  }

  Future<SyncResult> syncPendingScores() async {
    if (!_supabase.isAvailable) {
      return SyncResult(
        attempted: 0,
        synced: 0,
        isConfigured: _supabase.isConfigured,
      );
    }

    final pending = _local.getPendingSyncScores();
    int syncedCount = 0;
    for (final entry in pending) {
      final ok = await _supabase.submitScore(entry);
      if (ok) {
        await _local.markScoreSynced(entry.id);
        syncedCount++;
      }
    }

    if (syncedCount > 0) {
      notifyListeners();
    }

    return SyncResult(
      attempted: pending.length,
      synced: syncedCount,
      isConfigured: true,
    );
  }

  Future<LeaderboardFetchResult> fetchCloudLeaderboard({int? level}) async {
    if (!_supabase.isAvailable) {
      return LeaderboardFetchResult(
        entries: const [],
        status: LeaderboardStatus.notConfigured,
        errorMessage: _supabase.initError,
      );
    }

    try {
      final remote = await _supabase.fetchLeaderboard(level: level);
      return LeaderboardFetchResult(
        entries: remote,
        status: LeaderboardStatus.loaded,
      );
    } catch (e) {
      return LeaderboardFetchResult(
        entries: const [],
        status: LeaderboardStatus.offlineOrError,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> deleteLocalScore(String id) async {
    await _local.deleteScore(id);
    notifyListeners();
  }

  Future<void> clearLocalScores() async {
    await _local.clearScores();
    notifyListeners();
  }

  /// Loads questions from Supabase -> Hive cache -> built-in 45 local questions.
  Future<List<QuizQuestion>> loadQuestionsForLevel(int level) async {
    if (_supabase.isAvailable) {
      final remote = await _supabase.fetchQuestions(level);
      if (remote != null && remote.isNotEmpty) {
        await _local.cacheQuestions(level, remote);
        return remote;
      }
    }

    final cached = _local.getCachedQuestions(level);
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    return QuizRepository.getQuestionsByLevel(level);
  }
}
