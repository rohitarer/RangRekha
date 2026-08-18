/// Amount of automatic help shown to the player.
///
/// Difficulty should primarily come from understanding and reproducing
/// the Rangoli, not from making touch controls frustrating.
enum GameplayGuidance {
  strong,
  moderate,
  limited,
  minimal,
  none,
}

/// Central gameplay and campaign tuning values for RangRekha.
///
/// Keep numbers that affect game behavior here instead of scattering
/// magic numbers throughout screens, controllers and systems.
abstract final class GameConstants {
  // ---------------------------------------------------------------------------
  // Campaign
  // ---------------------------------------------------------------------------

  static const int totalLevels = 100;

  static const int firstLevel = 1;
  static const int finalLevel = 100;

  static const int maxStarsPerLevel = 3;

  static const int maximumCampaignStars =
      totalLevels * maxStarsPerLevel;

  // ---------------------------------------------------------------------------
  // Difficulty sections
  // ---------------------------------------------------------------------------

  static const int beginnerStart = 1;
  static const int beginnerEnd = 20;

  static const int easyStart = 21;
  static const int easyEnd = 40;

  static const int mediumStart = 41;
  static const int mediumEnd = 60;

  static const int hardStart = 61;
  static const int hardEnd = 80;

  static const int masterStart = 81;
  static const int masterEnd = 100;

  static const String beginnerLabel =
      'Beginner';

  static const String easyLabel =
      'Easy';

  static const String mediumLabel =
      'Medium';

  static const String hardLabel =
      'Hard';

  static const String masterLabel =
      'Master';

  // ---------------------------------------------------------------------------
  // Difficulty - player guidance
  // ---------------------------------------------------------------------------

  /// Beginner:
  /// Strong automatic guidance.
  ///
  /// - valid starting dots may be highlighted
  /// - next valid dot may be highlighted while drawing
  static const GameplayGuidance beginnerGuidance =
      GameplayGuidance.strong;

  /// Easy:
  /// Starting guidance remains visible and the next dot can still
  /// be shown while the player is drawing.
  static const GameplayGuidance easyGuidance =
      GameplayGuidance.moderate;

  /// Medium:
  /// Show where a path can begin, but stop automatically showing
  /// every next dot.
  static const GameplayGuidance mediumGuidance =
      GameplayGuidance.limited;

  /// Hard:
  /// Only very subtle start guidance.
  static const GameplayGuidance hardGuidance =
      GameplayGuidance.minimal;

  /// Master:
  /// No automatic path guidance.
  ///
  /// Explicit rewarded hints still remain available.
  static const GameplayGuidance masterGuidance =
      GameplayGuidance.none;

  /// Visual strength of automatically highlighted dots.
  static const double beginnerGuidanceOpacity =
      1.0;

  static const double easyGuidanceOpacity =
      0.82;

  static const double mediumGuidanceOpacity =
      0.62;

  static const double hardGuidanceOpacity =
      0.34;

  static const double masterGuidanceOpacity =
      0.0;

  // ---------------------------------------------------------------------------
  // Board
  // ---------------------------------------------------------------------------

  /// Minimum supported board grid.
  static const int minimumGridSize = 3;

  /// Largest regular campaign board currently supported.
  static const int maximumGridSize = 10;

  /// Normalized padding used around generated dot grids.
  static const double defaultGridPadding =
      0.10;

  /// Smallest allowed normalized coordinate.
  static const double normalizedMinimum =
      0.0;

  /// Largest allowed normalized coordinate.
  static const double normalizedMaximum =
      1.0;

  // ---------------------------------------------------------------------------
  // Drawing
  // ---------------------------------------------------------------------------

  /// Finger movement smaller than this can be ignored when
  /// collecting visual stroke points.
  static const double minimumStrokePointDistance =
      1.5;

  /// Base magnetic snapping radius relative to the
  /// shortest side of the board.
  ///
  /// Difficulty-specific multipliers are applied separately.
  static const double snapRadiusFactor =
      0.06;

  /// Minimum magnetic touch radius in logical pixels.
  static const double minimumSnapRadius =
      16.0;

  /// Maximum magnetic touch radius in logical pixels.
  static const double maximumSnapRadius =
      32.0;

  /// Base validation corridor around the intended path.
  ///
  /// Difficulty-specific multipliers are applied separately.
  static const double pathToleranceRadius =
      20.0;

  // ---------------------------------------------------------------------------
  // Difficulty - drawing forgiveness
  // ---------------------------------------------------------------------------

  /// Beginner should feel highly forgiving.
  static const double beginnerSnapMultiplier =
      1.20;

  static const double easySnapMultiplier =
      1.10;

  static const double mediumSnapMultiplier =
      1.00;

  static const double hardSnapMultiplier =
      0.95;

  /// Master is tighter, but intentionally not pixel-perfect.
  static const double masterSnapMultiplier =
      0.90;

