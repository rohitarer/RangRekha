import 'package:flutter/foundation.dart';

/// Defines one drawable path/segment inside a Rangoli level.
///
/// A path is stored using dot IDs rather than pixel coordinates.
/// Example:
///
/// dot 1 → dot 2 → dot 5 → dot 8
///
/// This keeps gameplay logic independent from screen size.
@immutable
class RangoliPath {
  const RangoliPath({
    required this.id,
    required this.dotIds,
    this.isClosed = false,
    this.strokeWidthMultiplier = 1.0,
  }) : assert(dotIds.length >= 2);

  /// Unique path ID inside the level.
  final int id;

  /// Ordered IDs of dots/anchors the player should follow.
  ///
  /// Example:
  /// [1, 2, 5, 8]
  final List<int> dotIds;

  /// True when the final point connects back to the first.
  ///
  /// Useful for loops and enclosed Rangoli shapes.
  final bool isClosed;

  /// Allows certain Rangoli paths to render slightly thicker/thinner.
  ///
  /// Normally keep this at 1.0.
  final double strokeWidthMultiplier;

  /// First expected dot.
  int get startDotId => dotIds.first;

  /// Final expected dot.
  int get endDotId => dotIds.last;

  /// Number of connections inside this path.
  int get segmentCount {
    if (isClosed) {
      return dotIds.length;
    }

    return dotIds.length - 1;
  }

  /// Checks whether a dot belongs to this path.
  bool containsDot(int dotId) {
    return dotIds.contains(dotId);
  }

  /// Finds the expected next dot after [currentDotId].
  ///
  /// Returns null when there is no valid next dot.
  int? nextDotAfter(int currentDotId) {
    final index = dotIds.indexOf(currentDotId);

    if (index == -1) {
      return null;
    }

    if (index < dotIds.length - 1) {
      return dotIds[index + 1];
    }

    if (isClosed) {
      return dotIds.first;
    }

    return null;
  }

  /// Allows us to validate paths from either direction later.
  bool matchesSequence(
    List<int> playerSequence, {
    bool allowReverse = true,
  }) {
    if (playerSequence.length != dotIds.length) {
      return false;
    }

    if (listEquals(playerSequence, dotIds)) {
      return true;
    }

    if (allowReverse) {
      final reversed = dotIds.reversed.toList();

      if (listEquals(playerSequence, reversed)) {
        return true;
      }
    }

    return false;
  }

  RangoliPath copyWith({
    int? id,
    List<int>? dotIds,
    bool? isClosed,
    double? strokeWidthMultiplier,
  }) {
    return RangoliPath(
      id: id ?? this.id,
      dotIds: dotIds ?? this.dotIds,
      isClosed: isClosed ?? this.isClosed,
      strokeWidthMultiplier:
          strokeWidthMultiplier ?? this.strokeWidthMultiplier,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dotIds': dotIds,
      'isClosed': isClosed,
      'strokeWidthMultiplier': strokeWidthMultiplier,
    };
  }

  factory RangoliPath.fromJson(
    Map<String, dynamic> json,
  ) {
    return RangoliPath(
      id: json['id'] as int,
      dotIds: (json['dotIds'] as List)
          .map(
            (value) => value as int,
          )
          .toList(),
      isClosed: json['isClosed'] as bool? ?? false,
      strokeWidthMultiplier:
          (json['strokeWidthMultiplier'] as num?)
                  ?.toDouble() ??
              1.0,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is RangoliPath &&
            other.id == id &&
            listEquals(other.dotIds, dotIds) &&
            other.isClosed == isClosed &&
            other.strokeWidthMultiplier ==
                strokeWidthMultiplier;
  }

  @override
  int get hashCode => Object.hash(
        id,
        Object.hashAll(dotIds),
        isClosed,
        strokeWidthMultiplier,
      );

  @override
  String toString() {
    return 'RangoliPath('
        'id: $id, '
        'dots: $dotIds, '
        'closed: $isClosed'
        ')';
  }
}
