import '../models/rangoli_level.dart';

import 'levels/levels_001_020.dart';
import 'levels/levels_021_040.dart';
import 'levels/levels_041_060.dart';
import 'levels/levels_061_080.dart';
import 'levels/levels_081_100.dart';

/// Central access point for all Rangoli level data.
///
/// Screens and game controllers should use this repository instead of
/// importing individual campaign data files directly.
class LevelRepository {
  LevelRepository({
    required List<RangoliLevel> levels,
  }) : _levels = List<RangoliLevel>.unmodifiable(
          List<RangoliLevel>.from(levels)
            ..sort(
              (a, b) => a.id.compareTo(b.id),
            ),
        ) {
    _levelsById = {
      for (final level in _levels)
        level.id: level,
    };
  }

  /// Main production repository containing the complete
  /// RangRekha 100-level campaign.
  static final LevelRepository instance =
      LevelRepository(
    levels: [
      ...levels001To020,
      ...levels021To040,
      ...levels041To060,
      ...levels061To080,
      ...levels081To100,
    ],
  );

  final List<RangoliLevel> _levels;

  late final Map<int, RangoliLevel> _levelsById;

  /// All campaign levels in level-number order.
  List<RangoliLevel> get levels => _levels;

  /// Total number of levels currently loaded.
  int get levelCount => _levels.length;

  /// Whether all 100 campaign levels are present.
  bool get hasFullCampaign =>
      levelCount == 100 &&
      containsLevel(1) &&
      containsLevel(100);

  /// First available level.
  RangoliLevel? get firstLevel {
    if (_levels.isEmpty) {
      return null;
    }

    return _levels.first;
  }

  /// Final available level.
  RangoliLevel? get lastLevel {
    if (_levels.isEmpty) {
      return null;
    }

    return _levels.last;
  }

  /// Finds a level by its 1-based level ID.
  RangoliLevel? getLevel(int levelId) {
    return _levelsById[levelId];
  }

  /// Same as [getLevel], but throws if the level does not exist.
  RangoliLevel requireLevel(int levelId) {
    final level = getLevel(levelId);

    if (level == null) {
      throw StateError(
        'Rangoli level $levelId was not found.',
      );
    }

    return level;
  }

  /// Returns whether the repository contains this level.
  bool containsLevel(int levelId) {
    return _levelsById.containsKey(levelId);
  }

  /// Finds the level after [levelId].
  ///
  /// Returns null after the final campaign level.
  RangoliLevel? nextLevel(int levelId) {
    final currentIndex = _levels.indexWhere(
      (level) => level.id == levelId,
    );

    if (currentIndex == -1 ||
        currentIndex >= _levels.length - 1) {
      return null;
    }

    return _levels[currentIndex + 1];
  }

  /// Finds the level before [levelId].
  ///
  /// Returns null for the first campaign level.
  RangoliLevel? previousLevel(int levelId) {
    final currentIndex = _levels.indexWhere(
      (level) => level.id == levelId,
    );

    if (currentIndex <= 0) {
      return null;
    }

    return _levels[currentIndex - 1];
  }

  /// Returns levels matching a difficulty.
  List<RangoliLevel> levelsByDifficulty(
    RangoliDifficulty difficulty,
  ) {
    return List<RangoliLevel>.unmodifiable(
      _levels.where(
        (level) =>
            level.difficulty == difficulty,
      ),
    );
  }

  /// Returns levels inspired by a particular region.
  List<RangoliLevel> levelsByRegion(
    String region,
  ) {
    final normalizedRegion =
        region.trim().toLowerCase();

    return List<RangoliLevel>.unmodifiable(
      _levels.where(
        (level) =>
            level.region
                .trim()
                .toLowerCase() ==
            normalizedRegion,
      ),
    );
  }

  /// Returns levels using a particular Rangoli style.
  List<RangoliLevel> levelsByStyle(
    String style,
  ) {
    final normalizedStyle =
        style.trim().toLowerCase();

    return List<RangoliLevel>.unmodifiable(
      _levels.where(
        (level) =>
            level.style
                .trim()
                .toLowerCase() ==
            normalizedStyle,
      ),
    );
  }

  /// Returns levels whose name contains [query].
  List<RangoliLevel> searchByName(
    String query,
  ) {
    final normalizedQuery =
        query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      return const [];
    }

    return List<RangoliLevel>.unmodifiable(
      _levels.where(
        (level) =>
            level.name
                .toLowerCase()
                .contains(normalizedQuery),
      ),
    );
  }

  /// Checks the campaign dataset for structural problems.
  ///
  /// Useful during development and testing as the level
  /// definitions become more complex.
  List<String> validate() {
    final problems = <String>[];

    if (_levels.isEmpty) {
      problems.add(
        'Repository contains no levels.',
      );

      return problems;
    }

    if (_levels.length != 100) {
      problems.add(
        'Expected 100 campaign levels but found '
        '${_levels.length}.',
      );
    }

    final ids = <int>{};

    for (final level in _levels) {
      if (!ids.add(level.id)) {
        problems.add(
          'Duplicate level ID: ${level.id}.',
        );
      }

      if (level.id < 1 || level.id > 100) {
        problems.add(
          'Level ${level.id} has an ID outside '
          'the expected range 1–100.',
        );
      }

      if (level.name.trim().isEmpty) {
        problems.add(
          'Level ${level.id} has no name.',
        );
      }

      if (level.region.trim().isEmpty) {
        problems.add(
          'Level ${level.id} has no region.',
        );
      }

      if (level.style.trim().isEmpty) {
        problems.add(
          'Level ${level.id} has no style.',
        );
      }

      if (!level.isStructurallyValid) {
        problems.add(
          'Level ${level.id} has invalid '
          'dot/path data.',
        );
      }
    }

    // Verify that every level from 1 through 100 exists.
    for (var expectedId = 1;
        expectedId <= 100;
        expectedId++) {
      if (!ids.contains(expectedId)) {
        problems.add(
          'Missing Level $expectedId.',
        );
      }
    }

    return problems;
  }

  /// Throws when the campaign data contains any problem.
  ///
  /// Intended primarily for development/tests.
  void validateOrThrow() {
    final problems = validate();

    if (problems.isEmpty) {
      return;
    }

    throw StateError(
      'Invalid RangRekha level data:\n'
      '${problems.join('\n')}',
    );
  }
}