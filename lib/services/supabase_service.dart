import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/quiz_question.dart';
import '../models/score_entry.dart';

/// Cloud backend adapter for Supabase (leaderboard & optional remote questions).
class SupabaseService {
  SupabaseService._();

  static final SupabaseService instance = SupabaseService._();

  static const String leaderboardTable = 'leaderboard_scores';
  static const String questionsTable = 'quiz_questions';

  bool _initialized = false;
  bool _disabledForTest = false;
  String? _initError;

  bool get isConfigured => SupabaseConfig.isConfigured;
  bool get isAvailable => _initialized && SupabaseConfig.isConfigured;
  String? get initError => _initError;

  @visibleForTesting
  void disableForTest() {
    _disabledForTest = true;
    _initialized = false;
    _initError = null;
  }

  Future<void> init() async {
    if (_initialized || _disabledForTest || !SupabaseConfig.isConfigured) return;
    try {
      await Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        publishableKey: SupabaseConfig.supabaseAnonKey,
      );
      _initialized = true;
      _initError = null;
    } catch (e) {
      _initialized = false;
      _initError = e.toString();
      debugPrint('Supabase init skipped/failed: $e');
    }
  }

  SupabaseClient get _client => Supabase.instance.client;

  Future<bool> submitScore(ScoreEntry entry) async {
    if (!isAvailable) return false;
    try {
      await _client
          .from(leaderboardTable)
          .upsert(entry.toSupabaseMap(), ignoreDuplicates: true)
          .timeout(const Duration(seconds: 8));
      return true;
    } catch (e) {
      debugPrint('Supabase submitScore failed: $e');
      return false;
    }
  }

  Future<List<ScoreEntry>> fetchLeaderboard({
    int? level,
    int limit = 50,
  }) async {
    if (!isAvailable) {
      throw StateError('Supabase belum dikonfigurasi.');
    }

    var query = _client.from(leaderboardTable).select();
    if (level != null) {
      query = query.eq('level', level);
    }

    final rows = await query
        .order('score', ascending: false)
        .order('created_at', ascending: true)
        .limit(limit)
        .timeout(const Duration(seconds: 10));

    return (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(ScoreEntry.fromSupabaseMap)
        .toList();
  }

  Future<List<QuizQuestion>?> fetchQuestions(int level) async {
    if (!isAvailable) return null;
    try {
      final rows = await _client
          .from(questionsTable)
          .select()
          .eq('level', level)
          .order('sort_order', ascending: true)
          .timeout(const Duration(seconds: 6));

      final questions = (rows as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(QuizQuestion.fromJson)
          .where((q) => q.questionText.isNotEmpty && q.options.length >= 4)
          .toList();

      return questions.isEmpty ? null : questions;
    } catch (e) {
      debugPrint('Supabase fetchQuestions skipped: $e');
      return null;
    }
  }
}
