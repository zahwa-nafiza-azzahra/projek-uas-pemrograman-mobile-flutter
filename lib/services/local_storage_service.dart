import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/quiz_question.dart';
import '../models/score_entry.dart';

/// Offline-first local persistence powered by Hive.
class LocalStorageService {
  LocalStorageService._();

  static final LocalStorageService instance = LocalStorageService._();

  static const String settingsBoxName = 'math_quiz_settings';
  static const String scoresBoxName = 'math_quiz_scores';
  static const String questionsCacheBoxName = 'math_quiz_questions_cache';

  static const String _keySfxEnabled = 'sfx_enabled';
  static const String _keyMusicEnabled = 'music_enabled';
  static const String _keyPlayerName = 'player_name';
  static const String _keyLastLevel = 'last_level';
  static const String _keyDeviceId = 'device_id';

  final Uuid _uuid = const Uuid();

  Box<dynamic>? _settingsBox;
  Box<ScoreEntry>? _scoresBox;
  Box<dynamic>? _questionsCacheBox;
  bool _initialized = false;

  bool get isInitialized => _initialized;

  Future<void> init({String? customPath, bool inMemory = false}) async {
    if (_initialized) return;

    if (inMemory) {
      Hive.init(customPath);
    } else if (customPath != null) {
      Hive.init(customPath);
    } else {
      await Hive.initFlutter();
    }

    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ScoreEntryAdapter());
    }

    final memBytes = inMemory ? Uint8List(0) : null;
    _settingsBox = await Hive.openBox<dynamic>(settingsBoxName, bytes: memBytes);
    _scoresBox = await Hive.openBox<ScoreEntry>(scoresBoxName, bytes: memBytes);
    _questionsCacheBox =
        await Hive.openBox<dynamic>(questionsCacheBoxName, bytes: memBytes);

    if ((_settingsBox?.get(_keyDeviceId) as String?)?.isEmpty ?? true) {
      await _settingsBox?.put(_keyDeviceId, _uuid.v4());
    }

    _initialized = true;
  }

  /// Close open Hive boxes (mainly for unit test teardown).
  @visibleForTesting
  Future<void> resetForTest() async {
    await Hive.close();
    _settingsBox = null;
    _scoresBox = null;
    _questionsCacheBox = null;
    _initialized = false;
  }

  bool get soundEffectsEnabled =>
      (_settingsBox?.get(_keySfxEnabled) as bool?) ?? true;

  Future<void> setSoundEffectsEnabled(bool enabled) async {
    await _settingsBox?.put(_keySfxEnabled, enabled);
  }

  bool get musicEnabled => (_settingsBox?.get(_keyMusicEnabled) as bool?) ?? true;

  Future<void> setMusicEnabled(bool enabled) async {
    await _settingsBox?.put(_keyMusicEnabled, enabled);
  }

  String get playerName {
    final stored = (_settingsBox?.get(_keyPlayerName) as String?)?.trim() ?? '';
    return stored.isEmpty ? 'Player' : stored;
  }

  Future<void> setPlayerName(String name) async {
    final cleaned = name.trim();
    await _settingsBox?.put(_keyPlayerName, cleaned.isEmpty ? 'Player' : cleaned);
  }

  int get lastPlayedLevel => (_settingsBox?.get(_keyLastLevel) as int?) ?? 1;

  Future<void> setLastPlayedLevel(int level) async {
    await _settingsBox?.put(_keyLastLevel, level.clamp(1, 3));
  }

  String get deviceId => (_settingsBox?.get(_keyDeviceId) as String?) ?? '';

  Future<void> saveScore(ScoreEntry entry) async {
    await _scoresBox?.put(entry.id, entry);
  }

  List<ScoreEntry> getAllScores({int? level, bool sortByScore = true}) {
    final box = _scoresBox;
    if (box == null) return const [];

    final entries = box.values.where((entry) {
      if (level != null && entry.level != level) return false;
      return true;
    }).toList();

    entries.sort((a, b) {
      if (sortByScore) {
        final scoreCmp = b.score.compareTo(a.score);
        if (scoreCmp != 0) return scoreCmp;
      }
      return b.createdAt.compareTo(a.createdAt);
    });

    return entries;
  }

  int getBestScore({int? level}) {
    final entries = getAllScores(level: level, sortByScore: true);
    if (entries.isEmpty) return 0;
    return entries.first.score;
  }

  Map<int, int> getBestScoresByLevel() => <int, int>{
        1: getBestScore(level: 1),
        2: getBestScore(level: 2),
        3: getBestScore(level: 3),
      };

  List<ScoreEntry> getPendingSyncScores() {
    final box = _scoresBox;
    if (box == null) return const [];
    return box.values.where((e) => !e.syncedToCloud).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  Future<void> markScoreSynced(String id) async {
    final box = _scoresBox;
    if (box == null) return;
    final existing = box.get(id);
    if (existing != null && !existing.syncedToCloud) {
      await box.put(id, existing.copyWith(syncedToCloud: true));
    }
  }

  Future<void> deleteScore(String id) async {
    await _scoresBox?.delete(id);
  }

  Future<void> clearScores() async {
    await _scoresBox?.clear();
  }

  Future<void> cacheQuestions(int level, List<QuizQuestion> questions) async {
    final encoded = questions.map((q) => q.toJson()).toList();
    await _questionsCacheBox?.put('level_$level', encoded);
  }

  List<QuizQuestion>? getCachedQuestions(int level) {
    final raw = _questionsCacheBox?.get('level_$level');
    if (raw is! List) return null;
    final parsed = raw
        .whereType<Map>()
        .map((m) => QuizQuestion.fromJson(Map<String, dynamic>.from(m)))
        .where((q) => q.questionText.isNotEmpty && q.options.length >= 4)
        .toList();
    return parsed.isEmpty ? null : parsed;
  }
}
