import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../services/local_storage_service.dart';

enum QuizSfx { button, correct, incorrect, level, timeUp, warning }

/// Centralized audio manager mirroring SoundManager.kt, backed by Hive settings.
class SoundManager extends ChangeNotifier {
  SoundManager._();

  static final SoundManager instance = SoundManager._();

  AudioPlayer? _bgmPlayer;
  AudioPlayer? _resultPlayer;
  AudioPlayer? _sfxPlayer;

  bool _isInitialized = false;
  bool _isSoundEffectsEnabled = true;
  bool _isMusicEnabled = true;
  bool _isBgmPlaying = false;

  bool get isSoundEffectsEnabled => _isSoundEffectsEnabled;
  bool get isMusicEnabled => _isMusicEnabled;

  Future<void> init() async {
    final storage = LocalStorageService.instance;
    if (storage.isInitialized) {
      _isSoundEffectsEnabled = storage.soundEffectsEnabled;
      _isMusicEnabled = storage.musicEnabled;
    }

    if (_isInitialized) return;
    _isInitialized = true;

    try {
      _bgmPlayer = AudioPlayer();
      await _bgmPlayer?.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer?.setVolume(0.6);

      _resultPlayer = AudioPlayer();
      await _resultPlayer?.setReleaseMode(ReleaseMode.stop);
      await _resultPlayer?.setVolume(0.8);
      _resultPlayer?.onPlayerComplete.listen((_) {
        if (_isMusicEnabled) {
          playBgm();
        }
      });

      _sfxPlayer = AudioPlayer();
      await _sfxPlayer?.setReleaseMode(ReleaseMode.stop);
    } catch (e) {
      // Safe no-op in headless widget tests or unsupported test environments.
      debugPrint('Audio initialization skipped: $e');
    }
  }

  Future<void> setSoundEffectsEnabled(bool enabled) async {
    _isSoundEffectsEnabled = enabled;
    await LocalStorageService.instance.setSoundEffectsEnabled(enabled);
    notifyListeners();
  }

  Future<void> setMusicEnabled(bool enabled) async {
    _isMusicEnabled = enabled;
    await LocalStorageService.instance.setMusicEnabled(enabled);
    if (!enabled) {
      await pauseBgm();
      await stopResult();
    } else {
      await playBgm();
    }
    notifyListeners();
  }

  Future<void> playBgm() async {
    if (!_isMusicEnabled || _bgmPlayer == null) return;
    await stopResult();
    if (_isBgmPlaying) return;
    try {
      await _bgmPlayer?.play(AssetSource('audio/global_audio.mp3'));
      _isBgmPlaying = true;
    } catch (e) {
      debugPrint('playBgm skipped: $e');
    }
  }

  Future<void> pauseBgm() async {
    if (_bgmPlayer == null) return;
    try {
      await _bgmPlayer?.pause();
      _isBgmPlaying = false;
    } catch (_) {}
  }

  Future<void> resumeBgm() async {
    if (!_isMusicEnabled || _bgmPlayer == null) return;
    try {
      await _bgmPlayer?.resume();
      _isBgmPlaying = true;
    } catch (_) {
      await playBgm();
    }
  }

  Future<void> playResult() async {
    if (!_isMusicEnabled || _resultPlayer == null) return;
    await pauseBgm();
    await stopResult();
    try {
      await _resultPlayer?.play(AssetSource('audio/result.mp3'));
    } catch (e) {
      debugPrint('playResult skipped: $e');
    }
  }

  Future<void> stopResult() async {
    try {
      await _resultPlayer?.stop();
    } catch (_) {}
  }

  Future<void> stopSfx() async {
    try {
      await _sfxPlayer?.stop();
    } catch (_) {}
  }

  Future<void> playSfx(QuizSfx sfx, {double volume = 1.0}) async {
    if (!_isSoundEffectsEnabled || _sfxPlayer == null) return;
    final asset = switch (sfx) {
      QuizSfx.button => 'audio/button.mp3',
      QuizSfx.correct => 'audio/correct_answer.mp3',
      QuizSfx.incorrect => 'audio/incorrect_answer.mp3',
      QuizSfx.level => 'audio/pilih_level.mp3',
      QuizSfx.timeUp => 'audio/time_up.mp3',
      QuizSfx.warning => 'audio/button.mp3',
    };
    try {
      await _sfxPlayer?.stop();
      await _sfxPlayer?.setVolume(volume);
      await _sfxPlayer?.play(AssetSource(asset));
    } catch (e) {
      debugPrint('playSfx skipped: $e');
    }
  }

  Future<void> release() async {
    try {
      await _bgmPlayer?.dispose();
      await _resultPlayer?.dispose();
      await _sfxPlayer?.dispose();
    } catch (_) {}
    _bgmPlayer = null;
    _resultPlayer = null;
    _sfxPlayer = null;
    _isBgmPlaying = false;
    _isInitialized = false;
  }
}
