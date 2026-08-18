import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../core/constants/game_constants.dart';
import '../../models/rangoli_level.dart';
import '../../models/rangoli_path.dart';
import '../systems/path_validation_system.dart';

/// Owns path-validation state for one Rangoli level.
///
/// Responsibilities:
/// - track completed Rangoli paths
/// - validate snapped dot sequences
/// - optionally validate the player's actual finger geometry
/// - expose legal starting/next dots
/// - track mistakes
/// - calculate completion progress
/// - report level completion
///
/// Finger movement and snapping stay inside DrawingController
/// and SnappingSystem.
class ValidationController extends ChangeNotifier {
  ValidationController({
    required RangoliLevel level,
  }) : _level = level;

  final RangoliLevel _level;

  final Set<int> _completedPathIds = <int>{};

  PathValidationResult? _lastResult;

  int _mistakes = 0;

  RangoliLevel get level => _level;

  /// IDs of successfully completed paths.
  Set<int> get completedPathIds =>
      Set<int>.unmodifiable(
        _completedPathIds,
      );

  /// Number of successfully completed paths.
  int get completedPathCount =>
      _completedPathIds.length;

  /// Total paths required by this level.
  int get totalPathCount =>
      _level.paths.length;

  /// Number of invalid or incomplete released strokes.
  int get mistakes => _mistakes;

  /// Most recent validation result.
  PathValidationResult? get lastResult =>
      _lastResult;

  PathValidationStatus? get lastValidationStatus =>
      _lastResult?.status;

  /// Completion progress from 0.0 to 1.0.
  double get progress =>
      PathValidationSystem.completionProgress(
        level: _level,
        completedPathIds:
            _completedPathIds,
      );

  /// True only when every required path is complete.
  bool get isLevelComplete =>
      PathValidationSystem.isLevelComplete(
        level: _level,
        completedPathIds:
            _completedPathIds,
      );

  /// All valid starting dots for unfinished paths.
  Set<int> get validStartDotIds =>
      PathValidationSystem.validStartDotIds(
        level: _level,
        completedPathIds:
            _completedPathIds,
      );

  /// Valid next dots for the active snapped sequence.
  Set<int> allowedNextDotIds(
    List<int> currentDotIds,
  ) {
    return PathValidationSystem.allowedNextDotIds(
      level: _level,
      currentDotIds:
          currentDotIds,
      completedPathIds:
          _completedPathIds,
    );
  }

  /// Returns legal starting dots when no stroke exists,
  /// otherwise legal next dots.
  Set<int> allowedDotIdsFor(
    List<int> currentDotIds,
  ) {
    if (currentDotIds.isEmpty) {
      return validStartDotIds;
    }

    return allowedNextDotIds(
      currentDotIds,
    );
  }

  /// Checks whether a partial dot sequence could still
  /// become one of the unfinished paths.
  bool canStillBecomeValid(
    List<int> currentDotIds,
  ) {
    return PathValidationSystem.canStillBecomeValid(
      level: _level,
      dotIds:
          currentDotIds,
      completedPathIds:
          _completedPathIds,
    );
  }

  /// Validates one released player stroke.
  ///
  /// [dotIds] is the snapped dot sequence.
  ///
  /// [drawnPoints] is the actual finger movement recorded
  /// while the stroke was being drawn.
  ///
  /// When both [drawnPoints] and [boardSize] are supplied,
  /// the path corridor is checked in addition to dot order.
  PathValidationResult validateStroke({
    required List<int> dotIds,
    List<Offset>? drawnPoints,
    Size? boardSize,
    double tolerance =
        GameConstants.pathToleranceRadius,
  }) {
    final result =
        PathValidationSystem.validateStroke(
      level: _level,
      dotIds: dotIds,
      completedPathIds:
          _completedPathIds,
      drawnPoints:
          drawnPoints,
      boardSize:
          boardSize,
      tolerance:
          tolerance,
    );

    _lastResult = result;

    switch (result.status) {
      case PathValidationStatus.valid:
        final pathId =
            result.matchedPathId;

        if (pathId != null) {
          _completedPathIds.add(
            pathId,
          );
        }

      case PathValidationStatus.invalid:
      case PathValidationStatus.incomplete:
        _mistakes++;

      case PathValidationStatus.alreadyCompleted:
        break;
    }

    notifyListeners();

    return result;
  }

  /// Returns whether a particular path is complete.
  bool isPathCompleted(
    int pathId,
  ) {
    return _completedPathIds.contains(
      pathId,
    );
  }

  /// Returns a completed RangoliPath by ID.
  ///
  /// Returns null if the path does not exist or has not
  /// been completed yet.
  RangoliPath? completedPathById(
    int pathId,
  ) {
    if (!_completedPathIds.contains(
      pathId,
    )) {
      return null;
    }

    return _level.pathById(
      pathId,
    );
  }

  /// First unfinished path in the level.
  ///
  /// Useful for the future hint system.
  RangoliPath? get nextIncompletePath {
    for (final path in _level.paths) {
      if (!_completedPathIds.contains(
        path.id,
      )) {
        return path;
      }
    }

    return null;
  }

  int? get nextIncompletePathId =>
      nextIncompletePath?.id;

  /// Dot sequence of the next unfinished path.
  List<int> get nextHintDotIds {
    final path =
        nextIncompletePath;

    if (path == null) {
      return const <int>[];
    }

    return List<int>.unmodifiable(
      path.dotIds,
    );
  }

  /// Clears the previous validation message when a fresh
  /// stroke begins.
  void clearLastResult() {
    if (_lastResult == null) {
      return;
    }

    _lastResult = null;

    notifyListeners();
  }

  /// Resets all validation state for the level.
  void reset() {
    _completedPathIds.clear();

    _lastResult = null;
    _mistakes = 0;

    notifyListeners();
  }
}