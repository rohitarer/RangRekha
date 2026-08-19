import 'package:flutter/foundation.dart';

import 'rangoli_path_segment.dart';

/// Defines how a Rangoli path participates in the level.
///
/// [gameplay]
///     The player must trace/draw this path.
///
/// [staticLinework]
///     Canonical Rangoli linework that appears in the finished design but is
///     not required to be drawn by the player.
///
///     Example:
///     Level 1 may use small decorative rice-flour rings as static linework.
///
/// [guide]
///     Development/construction geometry only.
///
///     Guide paths must never be treated as part of the finished Rangoli.
enum RangoliPathPurpose {
  gameplay,
  staticLinework,
  guide,
}

/// Defines one canonical path/stroke inside a Rangoli level.
///
/// ---------------------------------------------------------------------------
/// LEGACY DOT-BASED GEOMETRY
/// ---------------------------------------------------------------------------
///
/// Existing RangRekha levels currently define paths using dot IDs:
///
/// ```text
/// dot 2 → dot 6 → dot 8 → dot 4
/// ```
///
/// Example:
///
/// ```dart
/// RangoliPath(
///   id: 1,
///   dotIds: const [2, 6, 8, 4],
///   isClosed: true,
/// )
/// ```
///
/// This remains fully supported.
///
/// ---------------------------------------------------------------------------
/// VECTOR GEOMETRY
/// ---------------------------------------------------------------------------
///
/// Production Rangolis can additionally provide exact vector segments:
///
/// - straight lines
/// - quadratic Bézier curves
/// - cubic Bézier curves
///
/// Example:
///
/// ```dart
/// RangoliPath(
///   id: 2,
///   dotIds: const [10, 11, 12],
///   segments: const [
///     ...
///   ],
/// )
/// ```
///
/// In that case:
///
/// [dotIds]
///     describe the gameplay interaction sequence.
///
/// [segments]
///     describe the exact visual/validation geometry between those anchors.
///
/// This separation is critical.
///
/// It allows:
///
/// ```text
/// gameplay dots
///      ↓
/// meaningful player anchors
///
/// vector segments
///      ↓
/// actual smooth Rangoli geometry
/// ```
///
/// Therefore an authentic curved Rangoli does NOT require placing visible
/// dots along every curve.
///
/// ---------------------------------------------------------------------------
/// SINGLE SOURCE OF TRUTH
/// ---------------------------------------------------------------------------
///
/// Eventually the intended pipeline is:
///
/// ```text
/// Python canonical geometry
///          ↓
/// Flutter RangoliPath
///          ↓
/// exact gameplay geometry
/// ```
///
/// The reference artwork, blueprint and gameplay path should therefore all
/// correspond to the same master design.
@immutable
class RangoliPath {
  const RangoliPath({
  required this.id,
  this.dotIds = const <int>[],
  this.segments = const <RangoliPathSegment>[],
  this.isClosed = false,
  this.strokeWidthMultiplier = 1.0,
  this.purpose = RangoliPathPurpose.gameplay,
  this.isRequired = true,
  this.allowReverse = true,
})  : assert(id > 0),
      assert(strokeWidthMultiplier > 0.0),
      assert(
        dotIds.length >= 2 || segments.length > 0,
        'A RangoliPath requires dot geometry or vector segments.',
      ),
      assert(
        purpose != RangoliPathPurpose.gameplay ||
            dotIds.length >= 2,
        'Gameplay paths require at least two dot IDs.',
      );

  /// Unique path ID inside the level.
  ///
  /// IDs should be unique within one [RangoliLevel].
  final int id;

  /// Ordered gameplay dot/anchor IDs.
  ///
  /// Existing levels use this as the complete path geometry.
  ///
  /// New vector levels use this primarily as the player's logical sequence.
  ///
  /// Example:
  ///
  /// ```text
  /// [2, 6, 8, 4]
  /// ```
  ///
  /// For [RangoliPathPurpose.staticLinework] and
  /// [RangoliPathPurpose.guide], this list may be empty.
  final List<int> dotIds;

  /// Exact vector geometry for this path.
  ///
  /// Supported segment types are defined by [RangoliPathSegment]:
  ///
  /// - line
  /// - quadratic Bézier
  /// - cubic Bézier
  ///
  /// When this list is empty, the path continues to behave like the original
  /// dot-to-dot RangRekha path model.
  ///
  /// This lets us migrate all 100 levels gradually instead of breaking the
  /// existing campaign.
  final List<RangoliPathSegment> segments;

