import 'package:flutter/foundation.dart';

import 'rangoli_dot.dart';
import 'rangoli_fill_region.dart';
import 'rangoli_path.dart';

/// Difficulty progression used across RangRekha.
enum RangoliDifficulty { beginner, easy, medium, hard, master }

/// Static definition of one Rangoli level.
///
/// IMPORTANT:
/// This contains LEVEL DATA only.
///
/// Player-specific things like:
/// - unlocked state
/// - stars earned
/// - completion status
/// - best score
/// - which regions the player has already colored
///
/// belong in PlayerProgress / gameplay controllers, not here.
///
/// A production Rangoli level can now describe three related layers:
///
/// 1. [dots]
///    Interactive construction/snapping points.
///
/// 2. [paths]
///    Lines the player must draw.
///
/// 3. [fillRegions]
///    Enclosed areas that can be colored after drawing.
///
/// This makes the level geometry the source of truth for:
/// - gameplay
/// - blueprint rendering
/// - reference rendering
/// - Python-generated Rangoli assets
@immutable
class RangoliLevel {
  const RangoliLevel({
    required this.id,
    required this.name,
    required this.region,
    required this.style,
    required this.difficulty,
    required this.gridRows,
    required this.gridColumns,
    required this.dots,
    required this.paths,
    this.materialStyle = RangoliMaterialStyle.coloredPowder,
    this.fillRegions = const <RangoliFillRegion>[],
    this.allowedColorValues = const <int>[],
    this.referenceAsset,
    this.thumbnailAsset,
    this.rewardCoins = 10,
  }) : assert(id > 0),
       assert(gridRows >= 2),
       assert(gridColumns >= 2),
       assert(rewardCoins >= 0);

  /// Level number: 1 → 100.
  final int id;

  /// Display name.
  ///
  /// Example:
  /// "Lotus Bloom"
  final String name;

  /// Cultural / regional inspiration.
  ///
  /// Example:
  /// "Maharashtra"
  /// "Tamil Nadu"
  /// "West Bengal"
  final String region;

  /// Rangoli tradition/style.
  ///
  /// Example:
  /// "Dot Rangoli"
  /// "Pulli Kolam"
  /// "Muggu"
  /// "Alpana"
  /// "Aipan"
  /// "Pookkalam"
  final String style;

  /// Campaign difficulty.
  final RangoliDifficulty difficulty;

  /// Logical board dimensions.
  ///
  /// These describe the gameplay dot layout and do not necessarily mean
  /// every future decorative/fill control point must sit directly on the
  /// same regular grid.
  final int gridRows;
  final int gridColumns;

  /// Every visible / interactive dot in this level.
  final List<RangoliDot> dots;

  /// Paths that must be completed during the drawing phase.
  final List<RangoliPath> paths;

  /// Material/visual language used for the finished Rangoli.
  ///
  /// Examples:
  ///
  /// Tamil kolam:
  /// [RangoliMaterialStyle.riceFlour]
  ///
  /// Bengali alpana:
  /// [RangoliMaterialStyle.ricePaste]
  ///
  /// Kerala pookkalam:
  /// [RangoliMaterialStyle.flowerPetals]
  ///
  /// Kumaoni Aipan:
  /// [RangoliMaterialStyle.whiteOnGeru]
  ///
  /// Modern/festival Rangoli:
  /// [RangoliMaterialStyle.coloredPowder]
  final RangoliMaterialStyle materialStyle;

  /// Enclosed regions available during the coloring phase.
  ///
  /// Empty means the level currently has no interactive coloring phase.
  ///
  /// This default keeps all existing prototype levels backward-compatible
  /// while we migrate them to production-quality Rangoli geometry.
  final List<RangoliFillRegion> fillRegions;

  /// Colors available to the player for this level.
  ///
  /// Values use ARGB integers:
  ///
  /// ```dart
  /// 0xFFF6B73C
  /// ```
  ///
  /// Keeping these as integers makes Python / JSON generation easier and
  /// avoids coupling level data to Flutter's Color class.
  ///
  /// If empty, [effectiveColorValues] is derived from the target colors of
  /// the fill regions.
  final List<int> allowedColorValues;

  /// Optional full reference design shown to the player.
  ///
  /// Production levels may eventually generate this asset from the same
  /// canonical geometry used by [paths] and [fillRegions].
  final String? referenceAsset;

  /// Optional smaller version used in Level Map / collections.
  final String? thumbnailAsset;

  /// Coins awarded for completing the level.
  final int rewardCoins;

  // ---------------------------------------------------------------------------
  // BASIC COUNTS
  // ---------------------------------------------------------------------------

  /// Total number of drawable paths.
  int get pathCount => paths.length;

  /// Total number of dots.
  int get dotCount => dots.length;

  /// Total number of fillable regions.
  int get fillRegionCount => fillRegions.length;

