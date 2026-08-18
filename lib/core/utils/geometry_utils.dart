import 'dart:math' as math;
import 'dart:ui';

import '../constants/game_constants.dart';

abstract final class GeometryUtils {
  /// Euclidean distance between two points.
  static double distance(
    Offset first,
    Offset second,
  ) {
    return (first - second).distance;
  }

  /// Squared distance between two points.
  ///
  /// Prefer this when only comparing distances because it avoids sqrt().
  static double distanceSquared(
    Offset first,
    Offset second,
  ) {
    final dx = first.dx - second.dx;
    final dy = first.dy - second.dy;

    return (dx * dx) + (dy * dy);
  }

  /// Returns the closest point on the line segment [start] -> [end]
  /// to [point].
  static Offset closestPointOnSegment({
    required Offset point,
    required Offset start,
    required Offset end,
  }) {
    final segment = end - start;

    final lengthSquared =
        (segment.dx * segment.dx) +
        (segment.dy * segment.dy);

    if (lengthSquared <= 0) {
      return start;
    }

    final fromStart = point - start;

    final t = (
      (fromStart.dx * segment.dx) +
      (fromStart.dy * segment.dy)
    ) /
        lengthSquared;

    final clampedT = t.clamp(
      0.0,
      1.0,
    );

    return Offset(
      start.dx + (segment.dx * clampedT),
      start.dy + (segment.dy * clampedT),
    );
  }

  /// Distance between [point] and the nearest point on a segment.
  static double distanceToSegment({
    required Offset point,
    required Offset start,
    required Offset end,
  }) {
    final closest = closestPointOnSegment(
      point: point,
      start: start,
      end: end,
    );

    return distance(
      point,
      closest,
    );
  }

  /// Returns true when [point] lies within [tolerance] pixels
  /// of the segment.
  ///
  /// This will become the foundation of our forgiving path corridor.
  static bool isWithinSegmentCorridor({
    required Offset point,
    required Offset start,
    required Offset end,
    double tolerance =
        GameConstants.pathToleranceRadius,
  }) {
    if (tolerance < 0 ||
        !tolerance.isFinite) {
      return false;
    }

    return distanceToSegment(
          point: point,
          start: start,
          end: end,
        ) <=
        tolerance;
  }

  /// Returns the nearest distance from [point] to any segment
  /// in a polyline.
  ///
  /// Returns infinity when fewer than two path points exist.
  static double distanceToPolyline({
    required Offset point,
    required List<Offset> pathPoints,
    bool isClosed = false,
  }) {
    if (pathPoints.length < 2) {
      return double.infinity;
    }

    var nearestDistance =
        double.infinity;

    for (var index = 0;
        index < pathPoints.length - 1;
        index++) {
      final currentDistance =
          distanceToSegment(
        point: point,
        start: pathPoints[index],
        end: pathPoints[index + 1],
      );

      if (currentDistance <
          nearestDistance) {
        nearestDistance =
            currentDistance;
      }
    }

    if (isClosed &&
        pathPoints.length > 2) {
      final closingDistance =
          distanceToSegment(
        point: point,
        start: pathPoints.last,
        end: pathPoints.first,
      );

      if (closingDistance <
          nearestDistance) {
        nearestDistance =
            closingDistance;
      }
    }

    return nearestDistance;
  }

  /// Returns true when [point] is inside the tolerance corridor
  /// of any segment in [pathPoints].
  static bool isWithinPolylineCorridor({
    required Offset point,
    required List<Offset> pathPoints,
    bool isClosed = false,
    double tolerance =
        GameConstants.pathToleranceRadius,
  }) {
    return distanceToPolyline(
          point: point,
          pathPoints: pathPoints,
          isClosed: isClosed,
        ) <=
        tolerance;
  }

  /// Linear interpolation between two points.
  ///
  /// t = 0 returns [start].
  /// t = 1 returns [end].
  static Offset lerp(
    Offset start,
    Offset end,
    double t,
  ) {
    final safeT = t.clamp(
      0.0,
      1.0,
    );

    return Offset(
      start.dx +
          ((end.dx - start.dx) * safeT),
      start.dy +
          ((end.dy - start.dy) * safeT),
    );
  }

  /// Returns the midpoint between two points.
  static Offset midpoint(
    Offset first,
    Offset second,
  ) {
    return Offset(
      (first.dx + second.dx) / 2,
      (first.dy + second.dy) / 2,
    );
  }

  /// Length of an entire polyline.
  static double polylineLength(
    List<Offset> points, {
    bool isClosed = false,
  }) {
    if (points.length < 2) {
      return 0;
    }

    var total = 0.0;

    for (var index = 0;
        index < points.length - 1;
        index++) {
      total += distance(
        points[index],
        points[index + 1],
      );
    }

    if (isClosed &&
        points.length > 2) {
      total += distance(
        points.last,
        points.first,
      );
    }

    return total;
  }

  /// Converts a normalized 0–1 point into board coordinates.
  static Offset normalizedToBoard({
    required Offset normalized,
    required Size boardSize,
  }) {
    return Offset(
      normalized.dx * boardSize.width,
      normalized.dy * boardSize.height,
    );
  }

  /// Converts a board coordinate into a normalized 0–1 coordinate.
  static Offset boardToNormalized({
    required Offset point,
    required Size boardSize,
    bool clamp = true,
  }) {
    if (!_isValidSize(
      boardSize,
    )) {
      return Offset.zero;
    }

    var x =
        point.dx / boardSize.width;

    var y =
        point.dy / boardSize.height;

    if (clamp) {
      x = x.clamp(
        GameConstants.normalizedMinimum,
        GameConstants.normalizedMaximum,
      );

      y = y.clamp(
        GameConstants.normalizedMinimum,
        GameConstants.normalizedMaximum,
      );
    }

    return Offset(
      x,
      y,
    );
  }

  /// Returns whether a normalized coordinate is inside 0–1 bounds.
  static bool isNormalizedPoint(
    Offset point,
  ) {
    return point.dx.isFinite &&
        point.dy.isFinite &&
        point.dx >=
            GameConstants.normalizedMinimum &&
        point.dx <=
            GameConstants.normalizedMaximum &&
        point.dy >=
            GameConstants.normalizedMinimum &&
        point.dy <=
            GameConstants.normalizedMaximum;
  }

  /// Angle from [start] to [end], in radians.
  static double angleBetween(
    Offset start,
    Offset end,
  ) {
    return math.atan2(
      end.dy - start.dy,
      end.dx - start.dx,
    );
  }

  /// Difference between two angles, normalized to -pi...pi.
  static double angleDifference(
    double first,
    double second,
  ) {
    var difference =
        second - first;

    while (difference >
        math.pi) {
      difference -=
          math.pi * 2;
    }

    while (difference <
        -math.pi) {
      difference +=
          math.pi * 2;
    }

    return difference;
  }

  /// Returns whether [point] lies inside the board.
  static bool isInsideBoard({
    required Offset point,
    required Size boardSize,
  }) {
    if (!_isValidSize(
      boardSize,
    )) {
      return false;
    }

    return point.dx >= 0 &&
        point.dy >= 0 &&
        point.dx <= boardSize.width &&
        point.dy <= boardSize.height;
  }

  static bool _isValidSize(
    Size size,
  ) {
    return size.width > 0 &&
        size.height > 0 &&
        size.width.isFinite &&
        size.height.isFinite;
  }
}
