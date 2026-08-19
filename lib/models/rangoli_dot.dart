import 'dart:ui';

import 'package:flutter/foundation.dart';

enum RangoliDotRole {
  visibleDot,
  interactiveAnchor,
  pathAnchor,
  controlPoint,
}

@immutable
class RangoliDot {
  const RangoliDot({
    required this.id,
    required this.x,
    required this.y,
    this.role = RangoliDotRole.visibleDot,
    bool? isAnchor,
  })  : _anchorOverride = isAnchor,
        assert(id > 0),
        assert(x >= 0.0 && x <= 1.0),
        assert(y >= 0.0 && y <= 1.0);

  final int id;

  /// Normalized horizontal position: 0.0 → 1.0.
  final double x;

  /// Normalized vertical position: 0.0 → 1.0.
  final double y;

  final RangoliDotRole role;

  /// Preserves compatibility with older level data using `isAnchor`.
  final bool? _anchorOverride;

  /// Whether drawing can snap to this point.
  bool get isAnchor {
    if (_anchorOverride != null) {
      return _anchorOverride;
    }

    return role == RangoliDotRole.visibleDot ||
        role == RangoliDotRole.interactiveAnchor;
  }

  /// Whether this point should be drawn on the dotted gameplay board.
  bool get isVisible =>
      role == RangoliDotRole.visibleDot;

  /// Whether the player can interact/snap with this point.
  bool get isInteractive => isAnchor;

  bool get isInvisibleAnchor =>
      role == RangoliDotRole.interactiveAnchor;

  bool get isPathAnchor =>
      role == RangoliDotRole.pathAnchor;

  bool get isControlPoint =>
      role == RangoliDotRole.controlPoint;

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
    RangoliDotRole? role,
    bool? isAnchor,
  }) {
    return RangoliDot(
      id: id ?? this.id,
      x: x ?? this.x,
      y: y ?? this.y,
      role: role ?? this.role,
      isAnchor: isAnchor ??
          (role == null ? _anchorOverride : null),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'x': x,
      'y': y,
      'role': role.name,
      'isAnchor': isAnchor,
    };
  }

  factory RangoliDot.fromJson(
    Map<String, dynamic> json,
  ) {
    return RangoliDot(
      id: (json['id'] as num).toInt(),
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      role: _roleFromJson(
        json['role'],
      ),
      isAnchor: json['isAnchor'] as bool?,
    );
  }

  static RangoliDotRole _roleFromJson(
    dynamic value,
  ) {
    if (value == null) {
      // Old level JSON did not contain roles.
      return RangoliDotRole.visibleDot;
    }

    final String name = value.toString();

    for (final RangoliDotRole role
        in RangoliDotRole.values) {
      if (role.name == name) {
        return role;
      }
    }

    throw FormatException(
      'Unknown RangoliDotRole: $name',
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is RangoliDot &&
            other.id == id &&
            other.x == x &&
            other.y == y &&
            other.role == role &&
            other.isAnchor == isAnchor;
  }

  @override
  int get hashCode => Object.hash(
        id,
        x,
        y,
        role,
        isAnchor,
      );

  @override
  String toString() {
    return 'RangoliDot('
        'id: $id, '
        'x: $x, '
        'y: $y, '
        'role: ${role.name}, '
        'anchor: $isAnchor'
        ')';
  }
}