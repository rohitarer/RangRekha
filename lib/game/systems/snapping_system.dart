import 'dart:math' as math;
import 'dart:ui';

import '../../core/constants/game_constants.dart';
import '../../models/rangoli_dot.dart';

/// Result returned when a finger position successfully snaps
/// to a Rangoli dot.
class SnapResult {
  const SnapResult({
    required this.dot,
    required this.position,
    required this.distance,
    required this.snapRadius,
  });

  /// The Rangoli dot selected by the snapping system.
  final RangoliDot dot;

  /// Exact pixel position of the dot on the current board.
  final Offset position;

  /// Distance in logical pixels between the finger and the dot.
  final double distance;

  /// Magnetic radius that was accepted for this snap.
  final double snapRadius;

  /// How strongly the touch snapped to the dot.
  ///
  /// 1.0 = exactly on the dot.
  /// 0.0 = at the outer edge of the snap radius.
  double get strength {
    if (snapRadius <= 0) {
      return 0;
    }

    return (1.0 - (distance / snapRadius))
        .clamp(
          0.0,
          1.0,
        )
        .toDouble();
  }

  /// True when the player's finger is particularly close
  /// to the target dot.
  bool get isStrongSnap =>
      strength >= 0.60;
}

/// Handles magnetic snapping between finger positions
/// and normalized Rangoli dots.
///
/// This system contains no UI or gesture state.
///
/// Difficulty behavior:
///
/// Beginner -> larger, forgiving snap radius
/// Easy     -> slightly larger snap radius
/// Medium   -> normal snap radius
/// Hard     -> slightly tighter snap radius
/// Master   -> tightest campaign snap radius
///
/// Explicit [snapRadius] values always take priority over
/// difficulty-derived values.
abstract final class SnappingSystem {
  /// Finds the nearest allowed dot inside the magnetic
  /// snapping radius.
  ///
  /// Returns null when no valid candidate is close enough.
  ///
  /// [allowedDotIds] can restrict snapping to only dots
  /// permitted by the active Rangoli path.
  ///
  /// When [levelNumber] is provided, the snap radius is
  /// automatically adjusted for that campaign difficulty.
  static SnapResult? trySnap({
    required Offset touchPoint,
    required Size boardSize,
    required Iterable<RangoliDot> dots,
    Set<int>? allowedDotIds,
    bool anchorsOnly = false,
    double? snapRadius,
    int? levelNumber,
  }) {
    if (!_isValidBoardSize(
          boardSize,
        ) ||
        !_isFiniteOffset(
          touchPoint,
        )) {
      return null;
    }

    final effectiveRadius =
        _effectiveRadius(
      boardSize: boardSize,
      snapRadius: snapRadius,
      levelNumber: levelNumber,
    );

    final radiusSquared =
        effectiveRadius *
        effectiveRadius;

    RangoliDot? nearestDot;
    Offset? nearestPosition;

    var nearestDistanceSquared =
        double.infinity;

    for (final dot in dots) {
      if (anchorsOnly &&
          !dot.isAnchor) {
        continue;
      }

      if (allowedDotIds != null &&
          !allowedDotIds.contains(
            dot.id,
          )) {
        continue;
      }

      final dotPosition =
          dot.toOffset(
        boardSize,
      );

      if (!_isFiniteOffset(
        dotPosition,
      )) {
        continue;
      }

      final distanceSquared =
          SnappingSystem.distanceSquared(
        touchPoint,
        dotPosition,
      );

      if (distanceSquared >
          radiusSquared) {
        continue;
      }

      if (distanceSquared <
          nearestDistanceSquared) {
        nearestDistanceSquared =
            distanceSquared;

        nearestDot = dot;
        nearestPosition =
            dotPosition;
      }
    }

    if (nearestDot == null ||
        nearestPosition == null) {
      return null;
    }

    return SnapResult(
      dot: nearestDot,
      position: nearestPosition,
      distance: math.sqrt(
        nearestDistanceSquared,
      ),
      snapRadius:
          effectiveRadius,
    );
  }