  /// Number of regions required for completion.
  int get requiredFillRegionCount {
    return fillRegions.where((region) => region.isRequired).length;
  }

  /// Whether this level contains a coloring phase.
  bool get hasColoring => fillRegions.isNotEmpty;

  /// Whether at least one color region is required to complete the level.
  bool get requiresColoring {
    return fillRegions.any((region) => region.isRequired);
  }

  // ---------------------------------------------------------------------------
  // COLOR PALETTE
  // ---------------------------------------------------------------------------

  /// Effective palette for this level.
  ///
  /// If an explicit palette was authored, it is returned unchanged.
  ///
  /// Otherwise, the palette is automatically derived from the target colors
  /// used by the fill regions, preserving their first-seen order.
  List<int> get effectiveColorValues {
    if (allowedColorValues.isNotEmpty) {
      return List<int>.unmodifiable(allowedColorValues);
    }

    final seen = <int>{};
    final colors = <int>[];

    for (final region in fillRegions) {
      if (seen.add(region.targetColorValue)) {
        colors.add(region.targetColorValue);
      }
    }

    return List<int>.unmodifiable(colors);
  }

  // ---------------------------------------------------------------------------
  // DIFFICULTY
  // ---------------------------------------------------------------------------

  /// Human-readable difficulty label.
  String get difficultyLabel {
    return switch (difficulty) {
      RangoliDifficulty.beginner => 'Beginner',
      RangoliDifficulty.easy => 'Easy',
      RangoliDifficulty.medium => 'Medium',
      RangoliDifficulty.hard => 'Hard',
      RangoliDifficulty.master => 'Master',
    };
  }

  // ---------------------------------------------------------------------------
  // LOOKUPS
  // ---------------------------------------------------------------------------

  /// Finds one dot from its ID.
  RangoliDot? dotById(int dotId) {
    for (final dot in dots) {
      if (dot.id == dotId) {
        return dot;
      }
    }

    return null;
  }

  /// Finds one path from its ID.
  RangoliPath? pathById(int pathId) {
    for (final path in paths) {
      if (path.id == pathId) {
        return path;
      }
    }

    return null;
  }

  /// Finds one fill region from its ID.
  RangoliFillRegion? fillRegionById(int regionId) {
    for (final region in fillRegions) {
      if (region.id == regionId) {
        return region;
      }
    }

    return null;
  }

  // ---------------------------------------------------------------------------
  // VALIDATION
  // ---------------------------------------------------------------------------

  /// Validates basic level-data integrity.
  ///
  /// This is intentionally lightweight enough to use while authoring all
  /// 100 production levels.
  ///
  /// More detailed geometry/path validation belongs in dedicated tests and
  /// validation systems.
  bool get isStructurallyValid {
    if (dots.isEmpty || paths.isEmpty) {
      return false;
    }

    // -------------------------------------------------------------------------
    // DOT VALIDATION
    // -------------------------------------------------------------------------

    final dotIds = dots.map((dot) => dot.id).toSet();

    // Duplicate dot IDs.
    if (dotIds.length != dots.length) {
      return false;
    }

    // -------------------------------------------------------------------------
    // PATH VALIDATION
    // -------------------------------------------------------------------------

    final pathIds = paths.map((path) => path.id).toSet();

    // Duplicate path IDs.
    if (pathIds.length != paths.length) {
      return false;
    }

    // Every path must reference existing dots.
    for (final path in paths) {
      for (final dotId in path.dotIds) {
        if (!dotIds.contains(dotId)) {
          return false;
        }
      }
    }

    // -------------------------------------------------------------------------
    // FILL REGION VALIDATION
    // -------------------------------------------------------------------------

    final fillRegionIds = fillRegions.map((region) => region.id).toSet();

    // Duplicate fill-region IDs.
    if (fillRegionIds.length != fillRegions.length) {
      return false;
    }

    for (final region in fillRegions) {
      // A polygon needs at least three outer points.
      if (!region.hasValidOuterBoundary) {
        return false;
      }

      // All generated geometry must remain normalized.
      if (!region.isGeometryNormalized) {
        return false;
      }

      // Negative ordering has no useful meaning.
      if (region.fillOrder < 0) {
        return false;
      }
    }

    // -------------------------------------------------------------------------
    // COLOR PALETTE VALIDATION
    // -------------------------------------------------------------------------

    final uniquePalette = allowedColorValues.toSet();

    // Explicit palette should not contain duplicates.
    if (uniquePalette.length != allowedColorValues.length) {
      return false;
    }

    // ARGB colors must fit inside unsigned 32-bit color space.
    for (final colorValue in allowedColorValues) {
      if (!_isValidArgb(colorValue)) {
        return false;
      }
    }

    for (final region in fillRegions) {
      if (!_isValidArgb(region.targetColorValue)) {
        return false;
      }
    }

    // If an explicit palette exists, every target color used by a fill region
    // must be selectable from that palette.
    if (allowedColorValues.isNotEmpty) {
      for (final region in fillRegions) {
        if (!uniquePalette.contains(region.targetColorValue)) {
          return false;
        }
      }
    }

    return true;
  }

