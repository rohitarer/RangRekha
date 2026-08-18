import 'package:flutter/foundation.dart';

import 'rangoli_dot.dart';
import 'rangoli_path.dart';

/// Difficulty progression used across RangRekha.
enum RangoliDifficulty {
  beginner,
  easy,
  medium,
  hard,
  master,
}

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
///
/// belong in PlayerProgress, not here.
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
    this.referenceAsset,
    this.thumbnailAsset,
    this.rewardCoins = 10,
  })  : assert(id > 0),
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
  final String style;

  final RangoliDifficulty difficulty;

  /// Logical board dimensions.
  final int gridRows;
  final int gridColumns;

  /// Every visible / interactive dot in this level.
  final List<RangoliDot> dots;

  /// Paths that must be completed to finish the Rangoli.
  final List<RangoliPath> paths;

  /// Full reference design shown to the player.
  final String? referenceAsset;

  /// Smaller version used in Level Map / collections.
  final String? thumbnailAsset;

  /// Coins awarded for completing the level.
  final int rewardCoins;

  /// Total number of drawable paths.
  int get pathCount => paths.length;

  /// Total number of dots.
  int get dotCount => dots.length;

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

  /// Validates basic level-data integrity.
  ///
  /// Useful when we eventually create all 100 levels.
  bool get isStructurallyValid {
    if (dots.isEmpty || paths.isEmpty) {
      return false;
    }

    final dotIds = dots.map((dot) => dot.id).toSet();

    // Duplicate dot IDs.
    if (dotIds.length != dots.length) {
      return false;
    }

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

    return true;
  }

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
      referenceAsset: referenceAsset ?? this.referenceAsset,
      thumbnailAsset: thumbnailAsset ?? this.thumbnailAsset,
      rewardCoins: rewardCoins ?? this.rewardCoins,
    );
  }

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
      'referenceAsset': referenceAsset,
      'thumbnailAsset': thumbnailAsset,
      'rewardCoins': rewardCoins,
    };
  }

  factory RangoliLevel.fromJson(
    Map<String, dynamic> json,
  ) {
    return RangoliLevel(
      id: json['id'] as int,
      name: json['name'] as String,
      region: json['region'] as String,
      style: json['style'] as String,
      difficulty: RangoliDifficulty.values.firstWhere(
        (difficulty) =>
            difficulty.name == json['difficulty'],
      ),
      gridRows: json['gridRows'] as int,
      gridColumns: json['gridColumns'] as int,
      dots: (json['dots'] as List<dynamic>)
          .map(
            (item) => RangoliDot.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      paths: (json['paths'] as List<dynamic>)
          .map(
            (item) => RangoliPath.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      referenceAsset: json['referenceAsset'] as String?,
      thumbnailAsset: json['thumbnailAsset'] as String?,
      rewardCoins: json['rewardCoins'] as int? ?? 10,
    );
  }
}
