import 'dart:ui';

/// Describes the visual material used to render a Rangoli level.
///
/// This is intentionally separate from the puzzle geometry so the same
/// geometry can be rendered differently for regional traditions.
///
/// Examples:
/// - Tamil kolam: predominantly rice-flour linework
/// - Kumaoni Aipan: white rice paste on geru/red
/// - Kerala Pookkalam: flower-petal regions
/// - Festival Rangoli: coloured powder fills
enum RangoliMaterialStyle {
  coloredPowder,
  riceFlour,
  ricePaste,
  flowerPetals,
  whiteOnGeru,
}

/// A normalized point used for fill-region geometry.
///
/// Coordinates always use the 0.0–1.0 range:
///
/// x = 0.0 -> left edge
/// x = 1.0 -> right edge
///
/// y = 0.0 -> top edge
/// y = 1.0 -> bottom edge
///
/// Keeping geometry normalized allows the same Rangoli design to scale
/// correctly across different phones, tablets, preview cards and exported
/// reference artwork.
class RangoliFillPoint {
  const RangoliFillPoint({required this.x, required this.y});

  final double x;
  final double y;

  bool get isNormalized => x >= 0.0 && x <= 1.0 && y >= 0.0 && y <= 1.0;

  Offset toOffset(Size size) {
    return Offset(x * size.width, y * size.height);
  }

  RangoliFillPoint copyWith({double? x, double? y}) {
    return RangoliFillPoint(x: x ?? this.x, y: y ?? this.y);
  }

  Map<String, dynamic> toJson() {
    return {'x': x, 'y': y};
  }

  factory RangoliFillPoint.fromJson(Map<String, dynamic> json) {
    return RangoliFillPoint(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is RangoliFillPoint && other.x == x && other.y == y;
  }

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() {
    return 'RangoliFillPoint(x: $x, y: $y)';
  }
}

/// One colorable enclosed area inside a Rangoli design.
///
/// A region consists of:
///
/// - one outer boundary
/// - zero or more holes
/// - one expected/target color
///
/// Example:
///
/// A lotus petal:
///
/// ```text
/// outerBoundary = petal outline
/// holes = []
/// ```
///
/// A circular ring:
///
/// ```text
/// outerBoundary = outer circle
/// holes = [inner circle]
/// ```
///
/// Circles and curved shapes do not require special geometry types.
/// Python can generate sufficiently smooth polygon samples for them.
class RangoliFillRegion {
  const RangoliFillRegion({
    required this.id,
    required this.outerBoundary,
    required this.targetColorValue,
    this.holes = const <List<RangoliFillPoint>>[],
    this.label,
    this.isRequired = true,
    this.fillOrder = 0,
  });

  /// Unique ID within the level.
  final int id;

  /// Outer polygon forming the fillable region.
  final List<RangoliFillPoint> outerBoundary;

  /// Interior polygons that must remain unfilled.
  ///
  /// Useful for:
  /// - rings
  /// - hollow petals
  /// - outlined circular bands
  /// - complex mandala regions
  final List<List<RangoliFillPoint>> holes;

  /// Expected ARGB color.
  ///
  /// Example:
  ///
  /// ```dart
  /// 0xFFF6B73C
  /// ```
  ///
  /// The model deliberately stores an integer instead of Flutter [Color]
  /// so generated level data can easily come from JSON/Python.
  final int targetColorValue;

  /// Optional authoring/debug label.
  ///
  /// Examples:
  /// - "central_lotus"
  /// - "north_petal"
  /// - "outer_ring_02"
  final String? label;

  /// Whether this region must be correctly filled to complete the level.
  final bool isRequired;

  /// Optional intended progression for guided coloring.
  ///
  /// Zero means no explicit ordering requirement.
  final int fillOrder;

  bool get hasHoles => holes.isNotEmpty;

  bool get hasValidOuterBoundary => outerBoundary.length >= 3;