  /// Geometry corridor multiplier.
  ///
  /// This affects how closely the finger stroke needs to follow
  /// the expected Rangoli line.
  static const double beginnerPathToleranceMultiplier =
      1.25;

  static const double easyPathToleranceMultiplier =
      1.15;

  static const double mediumPathToleranceMultiplier =
      1.00;

  static const double hardPathToleranceMultiplier =
      0.92;

  static const double masterPathToleranceMultiplier =
      0.85;

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

  /// Minimum number of snapped dots needed before a stroke
  /// can represent a path.
  static const int minimumDotsPerPath = 2;

  /// Invalid strokes remove only the current attempt.
  static const bool preserveCompletedPathsOnMistake =
      true;

  /// Open Rangoli paths can be drawn in either direction.
  static const bool allowReverseOpenPaths =
      true;

  /// Closed paths may start from any dot in the loop.
  static const bool allowRotatedClosedPaths =
      true;

  // ---------------------------------------------------------------------------
  // Scoring
  // ---------------------------------------------------------------------------

  static const int maximumScore = 100;

  static const int mistakePenalty = 8;

  static const int hintPenalty = 18;

  static const int threeStarThreshold = 85;

  static const int twoStarThreshold = 60;

  static const int minimumStarsOnCompletion = 1;

  // ---------------------------------------------------------------------------
  // Rewards
  // ---------------------------------------------------------------------------

  /// Default reward when a level does not specify its own value.
  static const int defaultLevelRewardCoins = 10;

  /// Coins are only awarded for the first successful completion
  /// of a campaign level.
  static const bool rewardCoinsOnReplay = false;

  // ---------------------------------------------------------------------------
  // Hints
  // ---------------------------------------------------------------------------

  /// Number of unfinished paths revealed by one standard hint.
  static const int hintPathRevealCount = 1;

  /// Hints are intended to be rewarded-ad actions once AdMob
  /// is implemented.
  static const bool rewardedHintsEnabled = true;

  // ---------------------------------------------------------------------------
  // Animation timings
  // ---------------------------------------------------------------------------

  static const Duration fastAnimation =
      Duration(
    milliseconds: 160,
  );

  static const Duration normalAnimation =
      Duration(
    milliseconds: 280,
  );

  static const Duration slowAnimation =
      Duration(
    milliseconds: 450,
  );

  static const Duration levelCompleteAnimation =
      Duration(
    milliseconds: 650,
  );

  // ---------------------------------------------------------------------------
  // Campaign helpers
  // ---------------------------------------------------------------------------

  static bool isValidLevel(
    int level,
  ) {
    return level >= firstLevel &&
        level <= finalLevel;
  }

  static bool isFinalLevel(
    int level,
  ) {
    return level == finalLevel;
  }

  /// Returns a safe campaign level.
  ///
  /// Useful for gameplay tuning functions so accidental out-of-range
  /// values cannot produce strange difficulty behavior.
  static int clampLevel(
    int level,
  ) {
    return level
        .clamp(
          firstLevel,
          finalLevel,
        )
        .toInt();
  }

  /// Overall campaign progression from 0.0 at Level 1
  /// to 1.0 at Level 100.
  static double campaignDifficultyProgress(
    int level,
  ) {
    final safeLevel =
        clampLevel(
      level,
    );

    return (safeLevel - firstLevel) /
        (finalLevel - firstLevel);
  }

  /// Progress within the current 20-level difficulty section.
  ///
  /// Example:
  /// Level 41 -> 0.0
  /// Level 60 -> 1.0
  static double difficultySectionProgress(
    int level,
  ) {
    final safeLevel =
        clampLevel(
      level,
    );

    final int sectionStart;
    final int sectionEnd;

    if (safeLevel <= beginnerEnd) {
      sectionStart =
          beginnerStart;
      sectionEnd =
          beginnerEnd;
    } else if (safeLevel <= easyEnd) {
      sectionStart =
          easyStart;
      sectionEnd =
          easyEnd;
    } else if (safeLevel <= mediumEnd) {
      sectionStart =
          mediumStart;
      sectionEnd =
          mediumEnd;
    } else if (safeLevel <= hardEnd) {
      sectionStart =
          hardStart;
      sectionEnd =
          hardEnd;
    } else {
      sectionStart =
          masterStart;
      sectionEnd =
          masterEnd;
    }

    return (safeLevel - sectionStart) /
        (sectionEnd - sectionStart);
  }

  static String difficultyLabelForLevel(
    int level,
  ) {
    final safeLevel =
        clampLevel(
      level,
    );

    if (safeLevel <= beginnerEnd) {
      return beginnerLabel;
    }

    if (safeLevel <= easyEnd) {
      return easyLabel;
    }

    if (safeLevel <= mediumEnd) {
      return mediumLabel;
    }

    if (safeLevel <= hardEnd) {
      return hardLabel;
    }

    return masterLabel;
  }