  // ---------------------------------------------------------------------------
  // COPYING
  // ---------------------------------------------------------------------------

  RangoliLevel copyWith({
    int? id,
    String? name,
    String? region,
    String? style,
    RangoliDifficulty? difficulty,
    int? gridRows,
    int? gridColumns,
    List<RangoliDot>? dots,
    List<RangoliPath>? paths,
    RangoliMaterialStyle? materialStyle,
    List<RangoliFillRegion>? fillRegions,
    List<int>? allowedColorValues,
    String? referenceAsset,
    String? thumbnailAsset,
    int? rewardCoins,
  }) {
    return RangoliLevel(
      id: id ?? this.id,
      name: name ?? this.name,
      region: region ?? this.region,
      style: style ?? this.style,
      difficulty: difficulty ?? this.difficulty,
      gridRows: gridRows ?? this.gridRows,
      gridColumns: gridColumns ?? this.gridColumns,
      dots: dots ?? this.dots,
      paths: paths ?? this.paths,
      materialStyle: materialStyle ?? this.materialStyle,
      fillRegions: fillRegions ?? this.fillRegions,
      allowedColorValues: allowedColorValues ?? this.allowedColorValues,
      referenceAsset: referenceAsset ?? this.referenceAsset,
      thumbnailAsset: thumbnailAsset ?? this.thumbnailAsset,
      rewardCoins: rewardCoins ?? this.rewardCoins,
    );
  }

  // ---------------------------------------------------------------------------
  // SERIALIZATION
  // ---------------------------------------------------------------------------

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'region': region,
      'style': style,
      'difficulty': difficulty.name,
      'gridRows': gridRows,
      'gridColumns': gridColumns,
      'dots': dots.map((dot) => dot.toJson()).toList(),
      'paths': paths.map((path) => path.toJson()).toList(),
      'materialStyle': materialStyle.name,
      'fillRegions': fillRegions.map((region) => region.toJson()).toList(),
      'allowedColorValues': allowedColorValues,
      'referenceAsset': referenceAsset,
      'thumbnailAsset': thumbnailAsset,
      'rewardCoins': rewardCoins,
    };
  }

  factory RangoliLevel.fromJson(Map<String, dynamic> json) {
    final dotsJson = json['dots'] as List<dynamic>? ?? const <dynamic>[];

    final pathsJson = json['paths'] as List<dynamic>? ?? const <dynamic>[];

    final fillRegionsJson =
        json['fillRegions'] as List<dynamic>? ?? const <dynamic>[];

    final allowedColorValuesJson =
        json['allowedColorValues'] as List<dynamic>? ?? const <dynamic>[];

    return RangoliLevel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      region: json['region'] as String,
      style: json['style'] as String,
      difficulty: _difficultyFromJson(json['difficulty']),
      gridRows: (json['gridRows'] as num).toInt(),
      gridColumns: (json['gridColumns'] as num).toInt(),
      dots: dotsJson
          .map(
            (item) =>
                RangoliDot.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(growable: false),
      paths: pathsJson
          .map(
            (item) =>
                RangoliPath.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(growable: false),
      materialStyle: _materialStyleFromJson(json['materialStyle']),
      fillRegions: fillRegionsJson
          .map(
            (item) => RangoliFillRegion.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(growable: false),
      allowedColorValues: allowedColorValuesJson
          .map((item) => (item as num).toInt())
          .toList(growable: false),
      referenceAsset: json['referenceAsset'] as String?,
      thumbnailAsset: json['thumbnailAsset'] as String?,
      rewardCoins: (json['rewardCoins'] as num?)?.toInt() ?? 10,
    );
  }

  // ---------------------------------------------------------------------------
  // PRIVATE HELPERS
  // ---------------------------------------------------------------------------

  static RangoliDifficulty _difficultyFromJson(Object? value) {
    final name = value?.toString();

    for (final difficulty in RangoliDifficulty.values) {
      if (difficulty.name == name) {
        return difficulty;
      }
    }

    // Safe fallback for legacy or incomplete level data.
    return RangoliDifficulty.beginner;
  }

  static RangoliMaterialStyle _materialStyleFromJson(Object? value) {
    final name = value?.toString();

    for (final materialStyle in RangoliMaterialStyle.values) {
      if (materialStyle.name == name) {
        return materialStyle;
      }
    }

    // Existing prototype levels were effectively rendered as general
    // Rangoli artwork, so coloredPowder is the safest backward-compatible
    // fallback until each production design receives its real material style.
    return RangoliMaterialStyle.coloredPowder;
  }

  static bool _isValidArgb(int value) {
    return value >= 0 && value <= 0xFFFFFFFF;
  }
}
