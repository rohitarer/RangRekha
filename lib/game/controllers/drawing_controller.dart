import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../core/constants/game_constants.dart';
import '../../models/rangoli_level.dart';
import '../systems/path_validation_system.dart';
import '../systems/snapping_system.dart';
import 'validation_controller.dart';

/// One successfully validated Rangoli stroke.
///
/// Only valid strokes are stored. Invalid or incomplete strokes
/// disappear without affecting previously completed work.
class ValidatedDrawingStroke {
  const ValidatedDrawingStroke({
    required this.pathId,
    required this.dotIds,
    required this.points,
    required this.isClosed,
  });

  final int pathId;

  /// Snapped dot sequence used to validate this stroke.
  final List<int> dotIds;

  /// Clean board positions used to render the completed path.
  final List<Offset> points;

  final bool isClosed;
}

/// Owns the live drawing state for one Rangoli level.
///
/// Responsibilities:
/// - detect valid starting dots
/// - magnetically snap to allowed next dots
/// - apply level-based snap difficulty
/// - maintain the player's actual finger stroke
/// - send snapped dots + finger geometry to ValidationController
/// - retain successfully completed strokes
/// - discard only invalid/incomplete strokes
///
/// Path correctness, mistakes and completion progress belong
/// to [ValidationController].
class DrawingController extends ChangeNotifier {
  DrawingController({
    required RangoliLevel level,
  })  : _level = level,
        _validationController = ValidationController(
          level: level,
        );

  final RangoliLevel _level;

  final ValidationController
      _validationController;

  /// Actual finger points captured while drawing.
  ///
  /// These are used for live rendering and the forgiving
  /// geometry-corridor validation.
  final List<Offset> _currentStrokePoints =
      <Offset>[];

  /// Dots successfully reached through magnetic snapping.
  final List<int> _currentDotIds =
      <int>[];

  /// Clean versions of successfully validated paths.
  final List<ValidatedDrawingStroke>
      _completedStrokes =
      <ValidatedDrawingStroke>[];

  bool _isDrawing = false;

  RangoliLevel get level =>
      _level;

  ValidationController get validationController =>
      _validationController;

  bool get isDrawing =>
      _isDrawing;

  List<Offset> get currentStrokePoints =>
      List<Offset>.unmodifiable(
        _currentStrokePoints,
      );

  List<int> get currentDotIds =>
      List<int>.unmodifiable(
        _currentDotIds,
      );

  List<ValidatedDrawingStroke> get completedStrokes =>
      List<ValidatedDrawingStroke>.unmodifiable(
        _completedStrokes,
      );

  Set<int> get completedPathIds =>
      _validationController.completedPathIds;

  int get completedPathCount =>
      _validationController.completedPathCount;

  int get totalPathCount =>
      _validationController.totalPathCount;

  int get mistakes =>
      _validationController.mistakes;

  double get progress =>
      _validationController.progress;

  bool get isLevelComplete =>
      _validationController.isLevelComplete;

  PathValidationResult? get lastValidationResult =>
      _validationController.lastResult;

  PathValidationStatus? get lastValidationStatus =>
      _validationController.lastValidationStatus;

  int? get nextIncompletePathId =>
      _validationController.nextIncompletePathId;

  List<int> get nextHintDotIds =>
      _validationController.nextHintDotIds;

  /// Last dot reached during the active stroke.
  int? get lastSnappedDotId {
    if (_currentDotIds.isEmpty) {
      return null;
    }

    return _currentDotIds.last;
  }

  /// Current snap multiplier applied to this level.
  ///
  /// Useful for debugging and future tutorial UI.
  double get snapRadiusMultiplier =>
      GameConstants.snapRadiusMultiplierForLevel(
        _level.id,
      );

  /// Dots currently allowed by path validation.
  ///
  /// Before the first snap this returns legal starting dots.
  /// During a stroke it returns only legal next dots.
  Set<int> get allowedDotIds {
    return _validationController.allowedDotIdsFor(
      _currentDotIds,
    );
  }