  /// True when this path forms a closed loop.
  ///
  /// Legacy dot path:
  ///
  /// ```text
  /// 2 → 6 → 8 → 4 → 2
  /// ```
  ///
  /// may be stored as:
  ///
  /// ```dart
  /// dotIds: [2, 6, 8, 4],
  /// isClosed: true,
  /// ```
  ///
  /// For vector geometry, the segment list itself should normally describe
  /// the complete closed geometry.
  final bool isClosed;

  /// Relative visual stroke-width adjustment.
  ///
  /// Examples:
  ///
  /// ```text
  /// 1.00 = normal
  /// 0.80 = slightly thinner
  /// 1.20 = slightly thicker
  /// ```
  ///
  /// Material texture and the base stroke width are controlled elsewhere.
  final double strokeWidthMultiplier;

  /// Determines whether the path is gameplay, static linework or a guide.
  final RangoliPathPurpose purpose;

  /// Whether this path must be completed for level completion.
  ///
  /// Usually:
  ///
  /// ```text
  /// gameplay       → true
  /// staticLinework → false
  /// guide          → false
  /// ```
  ///
  /// It remains explicit instead of being inferred so future levels can have
  /// optional gameplay embellishments if desired.
  final bool isRequired;

  /// Whether the player may complete the path in reverse order.
  ///
  /// Beginner paths usually allow this.
  ///
  /// Certain future culturally structured or mechanically directional paths
  /// can disable it if required.
  final bool allowReverse;

  // ===========================================================================
  // GEOMETRY TYPE
  // ===========================================================================

  /// True when exact line/Bézier geometry is available.
  bool get hasVectorGeometry => segments.isNotEmpty;

  /// True for old campaign paths that rely entirely on dot-to-dot lines.
  bool get usesLegacyDotGeometry => segments.isEmpty;

  /// True when this path is intended to be drawn by the player.
  bool get isGameplay =>
      purpose == RangoliPathPurpose.gameplay;

  /// True when the path appears in the finished Rangoli reference.
  ///
  /// Guide geometry is excluded.
  bool get isVisibleInReference =>
      purpose != RangoliPathPurpose.guide;

  /// True when this is canonical visible linework but not player-drawn.
  bool get isStaticLinework =>
      purpose == RangoliPathPurpose.staticLinework;

  /// True when this is development/construction geometry only.
  bool get isGuide =>
      purpose == RangoliPathPurpose.guide;

  // ===========================================================================
  // DOT ACCESS
  // ===========================================================================

  /// First gameplay dot.
  ///
  /// Existing gameplay code can continue using this getter.
  ///
  /// Throws if called for a static/guide path without gameplay dots.
  int get startDotId {
    if (dotIds.isEmpty) {
      throw StateError(
        'RangoliPath $id has no gameplay start dot.',
      );
    }

    return dotIds.first;
  }

  /// Final gameplay dot.
  ///
  /// Throws if called for a static/guide path without gameplay dots.
  int get endDotId {
    if (dotIds.isEmpty) {
      throw StateError(
        'RangoliPath $id has no gameplay end dot.',
      );
    }

    return dotIds.last;
  }

  /// Safe nullable alternative for code that may inspect static linework.
  int? get startDotIdOrNull {
    if (dotIds.isEmpty) {
      return null;
    }

    return dotIds.first;
  }

  /// Safe nullable alternative for code that may inspect static linework.
  int? get endDotIdOrNull {
    if (dotIds.isEmpty) {
      return null;
    }

    return dotIds.last;
  }

  // ===========================================================================
  // SEGMENT COUNT
  // ===========================================================================

  /// Number of actual geometric connections in this path.
  ///
  /// For vector paths, the authored segment list is authoritative.
  ///
  /// For legacy paths, the original dot-based behavior is preserved.
  int get segmentCount {
    if (segments.isNotEmpty) {
      return segments.length;
    }

    if (dotIds.length < 2) {
      return 0;
    }

    if (isClosed) {
      return dotIds.length;
    }

    return dotIds.length - 1;
  }

  // ===========================================================================
  // DOT SEQUENCE HELPERS
  // ===========================================================================

  /// Checks whether a gameplay dot belongs to this path.
  bool containsDot(int dotId) {
    return dotIds.contains(dotId);
  }

