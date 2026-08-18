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

/// Geometry information calculated when the player's actual
/// finger stroke is checked against the intended Rangoli path.
class PathGeometryValidation {
  const PathGeometryValidation({
    required this.isValid,
    required this.checkedPoints,
    required this.maxDeviation,
    required this.averageDeviation,
    required this.tolerance,
  });

  final bool isValid;

  /// Number of finger points inspected.
  final int checkedPoints;

  /// Furthest distance any finger point moved away from
  /// the intended path.
  final double maxDeviation;

  /// Average distance from the player's finger path to
  /// the intended Rangoli path.
  final double averageDeviation;

  /// Allowed distance from the intended path.
  ///
  /// This is difficulty-adjusted unless an explicit tolerance
  /// was supplied by the caller.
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

  /// True when actual finger coordinates were supplied
  /// and corridor validation was performed.
  final bool geometryChecked;

  /// True when the finger stroke remained inside the
  /// acceptable path corridor.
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
      status ==
      PathValidationStatus.alreadyCompleted;
}

/// Validates player strokes against Rangoli level data.
///
/// Validation has two layers:
///
/// 1. Dot sequence validation
///    The player must visit the correct Rangoli dots
///    in the correct order.
///
/// 2. Optional geometry validation
///    The actual finger stroke must remain reasonably
///    close to the expected path.
///
/// Geometry validation is optional so callers that only
/// provide dot IDs continue working.
///
/// Geometry tolerance is difficulty-aware:
///
/// Beginner -> 1.25x
/// Easy     -> 1.15x
/// Medium   -> 1.00x
/// Hard     -> 0.92x
/// Master   -> 0.85x
///
/// Explicit [tolerance] values always override automatic
/// difficulty tuning.
abstract final class PathValidationSystem {
  /// Validates a completed finger stroke.
  ///
  /// [dotIds] contains the dots reached through snapping.
  ///
  /// When [drawnPoints] and [boardSize] are supplied, the
  /// player's actual finger path is also checked against the
  /// expected Rangoli path corridor.
  ///
  /// When [tolerance] is null, the value is automatically
  /// selected from the campaign level difficulty.
  static PathValidationResult validateStroke({
    required RangoliLevel level,
    required List<int> dotIds,
    Set<int> completedPathIds = const <int>{},
    List<Offset>? drawnPoints,
    Size? boardSize,
    double? tolerance,
  }) {
    final cleanedSequence =
        _removeConsecutiveDuplicates(
      dotIds,
    );

    if (cleanedSequence.length <
        GameConstants.minimumDotsPerPath) {
      return const PathValidationResult(
        status:
            PathValidationStatus.invalid,
      );
    }

    for (final path in level.paths) {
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
              PathValidationStatus
                  .alreadyCompleted,
          path: path,
          matchedPathId: path.id,
        );
      }

      final shouldCheckGeometry =
          drawnPoints != null &&
          boardSize != null &&
          drawnPoints.length >= 2 &&
          _isValidBoardSize(
            boardSize,
          );

      if (!shouldCheckGeometry) {
        return PathValidationResult(
          status:
              PathValidationStatus.valid,
          path: path,
          matchedPathId: path.id,
        );
      }

      final geometry =
          validatePathGeometry(
        level: level,
        path: path,
        drawnPoints: drawnPoints,
        boardSize: boardSize,
        tolerance: tolerance,
      );

      if (!geometry.isValid) {
        return PathValidationResult(
          status:
              PathValidationStatus.invalid,
          path: path,
          matchedPathId: path.id,
          geometryChecked: true,
          geometryValid: false,
          maxDeviation:
              geometry.maxDeviation,
          averageDeviation:
              geometry.averageDeviation,
        );
      }