  /// Attempts to begin drawing near a legal starting dot.
  ///
  /// The magnetic radius now depends on campaign difficulty:
  ///
  /// Beginner -> more forgiving
  /// Easy     -> slightly forgiving
  /// Medium   -> normal
  /// Hard     -> slightly tighter
  /// Master   -> tightest
  ///
  /// Returns true only when magnetic snapping finds a
  /// permitted starting position.
  bool startStroke({
    required Offset touchPoint,
    required Size boardSize,
  }) {
    if (_isDrawing ||
        isLevelComplete ||
        !_isInsideBoard(
          touchPoint,
          boardSize,
        )) {
      return false;
    }

    final validStarts =
        _validationController.validStartDotIds;

    if (validStarts.isEmpty) {
      return false;
    }

    final snap = SnappingSystem.trySnap(
      touchPoint: touchPoint,
      boardSize: boardSize,
      dots: _level.dots,
      allowedDotIds: validStarts,

      /// Activates Beginner -> Master snap tuning.
      levelNumber: _level.id,
    );

    if (snap == null) {
      return false;
    }

    _validationController.clearLastResult();

    _currentStrokePoints
      ..clear()
      ..add(
        snap.position,
      );

    _currentDotIds
      ..clear()
      ..add(
        snap.dot.id,
      );

    _isDrawing = true;

    notifyListeners();

    return true;
  }

  /// Updates the active finger stroke.
  ///
  /// Between valid dots the line follows the player's finger.
  /// When the finger comes close enough to an allowed next dot,
  /// that dot is magnetically added to the path sequence.
  ///
  /// Difficulty-based snapping applies to every next-dot attempt.
  void updateStroke({
    required Offset touchPoint,
    required Size boardSize,
  }) {
    if (!_isDrawing ||
        !_isInsideBoard(
          touchPoint,
          boardSize,
        )) {
      return;
    }

    final validNextDots =
        _validationController.allowedNextDotIds(
      _currentDotIds,
    );

    SnapResult? snap;

    if (validNextDots.isNotEmpty) {
      snap = SnappingSystem.trySnap(
        touchPoint: touchPoint,
        boardSize: boardSize,
        dots: _level.dots,
        allowedDotIds: validNextDots,

        /// Use the same difficulty-adjusted magnetic radius
        /// throughout the entire stroke.
        levelNumber: _level.id,
      );
    }

    if (snap != null &&
        snap.dot.id != lastSnappedDotId) {
      _currentDotIds.add(
        snap.dot.id,
      );

      /// Make sure the recorded finger path lands exactly
      /// on the snapped Rangoli dot.
      _addVisualPoint(
        snap.position,
      );
    } else {
      _addVisualPoint(
        touchPoint,
      );
    }

    notifyListeners();
  }

  /// Completes and validates the active stroke.
  ///
  /// Validation checks:
  ///
  /// 1. snapped dot order
  /// 2. actual finger geometry
  /// 3. forgiving path corridor
  ///
  /// Valid strokes are stored as clean snapped paths.
  /// Invalid/incomplete strokes disappear without damaging
  /// already completed paths.
  PathValidationResult finishStroke({
    required Size boardSize,
  }) {
    if (!_isDrawing) {
      return const PathValidationResult(
        status:
            PathValidationStatus.invalid,
      );
    }

    /// Copy these before validation because the active
    /// stroke is cleared immediately afterwards.
    final currentSequence =
        List<int>.from(
      _currentDotIds,
    );

    final actualFingerPoints =
        List<Offset>.from(
      _currentStrokePoints,
    );

    final result =
        _validationController.validateStroke(
      dotIds: currentSequence,
      drawnPoints: actualFingerPoints,
      boardSize: boardSize,
    );

    if (result.isValid &&
        result.path != null &&
        result.matchedPathId != null) {
      /// Once validated, render a clean path using exact
      /// Rangoli dot positions instead of preserving all
      /// of the player's small finger movements.
      final cleanPoints =
          _buildSnappedPoints(
        dotIds: currentSequence,
        boardSize: boardSize,
        isClosed:
            result.path!.isClosed,
      );

      _completedStrokes.add(
        ValidatedDrawingStroke(
          pathId:
              result.matchedPathId!,
          dotIds:
              List<int>.unmodifiable(
            currentSequence,
          ),
          points:
              List<Offset>.unmodifiable(
            cleanPoints,
          ),
          isClosed:
              result.path!.isClosed,
        ),
      );
    }

    _clearCurrentStroke();

    notifyListeners();

    return result;
  }