  /// Finds the expected next gameplay dot after [currentDotId].
  ///
  /// Returns null when:
  ///
  /// - the dot does not belong to this path
  /// - this is an open path and the current dot is the final dot
  /// - this path has no gameplay dots
  int? nextDotAfter(int currentDotId) {
    if (dotIds.isEmpty) {
      return null;
    }

    final int index =
        dotIds.indexOf(currentDotId);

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

  /// Finds the expected previous gameplay dot.
  ///
  /// This is useful for reverse tracing and future path-navigation logic.
  int? previousDotBefore(int currentDotId) {
    if (dotIds.isEmpty) {
      return null;
    }

    final int index =
        dotIds.indexOf(currentDotId);

    if (index == -1) {
      return null;
    }

    if (index > 0) {
      return dotIds[index - 1];
    }

    if (isClosed) {
      return dotIds.last;
    }

    return null;
  }

  // ===========================================================================
  // SEQUENCE VALIDATION
  // ===========================================================================

  /// Checks whether [playerSequence] matches this gameplay path.
  ///
  /// This method intentionally validates the LOGICAL anchor sequence.
  ///
  /// Fine geometric correctness is validated separately against the expected
  /// line/Bézier geometry.
  ///
  /// Therefore:
  ///
  /// ```text
  /// sequence validation
  ///         +
  /// geometry corridor validation
  ///         =
  /// final stroke validation
  /// ```
  ///
  /// [allowReverseOverride] can temporarily override the path's authored
  /// [allowReverse] setting.
  bool matchesSequence(
    List<int> playerSequence, {
    bool? allowReverseOverride,
  }) {
    if (!isGameplay) {
      return false;
    }

    if (playerSequence.length != dotIds.length) {
      return false;
    }

    if (listEquals(
      playerSequence,
      dotIds,
    )) {
      return true;
    }

    final bool reverseAllowed =
        allowReverseOverride ?? allowReverse;

    if (!reverseAllowed) {
      return false;
    }

    final List<int> reversed =
        dotIds.reversed.toList(
      growable: false,
    );

    return listEquals(
      playerSequence,
      reversed,
    );
  }

  // ===========================================================================
  // VECTOR SAMPLING
  // ===========================================================================

  /// Samples the complete exact vector path into normalized geometry points.
  ///
  /// Returns an empty list for legacy dot-only paths.
  ///
  /// This is useful for:
  ///
  /// - geometric corridor validation
  /// - path-distance checks
  /// - Flame debugging
  /// - comparing Flutter geometry with Python output
  /// - eventually rendering completed paths
  ///
  /// Example:
  ///
  /// ```dart
  /// final samples = path.sampleVectorGeometry(
  ///   stepsPerSegment: 32,
  /// );
  /// ```
  List<RangoliGeometryPoint> sampleVectorGeometry({
    int stepsPerSegment = 32,
  }) {
    assert(
      stepsPerSegment >= 1,
      'stepsPerSegment must be at least 1.',
    );

    if (segments.isEmpty) {
      return const <RangoliGeometryPoint>[];
    }

    final List<RangoliGeometryPoint> result =
        <RangoliGeometryPoint>[];

    for (int index = 0;
        index < segments.length;
        index++) {
      final RangoliPathSegment segment =
          segments[index];

      result.addAll(
        segment.sample(
          steps: stepsPerSegment,

          // Avoid duplicating the shared boundary point between adjacent
          // vector segments.
          includeStart: index == 0,
        ),
      );
    }

    return List<RangoliGeometryPoint>.unmodifiable(
      result,
    );
  }

  // ===========================================================================
  // COPY
  // ===========================================================================

  RangoliPath copyWith({
    int? id,
    List<int>? dotIds,
    List<RangoliPathSegment>? segments,
    bool? isClosed,
    double? strokeWidthMultiplier,
    RangoliPathPurpose? purpose,
    bool? isRequired,
    bool? allowReverse,
  }) {
    return RangoliPath(
      id: id ?? this.id,
      dotIds: dotIds ?? this.dotIds,
      segments: segments ?? this.segments,
      isClosed: isClosed ?? this.isClosed,
      strokeWidthMultiplier:
          strokeWidthMultiplier ??
              this.strokeWidthMultiplier,
      purpose: purpose ?? this.purpose,
      isRequired:
          isRequired ?? this.isRequired,
      allowReverse:
          allowReverse ?? this.allowReverse,
    );
  }

  // ===========================================================================
  // JSON
  // ===========================================================================

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'dotIds': dotIds,
      'segments': segments
          .map(
            (RangoliPathSegment segment) =>
                segment.toJson(),
          )
          .toList(
            growable: false,
          ),
      'isClosed': isClosed,
      'strokeWidthMultiplier':
          strokeWidthMultiplier,
      'purpose': purpose.name,
      'isRequired': isRequired,
      'allowReverse': allowReverse,
    };
  }

  /// Reads both the new path format and old RangRekha JSON.
  ///
  /// Old JSON may contain only:
  ///
  /// ```json
  /// {
  ///   "id": 1,
  ///   "dotIds": [2, 6, 8, 4],
  ///   "isClosed": true,
  ///   "strokeWidthMultiplier": 1.0
  /// }
  /// ```
  ///
  /// Missing vector fields safely receive their legacy defaults.
  factory RangoliPath.fromJson(
    Map<String, dynamic> json,
  ) {
    final List<dynamic> rawDotIds =
        json['dotIds'] as List<dynamic>? ??
            const <dynamic>[];

    final List<dynamic> rawSegments =
        json['segments'] as List<dynamic>? ??
            const <dynamic>[];

    return RangoliPath(
      id: json['id'] as int,

      dotIds: rawDotIds
          .map(
            (dynamic value) =>
                (value as num).toInt(),
          )
          .toList(
            growable: false,
          ),

      segments: rawSegments
          .map(
            (dynamic value) =>
                RangoliPathSegment.fromJson(
              Map<String, dynamic>.from(
                value as Map,
              ),
            ),
          )
          .toList(
            growable: false,
          ),

      isClosed:
          json['isClosed'] as bool? ?? false,

      strokeWidthMultiplier:
          (json['strokeWidthMultiplier']
                      as num?)
                  ?.toDouble() ??
              1.0,

      purpose: _purposeFromJson(
        json['purpose'],
      ),

      isRequired:
          json['isRequired'] as bool? ??
              true,

      allowReverse:
          json['allowReverse'] as bool? ??
              true,
    );
  }

  static RangoliPathPurpose _purposeFromJson(
    dynamic value,
  ) {
    if (value == null) {
      // All legacy RangRekha paths were gameplay paths.
      return RangoliPathPurpose.gameplay;
    }

    final String raw =
        value.toString();

    for (final RangoliPathPurpose purpose
        in RangoliPathPurpose.values) {
      if (purpose.name == raw) {
        return purpose;
      }
    }

    throw FormatException(
      'Unknown RangoliPathPurpose: $raw',
    );
  }

  // ===========================================================================
  // EQUALITY
  // ===========================================================================

  @override
  bool operator ==(Object other) {
    return identical(
          this,
          other,
        ) ||
        other is RangoliPath &&
            other.id == id &&
            listEquals(
              other.dotIds,
              dotIds,
            ) &&
            _segmentListsEqual(
              other.segments,
              segments,
            ) &&
            other.isClosed == isClosed &&
            other.strokeWidthMultiplier ==
                strokeWidthMultiplier &&
            other.purpose == purpose &&
            other.isRequired == isRequired &&
            other.allowReverse ==
                allowReverse;
  }

  static bool _segmentListsEqual(
    List<RangoliPathSegment> a,
    List<RangoliPathSegment> b,
  ) {
    if (identical(a, b)) {
      return true;
    }

    if (a.length != b.length) {
      return false;
    }

    for (int index = 0;
        index < a.length;
        index++) {
      if (!_segmentsEqual(
        a[index],
        b[index],
      )) {
        return false;
      }
    }

    return true;
  }

  static bool _segmentsEqual(
    RangoliPathSegment a,
    RangoliPathSegment b,
  ) {
    return a.type == b.type &&
        a.start == b.start &&
        a.end == b.end &&
        a.control1 == b.control1 &&
        a.control2 == b.control2;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      Object.hashAll(dotIds),
      Object.hashAll(
        segments.map(
          _segmentHash,
        ),
      ),
      isClosed,
      strokeWidthMultiplier,
      purpose,
      isRequired,
      allowReverse,
    );
  }

  static int _segmentHash(
    RangoliPathSegment segment,
  ) {
    return Object.hash(
      segment.type,
      segment.start,
      segment.end,
      segment.control1,
      segment.control2,
    );
  }

  // ===========================================================================
  // DEBUGGING
  // ===========================================================================

  @override
  String toString() {
    return 'RangoliPath('
        'id: $id, '
        'dots: $dotIds, '
        'vectorSegments: ${segments.length}, '
        'closed: $isClosed, '
        'purpose: ${purpose.name}, '
        'required: $isRequired'
        ')';
  }
}