import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../models/rangoli_level.dart';
import '../../models/rangoli_path.dart';
import '../systems/path_validation_system.dart';

class ValidationController extends ChangeNotifier {
  ValidationController({
    required RangoliLevel level,
  }) : _level = level;

  final RangoliLevel _level;

  final Set<int> _completedPathIds = <int>{};

  PathValidationResult? _lastResult;

  int _mistakes = 0;

  RangoliLevel get level => _level;

  Iterable<RangoliPath> get _requiredGameplayPaths {
    return _level.paths.where(
      (RangoliPath path) =>
          path.isGameplay && path.isRequired,
    );
  }

  Set<int> get completedPathIds =>
      Set<int>.unmodifiable(
        _completedPathIds,
      );

  int get completedPathCount {
    int count = 0;

    for (final RangoliPath path
        in _requiredGameplayPaths) {
      if (_completedPathIds.contains(path.id)) {
        count++;
      }
    }

    return count;
  }

  int get totalPathCount =>
      _requiredGameplayPaths.length;

  int get mistakes => _mistakes;

  PathValidationResult? get lastResult =>
      _lastResult;

  PathValidationStatus? get lastValidationStatus =>
      _lastResult?.status;

  double get progress =>
      PathValidationSystem.completionProgress(
        level: _level,
        completedPathIds: _completedPathIds,
      );

  bool get isLevelComplete =>
      PathValidationSystem.isLevelComplete(
        level: _level,
        completedPathIds: _completedPathIds,
      );

  Set<int> get validStartDotIds =>
      PathValidationSystem.validStartDotIds(
        level: _level,
        completedPathIds: _completedPathIds,
      );

  Set<int> allowedNextDotIds(
    List<int> currentDotIds,
  ) {
    return PathValidationSystem.allowedNextDotIds(
      level: _level,
      currentDotIds: currentDotIds,
      completedPathIds: _completedPathIds,
    );
  }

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

  bool canStillBecomeValid(
    List<int> currentDotIds,
  ) {
    return PathValidationSystem.canStillBecomeValid(
      level: _level,
      dotIds: currentDotIds,
      completedPathIds: _completedPathIds,
    );
  }

  PathValidationResult validateStroke({
    required List<int> dotIds,
    List<Offset>? drawnPoints,
    Size? boardSize,
    double? tolerance,
  }) {
    final PathValidationResult result =
        PathValidationSystem.validateStroke(
      level: _level,
      dotIds: dotIds,
      completedPathIds: _completedPathIds,
      drawnPoints: drawnPoints,
      boardSize: boardSize,
      tolerance: tolerance,
    );

    _lastResult = result;

    switch (result.status) {
      case PathValidationStatus.valid:
        final int? pathId =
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

  bool isPathCompleted(
    int pathId,
  ) {
    return _completedPathIds.contains(
      pathId,
    );
  }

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

  RangoliPath? get nextIncompletePath {
    for (final RangoliPath path
        in _requiredGameplayPaths) {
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

  List<int> get nextHintDotIds {
    final RangoliPath? path =
        nextIncompletePath;

    if (path == null) {
      return const <int>[];
    }

    return List<int>.unmodifiable(
      path.dotIds,
    );
  }

  void clearLastResult() {
    if (_lastResult == null) {
      return;
    }

    _lastResult = null;

    notifyListeners();
  }

  void reset() {
    _completedPathIds.clear();

    _lastResult = null;

    _mistakes = 0;

    notifyListeners();
  }
}