import 'dart:async';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';

import '../core/services/audio_service.dart';
import '../core/services/haptic_service.dart';
import '../models/rangoli_fill_region.dart';
import '../models/rangoli_level.dart';
import 'components/rangoli_board.dart';
import 'controllers/coloring_controller.dart';
import 'controllers/level_controller.dart';
import 'systems/path_validation_system.dart';

typedef RangoliGameDotSnappedCallback = void Function(int dotId);

typedef RangoliGameStrokeFinishedCallback =
    void Function(PathValidationResult result);

typedef RangoliGameFillFinishedCallback =
    void Function(RangoliFillRegion region, ColoringFillResult result);

typedef RangoliGameLevelCompletedCallback = void Function();

/// World containing the playable Rangoli board.
class RangoliWorld extends World {
  RangoliWorld({
    required this.level,
    required this.levelController,
    required this.coloringController,
  });

  final RangoliLevel level;

  final LevelController levelController;

  final ColoringController coloringController;
}

/// Root Flame game for one RangRekha level.
///
/// Responsibilities:
/// - own/configure the Flame world and camera
/// - mount RangoliBoard
/// - connect drawing and coloring controllers
/// - connect board interaction feedback
/// - trigger audio and haptics
/// - expose hint/restart controls
/// - expose overall drawing + coloring progress
/// - forward gameplay events to GameplayScreen
///
/// Drawing validation remains inside:
///
/// DrawingController
///     ↓
/// ValidationController
///     ↓
/// PathValidationSystem
///
/// Coloring state remains inside:
///
/// ColoringController
///     ↓
/// RangoliFillComponent
class RangoliGame extends FlameGame<RangoliWorld> {
  factory RangoliGame({
    required RangoliLevel level,
    LevelController? levelController,
    ColoringController? coloringController,
    RangoliGameDotSnappedCallback? onDotSnapped,
    RangoliGameStrokeFinishedCallback? onStrokeFinished,
    RangoliGameFillFinishedCallback? onFillFinished,
    RangoliGameLevelCompletedCallback? onLevelCompleted,
  }) {
    assert(
      levelController == null || levelController.level.id == level.id,
      'LevelController level does not match RangoliGame level.',
    );

    assert(
      coloringController == null || coloringController.level.id == level.id,
      'ColoringController level does not match RangoliGame level.',
    );

    final resolvedLevelController =
        levelController ?? LevelController(level: level);

    final resolvedColoringController =
        coloringController ?? ColoringController(level: level);

    return RangoliGame._(
      level: level,
      levelController: resolvedLevelController,
      coloringController: resolvedColoringController,
      ownsLevelController: levelController == null,
      ownsColoringController: coloringController == null,
      onDotSnapped: onDotSnapped,
      onStrokeFinished: onStrokeFinished,
      onFillFinished: onFillFinished,
      onLevelCompleted: onLevelCompleted,
    );
  }

  RangoliGame._({
    required RangoliLevel level,
    required this.levelController,
    required this.coloringController,
    required bool ownsLevelController,
    required bool ownsColoringController,
    this.onDotSnapped,
    this.onStrokeFinished,
    this.onFillFinished,
    this.onLevelCompleted,
  }) : _ownsLevelController = ownsLevelController,
       _ownsColoringController = ownsColoringController,
       super(
         world: RangoliWorld(
           level: level,
           levelController: levelController,
           coloringController: coloringController,
         ),
       );

  /// Logical size used by the actual Rangoli board.
  ///
  /// Flame's camera scales this logical board to whatever
  /// physical size GameWidget receives.
  static const double _logicalBoardSize = 360.0;

  /// Slightly larger than the board so effects near the edges
  /// have some breathing room.
  static const double _logicalViewportSize = 392.0;

  final bool _ownsLevelController;

  final bool _ownsColoringController;

  final LevelController levelController;

  final ColoringController coloringController;

  final RangoliGameDotSnappedCallback? onDotSnapped;

  final RangoliGameStrokeFinishedCallback? onStrokeFinished;

  final RangoliGameFillFinishedCallback? onFillFinished;

  final RangoliGameLevelCompletedCallback? onLevelCompleted;

  RangoliBoard? _board;

  RangoliBoard? get board => _board;

  RangoliLevel get level => levelController.level;

  // ---------------------------------------------------------------------------
  // GAMEPLAY PHASE
  // ---------------------------------------------------------------------------

  /// Whether every required drawing path has been completed.
  bool get isDrawingComplete => levelController.isLevelComplete;

  /// Whether coloring requirements have been completed.
  ///
  /// Drawing-only legacy levels automatically return true.
  bool get isColoringComplete {
    if (!level.requiresColoring) {
      return true;
    }

    return coloringController.isComplete;
  }

