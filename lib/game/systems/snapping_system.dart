import 'dart:math' as math;
import 'dart:ui';

import '../../core/constants/game_constants.dart';
import '../../models/rangoli_dot.dart';

class SnapResult {
  const SnapResult({
    required this.dot,
    required this.position,
    required this.distance,
    required this.snapRadius,
  });

  final RangoliDot dot;

  final Offset position;

  final double distance;

  final double snapRadius;

  double get strength {
    if (snapRadius <= 0) {
      return 0.0;
    }

    return (1.0 - (distance / snapRadius)).clamp(0.0, 1.0).toDouble();
  }

  bool get isStrongSnap => strength >= 0.60;
}

abstract final class SnappingSystem {
  static const double _minimumProgressRatio = 0.48;

  static const double _startContactRadiusFactor = 0.50;

  static const double _successiveContactRadiusFactor = 0.48;

  static const double _segmentContactRatio = 0.42;

  static const double _minimumStartContactRadius = 7.0;

  static const double _maximumStartContactRadius = 12.0;

  static const double _minimumSuccessiveContactRadius = 6.0;

  static const double _maximumSuccessiveContactRadius = 11.0;

  static SnapResult? trySnap({
    required Offset touchPoint,
    required Size boardSize,
    required Iterable<RangoliDot> dots,
    Set<int>? allowedDotIds,
    bool anchorsOnly = false,
    double? snapRadius,
    int? levelNumber,
    Offset? previousSnappedPoint,
  }) {
    if (!_isValidBoardSize(boardSize) || !_isFiniteOffset(touchPoint)) {
      return null;
    }

    final double effectiveRadius = _effectiveRadius(
      boardSize: boardSize,
      snapRadius: snapRadius,
      levelNumber: levelNumber,
    );

    final double radiusSquared = effectiveRadius * effectiveRadius;

    RangoliDot? nearestDot;
    Offset? nearestPosition;

    double nearestDistanceSquared = double.infinity;

    for (final RangoliDot dot in dots) {
      if (!dot.isInteractive) {
        continue;
      }

      if (anchorsOnly && !dot.isAnchor) {
        continue;
      }

      if (allowedDotIds != null && !allowedDotIds.contains(dot.id)) {
        continue;
      }

      final Offset dotPosition = dot.toOffset(boardSize);

      if (!_isFiniteOffset(dotPosition)) {
        continue;
      }

      final double distanceSquared = SnappingSystem.distanceSquared(
        touchPoint,
        dotPosition,
      );

      if (distanceSquared > radiusSquared) {
        continue;
      }

      if (distanceSquared < nearestDistanceSquared) {
        nearestDistanceSquared = distanceSquared;

        nearestDot = dot;
        nearestPosition = dotPosition;
      }
    }

    if (nearestDot == null || nearestPosition == null) {
      return null;
    }

    if (!_passesSuccessiveSnapHysteresis(
      touchPoint: touchPoint,
      candidatePoint: nearestPosition,
      previousSnappedPoint: previousSnappedPoint,
    )) {
      return null;
    }

    final double distanceToCandidate = math.sqrt(nearestDistanceSquared);

    final double contactRadius = _contactRadius(
      effectiveRadius: effectiveRadius,
      candidatePoint: nearestPosition,
      previousSnappedPoint: previousSnappedPoint,
    );

    if (distanceToCandidate > contactRadius) {
      return null;
    }

    return SnapResult(
      dot: nearestDot,
      position: nearestPosition,
      distance: distanceToCandidate,
      snapRadius: effectiveRadius,
    );
  }

  static SnapResult? nearestDot({
    required Offset touchPoint,
    required Size boardSize,
    required Iterable<RangoliDot> dots,
    Set<int>? allowedDotIds,
    bool anchorsOnly = false,
    int? levelNumber,
  }) {
    if (!_isValidBoardSize(boardSize) || !_isFiniteOffset(touchPoint)) {
      return null;
    }

    RangoliDot? nearestDot;
    Offset? nearestPosition;

    double nearestDistanceSquared = double.infinity;

    for (final RangoliDot dot in dots) {
      if (!dot.isInteractive) {
        continue;
      }

      if (anchorsOnly && !dot.isAnchor) {
        continue;
      }

      if (allowedDotIds != null && !allowedDotIds.contains(dot.id)) {
        continue;
      }

      final Offset dotPosition = dot.toOffset(boardSize);

      if (!_isFiniteOffset(dotPosition)) {
        continue;
      }

      final double distanceSquared = SnappingSystem.distanceSquared(
        touchPoint,
        dotPosition,
      );

      if (distanceSquared < nearestDistanceSquared) {
        nearestDistanceSquared = distanceSquared;

        nearestDot = dot;
        nearestPosition = dotPosition;
      }
    }

    if (nearestDot == null || nearestPosition == null) {
      return null;
    }

    return SnapResult(
      dot: nearestDot,
      position: nearestPosition,
      distance: math.sqrt(nearestDistanceSquared),
      snapRadius: radiusForBoard(boardSize, levelNumber: levelNumber),
    );
  }

  static Offset positionForDot({
    required RangoliDot dot,
    required Size boardSize,
  }) {
    return dot.toOffset(boardSize);
  }

  static double radiusForBoard(
    Size boardSize, {
    double factor = GameConstants.snapRadiusFactor,
    int? levelNumber,
  }) {
    if (!_isValidBoardSize(boardSize)) {
      return GameConstants.minimumSnapRadius;
    }

    final double safeFactor = factor.isFinite && factor > 0
        ? factor
        : GameConstants.snapRadiusFactor;

    final double baseRadius = (boardSize.shortestSide * safeFactor)
        .clamp(GameConstants.minimumSnapRadius, GameConstants.maximumSnapRadius)
        .toDouble();

    if (levelNumber == null) {
      return baseRadius;
    }

    return GameConstants.adjustedSnapRadius(levelNumber, baseRadius);
  }

