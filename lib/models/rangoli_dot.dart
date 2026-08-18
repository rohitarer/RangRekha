import 'package:flutter/material.dart';

/// A normalized dot/anchor used by a Rangoli level.
///
/// x and y are stored from 0.0 → 1.0 instead of pixels.
///
/// Example:
/// x: 0.5, y: 0.5 = center of the board.
///
/// This keeps every level responsive across different screen sizes.
@immutable
class RangoliDot {
  const RangoliDot({
    required this.id,
    required this.x,
    required this.y,
    this.isAnchor = true,
  })  : assert(x >= 0 && x <= 1),
        assert(y >= 0 && y <= 1);

  /// Unique dot ID inside the level.
  final int id;

  /// Horizontal normalized position: 0.0 → 1.0.
  final double x;

  /// Vertical normalized position: 0.0 → 1.0.
  final double y;

  /// Whether drawing can snap directly to this dot.
  ///
  /// Later some dots may exist only as visual Rangoli guides.
  final bool isAnchor;

  /// Converts normalized coordinates to actual board pixels.
  Offset toOffset(Size boardSize) {
    return Offset(
      x * boardSize.width,
      y * boardSize.height,
    );
  }

  RangoliDot copyWith({
    int? id,
    double? x,
    double? y,
    bool? isAnchor,
  }) {
    return RangoliDot(
      id: id ?? this.id,
      x: x ?? this.x,
      y: y ?? this.y,
      isAnchor: isAnchor ?? this.isAnchor,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'x': x,
      'y': y,
      'isAnchor': isAnchor,
    };
  }

  factory RangoliDot.fromJson(
    Map<String, dynamic> json,
  ) {
    return RangoliDot(
      id: json['id'] as int,
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      isAnchor: json['isAnchor'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is RangoliDot &&
            other.id == id &&
            other.x == x &&
            other.y == y &&
            other.isAnchor == isAnchor;
  }

  @override
  int get hashCode => Object.hash(
        id,
        x,
        y,
        isAnchor,
      );

  @override
  String toString() {
    return 'RangoliDot(id: $id, x: $x, y: $y, anchor: $isAnchor)';
  }
}
