import 'package:flutter/foundation.dart';

/// Stores player-specific progression.
///
/// This is separate from RangoliLevel because level data is static,
/// while player progress changes over time.
@immutable
class PlayerProgress {
  const PlayerProgress({
    this.highestUnlockedLevel = 1,
    this.totalCoins = 0,
    this.levelStars = const {},
    this.completedLevels = const {},
  });

  /// Highest level currently available to the player.
  final int highestUnlockedLevel;

  /// Total coins earned.
  final int totalCoins;

  /// Stars earned per level.
  ///
  /// Example:
  /// {
  ///   1: 3,
  ///   2: 2,
  ///   3: 1,
  /// }
  final Map<int, int> levelStars;

  /// IDs of completed levels.
  final Set<int> completedLevels;

  /// Total stars earned across the whole game.
  int get totalStars {
    return levelStars.values.fold(
      0,
      (total, stars) => total + stars,
    );
  }

  /// Number of completed levels.
  int get completedLevelCount => completedLevels.length;

  /// Overall campaign progress from 0 → 1.
  double get campaignProgress {
    return (completedLevelCount / 100).clamp(0.0, 1.0);
  }

  bool isLevelUnlocked(int levelId) {
    return levelId <= highestUnlockedLevel;
  }

  bool isLevelCompleted(int levelId) {
    return completedLevels.contains(levelId);
  }

  int starsForLevel(int levelId) {
    return levelStars[levelId] ?? 0;
  }

  /// Returns updated progress after completing a level.
  PlayerProgress completeLevel({
    required int levelId,
    required int stars,
    required int coinsEarned,
  }) {
    assert(stars >= 0 && stars <= 3);

    final updatedStars = Map<int, int>.from(levelStars);

    // Keep the best score achieved for the level.
    final previousStars = updatedStars[levelId] ?? 0;

    if (stars > previousStars) {
      updatedStars[levelId] = stars;
    }

    final updatedCompleted =
        Set<int>.from(completedLevels)
          ..add(levelId);

    final nextUnlockedLevel = levelId >= 100
        ? highestUnlockedLevel
        : levelId + 1;

    final updatedHighestUnlocked =
        nextUnlockedLevel > highestUnlockedLevel
            ? nextUnlockedLevel
            : highestUnlockedLevel;

    return copyWith(
      highestUnlockedLevel: updatedHighestUnlocked,
      totalCoins: totalCoins + coinsEarned,
      levelStars: updatedStars,
      completedLevels: updatedCompleted,
    );
  }

  PlayerProgress addCoins(int amount) {
    return copyWith(
      totalCoins: totalCoins + amount,
    );
  }

  PlayerProgress copyWith({
    int? highestUnlockedLevel,
    int? totalCoins,
    Map<int, int>? levelStars,
    Set<int>? completedLevels,
  }) {
    return PlayerProgress(
      highestUnlockedLevel:
          highestUnlockedLevel ?? this.highestUnlockedLevel,
      totalCoins: totalCoins ?? this.totalCoins,
      levelStars: levelStars ?? this.levelStars,
      completedLevels:
          completedLevels ?? this.completedLevels,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'highestUnlockedLevel': highestUnlockedLevel,
      'totalCoins': totalCoins,
      'levelStars': levelStars.map(
        (key, value) => MapEntry(
          key.toString(),
          value,
        ),
      ),
      'completedLevels': completedLevels.toList(),
    };
  }

  factory PlayerProgress.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawStars =
        json['levelStars'] as Map<String, dynamic>? ?? {};

    final parsedStars = <int, int>{};

    for (final entry in rawStars.entries) {
      parsedStars[int.parse(entry.key)] =
          (entry.value as num).toInt();
    }

    final rawCompleted =
        json['completedLevels'] as List<dynamic>? ?? [];

    return PlayerProgress(
      highestUnlockedLevel:
          json['highestUnlockedLevel'] as int? ?? 1,
      totalCoins:
          json['totalCoins'] as int? ?? 0,
      levelStars: parsedStars,
      completedLevels: rawCompleted
          .map((value) => (value as num).toInt())
          .toSet(),
    );
  }
}
