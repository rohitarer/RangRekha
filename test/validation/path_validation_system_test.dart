import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:rangoli/game/systems/path_validation_system.dart';
import 'package:rangoli/models/rangoli_dot.dart';
import 'package:rangoli/models/rangoli_level.dart';
import 'package:rangoli/models/rangoli_path.dart';

void main() {
  late RangoliLevel level;

  setUp(() {
    level = RangoliLevel(
      id: 1,
      name: 'Validation Test',
      region: 'Test',
      style: 'Geometric',
      difficulty: RangoliDifficulty.beginner,
      gridRows: 3,
      gridColumns: 3,
      dots: const [
        RangoliDot(
          id: 1,
          x: 0.2,
          y: 0.2,
        ),
        RangoliDot(
          id: 2,
          x: 0.5,
          y: 0.2,
        ),
        RangoliDot(
          id: 3,
          x: 0.8,
          y: 0.2,
        ),
        RangoliDot(
          id: 4,
          x: 0.2,
          y: 0.5,
        ),
        RangoliDot(
          id: 5,
          x: 0.5,
          y: 0.5,
        ),
        RangoliDot(
          id: 6,
          x: 0.8,
          y: 0.5,
        ),
        RangoliDot(
          id: 7,
          x: 0.2,
          y: 0.8,
        ),
        RangoliDot(
          id: 8,
          x: 0.5,
          y: 0.8,
        ),
        RangoliDot(
          id: 9,
          x: 0.8,
          y: 0.8,
        ),
      ],
      paths: [
        RangoliPath(
          id: 1,
          dotIds: [
            1,
            2,
            3,
          ],
        ),
        RangoliPath(
          id: 2,
          dotIds: [
            4,
            5,
            6,
          ],
        ),
        RangoliPath(
          id: 3,
          dotIds: [
            7,
            8,
            9,
          ],
        ),
        RangoliPath(
          id: 4,
          dotIds: [
            1,
            3,
            9,
            7,
          ],
          isClosed: true,
        ),
      ],
    );
  });

  group('validateStroke', () {
    test('accepts exact open path', () {
      final result =
          PathValidationSystem.validateStroke(
        level: level,
        dotIds: const [
          1,
          2,
          3,
        ],
      );

      expect(
        result.isValid,
        isTrue,
      );

      expect(
        result.matchedPathId,
        1,
      );
    });

    test('accepts reversed open path', () {
      final result =
          PathValidationSystem.validateStroke(
        level: level,
        dotIds: const [
          3,
          2,
          1,
        ],
      );

      expect(
        result.isValid,
        isTrue,
      );

      expect(
        result.matchedPathId,
        1,
      );
    });

    test('rejects incorrect dot order', () {
      final result =
          PathValidationSystem.validateStroke(
        level: level,
        dotIds: const [
          1,
          3,
          2,
        ],
      );

      expect(
        result.isInvalid,
        isTrue,
      );
    });

    test(
      'marks released prefix as incomplete',
      () {
        final result =
            PathValidationSystem.validateStroke(
          level: level,
          dotIds: const [
            1,
            2,
          ],
        );

        expect(
          result.isIncomplete,
          isTrue,
        );
      },
    );

    test('rejects a one-dot stroke', () {
      final result =
          PathValidationSystem.validateStroke(
        level: level,
        dotIds: const [
          1,
        ],
      );

      expect(
        result.isInvalid,
        isTrue,
      );
    });

    test(
      'removes consecutive duplicate dot IDs',
      () {
        final result =
            PathValidationSystem.validateStroke(
          level: level,
          dotIds: const [
            1,
            1,
            2,
            2,
            3,
          ],
        );

        expect(
          result.isValid,
          isTrue,
        );

        expect(
          result.matchedPathId,
          1,
        );
      },
    );

    test(
      'reports already completed path',
      () {
        final result =
            PathValidationSystem.validateStroke(
          level: level,
          dotIds: const [
            1,
            2,
            3,
          ],
          completedPathIds: const {
            1,
          },
        );

        expect(
          result.isAlreadyCompleted,
          isTrue,
        );

        expect(
          result.matchedPathId,
          1,
        );
      },
    );
  });

  group('closed path validation', () {
    test(
      'accepts original closed-loop order',
      () {
        final result =
            PathValidationSystem.validateStroke(
          level: level,
          dotIds: const [
            1,
            3,
            9,
            7,
          ],
        );

        expect(
          result.isValid,
          isTrue,
        );

        expect(
          result.matchedPathId,
          4,
        );
      },
    );

    test(
      'accepts closed loop starting from another dot',
      () {
        final result =
            PathValidationSystem.validateStroke(
          level: level,
          dotIds: const [
            9,
            7,
            1,
            3,
          ],
        );

        expect(
          result.isValid,
          isTrue,
        );

        expect(
          result.matchedPathId,
          4,
        );
      },
    );

    test(
      'accepts closed loop in reverse direction',
      () {
        final result =
            PathValidationSystem.validateStroke(
          level: level,
          dotIds: const [
            1,
            7,
            9,
            3,
          ],
        );

        expect(
          result.isValid,
          isTrue,
        );

        expect(
          result.matchedPathId,
          4,
        );
      },
    );
  });

  group('partial validation', () {
    test(
      'empty sequence can still become valid',
      () {
        expect(
          PathValidationSystem
              .canStillBecomeValid(
            level: level,
            dotIds: const [],
          ),
          isTrue,
        );
      },
    );

    test(
      'correct prefix can still become valid',
      () {
        expect(
          PathValidationSystem
              .canStillBecomeValid(
            level: level,
            dotIds: const [
              1,
              2,
            ],
          ),
          isTrue,
        );
      },
    );

    test(
      'reverse prefix can still become valid',
      () {
        expect(
          PathValidationSystem
              .canStillBecomeValid(
            level: level,
            dotIds: const [
              3,
              2,
            ],
          ),
          isTrue,
        );
      },
    );

    test(
      'incorrect sequence cannot become valid',
      () {
        expect(
          PathValidationSystem
              .canStillBecomeValid(
            level: level,
            dotIds: const [
              2,
              5,
            ],
          ),
          isFalse,
        );
      },
    );
  });

  group('allowed next dots', () {
    test(
      'returns legal starts when sequence is empty',
      () {
        final starts =
            PathValidationSystem
                .allowedNextDotIds(
          level: level,
          currentDotIds:
              const [],
        );

        expect(
          starts.contains(1),
          isTrue,
        );

        expect(
          starts.contains(3),
          isTrue,
        );

        expect(
          starts.contains(4),
          isTrue,
        );

        expect(
          starts.contains(6),
          isTrue,
        );

        // Closed path allows any loop dot as a start.
        expect(
          starts.contains(9),
          isTrue,
        );

        expect(
          starts.contains(7),
          isTrue,
        );
      },
    );

    test(
      'returns correct next dot for forward path',
      () {
        final next =
            PathValidationSystem
                .allowedNextDotIds(
          level: level,
          currentDotIds:
              const [
            1,
          ],
        );

        expect(
          next.contains(2),
          isTrue,
        );
      },
    );

    test(
      'returns correct next dot for reversed path',
      () {
        final next =
            PathValidationSystem
                .allowedNextDotIds(
          level: level,
          currentDotIds:
              const [
            3,
          ],
        );

        expect(
          next.contains(2),
          isTrue,
        );
      },
    );

    test(
      'completed paths are excluded',
      () {
        final starts =
            PathValidationSystem
                .validStartDotIds(
          level: level,
          completedPathIds:
              const {
            1,
          },
        );

        expect(
          starts.contains(2),
          isFalse,
        );

        // Dot 1 is still legal because the closed path
        // also contains it.
        expect(
          starts.contains(1),
          isTrue,
        );
      },
    );
  });

  group('level completion', () {
    test(
      'returns false before all paths are complete',
      () {
        expect(
          PathValidationSystem
              .isLevelComplete(
            level: level,
            completedPathIds:
                const {
              1,
              2,
              3,
            },
          ),
          isFalse,
        );
      },
    );

    test(
      'returns true when every path is complete',
      () {
        expect(
          PathValidationSystem
              .isLevelComplete(
            level: level,
            completedPathIds:
                const {
              1,
              2,
              3,
              4,
            },
          ),
          isTrue,
        );
      },
    );

    test(
      'calculates completion progress correctly',
      () {
        final progress =
            PathValidationSystem
                .completionProgress(
          level: level,
          completedPathIds:
              const {
            1,
            2,
          },
        );

        expect(
          progress,
          0.5,
        );
      },
    );
  });

  group('geometry validation', () {
    const boardSize =
        Size(
      300,
      300,
    );

    test(
      'accepts finger stroke near expected path',
      () {
        final result =
            PathValidationSystem.validateStroke(
          level: level,
          dotIds: const [
            1,
            2,
            3,
          ],
          boardSize: boardSize,
          drawnPoints: const [
            Offset(60, 60),
            Offset(100, 62),
            Offset(150, 59),
            Offset(200, 61),
            Offset(240, 60),
          ],
          tolerance: 20,
        );

        expect(
          result.isValid,
          isTrue,
        );

        expect(
          result.geometryChecked,
          isTrue,
        );

        expect(
          result.geometryValid,
          isTrue,
        );
      },
    );

    test(
      'rejects finger stroke far outside corridor',
      () {
        final result =
            PathValidationSystem.validateStroke(
          level: level,
          dotIds: const [
            1,
            2,
            3,
          ],
          boardSize: boardSize,
          drawnPoints: const [
            Offset(60, 60),
            Offset(100, 150),
            Offset(150, 200),
            Offset(200, 150),
            Offset(240, 60),
          ],
          tolerance: 20,
        );

        expect(
          result.isInvalid,
          isTrue,
        );

        expect(
          result.geometryChecked,
          isTrue,
        );

        expect(
          result.geometryValid,
          isFalse,
        );

        expect(
          result.maxDeviation,
          isNotNull,
        );

        expect(
          result.maxDeviation!,
          greaterThan(20),
        );
      },
    );

    test(
      'does not perform geometry check when points are omitted',
      () {
        final result =
            PathValidationSystem.validateStroke(
          level: level,
          dotIds: const [
            1,
            2,
            3,
          ],
        );

        expect(
          result.isValid,
          isTrue,
        );

        expect(
          result.geometryChecked,
          isFalse,
        );
      },
    );

    test(
      'expectedPathPoints returns board coordinates',
      () {
        final path =
            level.pathById(1);

        expect(
          path,
          isNotNull,
        );

        final points =
            PathValidationSystem
                .expectedPathPoints(
          level: level,
          path: path!,
          boardSize: boardSize,
        );

        expect(
          points.length,
          3,
        );

        expect(
          points[0],
          const Offset(
            60,
            60,
          ),
        );

        expect(
          points[1],
          const Offset(
            150,
            60,
          ),
        );

        expect(
          points[2],
          const Offset(
            240,
            60,
          ),
        );
      },
    );
  });
}
