import 'dart:ui';

import '../../core/constants/game_constants.dart';
import '../../core/utils/geometry_utils.dart';
import '../../models/rangoli_level.dart';
import '../../models/rangoli_path.dart';

enum PathValidationStatus {
  valid,
  incomplete,
  invalid,
  alreadyCompleted,
}

class PathGeometryValidation {
  const PathGeometryValidation({
    required this.isValid,
    required this.checkedPoints,
    required this.maxDeviation,
    required this.averageDeviation,
    required this.tolerance,
  });

  final bool isValid;
  final int checkedPoints;
  final double maxDeviation;
  final double averageDeviation;
  final double tolerance;
}

class PathValidationResult {
  const PathValidationResult({
    required this.status,
    this.path,
    this.matchedPathId,
    this.geometryChecked = false,
    this.geometryValid = true,
    this.maxDeviation,
    this.averageDeviation,
  });

  final PathValidationStatus status;
  final RangoliPath? path;
  final int? matchedPathId;

  final bool geometryChecked;
  final bool geometryValid;

  final double? maxDeviation;
  final double? averageDeviation;

  bool get isValid =>
      status == PathValidationStatus.valid;

  bool get isIncomplete =>
      status == PathValidationStatus.incomplete;

  bool get isInvalid =>
      status == PathValidationStatus.invalid;

  bool get isAlreadyCompleted =>
      status == PathValidationStatus.alreadyCompleted;
}

abstract final class PathValidationSystem {
  static PathValidationResult validateStroke({
    required RangoliLevel level,
    required List<int> dotIds,
    Set<int> completedPathIds = const <int>{},
    List<Offset>? drawnPoints,
    Size? boardSize,
    double? tolerance,
  }) {
    final List<int> cleanedSequence =
        _removeConsecutiveDuplicates(
      dotIds,
    );

    if (cleanedSequence.length <
        GameConstants.minimumDotsPerPath) {
      return const PathValidationResult(
        status: PathValidationStatus.invalid,
      );
    }

    for (final RangoliPath path
        in _gameplayPaths(level)) {
      if (!_matchesPath(
        path,
        cleanedSequence,
      )) {
        continue;
      }

      if (completedPathIds.contains(
        path.id,
      )) {
        return PathValidationResult(
          status:
              PathValidationStatus.alreadyCompleted,
          path: path,
          matchedPathId: path.id,
        );
      }

      final bool shouldCheckGeometry =
          drawnPoints != null &&
              boardSize != null &&
              drawnPoints.length >= 2 &&
              _isValidBoardSize(
                boardSize,
              );

      if (!shouldCheckGeometry) {
        return PathValidationResult(
          status: PathValidationStatus.valid,
          path: path,
          matchedPathId: path.id,
        );
      }

      final PathGeometryValidation geometry =
          validatePathGeometry(
        level: level,
        path: path,
        drawnPoints: drawnPoints,
        boardSize: boardSize,
        tolerance: tolerance,
      );

      if (!geometry.isValid) {
        return PathValidationResult(
          status: PathValidationStatus.invalid,
          path: path,
          matchedPathId: path.id,
          geometryChecked: true,
          geometryValid: false,
          maxDeviation: geometry.maxDeviation,
          averageDeviation:
              geometry.averageDeviation,
        );
      }

      return PathValidationResult(
        status: PathValidationStatus.valid,
        path: path,
        matchedPathId: path.id,
        geometryChecked: true,
        geometryValid: true,
        maxDeviation: geometry.maxDeviation,
        averageDeviation:
            geometry.averageDeviation,
      );
    }

    if (canStillBecomeValid(
      level: level,
      dotIds: cleanedSequence,
      completedPathIds: completedPathIds,
    )) {
      return const PathValidationResult(
        status: PathValidationStatus.incomplete,
      );
    }

    return const PathValidationResult(
      status: PathValidationStatus.invalid,
    );
  }

