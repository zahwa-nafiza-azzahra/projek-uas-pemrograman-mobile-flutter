import 'package:flutter/material.dart';
import 'audio/sound_manager.dart';
import 'data/score_repository.dart';
import 'services/local_storage_service.dart';
import 'services/supabase_service.dart';
import 'theme/app_theme.dart';
import 'ui/screens/about_screen.dart';
import 'ui/screens/high_score_screen.dart';
import 'ui/screens/level_selection_screen.dart';
import 'ui/screens/main_menu_screen.dart';
import 'ui/screens/quiz_screen.dart';
import 'ui/screens/settings_screen.dart';
import 'ui/screens/splash_screen.dart';

enum AppRoute {
  splash,
  mainMenu,
  levelSelection,
  quiz,
  highScore,
  settings,
  about,
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MathQuizApp());
}

class MathQuizApp extends StatefulWidget {
  const MathQuizApp({super.key, this.initialRoute = AppRoute.splash});

  final AppRoute initialRoute;

  @override
  State<MathQuizApp> createState() => _MathQuizAppState();
}

class _MathQuizAppState extends State<MathQuizApp> with WidgetsBindingObserver {
  late AppRoute _currentRoute;
  int _selectedLevel = 1;
  bool _isResultDialogOpen = false;
  bool _servicesReady = false;

  @override
  void initState() {
    super.initState();
    _currentRoute = widget.initialRoute;
    _servicesReady = LocalStorageService.instance.isInitialized;
    if (_servicesReady) {
      _selectedLevel = LocalStorageService.instance.lastPlayedLevel;
    }
    WidgetsBinding.instance.addObserver(this);
    _bootstrapServices();
  }

  Future<void> _bootstrapServices() async {
    await LocalStorageService.instance.init();
    await SupabaseService.instance.init();
    await SoundManager.instance.init();
    if (!mounted) return;
    setState(() {
      _selectedLevel = LocalStorageService.instance.lastPlayedLevel;
      _servicesReady = true;
    });
    if (_currentRoute != AppRoute.quiz || !_isResultDialogOpen) {
      await SoundManager.instance.playBgm();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      SoundManager.instance.pauseBgm();
    } else if (state == AppLifecycleState.resumed && !_isResultDialogOpen) {
      SoundManager.instance.resumeBgm();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    SoundManager.instance.release();
    super.dispose();
  }

  void _navigateTo(AppRoute route) {
    setState(() {
      _currentRoute = route;
      if (route != AppRoute.quiz) {
        _isResultDialogOpen = false;
      }
    });
    if (route != AppRoute.quiz) {
      SoundManager.instance.playBgm();
    }
  }

  void _startLevel(int level) {
    SoundManager.instance.playSfx(QuizSfx.level);
    setState(() {
      _selectedLevel = level;
      _isResultDialogOpen = false;
      _currentRoute = AppRoute.quiz;
    });
  }

  void _handleSystemBack() {
    switch (_currentRoute) {
      case AppRoute.levelSelection:
      case AppRoute.highScore:
      case AppRoute.settings:
        SoundManager.instance.playSfx(QuizSfx.button);
        _navigateTo(AppRoute.mainMenu);
      case AppRoute.about:
        SoundManager.instance.playSfx(QuizSfx.button);
        _navigateTo(AppRoute.settings);
      case AppRoute.splash:
      case AppRoute.mainMenu:
      case AppRoute.quiz:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final allowSystemPop = _currentRoute == AppRoute.mainMenu ||
        _currentRoute == AppRoute.splash ||
        _currentRoute == AppRoute.quiz;

    return MaterialApp(
      title: 'Math Quiz',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: PopScope(
        canPop: allowSystemPop,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            _handleSystemBack();
          }
        },
        child: AnimatedBuilder(
        animation: Listenable.merge([
          SoundManager.instance,
          ScoreRepository.instance,
        ]),
        builder: (context, _) {
          final scores = ScoreRepository.instance;
          final sound = SoundManager.instance;

          return switch (_currentRoute) {
            AppRoute.splash => SplashScreen(
                isReady: _servicesReady,
                onTimeout: () => _navigateTo(AppRoute.mainMenu),
              ),
            AppRoute.mainMenu => MainMenuScreen(
                playerName: scores.playerName,
                bestScore: scores.getPersonalBest(),
                currentLevel: _selectedLevel,
                onPlayClick: () {
                  sound.playSfx(QuizSfx.button);
                  _navigateTo(AppRoute.levelSelection);
                },
                onHighScoreClick: () {
                  sound.playSfx(QuizSfx.button);
                  _navigateTo(AppRoute.highScore);
                },
                onSettingsClick: () {
                  sound.playSfx(QuizSfx.button);
                  _navigateTo(AppRoute.settings);
                },
              ),
            AppRoute.levelSelection => LevelSelectionScreen(
                bestScoresByLevel: scores.getPersonalBestsByLevel(),
                onBackClick: () {
                  sound.playSfx(QuizSfx.button);
                  _navigateTo(AppRoute.mainMenu);
                },
                onEasyClick: () => _startLevel(1),
                onMediumClick: () => _startLevel(2),
                onHardClick: () => _startLevel(3),
              ),
            AppRoute.quiz => QuizScreen(
                level: _selectedLevel,
                onBackClick: () => _navigateTo(AppRoute.levelSelection),
                onNextLevel: () {
                  if (_selectedLevel < 3) {
                    setState(() {
                      _selectedLevel++;
                    });
                    SoundManager.instance.playBgm();
                  } else {
                    _navigateTo(AppRoute.levelSelection);
                  }
                },
                onHome: () => _navigateTo(AppRoute.mainMenu),
                onViewHighScores: () => _navigateTo(AppRoute.highScore),
                onResultDialogStateChanged: (visible) {
                  _isResultDialogOpen = visible;
                  if (visible) {
                    SoundManager.instance.playResult();
                  } else {
                    SoundManager.instance.playBgm();
                  }
                },
              ),
            AppRoute.highScore => HighScoreScreen(
                onBackClick: () {
                  sound.playSfx(QuizSfx.button);
                  _navigateTo(AppRoute.mainMenu);
                },
              ),
            AppRoute.settings => SettingsScreen(
                onBackClick: () {
                  sound.playSfx(QuizSfx.button);
                  _navigateTo(AppRoute.mainMenu);
                },
                onAboutClick: () {
                  sound.playSfx(QuizSfx.button);
                  _navigateTo(AppRoute.about);
                },
                soundEffectsEnabled: sound.isSoundEffectsEnabled,
                onSoundEffectsChange: (enabled) async {
                  await sound.setSoundEffectsEnabled(enabled);
                  if (enabled) {
                    await sound.playSfx(QuizSfx.button);
                  }
                },
                musicEnabled: sound.isMusicEnabled,
                onMusicChange: (enabled) => sound.setMusicEnabled(enabled),
                playerName: scores.playerName,
                onPlayerNameChange: (name) => scores.updatePlayerName(name),
              ),
            AppRoute.about => AboutScreen(
                onBackClick: () {
                  sound.playSfx(QuizSfx.button);
                  _navigateTo(AppRoute.settings);
                },
              ),
          };
        },
      ),
      ),
    );
  }
}