  static bool isNearDot({
    required Offset touchPoint,
    required RangoliDot dot,
    required Size boardSize,
    double? snapRadius,
    int? levelNumber,
  }) {
    if (!dot.isInteractive) {
      return false;
    }

    if (!_isValidBoardSize(boardSize) || !_isFiniteOffset(touchPoint)) {
      return false;
    }

    final Offset dotPosition = dot.toOffset(boardSize);

    if (!_isFiniteOffset(dotPosition)) {
      return false;
    }

    final double effectiveRadius = _effectiveRadius(
      boardSize: boardSize,
      snapRadius: snapRadius,
      levelNumber: levelNumber,
    );

    final double distanceSquared = SnappingSystem.distanceSquared(
      touchPoint,
      dotPosition,
    );

    final double radiusSquared = effectiveRadius * effectiveRadius;

    return distanceSquared <= radiusSquared;
  }

  static double distanceToDot({
    required Offset touchPoint,
    required RangoliDot dot,
    required Size boardSize,
  }) {
    if (!_isValidBoardSize(boardSize) || !_isFiniteOffset(touchPoint)) {
      return double.infinity;
    }

    final Offset dotPosition = dot.toOffset(boardSize);

    if (!_isFiniteOffset(dotPosition)) {
      return double.infinity;
    }

    return math.sqrt(SnappingSystem.distanceSquared(touchPoint, dotPosition));
  }

  static Offset snapOrOriginal({
    required Offset touchPoint,
    required Size boardSize,
    required Iterable<RangoliDot> dots,
    Set<int>? allowedDotIds,
    bool anchorsOnly = false,
    double? snapRadius,
    int? levelNumber,
  }) {
    final SnapResult? result = trySnap(
      touchPoint: touchPoint,
      boardSize: boardSize,
      dots: dots,
      allowedDotIds: allowedDotIds,
      anchorsOnly: anchorsOnly,
      snapRadius: snapRadius,
      levelNumber: levelNumber,
    );

    return result?.position ?? touchPoint;
  }

  static bool canSnap({
    required Offset touchPoint,
    required Size boardSize,
    required Iterable<RangoliDot> dots,
    Set<int>? allowedDotIds,
    bool anchorsOnly = false,
    double? snapRadius,
    int? levelNumber,
  }) {
    return trySnap(
          touchPoint: touchPoint,
          boardSize: boardSize,
          dots: dots,
          allowedDotIds: allowedDotIds,
          anchorsOnly: anchorsOnly,
          snapRadius: snapRadius,
          levelNumber: levelNumber,
        ) !=
        null;
  }

  static double distanceSquared(Offset first, Offset second) {
    final double dx = first.dx - second.dx;

    final double dy = first.dy - second.dy;

    return (dx * dx) + (dy * dy);
  }

  static bool _passesSuccessiveSnapHysteresis({
    required Offset touchPoint,
    required Offset candidatePoint,
    required Offset? previousSnappedPoint,
  }) {
    if (previousSnappedPoint == null ||
        !_isFiniteOffset(previousSnappedPoint)) {
      return true;
    }

    final double segmentDistance = math.sqrt(
      distanceSquared(previousSnappedPoint, candidatePoint),
    );

    if (segmentDistance <= 1e-9) {
      return true;
    }

    final double distanceToPrevious = math.sqrt(
      distanceSquared(touchPoint, previousSnappedPoint),
    );

    final double distanceToCandidate = math.sqrt(
      distanceSquared(touchPoint, candidatePoint),
    );

    final double minimumProgress = segmentDistance * _minimumProgressRatio;

    return distanceToPrevious >= minimumProgress &&
        distanceToCandidate < distanceToPrevious;
  }

  static double _contactRadius({
    required double effectiveRadius,
    required Offset candidatePoint,
    required Offset? previousSnappedPoint,
  }) {
    if (previousSnappedPoint == null ||
        !_isFiniteOffset(previousSnappedPoint)) {
      return (effectiveRadius * _startContactRadiusFactor)
          .clamp(_minimumStartContactRadius, _maximumStartContactRadius)
          .toDouble();
    }

    var contactRadius = effectiveRadius * _successiveContactRadiusFactor;

    final segmentDistance = math.sqrt(
      distanceSquared(previousSnappedPoint, candidatePoint),
    );

    if (segmentDistance > 1e-9) {
      contactRadius = math.min(
        contactRadius,
        segmentDistance * _segmentContactRatio,
      );
    }

    return contactRadius
        .clamp(_minimumSuccessiveContactRadius, _maximumSuccessiveContactRadius)
        .toDouble();
  }

  static double _effectiveRadius({
    required Size boardSize,
    required double? snapRadius,
    required int? levelNumber,
  }) {
    if (snapRadius != null) {
      return _sanitizeRadius(snapRadius);
    }

    return radiusForBoard(boardSize, levelNumber: levelNumber);
  }

  static double _sanitizeRadius(double radius) {
    if (!radius.isFinite || radius <= 0) {
      return GameConstants.minimumSnapRadius;
    }

    return radius;
  }

  static bool _isValidBoardSize(Size size) {
    return size.width > 0 &&
        size.height > 0 &&
        size.width.isFinite &&
        size.height.isFinite;
  }

  static bool _isFiniteOffset(Offset point) {
    return point.dx.isFinite && point.dy.isFinite;
  }
}