      return PathValidationResult(
        status:
            PathValidationStatus.valid,
        path: path,
        matchedPathId: path.id,
        geometryChecked: true,
        geometryValid: true,
        maxDeviation:
            geometry.maxDeviation,
        averageDeviation:
            geometry.averageDeviation,
      );
    }

    if (canStillBecomeValid(
      level: level,
      dotIds: cleanedSequence,
      completedPathIds:
          completedPathIds,
    )) {
      return const PathValidationResult(
        status:
            PathValidationStatus.incomplete,
      );
    }

    return const PathValidationResult(
      status:
          PathValidationStatus.invalid,
    );
  }

  /// Checks the player's actual finger coordinates against
  /// the intended Rangoli line.
  ///
  /// Each finger point must remain inside the tolerance
  /// corridor surrounding the expected path.
  ///
  /// If [tolerance] is not supplied, campaign difficulty
  /// automatically determines the corridor width.
  static PathGeometryValidation
      validatePathGeometry({
    required RangoliLevel level,
    required RangoliPath path,
    required List<Offset> drawnPoints,
    required Size boardSize,
    double? tolerance,
  }) {
    final safeTolerance =
        _resolveTolerance(
      level: level,
      tolerance: tolerance,
    );

    if (!_isValidBoardSize(
          boardSize,
        ) ||
        drawnPoints.length < 2) {
      return PathGeometryValidation(
        isValid: false,
        checkedPoints: 0,
        maxDeviation:
            double.infinity,
        averageDeviation:
            double.infinity,
        tolerance:
            safeTolerance,
      );
    }

    final expectedPoints =
        _pathPoints(
      level: level,
      path: path,
      boardSize: boardSize,
    );

    if (expectedPoints.length < 2) {
      return PathGeometryValidation(
        isValid: false,
        checkedPoints: 0,
        maxDeviation:
            double.infinity,
        averageDeviation:
            double.infinity,
        tolerance:
            safeTolerance,
      );
    }

    var checkedPoints = 0;
    var totalDeviation = 0.0;
    var maxDeviation = 0.0;

    for (final point in drawnPoints) {
      if (!_isFinitePoint(
        point,
      )) {
        continue;
      }

      final deviation =
          GeometryUtils.distanceToPolyline(
        point: point,
        pathPoints: expectedPoints,
        isClosed: path.isClosed,
      );

      if (!deviation.isFinite) {
        continue;
      }

      checkedPoints++;

      totalDeviation +=
          deviation;

      if (deviation >
          maxDeviation) {
        maxDeviation =
            deviation;
      }
    }

    if (checkedPoints == 0) {
      return PathGeometryValidation(
        isValid: false,
        checkedPoints: 0,
        maxDeviation:
            double.infinity,
        averageDeviation:
            double.infinity,
        tolerance:
            safeTolerance,
      );
    }

    final averageDeviation =
        totalDeviation /
        checkedPoints;

    return PathGeometryValidation(
      isValid:
          maxDeviation <=
          safeTolerance,
      checkedPoints:
          checkedPoints,
      maxDeviation:
          maxDeviation,
      averageDeviation:
          averageDeviation,
      tolerance:
          safeTolerance,
    );
  }

  /// Returns the effective geometry tolerance for a level.
  ///
  /// Useful for tests and future debugging UI.
  static double toleranceForLevel(
    RangoliLevel level,
  ) {
    return GameConstants
        .pathToleranceForLevel(
      level.id,
    );
  }

  /// Returns true while drawing when the current snapped
  /// sequence could still become one of the unfinished paths.
  static bool canStillBecomeValid({
    required RangoliLevel level,
    required List<int> dotIds,
    Set<int> completedPathIds = const <int>{},
  }) {
    if (dotIds.isEmpty) {
      return true;
    }

    final sequence =
        _removeConsecutiveDuplicates(
      dotIds,
    );

    for (final path in level.paths) {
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

  /// Returns valid next target dot IDs for the player's
  /// current snapped sequence.
  static Set<int> allowedNextDotIds({
    required RangoliLevel level,
    required List<int> currentDotIds,
    Set<int> completedPathIds = const <int>{},
  }) {
    final result = <int>{};

    final sequence =
        _removeConsecutiveDuplicates(
      currentDotIds,
    );

    if (sequence.isEmpty) {
      return validStartDotIds(
        level: level,
        completedPathIds:
            completedPathIds,
      );
    }

    for (final path in level.paths) {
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

    return result;
  }

  /// Returns all legal starting dots for unfinished paths.
  static Set<int> validStartDotIds({
    required RangoliLevel level,
    Set<int> completedPathIds = const <int>{},
  }) {
    final result = <int>{};

    for (final path in level.paths) {
      if (completedPathIds.contains(
            path.id,
          ) ||
          path.dotIds.isEmpty) {
        continue;
      }

      if (path.isClosed) {
        if (GameConstants
            .allowRotatedClosedPaths) {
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

      if (GameConstants
          .allowReverseOpenPaths) {
        result.add(
          path.dotIds.last,
        );
      }
    }

    return result;
  }

  /// Returns true after every required level path has
  /// been completed.
  static bool isLevelComplete({
    required RangoliLevel level,
    required Set<int> completedPathIds,
  }) {
    if (level.paths.isEmpty) {
      return false;
    }

    for (final path in level.paths) {
      if (!completedPathIds.contains(
        path.id,
      )) {
        return false;
      }
    }

    return true;
  }

  /// Level completion progress from 0.0 to 1.0.
  static double completionProgress({
    required RangoliLevel level,
    required Set<int> completedPathIds,
  }) {
    if (level.paths.isEmpty) {
      return 0.0;
    }

    var completed = 0;

    for (final path in level.paths) {
      if (completedPathIds.contains(
        path.id,
      )) {
        completed++;
      }
    }

    return (completed /
            level.paths.length)
        .clamp(
          0.0,
          1.0,
        )
        .toDouble();
  }

  /// Returns the expected pixel positions for a Rangoli path.
  ///
  /// Useful for hints, debugging and future visual validation.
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

      if (!GameConstants
          .allowReverseOpenPaths) {
        return false;
      }

      return _listsEqual(
        path.dotIds.reversed
            .toList(),
        sequence,
      );
    }

    if (!GameConstants
        .allowRotatedClosedPaths) {
      if (_listsEqual(
        path.dotIds,
        sequence,
      )) {
        return true;
      }

      return _listsEqual(
        path.dotIds.reversed
            .toList(),
        sequence,
      );
    }

    return _matchesClosedPath(
      path.dotIds,
      sequence,
    );
  }

  static bool _matchesClosedPath(
    List<int> expected,
    List<int> actual,
  ) {
    if (expected.length !=
            actual.length ||
        expected.isEmpty) {
      return false;
    }

    for (var start = 0;
        start < expected.length;
        start++) {
      var forwardMatch = true;
      var reverseMatch = true;

      for (var index = 0;
          index < expected.length;
          index++) {
        final forwardIndex =
            (start + index) %
            expected.length;

        final reverseIndex =
            (start - index) %
            expected.length;

        if (expected[
                forwardIndex] !=
            actual[index]) {
          forwardMatch = false;
        }

        if (expected[
                reverseIndex] !=
            actual[index]) {
          reverseMatch = false;
        }

        if (!forwardMatch &&
            !reverseMatch) {
          break;
        }
      }

      if (forwardMatch ||
          reverseMatch) {
        return true;
      }
    }

    return false;
  }

  static bool _matchesPartialPath(
    RangoliPath path,
    List<int> sequence,
  ) {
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

      if (!GameConstants
          .allowReverseOpenPaths) {
        return false;
      }

      return _isPrefix(
        path.dotIds.reversed
            .toList(),
        sequence,
      );
    }

    if (!GameConstants
        .allowRotatedClosedPaths) {
      return _isPrefix(
            path.dotIds,
            sequence,
          ) ||
          _isPrefix(
            path.dotIds.reversed
                .toList(),
            sequence,
          );
    }

    return _matchesClosedPartial(
      path.dotIds,
      sequence,
    );
  }

  static bool _matchesClosedPartial(
    List<int> expected,
    List<int> actual,
  ) {
    if (actual.length >
            expected.length ||
        actual.isEmpty) {
      return false;
    }

    for (var start = 0;
        start < expected.length;
        start++) {
      var forwardMatch = true;
      var reverseMatch = true;

      for (var index = 0;
          index < actual.length;
          index++) {
        final forwardIndex =
            (start + index) %
            expected.length;

        final reverseIndex =
            (start - index) %
            expected.length;

        if (expected[
                forwardIndex] !=
            actual[index]) {
          forwardMatch = false;
        }

        if (expected[
                reverseIndex] !=
            actual[index]) {
          reverseMatch = false;
        }

        if (!forwardMatch &&
            !reverseMatch) {
          break;
        }
      }

      if (forwardMatch ||
          reverseMatch) {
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
    if (sequence.length >=
        path.dotIds.length) {
      return;
    }

    if (!path.isClosed) {
      _collectNextFromDirection(
        expected:
            path.dotIds,
        sequence:
            sequence,
        output:
            output,
      );

      if (GameConstants
          .allowReverseOpenPaths) {
        _collectNextFromDirection(
          expected:
              path.dotIds.reversed
                  .toList(),
          sequence:
              sequence,
          output:
              output,
        );
      }

      return;
    }

    if (!GameConstants
        .allowRotatedClosedPaths) {
      _collectNextFromDirection(
        expected:
            path.dotIds,
        sequence:
            sequence,
        output:
            output,
      );

      _collectNextFromDirection(
        expected:
            path.dotIds.reversed
                .toList(),
        sequence:
            sequence,
        output:
            output,
      );

      return;
    }

    final expected =
        path.dotIds;

    for (var start = 0;
        start < expected.length;
        start++) {
      var forwardMatch = true;
      var reverseMatch = true;

      for (var index = 0;
          index < sequence.length;
          index++) {
        final forwardIndex =
            (start + index) %
            expected.length;

        final reverseIndex =
            (start - index) %
            expected.length;

        if (expected[
                forwardIndex] !=
            sequence[index]) {
          forwardMatch = false;
        }

        if (expected[
                reverseIndex] !=
            sequence[index]) {
          reverseMatch = false;
        }
      }

      if (forwardMatch) {
        final nextIndex =
            (start +
                    sequence.length) %
                expected.length;

        output.add(
          expected[nextIndex],
        );
      }

      if (reverseMatch) {
        final nextIndex =
            (start -
                    sequence.length) %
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

    if (sequence.length <
        expected.length) {
      output.add(
        expected[
            sequence.length],
      );
    }
  }

  static bool _isPrefix(
    List<int> expected,
    List<int> actual,
  ) {
    if (actual.length >
        expected.length) {
      return false;
    }

    for (var index = 0;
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
    if (first.length !=
        second.length) {
      return false;
    }

    for (var index = 0;
        index < first.length;
        index++) {
      if (first[index] !=
          second[index]) {
        return false;
      }
    }

    return true;
  }

  static List<int>
      _removeConsecutiveDuplicates(
    List<int> values,
  ) {
    if (values.isEmpty) {
      return const <int>[];
    }

    final result = <int>[
      values.first,
    ];

    for (var index = 1;
        index < values.length;
        index++) {
      if (values[index] !=
          result.last) {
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
    final result =
        <Offset>[];

    for (final dotId
        in path.dotIds) {
      final dot =
          level.dotById(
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

  /// Resolves the final geometry tolerance.
  ///
  /// An explicit caller-supplied value always wins.
  ///
  /// Otherwise use the campaign difficulty:
  ///
  /// Beginner 20px × 1.25 = 25px
  /// Easy     20px × 1.15 = 23px
  /// Medium   20px × 1.00 = 20px
  /// Hard     20px × 0.92 = 18.4px
  /// Master   20px × 0.85 = 17px
  static double _resolveTolerance({
    required RangoliLevel level,
    required double? tolerance,
  }) {
    if (tolerance != null) {
      return _sanitizeTolerance(
        tolerance,
      );
    }

    final difficultyTolerance =
        GameConstants.pathToleranceForLevel(
      level.id,
    );

    return _sanitizeTolerance(
      difficultyTolerance,
    );
  }

  static double _sanitizeTolerance(
    double tolerance,
  ) {
    if (!tolerance.isFinite ||
        tolerance <= 0) {
      return GameConstants
          .pathToleranceRadius;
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