  /// Overall level completion.
  ///
  /// A production colored Rangoli requires:
  ///
  /// drawing complete
  ///       +
  /// required fill regions correct
  bool get isLevelComplete => isDrawingComplete && isColoringComplete;

  bool get isColoringPhase =>
      isDrawingComplete &&
      level.requiresColoring &&
      !coloringController.isComplete;

  RangoliBoardPhase? get boardPhase => _board?.phase;

  // ---------------------------------------------------------------------------
  // PROGRESS
  // ---------------------------------------------------------------------------

  /// Combined drawing + coloring progress.
  ///
  /// Existing drawing-only levels behave exactly as before.
  double get progress {
    final totalPaths = levelController.totalPathCount;

    final completedPaths = levelController.completedPathCount;

    final totalFillRegions = level.requiredFillRegionCount;

    final completedFillRegions = coloringController.requiredCorrectRegionCount;

    final totalTasks = totalPaths + totalFillRegions;

    if (totalTasks <= 0) {
      return 1.0;
    }

    return ((completedPaths + completedFillRegions) / totalTasks).clamp(
      0.0,
      1.0,
    );
  }

  double get drawingProgress => levelController.progress;

  double get coloringProgress => coloringController.completionProgress;

  int get completedColorRegionCount =>
      coloringController.requiredCorrectRegionCount;

  int get remainingColorRegionCount =>
      coloringController.remainingRequiredRegionCount;

  // ---------------------------------------------------------------------------
  // SCORE / SESSION INFORMATION
  // ---------------------------------------------------------------------------

  /// Drawing mistakes currently tracked by LevelController.
  int get mistakes => levelController.mistakes;

  /// Coloring mistakes tracked separately by ColoringController.
  int get colorMistakes => coloringController.mistakeCount;

  /// Combined mistakes across both gameplay phases.
  int get totalMistakes => mistakes + colorMistakes;

  int get hintsUsed => levelController.hintsUsed;

  int get estimatedStars => levelController.estimatedStars;

  int get estimatedScore => levelController.estimatedScore;

  bool get canUseHint => !isDrawingComplete && levelController.canUseHint;

  int? get nextHintPathId => levelController.nextHintPathId;

  List<int> get nextHintDotIds => levelController.nextHintDotIds;

  // ---------------------------------------------------------------------------
  // COLORING
  // ---------------------------------------------------------------------------

  List<int> get availableColorValues => coloringController.availableColorValues;

  int? get selectedColorValue => coloringController.selectedColorValue;

  bool selectColor(int colorValue) {
    return coloringController.selectColor(colorValue);
  }

  int? colorForRegion(int regionId) {
    return coloringController.colorForRegion(regionId);
  }

  // ---------------------------------------------------------------------------
  // FLAME
  // ---------------------------------------------------------------------------

  /// Keep the GameWidget background transparent so the
  /// Flutter GameplayScreen can own the surrounding UI.
  @override
  Color backgroundColor() {
    return const Color(0x00000000);
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _configureCamera();

    await _createBoard();
  }

  /// Centers the logical board in Flame's camera and ensures
  /// the full board remains visible on different device sizes.
  void _configureCamera() {
    camera.viewfinder
      ..anchor = Anchor.center
      ..position = Vector2.zero()
      ..visibleGameSize = Vector2.all(_logicalViewportSize);
  }

  Future<void> _createBoard() async {
    final halfBoard = _logicalBoardSize / 2;

    final component = RangoliBoard(
      level: level,

      drawingController: levelController.drawingController,

      /// IMPORTANT:
      ///
      /// GameplayScreen, RangoliGame and RangoliBoard must all
      /// share this exact ColoringController instance.
      ///
      /// This means selecting a palette color in Flutter
      /// immediately affects Flame fill-region interactions.
      coloringController: coloringController,

      boardSize: const Size(_logicalBoardSize, _logicalBoardSize),

      /// Camera looks at world position (0, 0).
      ///
      /// Since RangoliBoard uses Anchor.topLeft, move the
      /// board half its width/height so its center becomes 0,0.
      position: Vector2(-halfBoard, -halfBoard),

      onDotSnapped: _handleDotSnapped,

      onStrokeFinished: _handleStrokeFinished,

      onFillResult: _handleFillFinished,

      onLevelCompleted: _handleLevelCompleted,
    );

    _board = component;

    await world.add(component);
  }

  // ---------------------------------------------------------------------------
  // DRAWING FEEDBACK
  // ---------------------------------------------------------------------------

