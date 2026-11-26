import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_quiz/data/quiz_data.dart';
import 'package:math_quiz/data/score_repository.dart';
import 'package:math_quiz/models/quiz_question.dart';
import 'package:math_quiz/models/score_entry.dart';
import 'package:math_quiz/services/local_storage_service.dart';

void main() {
  group('QuizRepository', () {
    test('provides 15 valid questions per level and correct durations', () {
      expect(QuizRepository.getLevelName(1), 'Easy');
      expect(QuizRepository.getLevelName(2), 'Medium');
      expect(QuizRepository.getLevelName(3), 'Hard');

      expect(QuizRepository.getLevelDuration(1), 15);
      expect(QuizRepository.getLevelDuration(2), 13);
      expect(QuizRepository.getLevelDuration(3), 10);

      for (final level in [1, 2, 3]) {
        final questions = QuizRepository.getQuestionsByLevel(level);
        expect(questions.length, 15);
        for (final q in questions) {
          expect(q.options.length, 4);
          expect(q.options.contains(q.correctAnswer), isTrue);
        }
      }
    });
  });

  group('LocalStorageService & ScoreRepository (Hive)', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('math_quiz_hive_test_');
      await LocalStorageService.instance.resetForTest();
      await LocalStorageService.instance.init(customPath: tempDir.path);
    });

    tearDown(() async {
      await LocalStorageService.instance.resetForTest();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('persists player name, audio toggles, and scores in Hive', () async {
      final storage = LocalStorageService.instance;
      expect(storage.playerName, 'Player');
      expect(storage.soundEffectsEnabled, isTrue);
      expect(storage.musicEnabled, isTrue);

      await storage.setPlayerName('Budi');
      await storage.setSoundEffectsEnabled(false);
      await storage.setMusicEnabled(false);
      await storage.setLastPlayedLevel(3);

      expect(storage.playerName, 'Budi');
      expect(storage.soundEffectsEnabled, isFalse);
      expect(storage.musicEnabled, isFalse);
      expect(storage.lastPlayedLevel, 3);

      final entry1 = ScoreEntry(
        id: 's1',
        playerName: 'Budi',
        level: 1,
        score: 80,
        correctCount: 8,
        totalQuestions: 15,
        durationSeconds: 45,
        createdAt: DateTime(2026, 11, 26, 10, 0),
      );
      final entry2 = ScoreEntry(
        id: 's2',
        playerName: 'Budi',
        level: 1,
        score: 120,
        correctCount: 12,
        totalQuestions: 15,
        durationSeconds: 38,
        createdAt: DateTime(2026, 11, 26, 10, 5),
      );

      await storage.saveScore(entry1);
      await storage.saveScore(entry2);

      expect(storage.getBestScore(level: 1), 120);
      expect(storage.getAllScores(level: 1).map((e) => e.id).toList(), ['s2', 's1']);
      expect(storage.getPendingSyncScores().length, 2);

      await storage.markScoreSynced('s1');
      expect(storage.getPendingSyncScores().map((e) => e.id).toList(), ['s2']);
    });

    test('caches questions and handles ScoreRepository offline-first flow', () async {
      final repo = ScoreRepository.forTest(localStorage: LocalStorageService.instance);
      await repo.updatePlayerName('Sari');

      final firstSave = await repo.saveQuizResult(
        level: 2,
        score: 90,
        correctCount: 9,
        totalQuestions: 15,
        durationSeconds: 50,
      );
      expect(firstSave.isNewPersonalBest, isTrue);
      expect(firstSave.syncedToCloud, isFalse);
      expect(firstSave.entry.playerName, 'Sari');

      final lowerSave = await repo.saveQuizResult(
        level: 2,
        score: 60,
        correctCount: 6,
        totalQuestions: 15,
        durationSeconds: 55,
      );
      expect(lowerSave.isNewPersonalBest, isFalse);
      expect(repo.getPersonalBest(level: 2), 90);

      final leaderboard = await repo.fetchCloudLeaderboard(level: 2);
      expect(leaderboard.status, LeaderboardStatus.notConfigured);

      await LocalStorageService.instance.cacheQuestions(2, const [
        QuizQuestion(
          id: 99,
          level: 2,
          questionText: '2 × 9 = ?',
          options: ['16', '18', '20', '22'],
          correctAnswer: '18',
        ),
      ]);
      final loadedQuestions = await repo.loadQuestionsForLevel(2);
      expect(loadedQuestions.first.questionText, '2 × 9 = ?');
    });
  });
}
