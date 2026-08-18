import '../../core/constants/game_constants.dart';

/// Result calculated when a Rangoli level is completed.
class LevelScore {
  const LevelScore({
    required this.stars,
    required this.score,
    required this.mistakes,
    required this.hintsUsed,
  });

  final int stars;

  /// Internal score from 0–100.
  final int score;

  final int mistakes;
  final int hintsUsed;

  bool get isPerfect =>
      stars == GameConstants.maxStarsPerLevel &&
      score == GameConstants.maximumScore &&
      mistakes == 0 &&
      hintsUsed == 0;

  bool get isThreeStar =>
      stars == GameConstants.maxStarsPerLevel;

  bool get isTwoStar =>
      stars == 2;

  bool get isOneStar =>
      stars == GameConstants.minimumStarsOnCompletion;
}

/// Calculates completion quality for a Rangoli level.
///
/// Drawing correctness is handled elsewhere.
/// This system only converts mistakes and hints into a final
/// score and star rating.
abstract final class ScoringSystem {
  /// Calculates the player's final result.
  ///
  /// Completing a level always earns at least one star.
  static LevelScore calculate({
    required int mistakes,
    required int hintsUsed,
  }) {
    final safeMistakes =
        mistakes < 0 ? 0 : mistakes;

    final safeHints =
        hintsUsed < 0 ? 0 : hintsUsed;

    var score =
        GameConstants.maximumScore;

    score -=
        safeMistakes *
        GameConstants.mistakePenalty;

    score -=
        safeHints *
        GameConstants.hintPenalty;

    final finalScore = score
        .clamp(
          0,
          GameConstants.maximumScore,
        )
        .toInt();

    final stars =
        _starsForScore(
      finalScore,
    );

    return LevelScore(
      stars: stars,
      score: finalScore,
      mistakes: safeMistakes,
      hintsUsed: safeHints,
    );
  }

  static int _starsForScore(
    int score,
  ) {
    if (score >=
        GameConstants.threeStarThreshold) {
      return GameConstants.maxStarsPerLevel;
    }

    if (score >=
        GameConstants.twoStarThreshold) {
      return 2;
    }

    return GameConstants.minimumStarsOnCompletion;
  }

  /// Useful for showing a live star estimate before completion.
  static int estimatedStars({
    required int mistakes,
    required int hintsUsed,
  }) {
    return calculate(
      mistakes: mistakes,
      hintsUsed: hintsUsed,
    ).stars;
  }

  /// Returns the player's current score before level completion.
  static int estimatedScore({
    required int mistakes,
    required int hintsUsed,
  }) {
    return calculate(
      mistakes: mistakes,
      hintsUsed: hintsUsed,
    ).score;
  }

  /// Returns how many mistakes can still be made while keeping
  /// the current star target.
  ///
  /// This ignores any future hint usage.
  static int remainingMistakesForThreeStars({
    required int mistakes,
    required int hintsUsed,
  }) {
    final currentScore =
        estimatedScore(
      mistakes: mistakes,
      hintsUsed: hintsUsed,
    );

    if (currentScore <
        GameConstants.threeStarThreshold) {
      return 0;
    }

    final sparePoints =
        currentScore -
        GameConstants.threeStarThreshold;

    return sparePoints ~/
        GameConstants.mistakePenalty;
  }
}