import 'dart:async';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';

import '../core/services/audio_service.dart';
import '../core/services/haptic_service.dart';
import '../models/rangoli_level.dart';
import 'components/rangoli_board.dart';
import 'controllers/level_controller.dart';
import 'systems/path_validation_system.dart';

typedef RangoliGameDotSnappedCallback = void Function(
  int dotId,
);

typedef RangoliGameStrokeFinishedCallback = void Function(
  PathValidationResult result,
);

typedef RangoliGameLevelCompletedCallback = void Function();

/// World containing the playable Rangoli board.
class RangoliWorld extends World {
  RangoliWorld({
    required this.level,
    required this.levelController,
  });

  final RangoliLevel level;

  final LevelController levelController;
}

/// Root Flame game for one RangRekha level.
///
/// Responsibilities:
/// - own/configure the Flame world and camera
/// - mount RangoliBoard
/// - connect board interaction feedback
/// - trigger audio and haptics
/// - expose hint/restart controls
/// - forward gameplay events to GameplayScreen
///
/// Actual path validation remains inside:
///
/// DrawingController
///     ↓
/// ValidationController
///     ↓
/// PathValidationSystem
class RangoliGame extends FlameGame<RangoliWorld> {
  factory RangoliGame({
    required RangoliLevel level,
    LevelController? levelController,
    RangoliGameDotSnappedCallback? onDotSnapped,
    RangoliGameStrokeFinishedCallback? onStrokeFinished,
    RangoliGameLevelCompletedCallback? onLevelCompleted,
  }) {
    final controller =
        levelController ??
        LevelController(
          level: level,
        );

    return RangoliGame._(
      level: level,
      levelController: controller,
      ownsLevelController:
          levelController == null,
      onDotSnapped:
          onDotSnapped,
      onStrokeFinished:
          onStrokeFinished,
      onLevelCompleted:
          onLevelCompleted,
    );
  }

  RangoliGame._({
    required RangoliLevel level,
    required this.levelController,
    required bool ownsLevelController,
    this.onDotSnapped,
    this.onStrokeFinished,
    this.onLevelCompleted,
  })  : _ownsLevelController =
            ownsLevelController,
        super(
          world: RangoliWorld(
            level: level,
            levelController:
                levelController,
          ),
        );

  /// Logical size used by the actual Rangoli board.
  ///
  /// Flame's camera scales this logical board to whatever
  /// physical size GameWidget receives.
  static const double _logicalBoardSize =
      360.0;

  /// Slightly larger than the board so effects near the edges
  /// have some breathing room.
  static const double _logicalViewportSize =
      392.0;

  final bool _ownsLevelController;

  final LevelController levelController;

  final RangoliGameDotSnappedCallback?
      onDotSnapped;

  final RangoliGameStrokeFinishedCallback?
      onStrokeFinished;

  final RangoliGameLevelCompletedCallback?
      onLevelCompleted;

  RangoliBoard? _board;

  RangoliBoard? get board =>
      _board;

  RangoliLevel get level =>
      levelController.level;

  bool get isLevelComplete =>
      levelController.isLevelComplete;

  double get progress =>
      levelController.progress;

  int get mistakes =>
      levelController.mistakes;

  int get hintsUsed =>
      levelController.hintsUsed;

  int get estimatedStars =>
      levelController.estimatedStars;

  int get estimatedScore =>
      levelController.estimatedScore;

  bool get canUseHint =>
      levelController.canUseHint;

  int? get nextHintPathId =>
      levelController.nextHintPathId;

  List<int> get nextHintDotIds =>
      levelController.nextHintDotIds;

  /// Keep the GameWidget background transparent so the
  /// Flutter GameplayScreen can own the surrounding UI.
  @override
  Color backgroundColor() {
    return const Color(
      0x00000000,
    );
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
      ..anchor =
          Anchor.center
      ..position =
          Vector2.zero()
      ..visibleGameSize =
          Vector2.all(
        _logicalViewportSize,
      );
  }

  Future<void> _createBoard() async {
    final halfBoard =
        _logicalBoardSize / 2;

    final component =
        RangoliBoard(
      level: level,
      drawingController:
          levelController
              .drawingController,
      boardSize: const Size(
        _logicalBoardSize,
        _logicalBoardSize,
      ),

      /// Camera looks at world position (0, 0).
      /// Since RangoliBoard uses Anchor.topLeft, move the
      /// board half its width/height so its center becomes 0,0.
      position: Vector2(
        -halfBoard,
        -halfBoard,
      ),
      onDotSnapped:
          _handleDotSnapped,
      onStrokeFinished:
          _handleStrokeFinished,
      onLevelCompleted:
          _handleLevelCompleted,
    );

    _board = component;

    await world.add(
      component,
    );
  }

  /// Called by RangoliBoard every time snapping reaches a
  /// new legal dot.
  void _handleDotSnapped(
    int dotId,
  ) {
    unawaited(
      AudioService.instance.snap(),
    );

    unawaited(
      HapticService.instance.snap(),
    );

    onDotSnapped?.call(
      dotId,
    );
  }

  /// Called after the player releases a stroke.
  void _handleStrokeFinished(
    PathValidationResult result,
  ) {
    if (result.isValid) {
      /// Don't play both path-complete and level-complete
      /// feedback on the final path.
      if (!levelController
          .isLevelComplete) {
        unawaited(
          AudioService.instance
              .pathComplete(),
        );

        unawaited(
          HapticService.instance
              .pathComplete(),
        );
      }
    } else if (result.isInvalid ||
        result.isIncomplete) {
      unawaited(
        AudioService.instance
            .mistake(),
      );

      unawaited(
        HapticService.instance
            .mistake(),
      );
    }

    /// Re-drawing an already completed path intentionally
    /// produces no error feedback.

    onStrokeFinished?.call(
      result,
    );
  }

  /// Called once when every required path has been completed.
  void _handleLevelCompleted() {
    unawaited(
      AudioService.instance
          .levelComplete(),
    );

    unawaited(
      HapticService.instance
          .levelComplete(),
    );

    onLevelCompleted?.call();
  }

  /// Reveals the next unfinished Rangoli path as a hint.
  ///
  /// Call this only after the future rewarded-ad flow has
  /// successfully granted the hint.
  ///
  /// Returns false when no hint can currently be used.
  bool revealNextHint() {
    if (!levelController
        .registerHintUsed()) {
      return false;
    }

    _board?.showNextPathHint();

    return true;
  }

  /// Removes the currently displayed hint.
  void clearHint() {
    _board?.clearHint();
  }

  /// Cancels only the active unfinished finger stroke.
  void cancelCurrentStroke() {
    _board?.cancelCurrentStroke();
  }

  /// Completely restarts the current attempt.
  ///
  /// LevelController resets session information such as
  /// hints and scoring.
  ///
  /// RangoliBoard resets its visual state and effects.
  void restartLevel() {
    levelController.restartLevel();

    /// RangoliBoard.restartLevel() also resets its
    /// DrawingController. That operation is idempotent and is
    /// intentionally repeated here so board-only visual state,
    /// hints and temporary effects are cleared as well.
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

  @override
  void onDispose() {
    if (_ownsLevelController) {
      levelController.dispose();
    }

    super.onDispose();
  }
}