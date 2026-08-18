import 'package:flutter/foundation.dart';

import '../core/constants/game_constants.dart';
import '../core/services/storage_service.dart';
import '../models/player_progress.dart';

/// Owns the player's persistent campaign progress.
///
/// Responsibilities:
/// - load/save local progress
/// - track unlocked levels
/// - track completed levels
/// - preserve the best star result per level
/// - prevent duplicate level-completion coin rewards
/// - expose total stars/coins/campaign progress
///
/// Gameplay scoring itself remains inside ScoringSystem.
class ProgressController extends ChangeNotifier {
  ProgressController({
    StorageService? storageService,
  }) : _storageService =
            storageService ?? StorageService.instance;

  final StorageService _storageService;

  PlayerProgress _progress =
      const PlayerProgress();

  bool _isLoading = true;

  PlayerProgress get progress =>
      _progress;

  bool get isLoading =>
      _isLoading;

  /// Highest campaign level currently available to the player.
  int get currentLevel =>
      _progress.highestUnlockedLevel;

  int get highestUnlockedLevel =>
      _progress.highestUnlockedLevel;

  int get totalCoins =>
      _progress.totalCoins;

  int get totalStars =>
      _progress.totalStars;

  int get completedLevels =>
      _progress.completedLevelCount;

  double get campaignProgress =>
      _progress.campaignProgress;

  /// Maximum stars possible across the 100-level campaign.
  int get maximumCampaignStars =>
      GameConstants.maximumCampaignStars;

  /// True after Level 100 has been completed.
  bool get isCampaignComplete =>
      _progress.isLevelCompleted(
        GameConstants.finalLevel,
      );

  /// True when at least one campaign level has been completed.
  bool get hasStartedCampaign =>
      completedLevels > 0;

  Future<void> initialize() async {
    _isLoading = true;

    notifyListeners();

    try {
      _progress =
          await _storageService.loadProgress();
    } finally {
      _isLoading = false;

      notifyListeners();
    }
  }

  bool isLevelUnlocked(
    int levelId,
  ) {
    if (!GameConstants.isValidLevel(
      levelId,
    )) {
      return false;
    }

    return _progress.isLevelUnlocked(
      levelId,
    );
  }

  bool isLevelCompleted(
    int levelId,
  ) {
    if (!GameConstants.isValidLevel(
      levelId,
    )) {
      return false;
    }

    return _progress.isLevelCompleted(
      levelId,
    );
  }

  int starsForLevel(
    int levelId,
  ) {
    if (!GameConstants.isValidLevel(
      levelId,
    )) {
      return 0;
    }

    return _progress.starsForLevel(
      levelId,
    );
  }

  /// Saves a completed level.
  ///
  /// Important rules:
  ///
  /// - stars never decrease on replay
  /// - level reward coins are granted only on first completion
  /// - negative coins are ignored
  /// - stars are clamped to the valid 1–3 range
  /// - the next level is unlocked by PlayerProgress
  ///
  /// [coinsEarned] should normally come from LevelController.
  Future<void> completeLevel({
    required int levelId,
    required int stars,
    required int coinsEarned,
  }) async {
    if (!GameConstants.isValidLevel(
      levelId,
    )) {
      throw ArgumentError.value(
        levelId,
        'levelId',
        'Level must be between '
            '${GameConstants.firstLevel} and '
            '${GameConstants.finalLevel}.',
      );
    }

    final wasAlreadyCompleted =
        _progress.isLevelCompleted(
      levelId,
    );

    final previousStars =
        _progress.starsForLevel(
      levelId,
    );

    final safeStars =
        stars
            .clamp(
              GameConstants.minimumStarsOnCompletion,
              GameConstants.maxStarsPerLevel,
            )
            .toInt();

    /// Never replace a better previous result.
    final bestStars =
        safeStars > previousStars
            ? safeStars
            : previousStars;

    /// Campaign completion reward is one-time only.
    final safeCoins =
        wasAlreadyCompleted
            ? 0
            : coinsEarned < 0
                ? 0
                : coinsEarned;

    /// A replay with no improvement and no reward changes
    /// nothing, so there is no reason to write storage again.
    if (wasAlreadyCompleted &&
        bestStars == previousStars &&
        safeCoins == 0) {
      return;
    }

    _progress =
        _progress.completeLevel(
      levelId: levelId,
      stars: bestStars,
      coinsEarned: safeCoins,
    );

    notifyListeners();

    await _storageService.saveProgress(
      _progress,
    );
  }

  /// Adds coins from a non-level reward source.
  ///
  /// Examples later:
  /// - daily reward
  /// - rewarded ad
  /// - event reward
  Future<void> addCoins(
    int amount,
  ) async {
    if (amount <= 0) {
      return;
    }

    _progress =
        _progress.addCoins(
      amount,
    );

    notifyListeners();

    await _storageService.saveProgress(
      _progress,
    );
  }

  /// Resets all campaign progress to a fresh install state.
  Future<void> resetProgress() async {
    await _storageService.resetProgress();

    _progress =
        const PlayerProgress();

    _isLoading = false;

    notifyListeners();
  }
}