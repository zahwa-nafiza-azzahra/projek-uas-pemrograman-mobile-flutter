import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_quiz/main.dart';
import 'package:math_quiz/models/quiz_question.dart';
import 'package:math_quiz/services/local_storage_service.dart';
import 'package:math_quiz/theme/app_theme.dart';
import 'package:math_quiz/ui/screens/high_score_screen.dart';
import 'package:math_quiz/ui/screens/main_menu_screen.dart';
import 'package:math_quiz/ui/screens/quiz_screen.dart';
import 'package:math_quiz/ui/screens/settings_screen.dart';

void main() {
  setUp(() async {
    await LocalStorageService.instance.resetForTest();
    await LocalStorageService.instance.init(inMemory: true);
  });

  tearDown(() async {
    await LocalStorageService.instance.resetForTest();
  });

  testWidgets('SplashScreen navigates to MainMenuScreen after timeout', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MathQuizApp());
    expect(find.text('Test your math skills!'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pump();

    expect(find.text('Best: 0'), findsOneWidget);
  });

  testWidgets('MainMenuScreen displays player stats and handles taps', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);

    var playTapped = false;
    var highScoreTapped = false;
    var settingsTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: MainMenuScreen(
          playerName: 'Andi',
          bestScore: 140,
          currentLevel: 2,
          onPlayClick: () => playTapped = true,
          onHighScoreClick: () => highScoreTapped = true,
          onSettingsClick: () => settingsTapped = true,
        ),
      ),
    );

    expect(find.text('Andi'), findsOneWidget);
    expect(find.text('Best: 140'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('PLAY'));
    await tester.tap(find.bySemanticsLabel('HIGH SCORE'));
    await tester.tap(find.bySemanticsLabel('SETTINGS'));
    await tester.pump();

    expect(playTapped, isTrue);
    expect(highScoreTapped, isTrue);
    expect(settingsTapped, isTrue);
  });

  testWidgets('QuizScreen plays through questions and saves result to Hive', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);

    const sampleQuestions = [
      QuizQuestion(
        id: 1,
        level: 1,
        questionText: '2 + 3 = ?',
        options: ['4', '5', '6', '7'],
        correctAnswer: '5',
      ),
      QuizQuestion(
        id: 2,
        level: 1,
        questionText: '9 - 4 = ?',
        options: ['3', '4', '5', '6'],
        correctAnswer: '5',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: QuizScreen(
          level: 1,
          questionsOverride: sampleQuestions,
          onBackClick: () {},
          onNextLevel: () {},
          onHome: () {},
        ),
      ),
    );

    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('2 + 3 = ?'), findsOneWidget);

    // Background stack must expand to the full screen size (no white cutoff at bottom)
    final screenSize = tester.getSize(find.byType(Scaffold));
    final bgSize = tester.getSize(find.byType(Stack).first);
    expect(bgSize.height, screenSize.height);

    // Answer question 1 correctly
    await tester.tap(find.text('5'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text('🏆 Score: 10'), findsOneWidget);

    final q1Rect = tester.getRect(find.text('2 + 3 = ?'));
    final correctRect = tester.getRect(find.text('Correct!'));
    expect(q1Rect.bottom, lessThan(correctRect.top));

    // Move to question 2
    await tester.ensureVisible(find.bySemanticsLabel('Next'));
    await tester.tap(find.bySemanticsLabel('Next'));
    await tester.pump();

    expect(find.text('2/2'), findsOneWidget);
    expect(find.text('9 - 4 = ?'), findsOneWidget);

    // Answer question 2 incorrectly
    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Incorrect!'), findsOneWidget);
    final q2Rect = tester.getRect(find.text('9 - 4 = ?'));
    final incorrectRect = tester.getRect(find.text('Incorrect!'));
    expect(q2Rect.bottom, lessThan(incorrectRect.top));

    // Wait 1s for QuizResultDialog and allow microtasks to flush
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();

    expect(find.text('Quiz Complete!'), findsOneWidget);
    expect(find.text('1/2 Correct Answers'), findsOneWidget);
    expect(find.text('Saved offline in Hive'), findsOneWidget);
    expect(LocalStorageService.instance.getBestScore(level: 1), 10);
  });

  testWidgets('SettingsScreen & HighScoreScreen render properly', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: SettingsScreen(
          onBackClick: () {},
          onAboutClick: () {},
          soundEffectsEnabled: true,
          onSoundEffectsChange: (_) {},
          musicEnabled: true,
          onMusicChange: (_) {},
          playerName: 'Player',
          onPlayerNameChange: (_) {},
        ),
      ),
    );

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Sound Effects'), findsOneWidget);
    expect(find.text('Music'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: HighScoreScreen(onBackClick: () {}),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('High Score'), findsOneWidget);
    expect(find.text('My Scores (Hive)'), findsOneWidget);
    expect(find.text('Leaderboard (Supabase)'), findsOneWidget);
  });
}
