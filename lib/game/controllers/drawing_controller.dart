import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../core/constants/game_constants.dart';
import '../../models/rangoli_dot.dart';
import '../../models/rangoli_level.dart';
import '../../models/rangoli_path.dart';
import '../systems/path_validation_system.dart';
import '../systems/snapping_system.dart';
import 'validation_controller.dart';

class ValidatedDrawingStroke {
  const ValidatedDrawingStroke({
    required this.pathId,
    required this.dotIds,
    required this.points,
    required this.isClosed,
  });

  final int pathId;
  final List<int> dotIds;
  final List<Offset> points;
  final bool isClosed;
}

class DrawingController extends ChangeNotifier {
  DrawingController({required RangoliLevel level})
    : _level = level,
      _validationController = ValidationController(level: level);

  final RangoliLevel _level;

  final ValidationController _validationController;

  final List<Offset> _currentStrokePoints = <Offset>[];

  final List<int> _currentDotIds = <int>[];

  final List<ValidatedDrawingStroke> _completedStrokes =
      <ValidatedDrawingStroke>[];

  static const double _strokeSampleSpacing = 0.9;

  static const int _maximumSamplesPerUpdate = 128;

  static const double _pointEpsilon = 1e-9;

  bool _isDrawing = false;

  RangoliLevel get level => _level;

  ValidationController get validationController => _validationController;

  bool get isDrawing => _isDrawing;

  List<Offset> get currentStrokePoints =>
      List<Offset>.unmodifiable(_currentStrokePoints);

  List<int> get currentDotIds => List<int>.unmodifiable(_currentDotIds);

  List<ValidatedDrawingStroke> get completedStrokes =>
      List<ValidatedDrawingStroke>.unmodifiable(_completedStrokes);

  Set<int> get completedPathIds => _validationController.completedPathIds;

  int get completedPathCount => _validationController.completedPathCount;

  int get totalPathCount => _validationController.totalPathCount;

  int get mistakes => _validationController.mistakes;

  double get progress => _validationController.progress;

  bool get isLevelComplete => _validationController.isLevelComplete;

  PathValidationResult? get lastValidationResult =>
      _validationController.lastResult;

  PathValidationStatus? get lastValidationStatus =>
      _validationController.lastValidationStatus;

  int? get nextIncompletePathId => _validationController.nextIncompletePathId;

  List<int> get nextHintDotIds => _validationController.nextHintDotIds;

  int? get lastSnappedDotId {
    if (_currentDotIds.isEmpty) {
      return null;
    }

    return _currentDotIds.last;
  }

  double get snapRadiusMultiplier =>
      GameConstants.snapRadiusMultiplierForLevel(_level.id);

  List<RangoliDot> get _interactiveDots {
    return _level.dots
        .where((RangoliDot dot) => dot.isInteractive)
        .toList(growable: false);
  }

  Set<int> get allowedDotIds {
    return _validationController.allowedDotIdsFor(_currentDotIds);
  }

  bool startStroke({required Offset touchPoint, required Size boardSize}) {
    if (_isDrawing ||
        isLevelComplete ||
        !_isInsideBoard(touchPoint, boardSize)) {
      return false;
    }

    final Set<int> validStarts = _validationController.validStartDotIds;

    if (validStarts.isEmpty) {
      return false;
    }

    final snap = SnappingSystem.trySnap(
      touchPoint: touchPoint,
      boardSize: boardSize,
      dots: _interactiveDots,
      allowedDotIds: validStarts,
      levelNumber: _level.id,
      previousSnappedPoint: null,
    );

    if (snap == null) {
      return false;
    }

    _validationController.clearLastResult();

    _currentStrokePoints
      ..clear()
      ..add(snap.position);

    _addVisualPoint(touchPoint);

    _currentDotIds
      ..clear()
      ..add(snap.dot.id);

    _isDrawing = true;

    notifyListeners();

    return true;
  }

  void updateStroke({required Offset touchPoint, required Size boardSize}) {
    if (!_isDrawing || !_isInsideBoard(touchPoint, boardSize)) {
      return;
    }

    final Set<int> validNextDots = _validationController.allowedNextDotIds(
      _currentDotIds,
    );

    SnapResult? snap;

    if (validNextDots.isNotEmpty) {
      final previousDotId = lastSnappedDotId;

      final previousDot = previousDotId == null
          ? null
          : _level.dotById(previousDotId);

      final previousSnappedPoint = previousDot?.toOffset(boardSize);

      snap = SnappingSystem.trySnap(
        touchPoint: touchPoint,
        boardSize: boardSize,
        dots: _interactiveDots,
        allowedDotIds: validNextDots,
        levelNumber: _level.id,
        previousSnappedPoint: previousSnappedPoint,
      );
    }

    if (snap != null && snap.dot.id != lastSnappedDotId) {
      _currentDotIds.add(snap.dot.id);

      _addVisualPoint(snap.position);
    } else {
      _addVisualPoint(touchPoint);
    }

    notifyListeners();
  }