  /// Called by RangoliBoard every time snapping reaches a
  /// new legal dot.
  void _handleDotSnapped(int dotId) {
    unawaited(AudioService.instance.snap());

    unawaited(HapticService.instance.snap());

    onDotSnapped?.call(dotId);
  }

  /// Called after the player releases a stroke.
  void _handleStrokeFinished(PathValidationResult result) {
    if (result.isValid) {
      /// When the final drawing path leads into a coloring
      /// phase, this is NOT yet the end of the level.
      ///
      /// Therefore path-complete feedback should still play.
      if (!isLevelComplete) {
        unawaited(AudioService.instance.pathComplete());

        unawaited(HapticService.instance.pathComplete());
      }
    } else if (result.isInvalid || result.isIncomplete) {
      unawaited(AudioService.instance.mistake());

      unawaited(HapticService.instance.mistake());
    }

    /// Re-drawing an already completed path intentionally
    /// produces no error feedback.

    onStrokeFinished?.call(result);
  }

  // ---------------------------------------------------------------------------
  // COLORING FEEDBACK
  // ---------------------------------------------------------------------------

  void _handleFillFinished(
    RangoliFillRegion region,
    ColoringFillResult result,
  ) {
    switch (result) {
      case ColoringFillResult.correct:

        /// Light confirmation rather than full path-complete
        /// feedback for every individual color region.
        unawaited(AudioService.instance.snap());

        unawaited(HapticService.instance.snap());

      case ColoringFillResult.incorrect:
        unawaited(AudioService.instance.mistake());

        unawaited(HapticService.instance.mistake());

      case ColoringFillResult.alreadyCorrect:
      case ColoringFillResult.noColorSelected:
      case ColoringFillResult.regionNotFound:
      case ColoringFillResult.coloringUnavailable:
      case ColoringFillResult.lockedByFillOrder:

        /// No global feedback required.
        ///
        /// The board/UI can provide specific visual feedback later.
        break;
    }

    onFillFinished?.call(region, result);
  }

  // ---------------------------------------------------------------------------
  // LEVEL COMPLETION
  // ---------------------------------------------------------------------------

  /// Called once by RangoliBoard only when the ENTIRE level is complete.
  ///
  /// For drawing-only levels:
  ///
  /// all paths complete
  ///     ↓
  /// completion
  ///
  /// For production colored levels:
  ///
  /// all paths complete
  ///     ↓
  /// coloring phase
  ///     ↓
  /// all required regions correct
  ///     ↓
  /// completion
  void _handleLevelCompleted() {
    if (!isLevelComplete) {
      return;
    }

    unawaited(AudioService.instance.levelComplete());

    unawaited(HapticService.instance.levelComplete());

    onLevelCompleted?.call();
  }

  // ---------------------------------------------------------------------------
  // HINTS
  // ---------------------------------------------------------------------------

  /// Reveals the next unfinished Rangoli drawing path as a hint.
  ///
  /// Drawing hints are intentionally unavailable during the
  /// coloring phase.
  ///
  /// Call this only after the future rewarded-ad flow has
  /// successfully granted the hint.
  ///
  /// Returns false when no hint can currently be used.
  bool revealNextHint() {
    if (isDrawingComplete) {
      return false;
    }

    if (!levelController.registerHintUsed()) {
      return false;
    }

    _board?.showNextPathHint();

    return true;
  }

  /// Removes the currently displayed drawing hint.
  void clearHint() {
    _board?.clearHint();
  }

  // ---------------------------------------------------------------------------
  // CONTROLS
  // ---------------------------------------------------------------------------

  /// Cancels only the active unfinished finger stroke.
  void cancelCurrentStroke() {
    _board?.cancelCurrentStroke();
  }

  /// Completely restarts the current attempt.
  ///
  /// Resets:
  /// - drawing
  /// - coloring
  /// - hints
  /// - scoring/session state
  /// - board effects
  void restartLevel() {
    levelController.restartLevel();

    coloringController.resetColoring();

    /// RangoliBoard.restartLevel() also resets its DrawingController
    /// and ColoringController.
    ///
    /// Those reset operations are intentionally idempotent because
    /// the board additionally owns visual state, temporary hints
    /// and effects that must be cleared.
    _board?.restartLevel();
  }

  void pauseGameplay() {
    if (!paused) {
      pauseEngine();
    }
  }

  void resumeGameplay() {
    if (paused) {
      resumeEngine();
    }
  }

  // ---------------------------------------------------------------------------
  // DISPOSAL
  // ---------------------------------------------------------------------------

  @override
  void onDispose() {
    if (_ownsLevelController) {
      levelController.dispose();
    }

    if (_ownsColoringController) {
      coloringController.dispose();
    }

    super.onDispose();
  }
}