  static String difficultyRangeForLevel(
    int level,
  ) {
    final safeLevel =
        clampLevel(
      level,
    );

    if (safeLevel <= beginnerEnd) {
      return '$beginnerStart–$beginnerEnd';
    }

    if (safeLevel <= easyEnd) {
      return '$easyStart–$easyEnd';
    }

    if (safeLevel <= mediumEnd) {
      return '$mediumStart–$mediumEnd';
    }

    if (safeLevel <= hardEnd) {
      return '$hardStart–$hardEnd';
    }

    return '$masterStart–$masterEnd';
  }

  // ---------------------------------------------------------------------------
  // Difficulty helpers - guidance
  // ---------------------------------------------------------------------------

  static GameplayGuidance guidanceForLevel(
    int level,
  ) {
    final safeLevel =
        clampLevel(
      level,
    );

    if (safeLevel <= beginnerEnd) {
      return beginnerGuidance;
    }

    if (safeLevel <= easyEnd) {
      return easyGuidance;
    }

    if (safeLevel <= mediumEnd) {
      return mediumGuidance;
    }

    if (safeLevel <= hardEnd) {
      return hardGuidance;
    }

    return masterGuidance;
  }

  /// Whether untouched valid starting dots may be visually indicated.
  static bool showAutomaticStartGuidance(
    int level,
  ) {
    return switch (
        guidanceForLevel(level)) {
      GameplayGuidance.strong =>
        true,
      GameplayGuidance.moderate =>
        true,
      GameplayGuidance.limited =>
        true,
      GameplayGuidance.minimal =>
        true,
      GameplayGuidance.none =>
        false,
    };
  }

  /// Whether the game should automatically reveal a valid next dot
  /// after the player begins drawing.
  ///
  /// Only Beginner and Easy receive this assistance.
  static bool showAutomaticNextDotGuidance(
    int level,
  ) {
    return switch (
        guidanceForLevel(level)) {
      GameplayGuidance.strong =>
        true,
      GameplayGuidance.moderate =>
        true,
      GameplayGuidance.limited =>
        false,
      GameplayGuidance.minimal =>
        false,
      GameplayGuidance.none =>
        false,
    };
  }

  /// Beginner can show guidance before the first finger-down.
  ///
  /// Easy still shows valid starts, but its stronger route guidance
  /// should only become relevant once drawing begins.
  static bool showStrongIdleGuidance(
    int level,
  ) {
    return guidanceForLevel(level) ==
        GameplayGuidance.strong;
  }

  static double guidanceOpacityForLevel(
    int level,
  ) {
    return switch (
        guidanceForLevel(level)) {
      GameplayGuidance.strong =>
        beginnerGuidanceOpacity,
      GameplayGuidance.moderate =>
        easyGuidanceOpacity,
      GameplayGuidance.limited =>
        mediumGuidanceOpacity,
      GameplayGuidance.minimal =>
        hardGuidanceOpacity,
      GameplayGuidance.none =>
        masterGuidanceOpacity,
    };
  }

  // ---------------------------------------------------------------------------
  // Difficulty helpers - snapping
  // ---------------------------------------------------------------------------

  static double snapRadiusMultiplierForLevel(
    int level,
  ) {
    final safeLevel =
        clampLevel(
      level,
    );

    if (safeLevel <= beginnerEnd) {
      return beginnerSnapMultiplier;
    }

    if (safeLevel <= easyEnd) {
      return easySnapMultiplier;
    }

    if (safeLevel <= mediumEnd) {
      return mediumSnapMultiplier;
    }

    if (safeLevel <= hardEnd) {
      return hardSnapMultiplier;
    }

    return masterSnapMultiplier;
  }

  /// Calculates the difficulty-adjusted snap radius.
  ///
  /// The normal board-derived radius should be passed as [baseRadius].
  static double adjustedSnapRadius(
    int level,
    double baseRadius,
  ) {
    final adjusted =
        baseRadius *
        snapRadiusMultiplierForLevel(
          level,
        );

    return adjusted
        .clamp(
          minimumSnapRadius,
          maximumSnapRadius,
        )
        .toDouble();
  }

  // ---------------------------------------------------------------------------
  // Difficulty helpers - path geometry
  // ---------------------------------------------------------------------------

  static double pathToleranceMultiplierForLevel(
    int level,
  ) {
    final safeLevel =
        clampLevel(
      level,
    );

    if (safeLevel <= beginnerEnd) {
      return beginnerPathToleranceMultiplier;
    }

    if (safeLevel <= easyEnd) {
      return easyPathToleranceMultiplier;
    }

    if (safeLevel <= mediumEnd) {
      return mediumPathToleranceMultiplier;
    }

    if (safeLevel <= hardEnd) {
      return hardPathToleranceMultiplier;
    }

    return masterPathToleranceMultiplier;
  }

  /// Geometry tolerance to use when validating a level.
  static double pathToleranceForLevel(
    int level,
  ) {
    return pathToleranceRadius *
        pathToleranceMultiplierForLevel(
          level,
        );
  }
}