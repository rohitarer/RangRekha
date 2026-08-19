import 'package:flutter/foundation.dart';

import '../../data/level_repository.dart';
import '../../models/rangoli_level.dart';
import '../systems/scoring_system.dart';
import 'drawing_controller.dart';

/// Final session result produced when a Rangoli level is completed.
///
/// Persistence is intentionally handled elsewhere by ProgressController.
/// This class only describes what happened during the current play session.
class LevelCompletionResult {
  const LevelCompletionResult({
    required this.levelId,
    required this.stars,
    required this.score,
    required this.mistakes,
    required this.hintsUsed,
    required this.coinsEarned,
    required this.isFirstCompletion,
  });

  final int levelId;
  final int stars;
  final int score;
  final int mistakes;
  final int hintsUsed;
  final int coinsEarned;
  final bool isFirstCompletion;

  bool get isPerfect => stars == 3 && mistakes == 0 && hintsUsed == 0;

  bool get earnedCoins => coinsEarned > 0;
}

/// Owns the lifecycle of one playable Rangoli level.
///
/// Responsibilities:
/// - expose the current RangoliLevel
/// - own DrawingController
/// - track hints used during this attempt
/// - expose mistakes and drawing progress
/// - calculate live score/stars
/// - create the final completion result
/// - restart the level session
/// - resolve the next campaign level
///
/// It does NOT persist campaign progress.
/// ProgressController remains responsible for:
/// - unlocking levels
/// - storing stars
/// - storing coins
/// - saving completed levels
class LevelController extends ChangeNotifier {
  LevelController({
    required RangoliLevel level,
    LevelRepository? levelRepository,
  }) : _level = level,
       _levelRepository = levelRepository ?? LevelRepository.instance,
       _drawingController = DrawingController(level: level) {
    _drawingController.addListener(_onDrawingChanged);
  }

  /// Convenience constructor when only a level ID is known.
  factory LevelController.forLevelId(
    int levelId, {
    LevelRepository? levelRepository,
  }) {
    final repository = levelRepository ?? LevelRepository.instance;

    return LevelController(
      level: repository.requireLevel(levelId),
      levelRepository: repository,
    );
  }

  final RangoliLevel _level;
  final LevelRepository _levelRepository;
  final DrawingController _drawingController;

  static const int _baseScore = 100;
  static const int _mistakePenalty = 4;
  static const int _hintPenalty = 8;
  static const int _threeStarMinimumScore = 85;
  static const int _twoStarMinimumScore = 60;

  int _hintsUsed = 0;

  LevelCompletionResult? _completionResult;

  bool _completionHandled = false;

  RangoliLevel get level => _level;

  DrawingController get drawingController => _drawingController;

  int get levelId => _level.id;

  int get hintsUsed => _hintsUsed;

  int get mistakes => _drawingController.mistakes;

  int get completedPathCount => _drawingController.completedPathCount;

  int get totalPathCount => _drawingController.totalPathCount;

  double get progress => _drawingController.progress;

  bool get isDrawing => _drawingController.isDrawing;

  bool get isLevelComplete => _drawingController.isLevelComplete;

  bool get completionHandled => _completionHandled;

  LevelCompletionResult? get completionResult => _completionResult;

  /// Current score estimate while the player is still drawing.
  int get estimatedScore => currentScore.score;

  /// Current star estimate while the player is still drawing.
  int get estimatedStars => currentScore.stars;

  /// Full current scoring calculation.
  LevelScore get currentScore => _calculateCurrentScore();

  /// True while there is still an unfinished path that a
  /// hint could reveal.
  bool get canUseHint =>
      !isLevelComplete && _drawingController.nextIncompletePathId != null;

  /// Path ID that the next hint should target.
  int? get nextHintPathId => _drawingController.nextIncompletePathId;

  /// Dot IDs belonging to the next hint path.
  List<int> get nextHintDotIds => _drawingController.nextHintDotIds;

  /// Next campaign level.
  ///
  /// Returns null on Level 100.
  RangoliLevel? get nextLevel => _levelRepository.nextLevel(_level.id);

  bool get hasNextLevel => nextLevel != null;

  /// Records one successfully granted hint.
  ///
  /// Call this only after the rewarded-ad/hint action
  /// actually succeeds.
  bool registerHintUsed() {
    if (!canUseHint || _completionHandled) {
      return false;
    }

    _hintsUsed++;

    notifyListeners();

    return true;
  }

  /// Builds and stores the final session result.
  ///
  /// This should only be called after every Rangoli path
  /// has been validated.
  ///
  /// [isFirstCompletion] is supplied by ProgressController,
  /// because only persisted campaign state knows whether
  /// this level has been completed before.
  LevelCompletionResult? completeLevel({required bool isFirstCompletion}) {
    if (!isLevelComplete) {
      return null;
    }

    if (_completionHandled && _completionResult != null) {
      return _completionResult;
    }

    final score = currentScore;

    final coinsEarned = isFirstCompletion ? _level.rewardCoins : 0;

    final result = LevelCompletionResult(
      levelId: _level.id,
      stars: score.stars,
      score: score.score,
      mistakes: score.mistakes,
      hintsUsed: score.hintsUsed,
      coinsEarned: coinsEarned,
      isFirstCompletion: isFirstCompletion,
    );

    _completionResult = result;
    _completionHandled = true;

    notifyListeners();

    return result;
  }

  /// Restarts the entire current level attempt.
  ///
  /// This clears:
  /// - drawing
  /// - validated paths
  /// - mistakes
  /// - hints used
  /// - completion result
  void restartLevel() {
    _drawingController.restartLevel();

    _hintsUsed = 0;
    _completionResult = null;
    _completionHandled = false;

    notifyListeners();
  }

  /// Clears completion handling without resetting the drawing.
  ///
  /// Mainly useful during UI/navigation recovery.
  void resetCompletionState() {
    if (!_completionHandled && _completionResult == null) {
      return;
    }

    _completionHandled = false;
    _completionResult = null;

    notifyListeners();
  }

  void _onDrawingChanged() {
    notifyListeners();
  }

  LevelScore _calculateCurrentScore() {
    final score = _calculateScore();

    return LevelScore(
      stars: _calculateStars(score),
      score: score,
      mistakes: mistakes,
      hintsUsed: _hintsUsed,
    );
  }

  int _calculateScore() {
    return (_baseScore -
            (mistakes * _mistakePenalty) -
            (_hintsUsed * _hintPenalty))
        .clamp(0, _baseScore)
        .toInt();
  }

  int _calculateStars(int score) {
    if (score >= _threeStarMinimumScore) {
      return 3;
    }

    if (score >= _twoStarMinimumScore) {
      return 2;
    }

    return 1;
  }

  @override
  void dispose() {
    _drawingController.removeListener(_onDrawingChanged);

    _drawingController.dispose();

    super.dispose();
  }
}
