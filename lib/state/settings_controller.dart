import 'package:flutter/foundation.dart';

import '../core/services/audio_service.dart';
import '../core/services/haptic_service.dart';
import '../core/services/storage_service.dart';
import '../models/game_settings.dart';

class SettingsController extends ChangeNotifier {
  SettingsController({
    StorageService? storageService,
    AudioService? audioService,
    HapticService? hapticService,
  })  : _storageService =
            storageService ?? StorageService.instance,
        _audioService =
            audioService ?? AudioService.instance,
        _hapticService =
            hapticService ?? HapticService.instance;

  final StorageService _storageService;
  final AudioService _audioService;
  final HapticService _hapticService;

  GameSettings _settings =
      const GameSettings();

  bool _isLoading = true;

  GameSettings get settings =>
      _settings;

  bool get isLoading =>
      _isLoading;

  bool get musicEnabled =>
      _settings.musicEnabled;

  bool get soundEnabled =>
      _settings.soundEnabled;

  bool get hapticsEnabled =>
      _settings.hapticsEnabled;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    _settings =
        await _storageService.loadSettings();

    // Initialize Flame Audio once.
    await _audioService.initialize();

    // Apply saved preferences to runtime services.
    await _audioService.setMusicEnabled(
      _settings.musicEnabled,
    );

    _audioService.setSoundEnabled(
      _settings.soundEnabled,
    );

    _hapticService.setEnabled(
      _settings.hapticsEnabled,
    );

    // Preload short effects.
    await _audioService.preloadSoundEffects();

    // Start music only when the user's saved preference
    // allows it.
    if (_settings.musicEnabled) {
      await _audioService.startBackgroundMusic();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> setMusicEnabled(
    bool value,
  ) async {
    if (_settings.musicEnabled == value) {
      return;
    }

    _settings = _settings.copyWith(
      musicEnabled: value,
    );

    notifyListeners();

    await _audioService.setMusicEnabled(
      value,
    );

    if (value) {
      await _audioService.startBackgroundMusic();
    }

    await _storageService.saveSettings(
      _settings,
    );
  }

  Future<void> setSoundEnabled(
    bool value,
  ) async {
    if (_settings.soundEnabled == value) {
      return;
    }

    _settings = _settings.copyWith(
      soundEnabled: value,
    );

    notifyListeners();

    _audioService.setSoundEnabled(
      value,
    );

    await _storageService.saveSettings(
      _settings,
    );
  }

  Future<void> setHapticsEnabled(
    bool value,
  ) async {
    if (_settings.hapticsEnabled == value) {
      return;
    }

    _settings = _settings.copyWith(
      hapticsEnabled: value,
    );

    notifyListeners();

    _hapticService.setEnabled(
      value,
    );

    await _storageService.saveSettings(
      _settings,
    );
  }

  Future<void> resetSettings() async {
    await _storageService.resetSettings();

    _settings =
        const GameSettings();

    _audioService.setSoundEnabled(
      _settings.soundEnabled,
    );

    _hapticService.setEnabled(
      _settings.hapticsEnabled,
    );

    await _audioService.setMusicEnabled(
      _settings.musicEnabled,
    );

    if (_settings.musicEnabled) {
      await _audioService.startBackgroundMusic();
    }

    notifyListeners();
  }
}