  /// Finds the geometrically nearest allowed dot even when
  /// that dot is outside the normal magnetic radius.
  ///
  /// Useful for:
  /// - hints
  /// - debugging
  /// - tutorials
  /// - validation tools
  ///
  /// [levelNumber] does not change which dot is selected,
  /// because this method deliberately ignores snapping distance.
  /// It only changes the radius reported in [SnapResult].
  static SnapResult? nearestDot({
    required Offset touchPoint,
    required Size boardSize,
    required Iterable<RangoliDot> dots,
    Set<int>? allowedDotIds,
    bool anchorsOnly = false,
    int? levelNumber,
  }) {
    if (!_isValidBoardSize(
          boardSize,
        ) ||
        !_isFiniteOffset(
          touchPoint,
        )) {
      return null;
    }

    RangoliDot? nearestDot;
    Offset? nearestPosition;

    var nearestDistanceSquared =
        double.infinity;

    for (final dot in dots) {
      if (anchorsOnly &&
          !dot.isAnchor) {
        continue;
      }

      if (allowedDotIds != null &&
          !allowedDotIds.contains(
            dot.id,
          )) {
        continue;
      }

      final dotPosition =
          dot.toOffset(
        boardSize,
      );

      if (!_isFiniteOffset(
        dotPosition,
      )) {
        continue;
      }

      final distanceSquared =
          SnappingSystem.distanceSquared(
        touchPoint,
        dotPosition,
      );

      if (distanceSquared <
          nearestDistanceSquared) {
        nearestDistanceSquared =
            distanceSquared;

        nearestDot = dot;
        nearestPosition =
            dotPosition;
      }
    }

    if (nearestDot == null ||
        nearestPosition == null) {
      return null;
    }

    return SnapResult(
      dot: nearestDot,
      position: nearestPosition,
      distance: math.sqrt(
        nearestDistanceSquared,
      ),
      snapRadius:
          radiusForBoard(
        boardSize,
        levelNumber: levelNumber,
      ),
    );
  }

  /// Returns the exact pixel position of a normalized
  /// Rangoli dot on the current board.
  static Offset positionForDot({
    required RangoliDot dot,
    required Size boardSize,
  }) {
    return dot.toOffset(
      boardSize,
    );
  }

  /// Calculates the magnetic radius for a board.
  ///
  /// Without [levelNumber], this returns the normal Medium-style
  /// radius and preserves compatibility with existing callers.
  ///
  /// With [levelNumber], the base radius is adjusted using:
  ///
  /// Beginner -> 1.20x
  /// Easy     -> 1.10x
  /// Medium   -> 1.00x
  /// Hard     -> 0.95x
  /// Master   -> 0.90x
  static double radiusForBoard(
    Size boardSize, {
    double factor =
        GameConstants.snapRadiusFactor,
    int? levelNumber,
  }) {
    if (!_isValidBoardSize(
      boardSize,
    )) {
      return GameConstants
          .minimumSnapRadius;
    }

    final safeFactor =
        factor.isFinite &&
                factor > 0
            ? factor
            : GameConstants
                .snapRadiusFactor;

    final baseRadius =
        (boardSize.shortestSide *
                safeFactor)
            .clamp(
              GameConstants
                  .minimumSnapRadius,
              GameConstants
                  .maximumSnapRadius,
            )
            .toDouble();

    if (levelNumber == null) {
      return baseRadius;
    }

    return GameConstants
        .adjustedSnapRadius(
      levelNumber,
      baseRadius,
    );
  }

