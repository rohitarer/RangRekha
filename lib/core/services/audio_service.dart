import 'package:flame_audio/flame_audio.dart';

/// Central audio service for RangRekha.
///
/// Responsibilities:
/// - background music
/// - short sound effects
/// - music/sound settings
/// - audio preloading
///
/// Keep filenames here so the rest of the app does not need
/// to know where individual audio assets are stored.
class AudioService {
  AudioService._();

  static final AudioService instance =
      AudioService._();

  bool _initialized = false;

  bool _musicEnabled = true;
  bool _soundEnabled = true;

  bool _backgroundMusicStarted = false;

  bool get musicEnabled =>
      _musicEnabled;

  bool get soundEnabled =>
      _soundEnabled;

  /// FlameAudio automatically looks inside assets/audio/,
  /// so these paths are relative to that folder.
  static const String _backgroundMusic =
      'music/main_theme.mp3';

  static const String _snapSound =
      'sfx/snap.mp3';

  static const String _pathCompleteSound =
      'sfx/path_complete.mp3';

  static const String _mistakeSound =
      'sfx/mistake.mp3';

  static const String _levelCompleteSound =
      'sfx/level_complete.mp3';

  static const String _buttonSound =
      'sfx/button_tap.mp3';

  /// Initialize audio once near app startup.
  ///
  /// Safe to call more than once.
  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    await FlameAudio.bgm.initialize();

    _initialized = true;
  }

  /// Preloads short sound effects to avoid first-play delay.
  ///
  /// Call this after initialize().
  ///
  /// Do not preload long background music here.
  Future<void> preloadSoundEffects() async {
    try {
      await FlameAudio.audioCache.loadAll(
        const <String>[
          _snapSound,
          _pathCompleteSound,
          _mistakeSound,
          _levelCompleteSound,
          _buttonSound,
        ],
      );
    } catch (_) {
      // Missing audio assets should never crash gameplay.
      //
      // During development these files may not exist yet.
    }
  }

  /// Updates music preference.
  Future<void> setMusicEnabled(
    bool enabled,
  ) async {
    _musicEnabled = enabled;

    if (!_initialized) {
      return;
    }

    if (!enabled) {
      await stopBackgroundMusic();
    }
  }

  /// Updates sound-effect preference.
  void setSoundEnabled(
    bool enabled,
  ) {
    _soundEnabled = enabled;
  }

  /// Starts looping game background music.
  ///
  /// Calling this repeatedly does not restart the track.
  Future<void> startBackgroundMusic() async {
    if (!_musicEnabled ||
        _backgroundMusicStarted) {
      return;
    }

    await initialize();

    if (!_musicEnabled) {
      return;
    }

    try {
      await FlameAudio.bgm.play(
        _backgroundMusic,
        volume: 0.28,
      );

      _backgroundMusicStarted = true;
    } catch (_) {
      // Audio failure should never prevent the game from running.
      _backgroundMusicStarted = false;
    }
  }

  /// Stops background music completely.
  Future<void> stopBackgroundMusic() async {
    if (!_initialized) {
      _backgroundMusicStarted = false;
      return;
    }

    try {
      await FlameAudio.bgm.stop();
    } finally {
      _backgroundMusicStarted = false;
    }
  }

  /// Temporarily pauses current music.
  Future<void> pauseBackgroundMusic() async {
    if (!_initialized ||
        !_backgroundMusicStarted) {
      return;
    }

    try {
      await FlameAudio.bgm.pause();
    } catch (_) {
      // Ignore platform audio errors.
    }
  }

  /// Resumes previously paused music.
  Future<void> resumeBackgroundMusic() async {
    if (!_initialized ||
        !_musicEnabled ||
        !_backgroundMusicStarted) {
      return;
    }

    try {
      await FlameAudio.bgm.resume();
    } catch (_) {
      // Ignore platform audio errors.
    }
  }

  Future<void> snap() async {
    await _playSound(
      _snapSound,
      volume: 0.22,
    );
  }

  Future<void> pathComplete() async {
    await _playSound(
      _pathCompleteSound,
      volume: 0.55,
    );
  }

  Future<void> mistake() async {
    await _playSound(
      _mistakeSound,
      volume: 0.42,
    );
  }

  Future<void> levelComplete() async {
    await _playSound(
      _levelCompleteSound,
      volume: 0.70,
    );
  }

  Future<void> buttonTap() async {
    await _playSound(
      _buttonSound,
      volume: 0.28,
    );
  }

  Future<void> _playSound(
    String file, {
    required double volume,
  }) async {
    if (!_soundEnabled) {
      return;
    }

    try {
      await FlameAudio.play(
        file,
        volume: volume,
      );
    } catch (_) {
      // Sound files are optional during development.
      // A missing SFX must never interrupt gameplay.
    }
  }

  /// Release FlameAudio's lifecycle observer.
  ///
  /// Usually only needed if the global audio service itself
  /// is permanently torn down.
  Future<void> dispose() async {
    if (!_initialized) {
      return;
    }

    await stopBackgroundMusic();

    FlameAudio.bgm.dispose();

    _initialized = false;
  }
}