  bool get isGeometryNormalized {
    if (!outerBoundary.every((point) => point.isNormalized)) {
      return false;
    }

    for (final hole in holes) {
      if (hole.length < 3) {
        return false;
      }

      if (!hole.every((point) => point.isNormalized)) {
        return false;
      }
    }

    return true;
  }

  List<Offset> outerBoundaryForSize(Size size) {
    return outerBoundary
        .map((point) => point.toOffset(size))
        .toList(growable: false);
  }

  List<List<Offset>> holesForSize(Size size) {
    return holes
        .map(
          (hole) =>
              hole.map((point) => point.toOffset(size)).toList(growable: false),
        )
        .toList(growable: false);
  }

  RangoliFillRegion copyWith({
    int? id,
    List<RangoliFillPoint>? outerBoundary,
    List<List<RangoliFillPoint>>? holes,
    int? targetColorValue,
    String? label,
    bool? isRequired,
    int? fillOrder,
  }) {
    return RangoliFillRegion(
      id: id ?? this.id,
      outerBoundary: outerBoundary ?? this.outerBoundary,
      holes: holes ?? this.holes,
      targetColorValue: targetColorValue ?? this.targetColorValue,
      label: label ?? this.label,
      isRequired: isRequired ?? this.isRequired,
      fillOrder: fillOrder ?? this.fillOrder,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'outerBoundary': outerBoundary.map((point) => point.toJson()).toList(),
      'holes': holes
          .map((hole) => hole.map((point) => point.toJson()).toList())
          .toList(),
      'targetColorValue': targetColorValue,
      'label': label,
      'isRequired': isRequired,
      'fillOrder': fillOrder,
    };
  }

  factory RangoliFillRegion.fromJson(Map<String, dynamic> json) {
    final outerBoundaryJson =
        json['outerBoundary'] as List<dynamic>? ?? const [];

    final holesJson = json['holes'] as List<dynamic>? ?? const [];

    return RangoliFillRegion(
      id: json['id'] as int,
      outerBoundary: outerBoundaryJson
          .map(
            (point) => RangoliFillPoint.fromJson(
              Map<String, dynamic>.from(point as Map),
            ),
          )
          .toList(growable: false),
      holes: holesJson
          .map(
            (hole) => (hole as List<dynamic>)
                .map(
                  (point) => RangoliFillPoint.fromJson(
                    Map<String, dynamic>.from(point as Map),
                  ),
                )
                .toList(growable: false),
          )
          .toList(growable: false),
      targetColorValue: (json['targetColorValue'] as num).toInt(),
      label: json['label'] as String?,
      isRequired: json['isRequired'] as bool? ?? true,
      fillOrder: json['fillOrder'] as int? ?? 0,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is RangoliFillRegion &&
            other.id == id &&
            other.targetColorValue == targetColorValue &&
            other.label == label &&
            other.isRequired == isRequired &&
            other.fillOrder == fillOrder &&
            _listEquals(other.outerBoundary, outerBoundary) &&
            _nestedListEquals(other.holes, holes);
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      Object.hashAll(outerBoundary),
      Object.hashAll(holes.map(Object.hashAll)),
      targetColorValue,
      label,
      isRequired,
      fillOrder,
    );
  }

  @override
  String toString() {
    return 'RangoliFillRegion('
        'id: $id, '
        'label: $label, '
        'points: ${outerBoundary.length}, '
        'holes: ${holes.length}, '
        'targetColorValue: $targetColorValue'
        ')';
  }

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (identical(a, b)) {
      return true;
    }

    if (a.length != b.length) {
      return false;
    }

    for (var index = 0; index < a.length; index++) {
      if (a[index] != b[index]) {
        return false;
      }
    }

    return true;
  }

  static bool _nestedListEquals<T>(List<List<T>> a, List<List<T>> b) {
    if (identical(a, b)) {
      return true;
    }

    if (a.length != b.length) {
      return false;
    }

    for (var index = 0; index < a.length; index++) {
      if (!_listEquals(a[index], b[index])) {
        return false;
      }
    }

    return true;
  }
}
