import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Types of vector segments supported by RangRekha.
///
/// These correspond directly to the canonical Python geometry:
///
/// - line
/// - quadraticBezier
/// - cubicBezier
enum RangoliSegmentType {
  line,
  quadraticBezier,
  cubicBezier,
}

/// One normalized point used by a Rangoli path segment.
///
/// Coordinates are always in the range 0.0–1.0.
///
/// They are intentionally independent from actual screen pixels so that
/// the same Rangoli geometry can be rendered on phones of different sizes.
@immutable
class RangoliGeometryPoint {
  const RangoliGeometryPoint({
    required this.x,
    required this.y,
  })  : assert(x >= 0.0 && x <= 1.0),
        assert(y >= 0.0 && y <= 1.0);

  final double x;
  final double y;

  Offset toOffset(Size size) {
    return Offset(
      x * size.width,
      y * size.height,
    );
  }

  Offset toSquareOffset(double side) {
    return Offset(
      x * side,
      y * side,
    );
  }

  RangoliGeometryPoint copyWith({
    double? x,
    double? y,
  }) {
    return RangoliGeometryPoint(
      x: x ?? this.x,
      y: y ?? this.y,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'x': x,
      'y': y,
    };
  }

  factory RangoliGeometryPoint.fromJson(
    Map<String, dynamic> json,
  ) {
    return RangoliGeometryPoint(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is RangoliGeometryPoint &&
            other.x == x &&
            other.y == y;
  }

  @override
  int get hashCode => Object.hash(
        x,
        y,
      );

  @override
  String toString() {
    return 'RangoliGeometryPoint(x: $x, y: $y)';
  }
}

/// A single vector segment in a Rangoli stroke.
///
/// This is deliberately independent of visible gameplay dots.
///
/// Example:
///
/// ```text
/// visible dot
///     ●
///      \
///       \      invisible control point
///        ╲         ●
///         ╲      ╱
///          ╲   ╱
///           ●
/// ```
///
/// A player may only see the meaningful gameplay anchors while the renderer
/// uses invisible control points to produce authentic curved Rangoli paths.
@immutable
class RangoliPathSegment {
  const RangoliPathSegment._({
    required this.type,
    required this.start,
    required this.end,
    this.control1,
    this.control2,
  });

  /// Straight segment.
  factory RangoliPathSegment.line({
    required RangoliGeometryPoint start,
    required RangoliGeometryPoint end,
  }) {
    return RangoliPathSegment._(
      type: RangoliSegmentType.line,
      start: start,
      end: end,
    );
  }

  /// Quadratic Bézier segment:
  ///
  /// start → control → end
  factory RangoliPathSegment.quadratic({
    required RangoliGeometryPoint start,
    required RangoliGeometryPoint control,
    required RangoliGeometryPoint end,
  }) {
    return RangoliPathSegment._(
      type: RangoliSegmentType.quadraticBezier,
      start: start,
      end: end,
      control1: control,
    );
  }

  /// Cubic Bézier segment:
  ///
  /// start → control1 → control2 → end
  factory RangoliPathSegment.cubic({
    required RangoliGeometryPoint start,
    required RangoliGeometryPoint control1,
    required RangoliGeometryPoint control2,
    required RangoliGeometryPoint end,
  }) {
    return RangoliPathSegment._(
      type: RangoliSegmentType.cubicBezier,
      start: start,
      end: end,
      control1: control1,
      control2: control2,
    );
  }

  final RangoliSegmentType type;

  final RangoliGeometryPoint start;
  final RangoliGeometryPoint end;

  final RangoliGeometryPoint? control1;
  final RangoliGeometryPoint? control2;

  /// Evaluate the mathematical segment at [t].
  ///
  /// [t] must be between 0.0 and 1.0.
  RangoliGeometryPoint pointAt(double t) {
    assert(t >= 0.0 && t <= 1.0);

    switch (type) {
      case RangoliSegmentType.line:
        return _linePointAt(t);

      case RangoliSegmentType.quadraticBezier:
        return _quadraticPointAt(t);

      case RangoliSegmentType.cubicBezier:
        return _cubicPointAt(t);
    }
  }

  RangoliGeometryPoint _linePointAt(double t) {
    return RangoliGeometryPoint(
      x: start.x + ((end.x - start.x) * t),
      y: start.y + ((end.y - start.y) * t),
    );
  }