  static PathGeometryValidation
      validatePathGeometry({
    required RangoliLevel level,
    required RangoliPath path,
    required List<Offset> drawnPoints,
    required Size boardSize,
    double? tolerance,
  }) {
    final double safeTolerance =
        _resolveTolerance(
      level: level,
      tolerance: tolerance,
    );

    if (!_isValidBoardSize(boardSize) ||
        drawnPoints.length < 2) {
      return PathGeometryValidation(
        isValid: false,
        checkedPoints: 0,
        maxDeviation: double.infinity,
        averageDeviation: double.infinity,
        tolerance: safeTolerance,
      );
    }

    final List<Offset> expectedPoints =
        _pathPoints(
      level: level,
      path: path,
      boardSize: boardSize,
    );

    if (expectedPoints.length < 2) {
      return PathGeometryValidation(
        isValid: false,
        checkedPoints: 0,
        maxDeviation: double.infinity,
        averageDeviation: double.infinity,
        tolerance: safeTolerance,
      );
    }

    int checkedPoints = 0;
    double totalDeviation = 0.0;
    double maxDeviation = 0.0;

    for (final Offset point in drawnPoints) {
      if (!_isFinitePoint(point)) {
        continue;
      }

      final double deviation =
          GeometryUtils.distanceToPolyline(
        point: point,
        pathPoints: expectedPoints,
        isClosed: path.isClosed,
      );

      if (!deviation.isFinite) {
        continue;
      }

      checkedPoints++;

      totalDeviation += deviation;

      if (deviation > maxDeviation) {
        maxDeviation = deviation;
      }
    }

    if (checkedPoints == 0) {
      return PathGeometryValidation(
        isValid: false,
        checkedPoints: 0,
        maxDeviation: double.infinity,
        averageDeviation: double.infinity,
        tolerance: safeTolerance,
      );
    }

    final double averageDeviation =
        totalDeviation / checkedPoints;

    return PathGeometryValidation(
      isValid: maxDeviation <= safeTolerance,
      checkedPoints: checkedPoints,
      maxDeviation: maxDeviation,
      averageDeviation: averageDeviation,
      tolerance: safeTolerance,
    );
  }

  static double toleranceForLevel(
    RangoliLevel level,
  ) {
    return GameConstants.pathToleranceForLevel(
      level.id,
    );
  }

  static bool canStillBecomeValid({
    required RangoliLevel level,
    required List<int> dotIds,
    Set<int> completedPathIds = const <int>{},
  }) {
    if (dotIds.isEmpty) {
      return true;
    }

    final List<int> sequence =
        _removeConsecutiveDuplicates(
      dotIds,
    );

    for (final RangoliPath path
        in _gameplayPaths(level)) {
      if (completedPathIds.contains(
        path.id,
      )) {
        continue;
      }

      if (_matchesPartialPath(
        path,
        sequence,
      )) {
        return true;
      }
    }

    return false;
  }

  static Set<int> allowedNextDotIds({
    required RangoliLevel level,
    required List<int> currentDotIds,
    Set<int> completedPathIds = const <int>{},
  }) {
    final Set<int> result = <int>{};

    final List<int> sequence =
        _removeConsecutiveDuplicates(
      currentDotIds,
    );

    if (sequence.isEmpty) {
      return validStartDotIds(
        level: level,
        completedPathIds: completedPathIds,
      );
    }

    for (final RangoliPath path
        in _gameplayPaths(level)) {
      if (completedPathIds.contains(
        path.id,
      )) {
        continue;
      }

      _collectNextDotIds(
        path: path,
        sequence: sequence,
        output: result,
      );
    }

    return result.where((int dotId) {
      return level.dotById(dotId)?.isInteractive ==
          true;
    }).toSet();
  }

  static Set<int> validStartDotIds({
    required RangoliLevel level,
    Set<int> completedPathIds = const <int>{},
  }) {
    final Set<int> result = <int>{};

    for (final RangoliPath path
        in _gameplayPaths(level)) {
      if (completedPathIds.contains(path.id) ||
          path.dotIds.isEmpty) {
        continue;
      }

      if (path.isClosed) {
        if (GameConstants.allowRotatedClosedPaths) {
          result.addAll(
            path.dotIds,
          );
        } else {
          result.add(
            path.dotIds.first,
          );
        }

        continue;
      }

      result.add(
        path.dotIds.first,
      );

      if (path.allowReverse &&
          GameConstants.allowReverseOpenPaths) {
        result.add(
          path.dotIds.last,
        );
      }
    }

    return result.where((int dotId) {
      return level.dotById(dotId)?.isInteractive ==
          true;
    }).toSet();
  }

  static bool isLevelComplete({
    required RangoliLevel level,
    required Set<int> completedPathIds,
  }) {
    final List<RangoliPath> requiredPaths =
        _requiredGameplayPaths(
      level,
    );

    if (requiredPaths.isEmpty) {
      return false;
    }

    for (final RangoliPath path
        in requiredPaths) {
      if (!completedPathIds.contains(
        path.id,
      )) {
        return false;
      }
    }

    return true;
  }

  static double completionProgress({
    required RangoliLevel level,
    required Set<int> completedPathIds,
  }) {
    final List<RangoliPath> requiredPaths =
        _requiredGameplayPaths(
      level,
    );

    if (requiredPaths.isEmpty) {
      return 0.0;
    }

    int completed = 0;

    for (final RangoliPath path
        in requiredPaths) {
      if (completedPathIds.contains(
        path.id,
      )) {
        completed++;
      }
    }

    return (completed / requiredPaths.length)
        .clamp(
          0.0,
          1.0,
        )
        .toDouble();
  }

