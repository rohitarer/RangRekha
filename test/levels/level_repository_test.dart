import 'package:flutter_test/flutter_test.dart';

import 'package:rangoli/data/level_repository.dart';
import 'package:rangoli/models/rangoli_level.dart';

void main() {
  late LevelRepository repository;

  setUpAll(() {
    repository = LevelRepository.instance;
  });

  group('LevelRepository campaign', () {
    test('contains exactly 100 levels', () {
      expect(
        repository.levelCount,
        100,
      );

      expect(
        repository.hasFullCampaign,
        isTrue,
      );
    });

    test('contains every level ID from 1 to 100', () {
      final ids = repository.levels
          .map((level) => level.id)
          .toList();

      expect(
        ids,
        List<int>.generate(
          100,
          (index) => index + 1,
        ),
      );
    });

    test('contains no duplicate level IDs', () {
      final ids = repository.levels
          .map((level) => level.id)
          .toList();

      final uniqueIds = ids.toSet();

      expect(
        uniqueIds.length,
        ids.length,
      );
    });

    test('first level is Level 1', () {
      expect(
        repository.requireLevel(1).id,
        1,
      );
    });

    test('last level is Level 100', () {
      expect(
        repository.requireLevel(100).id,
        100,
      );
    });

    test('Level 100 is Bharat Threshold Masterpiece', () {
      final level =
          repository.requireLevel(100);

      expect(
        level.name,
        'Bharat Threshold Masterpiece',
      );

      expect(
        level.difficulty,
        RangoliDifficulty.master,
      );
    });
  });

  group('Level lookup', () {
    test('getLevel returns correct level', () {
      final level =
          repository.getLevel(25);

      expect(
        level,
        isNotNull,
      );

      expect(
        level!.id,
        25,
      );
    });

    test('containsLevel recognizes valid IDs', () {
      expect(
        repository.containsLevel(1),
        isTrue,
      );

      expect(
        repository.containsLevel(50),
        isTrue,
      );

      expect(
        repository.containsLevel(100),
        isTrue,
      );
    });

    test('containsLevel rejects invalid IDs', () {
      expect(
        repository.containsLevel(0),
        isFalse,
      );

      expect(
        repository.containsLevel(101),
        isFalse,
      );

      expect(
        repository.containsLevel(-1),
        isFalse,
      );
    });

    test('getLevel returns null for invalid IDs', () {
      expect(
        repository.getLevel(0),
        isNull,
      );

      expect(
        repository.getLevel(101),
        isNull,
      );
    });
  });

  group('Level navigation', () {
    test('nextLevel moves forward correctly', () {
      final next =
          repository.nextLevel(1);

      expect(
        next,
        isNotNull,
      );

      expect(
        next!.id,
        2,
      );
    });

    test('previousLevel moves backward correctly', () {
      final previous =
          repository.previousLevel(50);

      expect(
        previous,
        isNotNull,
      );

      expect(
        previous!.id,
        49,
      );
    });

    test('Level 1 has no previous level', () {
      expect(
        repository.previousLevel(1),
        isNull,
      );
    });

    test('Level 100 has no next level', () {
      expect(
        repository.nextLevel(100),
        isNull,
      );
    });

    test('all consecutive levels navigate correctly', () {
      for (var id = 1; id < 100; id++) {
        final next =
            repository.nextLevel(id);

        expect(
          next,
          isNotNull,
          reason:
              'Level $id should have a next level.',
        );

        expect(
          next!.id,
          id + 1,
          reason:
              'Level $id should lead to Level ${id + 1}.',
        );
      }
    });
  });

  group('Difficulty sections', () {
    test('Levels 1-20 are Beginner', () {
      for (var id = 1; id <= 20; id++) {
        expect(
          repository.requireLevel(id).difficulty,
          RangoliDifficulty.beginner,
          reason:
              'Level $id should be Beginner.',
        );
      }
    });

    test('Levels 21-40 are Easy', () {
      for (var id = 21; id <= 40; id++) {
        expect(
          repository.requireLevel(id).difficulty,
          RangoliDifficulty.easy,
          reason:
              'Level $id should be Easy.',
        );
      }
    });

    test('Levels 41-60 are Medium', () {
      for (var id = 41; id <= 60; id++) {
        expect(
          repository.requireLevel(id).difficulty,
          RangoliDifficulty.medium,
          reason:
              'Level $id should be Medium.',
        );
      }
    });

    test('Levels 61-80 are Hard', () {
      for (var id = 61; id <= 80; id++) {
        expect(
          repository.requireLevel(id).difficulty,
          RangoliDifficulty.hard,
          reason:
              'Level $id should be Hard.',
        );
      }
    });

    test('Levels 81-100 are Master', () {
      for (var id = 81; id <= 100; id++) {
        expect(
          repository.requireLevel(id).difficulty,
          RangoliDifficulty.master,
          reason:
              'Level $id should be Master.',
        );
      }
    });

    test('each difficulty contains exactly 20 levels', () {
      for (final difficulty
          in RangoliDifficulty.values) {
        final levels =
            repository.levelsByDifficulty(
          difficulty,
        );

        expect(
          levels.length,
          20,
          reason:
              '${difficulty.name} should contain 20 levels.',
        );
      }
    });
  });

  group('Level structure', () {
    test('every level is structurally valid', () {
      for (final level
          in repository.levels) {
        expect(
          level.isStructurallyValid,
          isTrue,
          reason:
              'Level ${level.id} (${level.name}) '
              'failed structural validation.',
        );
      }
    });

    test('every level has a name', () {
      for (final level
          in repository.levels) {
        expect(
          level.name.trim(),
          isNotEmpty,
          reason:
              'Level ${level.id} has no name.',
        );
      }
    });

    test('every level has a region', () {
      for (final level
          in repository.levels) {
        expect(
          level.region.trim(),
          isNotEmpty,
          reason:
              'Level ${level.id} has no region.',
        );
      }
    });

    test('every level has a style', () {
      for (final level
          in repository.levels) {
        expect(
          level.style.trim(),
          isNotEmpty,
          reason:
              'Level ${level.id} has no style.',
        );
      }
    });

    test('every level has dots', () {
      for (final level
          in repository.levels) {
        expect(
          level.dots,
          isNotEmpty,
          reason:
              'Level ${level.id} contains no dots.',
        );
      }
    });

    test('every level has at least one path', () {
      for (final level
          in repository.levels) {
        expect(
          level.paths,
          isNotEmpty,
          reason:
              'Level ${level.id} contains no paths.',
        );
      }
    });

    test('every path contains at least two dots', () {
      for (final level
          in repository.levels) {
        for (final path in level.paths) {
          expect(
            path.dotIds.length,
            greaterThanOrEqualTo(2),
            reason:
                'Level ${level.id}, '
                'Path ${path.id} contains fewer than 2 dots.',
          );
        }
      }
    });
  });

  group('Dot data', () {
    test('dot IDs are unique inside every level', () {
      for (final level
          in repository.levels) {
        final ids = level.dots
            .map((dot) => dot.id)
            .toList();

        expect(
          ids.toSet().length,
          ids.length,
          reason:
              'Level ${level.id} contains duplicate dot IDs.',
        );
      }
    });

    test('all dot coordinates are normalized', () {
      for (final level
          in repository.levels) {
        for (final dot in level.dots) {
          expect(
            dot.x,
            inInclusiveRange(
              0.0,
              1.0,
            ),
            reason:
                'Level ${level.id}, Dot ${dot.id} '
                'has invalid x=${dot.x}.',
          );

          expect(
            dot.y,
            inInclusiveRange(
              0.0,
              1.0,
            ),
            reason:
                'Level ${level.id}, Dot ${dot.id} '
                'has invalid y=${dot.y}.',
          );
        }
      }
    });
  });

  group('Path data', () {
    test('path IDs are unique inside every level', () {
      for (final level
          in repository.levels) {
        final ids = level.paths
            .map((path) => path.id)
            .toList();

        expect(
          ids.toSet().length,
          ids.length,
          reason:
              'Level ${level.id} contains duplicate path IDs.',
        );
      }
    });

    test('every path references existing dots', () {
      for (final level
          in repository.levels) {
        final validDotIds = level.dots
            .map((dot) => dot.id)
            .toSet();

        for (final path in level.paths) {
          for (final dotId
              in path.dotIds) {
            expect(
              validDotIds.contains(dotId),
              isTrue,
              reason:
                  'Level ${level.id}, '
                  'Path ${path.id} references '
                  'missing Dot $dotId.',
            );
          }
        }
      }
    });

    test(
      'paths do not contain consecutive duplicate dots',
      () {
        for (final level
            in repository.levels) {
          for (final path
              in level.paths) {
            for (var index = 1;
                index < path.dotIds.length;
                index++) {
              expect(
                path.dotIds[index],
                isNot(
                  path.dotIds[index - 1],
                ),
                reason:
                    'Level ${level.id}, '
                    'Path ${path.id} repeats '
                    'Dot ${path.dotIds[index]} consecutively.',
              );
            }
          }
        }
      },
    );
  });

  group('Repository validation', () {
    test(
      'repository validation completes without throwing',
      () {
        expect(
          repository.validateOrThrow,
          returnsNormally,
        );
      },
    );
  });
}
