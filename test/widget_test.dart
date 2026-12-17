import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_quiz/main.dart';
import 'package:math_quiz/models/quiz_question.dart';
import 'package:math_quiz/services/local_storage_service.dart';
import 'package:math_quiz/services/supabase_service.dart';
import 'package:math_quiz/theme/app_theme.dart';
import 'package:math_quiz/ui/components/math_quiz_branding.dart';
import 'package:math_quiz/ui/screens/high_score_screen.dart';
import 'package:math_quiz/ui/screens/level_selection_screen.dart';
import 'package:math_quiz/ui/screens/main_menu_screen.dart';
import 'package:math_quiz/ui/screens/quiz_screen.dart';
import 'package:math_quiz/ui/screens/settings_screen.dart';
import 'package:math_quiz/ui/screens/splash_screen.dart';

void main() {
  setUp(() async {
    SupabaseService.instance.disableForTest();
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

    expect(find.bySemanticsLabel('PLAY'), findsOneWidget);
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

    final playFinder = find.bySemanticsLabel('PLAY');
    final highScoreFinder = find.bySemanticsLabel('HIGH SCORE');
    final settingsFinder = find.bySemanticsLabel('SETTINGS');

    final playRect = tester.getRect(playFinder);
    final highScoreRect = tester.getRect(highScoreFinder);
    final settingsRect = tester.getRect(settingsFinder);

    expect(highScoreRect.height, closeTo(settingsRect.height, 0.5));
    expect(highScoreRect.top - playRect.bottom, closeTo(12.0, 2.0));
    expect(settingsRect.left - highScoreRect.right, closeTo(12.0, 0.5));

    await tester.tap(playFinder);
    await tester.tap(highScoreFinder);
    await tester.tap(settingsFinder);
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
    expect(find.text('My Scores'), findsOneWidget);
    expect(find.text('Global Leaderboard'), findsOneWidget);
  });

  testWidgets('SplashScreen avoids setState during build when isReady flips after timeout', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);

    var isReady = false;
    var navigated = false;
    late void Function(VoidCallback) setHostState;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: StatefulBuilder(
          builder: (context, setState) {
            setHostState = setState;
            if (navigated) {
              return const Scaffold(body: Text('Main Menu Reached'));
            }
            return SplashScreen(
              isReady: isReady,
              duration: const Duration(milliseconds: 200),
              onTimeout: () => setState(() => navigated = true),
            );
          },
        ),
      ),
    );

    // Let splash duration elapse while isReady is still false.
    await tester.pump(const Duration(milliseconds: 300));
    expect(navigated, isFalse);

    // Now mark services ready after timer elapsed; must not throw during build.
    setHostState(() => isReady = true);
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Main Menu Reached'), findsOneWidget);
  });

  testWidgets('LevelSelectionScreen uses level_selection_bg without duplicate back button', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);

    var backTapped = false;
    var easyTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: LevelSelectionScreen(
          bestScoresByLevel: const {1: 140, 2: 90, 3: 0},
          onBackClick: () => backTapped = true,
          onEasyClick: () => easyTapped = true,
          onMediumClick: () {},
          onHardClick: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(BackButtonAnimated), findsNothing);
    final backTarget = find.byKey(const Key('level_selection_back_button'));
    expect(backTarget, findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/images/level_selection_bg.png',
      ),
      findsOneWidget,
    );

    final easyCard = find.bySemanticsLabel('Easy - Build your basics');
    final mediumCard = find.bySemanticsLabel('Medium - A bigger challenge');
    final hardCard = find.bySemanticsLabel('Hard - Test your skills');
    expect(easyCard, findsOneWidget);
    expect(mediumCard, findsOneWidget);
    expect(hardCard, findsOneWidget);

    final backRect = tester.getRect(backTarget);
    final easyRect = tester.getRect(easyCard);
    final mediumRect = tester.getRect(mediumCard);
    final hardRect = tester.getRect(hardCard);

    expect(backRect.bottom, lessThanOrEqualTo(easyRect.top));
    expect(easyRect.width, closeTo(mediumRect.width, 0.5));
    expect(mediumRect.width, closeTo(hardRect.width, 0.5));
    expect(easyRect.height, closeTo(mediumRect.height, 0.5));
    expect(mediumRect.height, closeTo(hardRect.height, 0.5));
    expect(mediumRect.top - easyRect.bottom, closeTo(hardRect.top - mediumRect.bottom, 0.5));
    expect(easyRect.bottom, lessThanOrEqualTo(mediumRect.top));
    expect(mediumRect.bottom, lessThanOrEqualTo(hardRect.top));
    expect(hardRect.bottom, lessThanOrEqualTo(800.0 * 0.82));

    await tester.tap(backTarget);
    await tester.tap(easyCard);
    expect(backTapped, isTrue);
    expect(easyTapped, isTrue);
  });

  testWidgets('HighScoreScreen saves edited player name without dialog teardown error', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MathQuizApp(initialRoute: AppRoute.highScore),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Player'), findsOneWidget);

    await tester.tap(find.text('Player'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Edit Player Name'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Wati');
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.text('Wati'), findsOneWidget);
  });
}
