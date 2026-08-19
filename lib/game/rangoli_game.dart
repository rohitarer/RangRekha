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

typedef RangoliGameDotSnappedCallback = void Function(
  int dotId,
);

typedef RangoliGameStrokeFinishedCallback = void Function(
  PathValidationResult result,
);

typedef RangoliGameFillFinishedCallback = void Function(
  RangoliFillRegion region,
  ColoringFillResult result,
);

typedef RangoliGameLevelCompletedCallback = void Function();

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
      levelController == null ||
          levelController.level.id == level.id,
      'LevelController level does not match RangoliGame level.',
    );

    assert(
      coloringController == null ||
          coloringController.level.id == level.id,
      'ColoringController level does not match RangoliGame level.',
    );

    final resolvedLevelController =
        levelController ??
        LevelController(
          level: level,
        );

    final resolvedColoringController =
        coloringController ??
        ColoringController(
          level: level,
        );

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

  static const double _logicalBoardSize = 360.0;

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

  bool _submissionFeedbackPlayed = false;

  RangoliBoard? get board => _board;

  RangoliLevel get level => levelController.level;

  bool get isDrawingComplete =>
      levelController.isLevelComplete;

  bool get isColoringComplete {
    if (!level.requiresColoring) {
      return true;
    }

    return coloringController.isComplete;
  }

  bool get isLevelComplete =>
      isDrawingComplete &&
      isColoringComplete;

  bool get isColoringPhase =>
      isDrawingComplete &&
      level.requiresColoring &&
      !coloringController.isComplete;

  bool get isReadyToSubmit =>
      isLevelComplete;

  RangoliBoardPhase? get boardPhase =>
      _board?.phase;

  double get progress {
    final totalPaths =
        levelController.totalPathCount;

    final completedPaths =
        levelController.completedPathCount;

    final totalFillRegions =
        level.requiredFillRegionCount;

    final completedFillRegions =
        coloringController
            .requiredCorrectRegionCount;

    final totalTasks =
        totalPaths +
        totalFillRegions;

    if (totalTasks <= 0) {
      return 1.0;
    }

    return ((completedPaths +
                completedFillRegions) /
            totalTasks)
        .clamp(
          0.0,
          1.0,
        );
  }

  double get drawingProgress =>
      levelController.progress;

  double get coloringProgress =>
      coloringController.completionProgress;

  int get completedColorRegionCount =>
      coloringController
          .requiredCorrectRegionCount;

  int get remainingColorRegionCount =>
      coloringController
          .remainingRequiredRegionCount;

  int get mistakes =>
      levelController.mistakes;

  int get colorMistakes =>
      coloringController.mistakeCount;

  int get totalMistakes =>
      mistakes +
      colorMistakes;

  int get hintsUsed =>
      levelController.hintsUsed;

  int get estimatedStars =>
      levelController.estimatedStars;

  int get estimatedScore =>
      levelController.estimatedScore;

  bool get canUseHint =>
      !isDrawingComplete &&
      levelController.canUseHint;

  int? get nextHintPathId =>
      levelController.nextHintPathId;

  List<int> get nextHintDotIds =>
      levelController.nextHintDotIds;

  List<int> get availableColorValues =>
      coloringController
          .availableColorValues;

  int? get selectedColorValue =>
      coloringController.selectedColorValue;

  bool selectColor(
    int colorValue,
  ) {
    return coloringController.selectColor(
      colorValue,
    );
  }

  int? colorForRegion(
    int regionId,
  ) {
    return coloringController.colorForRegion(
      regionId,
    );
  }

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

  void _configureCamera() {
    camera.viewfinder
      ..anchor = Anchor.center
      ..position = Vector2.zero()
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
      coloringController:
          coloringController,
      boardSize: const Size(
        _logicalBoardSize,
        _logicalBoardSize,
      ),
      position: Vector2(
        -halfBoard,
        -halfBoard,
      ),
      onDotSnapped:
          _handleDotSnapped,
      onStrokeFinished:
          _handleStrokeFinished,
      onFillResult:
          _handleFillFinished,
      onLevelCompleted:
          _handleLevelCompleted,
    );

    _board = component;

    await world.add(
      component,
    );
  }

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

  void _handleStrokeFinished(
    PathValidationResult result,
  ) {
    if (result.isValid) {
      unawaited(
        AudioService.instance
            .pathComplete(),
      );

      unawaited(
        HapticService.instance
            .pathComplete(),
      );
    } else if (result.isInvalid ||
        result.isIncomplete) {
      unawaited(
        AudioService.instance.mistake(),
      );

      unawaited(
        HapticService.instance.mistake(),
      );
    }

    onStrokeFinished?.call(
      result,
    );
  }

  void _handleFillFinished(
    RangoliFillRegion region,
    ColoringFillResult result,
  ) {
    switch (result) {
      case ColoringFillResult.correct:
        unawaited(
          AudioService.instance.snap(),
        );

        unawaited(
          HapticService.instance.snap(),
        );

      case ColoringFillResult.incorrect:
        unawaited(
          AudioService.instance.mistake(),
        );

        unawaited(
          HapticService.instance.mistake(),
        );

      case ColoringFillResult.alreadyCorrect:
      case ColoringFillResult.noColorSelected:
      case ColoringFillResult.regionNotFound:
      case ColoringFillResult.coloringUnavailable:
      case ColoringFillResult.lockedByFillOrder:
        break;
    }

    onFillFinished?.call(
      region,
      result,
    );
  }

  void _handleLevelCompleted() {
    if (!isLevelComplete) {
      return;
    }

    onLevelCompleted?.call();
  }

  bool showSubmissionCelebration() {
    if (!isLevelComplete) {
      return false;
    }

    if (_submissionFeedbackPlayed) {
      return true;
    }

    final board = _board;

    if (board == null) {
      return false;
    }

    _submissionFeedbackPlayed = true;

    board.showSubmissionCelebration();

    unawaited(
      AudioService.instance
          .levelComplete(),
    );

    unawaited(
      HapticService.instance
          .levelComplete(),
    );

    return true;
  }

  bool revealNextHint() {
    if (isDrawingComplete) {
      return false;
    }

    if (!levelController
        .registerHintUsed()) {
      return false;
    }

    _board?.showNextPathHint();

    return true;
  }

  void clearHint() {
    _board?.clearHint();
  }

  void cancelCurrentStroke() {
    _board?.cancelCurrentStroke();
  }

  void restartLevel() {
    _submissionFeedbackPlayed = false;

    levelController.restartLevel();

    coloringController.resetColoring();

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

    if (_ownsColoringController) {
      coloringController.dispose();
    }

    super.onDispose();
  }
}