  static List<Offset> expectedPathPoints({
    required RangoliLevel level,
    required RangoliPath path,
    required Size boardSize,
  }) {
    return List<Offset>.unmodifiable(
      _pathPoints(
        level: level,
        path: path,
        boardSize: boardSize,
      ),
    );
  }

  static bool _matchesPath(
    RangoliPath path,
    List<int> sequence,
  ) {
    if (!path.isGameplay) {
      return false;
    }

    if (path.dotIds.length !=
        sequence.length) {
      return false;
    }

    if (!path.isClosed) {
      if (_listsEqual(
        path.dotIds,
        sequence,
      )) {
        return true;
      }

      if (!path.allowReverse ||
          !GameConstants.allowReverseOpenPaths) {
        return false;
      }

      return _listsEqual(
        path.dotIds.reversed.toList(
          growable: false,
        ),
        sequence,
      );
    }

    if (!GameConstants.allowRotatedClosedPaths) {
      if (_listsEqual(
        path.dotIds,
        sequence,
      )) {
        return true;
      }

      if (!path.allowReverse) {
        return false;
      }

      return _listsEqual(
        path.dotIds.reversed.toList(
          growable: false,
        ),
        sequence,
      );
    }

    return _matchesClosedPath(
      path.dotIds,
      sequence,
      allowReverse: path.allowReverse,
    );
  }

  static bool _matchesClosedPath(
    List<int> expected,
    List<int> actual, {
    required bool allowReverse,
  }) {
    if (expected.length != actual.length ||
        expected.isEmpty) {
      return false;
    }

    for (int start = 0;
        start < expected.length;
        start++) {
      bool forwardMatch = true;
      bool reverseMatch = allowReverse;

      for (int index = 0;
          index < expected.length;
          index++) {
        final int forwardIndex =
            (start + index) % expected.length;

        if (expected[forwardIndex] !=
            actual[index]) {
          forwardMatch = false;
        }

        if (allowReverse) {
          final int reverseIndex =
              (start - index) % expected.length;

          if (expected[reverseIndex] !=
              actual[index]) {
            reverseMatch = false;
          }
        }

        if (!forwardMatch && !reverseMatch) {
          break;
        }
      }

      if (forwardMatch || reverseMatch) {
        return true;
      }
    }

    return false;
  }

  static bool _matchesPartialPath(
    RangoliPath path,
    List<int> sequence,
  ) {
    if (!path.isGameplay) {
      return false;
    }

    if (sequence.length >
        path.dotIds.length) {
      return false;
    }

    if (!path.isClosed) {
      if (_isPrefix(
        path.dotIds,
        sequence,
      )) {
        return true;
      }

      if (!path.allowReverse ||
          !GameConstants.allowReverseOpenPaths) {
        return false;
      }

      return _isPrefix(
        path.dotIds.reversed.toList(
          growable: false,
        ),
        sequence,
      );
    }

    if (!GameConstants.allowRotatedClosedPaths) {
      if (_isPrefix(
        path.dotIds,
        sequence,
      )) {
        return true;
      }

      if (!path.allowReverse) {
        return false;
      }

      return _isPrefix(
        path.dotIds.reversed.toList(
          growable: false,
        ),
        sequence,
      );
    }

    return _matchesClosedPartial(
      path.dotIds,
      sequence,
      allowReverse: path.allowReverse,
    );
  }

  static bool _matchesClosedPartial(
    List<int> expected,
    List<int> actual, {
    required bool allowReverse,
  }) {
    if (actual.length > expected.length ||
        actual.isEmpty) {
      return false;
    }

    for (int start = 0;
        start < expected.length;
        start++) {
      bool forwardMatch = true;
      bool reverseMatch = allowReverse;

      for (int index = 0;
          index < actual.length;
          index++) {
        final int forwardIndex =
            (start + index) % expected.length;

        if (expected[forwardIndex] !=
            actual[index]) {
          forwardMatch = false;
        }

        if (allowReverse) {
          final int reverseIndex =
              (start - index) % expected.length;

          if (expected[reverseIndex] !=
              actual[index]) {
            reverseMatch = false;
          }
        }

        if (!forwardMatch && !reverseMatch) {
          break;
        }
      }

      if (forwardMatch || reverseMatch) {
        return true;
      }
    }

    return false;
  }