  RangoliGeometryPoint _quadraticPointAt(double t) {
    final RangoliGeometryPoint control = control1!;

    final double oneMinusT = 1.0 - t;

    final double x =
        (oneMinusT * oneMinusT * start.x) +
            (2.0 * oneMinusT * t * control.x) +
            (t * t * end.x);

    final double y =
        (oneMinusT * oneMinusT * start.y) +
            (2.0 * oneMinusT * t * control.y) +
            (t * t * end.y);

    return RangoliGeometryPoint(
      x: x,
      y: y,
    );
  }

  RangoliGeometryPoint _cubicPointAt(double t) {
    final RangoliGeometryPoint c1 = control1!;
    final RangoliGeometryPoint c2 = control2!;

    final double oneMinusT = 1.0 - t;

    final double x =
        (oneMinusT * oneMinusT * oneMinusT * start.x) +
            (3.0 * oneMinusT * oneMinusT * t * c1.x) +
            (3.0 * oneMinusT * t * t * c2.x) +
            (t * t * t * end.x);

    final double y =
        (oneMinusT * oneMinusT * oneMinusT * start.y) +
            (3.0 * oneMinusT * oneMinusT * t * c1.y) +
            (3.0 * oneMinusT * t * t * c2.y) +
            (t * t * t * end.y);

    return RangoliGeometryPoint(
      x: x,
      y: y,
    );
  }

  /// Samples this vector segment into normalized points.
  ///
  /// This is useful for:
  ///
  /// - gameplay validation corridors
  /// - finger-distance calculations
  /// - Flame rendering fallback
  /// - debugging
  /// - comparing the Flutter path with Python output
  List<RangoliGeometryPoint> sample({
    int steps = 32,
    bool includeStart = true,
  }) {
    assert(steps >= 1);

    final List<RangoliGeometryPoint> result =
        <RangoliGeometryPoint>[];

    final int firstIndex = includeStart ? 0 : 1;

    for (int i = firstIndex; i <= steps; i++) {
      result.add(
        pointAt(i / steps),
      );
    }

    return result;
  }

  /// Converts this segment directly into a Flutter [Path].
  ///
  /// The incoming [path] is expected to already be positioned at [start].
  void appendToPath(
    Path path,
    Size size,
  ) {
    final Offset destination = end.toOffset(size);

    switch (type) {
      case RangoliSegmentType.line:
        path.lineTo(
          destination.dx,
          destination.dy,
        );

      case RangoliSegmentType.quadraticBezier:
        final Offset control =
            control1!.toOffset(size);

        path.quadraticBezierTo(
          control.dx,
          control.dy,
          destination.dx,
          destination.dy,
        );

      case RangoliSegmentType.cubicBezier:
        final Offset firstControl =
            control1!.toOffset(size);

        final Offset secondControl =
            control2!.toOffset(size);

        path.cubicTo(
          firstControl.dx,
          firstControl.dy,
          secondControl.dx,
          secondControl.dy,
          destination.dx,
          destination.dy,
        );
    }
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'type': type.name,
      'start': start.toJson(),
      'end': end.toJson(),
      if (control1 != null)
        'control1': control1!.toJson(),
      if (control2 != null)
        'control2': control2!.toJson(),
    };
  }

  factory RangoliPathSegment.fromJson(
    Map<String, dynamic> json,
  ) {
    final RangoliSegmentType type =
        RangoliSegmentType.values.firstWhere(
      (RangoliSegmentType value) =>
          value.name == json['type'],
    );

    final RangoliGeometryPoint start =
        RangoliGeometryPoint.fromJson(
      Map<String, dynamic>.from(
        json['start'] as Map,
      ),
    );

    final RangoliGeometryPoint end =
        RangoliGeometryPoint.fromJson(
      Map<String, dynamic>.from(
        json['end'] as Map,
      ),
    );

    switch (type) {
      case RangoliSegmentType.line:
        return RangoliPathSegment.line(
          start: start,
          end: end,
        );

      case RangoliSegmentType.quadraticBezier:
        return RangoliPathSegment.quadratic(
          start: start,
          control:
              RangoliGeometryPoint.fromJson(
            Map<String, dynamic>.from(
              json['control1'] as Map,
            ),
          ),
          end: end,
        );

      case RangoliSegmentType.cubicBezier:
        return RangoliPathSegment.cubic(
          start: start,
          control1:
              RangoliGeometryPoint.fromJson(
            Map<String, dynamic>.from(
              json['control1'] as Map,
            ),
          ),
          control2:
              RangoliGeometryPoint.fromJson(
            Map<String, dynamic>.from(
              json['control2'] as Map,
            ),
          ),
          end: end,
        );
    }
  }

  @override
  String toString() {
    return 'RangoliPathSegment('
        'type: $type, '
        'start: $start, '
        'end: $end'
        ')';
  }
}