  /// Cancels only the active unfinished stroke.
  ///
  /// Existing validated paths remain untouched.
  void cancelStroke() {
    if (!_isDrawing &&
        _currentStrokePoints.isEmpty &&
        _currentDotIds.isEmpty) {
      return;
    }

    _clearCurrentStroke();

    notifyListeners();
  }

  /// Completely restarts the current level.
  ///
  /// Clears:
  /// - active finger stroke
  /// - completed rendered strokes
  /// - completed path IDs
  /// - mistakes
  /// - previous validation status
  void restartLevel() {
    _clearCurrentStroke();

    _completedStrokes.clear();

    _validationController.reset();

    notifyListeners();
  }

  bool isPathCompleted(
    int pathId,
  ) {
    return _validationController.isPathCompleted(
      pathId,
    );
  }

  /// Returns whether the currently snapped sequence can
  /// still develop into a valid unfinished path.
  bool canCurrentStrokeStillBeValid() {
    if (_currentDotIds.isEmpty) {
      return true;
    }

    return _validationController.canStillBecomeValid(
      _currentDotIds,
    );
  }

  /// Returns the rendered completed stroke associated
  /// with a specific Rangoli path.
  ValidatedDrawingStroke? completedStrokeForPath(
    int pathId,
  ) {
    for (final stroke in _completedStrokes) {
      if (stroke.pathId == pathId) {
        return stroke;
      }
    }

    return null;
  }

  /// Adds an actual finger position while preventing
  /// excessive nearly-identical points from being stored.
  void _addVisualPoint(
    Offset point,
  ) {
    if (!_isFinitePoint(
      point,
    )) {
      return;
    }

    if (_currentStrokePoints.isEmpty) {
      _currentStrokePoints.add(
        point,
      );

      return;
    }

    final distance =
        (_currentStrokePoints.last - point)
            .distance;

    if (distance >=
        GameConstants.minimumStrokePointDistance) {
      _currentStrokePoints.add(
        point,
      );
    }
  }

  /// Builds the clean visual version of a validated path
  /// using exact Rangoli dot positions.
  List<Offset> _buildSnappedPoints({
    required List<int> dotIds,
    required Size boardSize,
    required bool isClosed,
  }) {
    final points =
        <Offset>[];

    for (final dotId in dotIds) {
      final dot =
          _level.dotById(
        dotId,
      );

      if (dot == null) {
        continue;
      }

      points.add(
        dot.toOffset(
          boardSize,
        ),
      );
    }

    /// Closed RangoliPath data does not repeat the first
    /// dot, so add it only to the rendered version.
    if (isClosed &&
        points.length >= 2 &&
        points.first != points.last) {
      points.add(
        points.first,
      );
    }

    return points;
  }

  void _clearCurrentStroke() {
    _currentStrokePoints.clear();

    _currentDotIds.clear();

    _isDrawing = false;
  }

  bool _isInsideBoard(
    Offset point,
    Size boardSize,
  ) {
    if (!_isValidBoardSize(
          boardSize,
        ) ||
        !_isFinitePoint(
          point,
        )) {
      return false;
    }

    return point.dx >= 0 &&
        point.dy >= 0 &&
        point.dx <= boardSize.width &&
        point.dy <= boardSize.height;
  }

  bool _isValidBoardSize(
    Size size,
  ) {
    return size.width > 0 &&
        size.height > 0 &&
        size.width.isFinite &&
        size.height.isFinite;
  }

  bool _isFinitePoint(
    Offset point,
  ) {
    return point.dx.isFinite &&
        point.dy.isFinite;
  }

  @override
  void dispose() {
    _validationController.dispose();

    super.dispose();
  }
}