  static void _collectNextDotIds({
    required RangoliPath path,
    required List<int> sequence,
    required Set<int> output,
  }) {
    if (!path.isGameplay ||
        sequence.length >= path.dotIds.length) {
      return;
    }

    if (!path.isClosed) {
      _collectNextFromDirection(
        expected: path.dotIds,
        sequence: sequence,
        output: output,
      );

      if (path.allowReverse &&
          GameConstants.allowReverseOpenPaths) {
        _collectNextFromDirection(
          expected: path.dotIds.reversed.toList(
            growable: false,
          ),
          sequence: sequence,
          output: output,
        );
      }

      return;
    }

    if (!GameConstants.allowRotatedClosedPaths) {
      _collectNextFromDirection(
        expected: path.dotIds,
        sequence: sequence,
        output: output,
      );

      if (path.allowReverse) {
        _collectNextFromDirection(
          expected: path.dotIds.reversed.toList(
            growable: false,
          ),
          sequence: sequence,
          output: output,
        );
      }

      return;
    }

    final List<int> expected =
        path.dotIds;

    for (int start = 0;
        start < expected.length;
        start++) {
      bool forwardMatch = true;
      bool reverseMatch = path.allowReverse;

      for (int index = 0;
          index < sequence.length;
          index++) {
        final int forwardIndex =
            (start + index) % expected.length;

        if (expected[forwardIndex] !=
            sequence[index]) {
          forwardMatch = false;
        }

        if (path.allowReverse) {
          final int reverseIndex =
              (start - index) % expected.length;

          if (expected[reverseIndex] !=
              sequence[index]) {
            reverseMatch = false;
          }
        }
      }

      if (forwardMatch) {
        final int nextIndex =
            (start + sequence.length) %
                expected.length;

        output.add(
          expected[nextIndex],
        );
      }

      if (reverseMatch) {
        final int nextIndex =
            (start - sequence.length) %
                expected.length;

        output.add(
          expected[nextIndex],
        );
      }
    }
  }

  static void _collectNextFromDirection({
    required List<int> expected,
    required List<int> sequence,
    required Set<int> output,
  }) {
    if (!_isPrefix(
      expected,
      sequence,
    )) {
      return;
    }

    if (sequence.length < expected.length) {
      output.add(
        expected[sequence.length],
      );
    }
  }

  static bool _isPrefix(
    List<int> expected,
    List<int> actual,
  ) {
    if (actual.length > expected.length) {
      return false;
    }

    for (int index = 0;
        index < actual.length;
        index++) {
      if (expected[index] !=
          actual[index]) {
        return false;
      }
    }

    return true;
  }

  static bool _listsEqual(
    List<int> first,
    List<int> second,
  ) {
    if (first.length != second.length) {
      return false;
    }

    for (int index = 0;
        index < first.length;
        index++) {
      if (first[index] != second[index]) {
        return false;
      }
    }

    return true;
  }

  static List<int> _removeConsecutiveDuplicates(
    List<int> values,
  ) {
    if (values.isEmpty) {
      return const <int>[];
    }

    final List<int> result = <int>[
      values.first,
    ];

    for (int index = 1;
        index < values.length;
        index++) {
      if (values[index] != result.last) {
        result.add(
          values[index],
        );
      }
    }

    return result;
  }

  static List<Offset> _pathPoints({
    required RangoliLevel level,
    required RangoliPath path,
    required Size boardSize,
  }) {
    if (path.hasVectorGeometry) {
      return path
          .sampleVectorGeometry(
            stepsPerSegment: 48,
          )
          .map(
            (point) => point.toOffset(
              boardSize,
            ),
          )
          .toList(
            growable: false,
          );
    }

    final List<Offset> result =
        <Offset>[];

    for (final int dotId in path.dotIds) {
      final dot = level.dotById(
        dotId,
      );

      if (dot == null) {
        continue;
      }

      result.add(
        dot.toOffset(
          boardSize,
        ),
      );
    }

    return result;
  }

  static Iterable<RangoliPath> _gameplayPaths(
    RangoliLevel level,
  ) {
    return level.paths.where(
      (RangoliPath path) =>
          path.isGameplay,
    );
  }

  static List<RangoliPath> _requiredGameplayPaths(
    RangoliLevel level,
  ) {
    return level.paths
        .where(
          (RangoliPath path) =>
              path.isGameplay &&
              path.isRequired,
        )
        .toList(
          growable: false,
        );
  }

  static double _resolveTolerance({
    required RangoliLevel level,
    required double? tolerance,
  }) {
    if (tolerance != null) {
      return _sanitizeTolerance(
        tolerance,
      );
    }

    return _sanitizeTolerance(
      GameConstants.pathToleranceForLevel(
        level.id,
      ),
    );
  }

  static double _sanitizeTolerance(
    double tolerance,
  ) {
    if (!tolerance.isFinite ||
        tolerance <= 0) {
      return GameConstants.pathToleranceRadius;
    }

    return tolerance;
  }

  static bool _isValidBoardSize(
    Size size,
  ) {
    return size.width > 0 &&
        size.height > 0 &&
        size.width.isFinite &&
        size.height.isFinite;
  }

  static bool _isFinitePoint(
    Offset point,
  ) {
    return point.dx.isFinite &&
        point.dy.isFinite;
  }
}