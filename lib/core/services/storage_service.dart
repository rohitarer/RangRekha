import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/game_settings.dart';
import '../../models/player_progress.dart';

/// Handles lightweight local persistence for RangRekha.
///
/// Stores:
/// - player progression
/// - stars
/// - coins
/// - completed levels
/// - game settings
///
/// No backend or cloud storage is required.
class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static const String _progressKey = 'rangrekha_player_progress';
  static const String _settingsKey = 'rangrekha_game_settings';

  // ---------------------------------------------------------------------------
  // Player Progress
  // ---------------------------------------------------------------------------

  Future<PlayerProgress> loadProgress() async {
    try {
      final rawJson = await _prefs.getString(_progressKey);

      if (rawJson == null || rawJson.isEmpty) {
        return const PlayerProgress();
      }

      final decoded = jsonDecode(rawJson);

      if (decoded is! Map) {
        return const PlayerProgress();
      }

      return PlayerProgress.fromJson(
        Map<String, dynamic>.from(decoded),
      );
    } catch (_) {
      // Corrupt local data should never prevent the game from opening.
      return const PlayerProgress();
    }
  }

  Future<void> saveProgress(
    PlayerProgress progress,
  ) async {
    final encoded = jsonEncode(
      progress.toJson(),
    );

    await _prefs.setString(
      _progressKey,
      encoded,
    );
  }

  // ---------------------------------------------------------------------------
  // Game Settings
  // ---------------------------------------------------------------------------

  Future<GameSettings> loadSettings() async {
    try {
      final rawJson = await _prefs.getString(_settingsKey);

      if (rawJson == null || rawJson.isEmpty) {
        return const GameSettings();
      }

      final decoded = jsonDecode(rawJson);

      if (decoded is! Map) {
        return const GameSettings();
      }

      return GameSettings.fromJson(
        Map<String, dynamic>.from(decoded),
      );
    } catch (_) {
      return const GameSettings();
    }
  }

  Future<void> saveSettings(
    GameSettings settings,
  ) async {
    final encoded = jsonEncode(
      settings.toJson(),
    );

    await _prefs.setString(
      _settingsKey,
      encoded,
    );
  }

  // ---------------------------------------------------------------------------
  // Reset
  // ---------------------------------------------------------------------------

  /// Resets player progression only.
  ///
  /// User preferences such as music and haptics remain unchanged.
  Future<void> resetProgress() async {
    await _prefs.remove(_progressKey);
  }

  /// Resets game settings to defaults.
  Future<void> resetSettings() async {
    await _prefs.remove(_settingsKey);
  }

  /// Removes only RangRekha-owned local data.
  ///
  /// Do not call SharedPreferences.clear() globally because other packages
  /// could potentially use the same preference store.
  Future<void> resetEverything() async {
    await _prefs.remove(_progressKey);
    await _prefs.remove(_settingsKey);
  }

  // ---------------------------------------------------------------------------
  // Development Helpers
  // ---------------------------------------------------------------------------

  Future<bool> hasSavedProgress() async {
    return _prefs.containsKey(_progressKey);
  }
}