  PathValidationResult finishStroke({required Size boardSize}) {
    if (!_isDrawing) {
      return const PathValidationResult(status: PathValidationStatus.invalid);
    }

    final List<int> currentSequence = List<int>.from(_currentDotIds);

    final List<Offset> actualFingerPoints = List<Offset>.from(
      _currentStrokePoints,
    );

    final PathValidationResult result = _validationController.validateStroke(
      dotIds: currentSequence,
      drawnPoints: actualFingerPoints,
      boardSize: boardSize,
    );

    if (result.isValid && result.path != null && result.matchedPathId != null) {
      final List<Offset> cleanPoints = _buildCompletedPathPoints(
        path: result.path!,
        dotIds: currentSequence,
        boardSize: boardSize,
      );

      _completedStrokes.add(
        ValidatedDrawingStroke(
          pathId: result.matchedPathId!,
          dotIds: List<int>.unmodifiable(currentSequence),
          points: List<Offset>.unmodifiable(cleanPoints),
          isClosed: result.path!.isClosed,
        ),
      );
    }

    _clearCurrentStroke();

    notifyListeners();

    return result;
  }

  void cancelStroke() {
    if (!_isDrawing && _currentStrokePoints.isEmpty && _currentDotIds.isEmpty) {
      return;
    }

    _clearCurrentStroke();

    notifyListeners();
  }

  void restartLevel() {
    _clearCurrentStroke();

    _completedStrokes.clear();

    _validationController.reset();

    notifyListeners();
  }

  bool isPathCompleted(int pathId) {
    return _validationController.isPathCompleted(pathId);
  }

  bool canCurrentStrokeStillBeValid() {
    if (_currentDotIds.isEmpty) {
      return true;
    }

    return _validationController.canStillBecomeValid(_currentDotIds);
  }

  ValidatedDrawingStroke? completedStrokeForPath(int pathId) {
    for (final ValidatedDrawingStroke stroke in _completedStrokes) {
      if (stroke.pathId == pathId) {
        return stroke;
      }
    }

    return null;
  }

  void _addVisualPoint(Offset point) {
    if (!_isFinitePoint(point)) {
      return;
    }

    if (_currentStrokePoints.isEmpty) {
      _currentStrokePoints.add(point);

      return;
    }

    final previous = _currentStrokePoints.last;
    final delta = point - previous;
    final distance = delta.distance;

    if (distance <= _pointEpsilon) {
      _currentStrokePoints[_currentStrokePoints.length - 1] = point;

      return;
    }

    final segmentCount = (distance / _strokeSampleSpacing).ceil().clamp(
      1,
      _maximumSamplesPerUpdate,
    );

    for (var index = 1; index <= segmentCount; index++) {
      if (index == segmentCount) {
        _currentStrokePoints.add(point);

        continue;
      }

      final progress = index / segmentCount;

      _currentStrokePoints.add(
        Offset(
          previous.dx + (delta.dx * progress),
          previous.dy + (delta.dy * progress),
        ),
      );
    }
  }

  List<Offset> _buildCompletedPathPoints({
    required RangoliPath path,
    required List<int> dotIds,
    required Size boardSize,
  }) {
    if (path.hasVectorGeometry) {
      final samples = path.sampleVectorGeometry(stepsPerSegment: 40);

      return samples
          .map((point) => point.toOffset(boardSize))
          .toList(growable: false);
    }

    final List<Offset> points = <Offset>[];

    for (final int dotId in dotIds) {
      final RangoliDot? dot = _level.dotById(dotId);

      if (dot == null) {
        continue;
      }

      points.add(dot.toOffset(boardSize));
    }

    if (path.isClosed && points.length >= 2 && points.first != points.last) {
      points.add(points.first);
    }

    return points;
  }

  void _clearCurrentStroke() {
    _currentStrokePoints.clear();

    _currentDotIds.clear();

    _isDrawing = false;
  }

  bool _isInsideBoard(Offset point, Size boardSize) {
    if (!_isValidBoardSize(boardSize) || !_isFinitePoint(point)) {
      return false;
    }

    return point.dx >= 0 &&
        point.dy >= 0 &&
        point.dx <= boardSize.width &&
        point.dy <= boardSize.height;
  }

  bool _isValidBoardSize(Size size) {
    return size.width > 0 &&
        size.height > 0 &&
        size.width.isFinite &&
        size.height.isFinite;
  }

  bool _isFinitePoint(Offset point) {
    return point.dx.isFinite && point.dy.isFinite;
  }

  @override
  void dispose() {
    _validationController.dispose();

    super.dispose();
  }
}