  /// Returns true when the finger is inside the magnetic
  /// area of a specific dot.
  static bool isNearDot({
    required Offset touchPoint,
    required RangoliDot dot,
    required Size boardSize,
    double? snapRadius,
    int? levelNumber,
  }) {
    if (!_isValidBoardSize(
          boardSize,
        ) ||
        !_isFiniteOffset(
          touchPoint,
        )) {
      return false;
    }

    final dotPosition =
        dot.toOffset(
      boardSize,
    );

    if (!_isFiniteOffset(
      dotPosition,
    )) {
      return false;
    }

    final effectiveRadius =
        _effectiveRadius(
      boardSize: boardSize,
      snapRadius: snapRadius,
      levelNumber: levelNumber,
    );

    final distanceSquared =
        SnappingSystem.distanceSquared(
      touchPoint,
      dotPosition,
    );

    final radiusSquared =
        effectiveRadius *
        effectiveRadius;

    return distanceSquared <=
        radiusSquared;
  }

  /// Returns the distance in logical pixels between a finger
  /// position and a Rangoli dot.
  static double distanceToDot({
    required Offset touchPoint,
    required RangoliDot dot,
    required Size boardSize,
  }) {
    if (!_isValidBoardSize(
          boardSize,
        ) ||
        !_isFiniteOffset(
          touchPoint,
        )) {
      return double.infinity;
    }

    final dotPosition =
        dot.toOffset(
      boardSize,
    );

    if (!_isFiniteOffset(
      dotPosition,
    )) {
      return double.infinity;
    }

    return math.sqrt(
      SnappingSystem.distanceSquared(
        touchPoint,
        dotPosition,
      ),
    );
  }

  /// Returns a snapped dot position when an allowed target
  /// is nearby.
  ///
  /// Otherwise returns the player's original finger position.
  static Offset snapOrOriginal({
    required Offset touchPoint,
    required Size boardSize,
    required Iterable<RangoliDot> dots,
    Set<int>? allowedDotIds,
    bool anchorsOnly = false,
    double? snapRadius,
    int? levelNumber,
  }) {
    final result =
        trySnap(
      touchPoint: touchPoint,
      boardSize: boardSize,
      dots: dots,
      allowedDotIds:
          allowedDotIds,
      anchorsOnly:
          anchorsOnly,
      snapRadius:
          snapRadius,
      levelNumber:
          levelNumber,
    );

    return result?.position ??
        touchPoint;
  }

  /// Returns whether any allowed dot is currently inside
  /// snapping range.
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
          touchPoint:
              touchPoint,
          boardSize:
              boardSize,
          dots:
              dots,
          allowedDotIds:
              allowedDotIds,
          anchorsOnly:
              anchorsOnly,
          snapRadius:
              snapRadius,
          levelNumber:
              levelNumber,
        ) !=
        null;
  }

  /// Convenience method for comparing two positions without
  /// calculating a square root.
  static double distanceSquared(
    Offset first,
    Offset second,
  ) {
    final dx =
        first.dx -
        second.dx;

    final dy =
        first.dy -
        second.dy;

    return (dx * dx) +
        (dy * dy);
  }

  /// Resolves the final radius used for an actual snap.
  ///
  /// Important:
  /// If [snapRadius] is supplied explicitly, it is considered
  /// a final override and no difficulty multiplier is applied.
  ///
  /// This keeps tests, tutorials and future special gameplay
  /// modes predictable.
  static double _effectiveRadius({
    required Size boardSize,
    required double? snapRadius,
    required int? levelNumber,
  }) {
    if (snapRadius != null) {
      return _sanitizeRadius(
        snapRadius,
      );
    }

    return radiusForBoard(
      boardSize,
      levelNumber:
          levelNumber,
    );
  }

  static double _sanitizeRadius(
    double radius,
  ) {
    if (!radius.isFinite ||
        radius <= 0) {
      return GameConstants
          .minimumSnapRadius;
    }

    return radius;
  }

  static bool _isValidBoardSize(
    Size size,
  ) {
    return size.width > 0 &&
        size.height > 0 &&
        size.width.isFinite &&
        size.height.isFinite;
  }

  static bool _isFiniteOffset(
    Offset point,
  ) {
    return point.dx.isFinite &&
        point.dy.isFinite;
  }
}