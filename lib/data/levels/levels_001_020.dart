import '../../models/rangoli_level.dart';
import 'level_data_helpers.dart';

/// Beginner campaign: Levels 1-20.
///
/// Progression:
///
/// 1-5
/// - 3x3 boards
/// - very short paths
/// - obvious symmetry
///
/// 6-10
/// - 4x4 boards
/// - longer paths
/// - nested shapes
/// - first multi-loop patterns
///
/// 11-14
/// - more crossings
/// - longer continuous strokes
/// - multiple similar-looking routes
///
/// 15-20
/// - 5x5 boards
/// - nested loops
/// - diamonds
/// - crosses
/// - spiral
/// - first beginner mandala
///
/// All of these remain Beginner levels, so strong automatic
/// gameplay guidance is still available.
final List<RangoliLevel> levels001To020 = [
  // ---------------------------------------------------------------------------
  // LEVEL 1
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 1,
    name: 'First Bloom',
    region: 'Maharashtra',
    style: 'Dot Rangoli',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 3,
    gridColumns: 3,
    dots: LevelDataHelpers.gridDots(
      rows: 3,
      columns: 3,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [
          2,
          6,
          8,
          4,
        ],
      ],
      closedPaths: {
        1,
      },
    ),
    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 2
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 2,
    name: 'Four Directions',
    region: 'Karnataka',
    style: 'Rangavalli-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 3,
    gridColumns: 3,
    dots: LevelDataHelpers.gridDots(
      rows: 3,
      columns: 3,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [
          2,
          5,
          8,
        ],
        [
          4,
          5,
          6,
        ],
      ],
    ),
    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 3
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 3,
    name: 'Crossing Light',
    region: 'Gujarat',
    style: 'Geometric Rangoli',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 3,
    gridColumns: 3,
    dots: LevelDataHelpers.gridDots(
      rows: 3,
      columns: 3,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.mainDiagonal(
          gridSize: 3,
        ),
        LevelDataHelpers.reverseDiagonal(
          gridSize: 3,
        ),
      ],
    ),
    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 4
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 4,
    name: 'Courtyard Frame',
    region: 'Rajasthan',
    style: 'Chowk-Inspired Geometry',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 3,
    gridColumns: 3,
    dots: LevelDataHelpers.gridDots(
      rows: 3,
      columns: 3,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 3,
          columns: 3,
        ),
        [
          2,
          5,
          8,
        ],
      ],
      closedPaths: {
        1,
      },
    ),
    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 5
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 5,
    name: 'Little Petals',
    region: 'Tamil Nadu',
    style: 'Pulli Kolam-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 3,
    gridColumns: 3,
    dots: LevelDataHelpers.gridDots(
      rows: 3,
      columns: 3,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [
          2,
          5,
          6,
        ],
        [
          6,
          5,
          8,
        ],
        [
          8,
          5,
          4,
        ],
        [
          4,
          5,
          2,
        ],
      ],
      closedPaths: {
        1,
        2,
        3,
        4,
      },
    ),
    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 6
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 6,
    name: 'Morning Diamond',
    region: 'Andhra Pradesh',
    style: 'Muggu-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,
    dots: LevelDataHelpers.gridDots(
      rows: 4,
      columns: 4,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [
          2,
          8,
          15,
          9,
        ],
      ],
      closedPaths: {
        1,
      },
    ),
    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 7
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 7,
    name: 'Twin Diagonals',
    region: 'Telangana',
    style: 'Muggu-Inspired Geometry',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,
    dots: LevelDataHelpers.gridDots(
      rows: 4,
      columns: 4,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.mainDiagonal(
          gridSize: 4,
        ),
        LevelDataHelpers.reverseDiagonal(
          gridSize: 4,
        ),
      ],
    ),
    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 8
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 8,
    name: 'Inner Courtyard',
    region: 'West Bengal',
    style: 'Alpana-Inspired Geometry',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,
    dots: LevelDataHelpers.gridDots(
      rows: 4,
      columns: 4,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      LevelDataHelpers.concentricPerimeters(
        rows: 4,
        columns: 4,
      ),
      closedPaths: {
        1,
        2,
      },
    ),
    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 9
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 9,
    name: 'Four Petal Garden',
    region: 'Kerala',
    style: 'Floral Rangoli-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,
    dots: LevelDataHelpers.gridDots(
      rows: 4,
      columns: 4,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [
          2,
          6,
          7,
          3,
        ],
        [
          7,
          8,
          12,
          11,
        ],
        [
          10,
          14,
          15,
          11,
        ],
        [
          5,
          9,
          10,
          6,
        ],
      ],
      closedPaths: {
        1,
        2,
        3,
        4,
      },
    ),
    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 10
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 10,
    name: 'Rice Flour Star',
    region: 'Odisha',
    style: 'Jhoti Chita-Inspired Geometry',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,
    dots: LevelDataHelpers.gridDots(
      rows: 4,
      columns: 4,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [
          2,
          6,
          11,
          15,
        ],
        [
          3,
          7,
          10,
          14,
        ],
        LevelDataHelpers.rowPath(
          row: 1,
          rows: 4,
          columns: 4,
        ),
        LevelDataHelpers.rowPath(
          row: 2,
          rows: 4,
          columns: 4,
        ),
      ],
    ),
    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 11
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 11,
    name: 'Sacred Square',
    region: 'Bihar',
    style: 'Aripan-Inspired Geometry',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,
    dots: LevelDataHelpers.gridDots(
      rows: 4,
      columns: 4,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [
          6,
          7,
          11,
          10,
        ],
        [
          2,
          6,
          5,
        ],
        [
          3,
          7,
          8,
        ],
        [
          14,
          10,
          9,
        ],
        [
          15,
          11,
          12,
        ],
      ],
      closedPaths: {
        1,
      },
    ),
    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 12
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 12,
    name: 'Festival Star',
    region: 'Uttar Pradesh',
    style: 'Chowk Purana-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,
    dots: LevelDataHelpers.gridDots(
      rows: 4,
      columns: 4,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [
          2,
          10,
          4,
          12,
          15,
          7,
          13,
          5,
        ],
      ],
      closedPaths: {
        1,
      },
    ),
    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 13
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 13,
    name: 'Temple Weave',
    region: 'Madhya Pradesh',
    style: 'Geometric Rangoli',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,
    dots: LevelDataHelpers.gridDots(
      rows: 4,
      columns: 4,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [
          1,
          6,
          3,
          8,
          16,
          11,
          14,
          9,
        ],
        [
          4,
          7,
          2,
          5,
          13,
          10,
          15,
          12,
        ],
      ],
      closedPaths: {
        1,
        2,
      },
    ),
    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 14
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 14,
    name: 'Coastal Flow',
    region: 'Goa',
    style: 'Festival Rangoli',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,
    dots: LevelDataHelpers.gridDots(
      rows: 4,
      columns: 4,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.horizontalSnake(
          rows: 4,
          columns: 4,
        ),
        LevelDataHelpers.mainDiagonal(
          gridSize: 4,
        ),
        LevelDataHelpers.reverseDiagonal(
          gridSize: 4,
        ),
      ],
    ),
    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 15
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 15,
    name: 'Five Dot Diamond',
    region: 'Punjab',
    style: 'Festive Floor-Art Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 5,
    gridColumns: 5,
    dots: LevelDataHelpers.gridDots(
      rows: 5,
      columns: 5,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.diamondPath(
          rows: 5,
          columns: 5,
        ),
        ...LevelDataHelpers.centerCrossPaths(
          rows: 5,
          columns: 5,
        ),
      ],
      closedPaths: {
        1,
      },
    ),
    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 16
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 16,
    name: 'Layered Courtyard',
    region: 'Assam',
    style: 'Regional Floor-Motif Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 5,
    gridColumns: 5,
    dots: LevelDataHelpers.gridDots(
      rows: 5,
      columns: 5,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        ...LevelDataHelpers.concentricPerimeters(
          rows: 5,
          columns: 5,
        ),
        ...LevelDataHelpers.centerCrossPaths(
          rows: 5,
          columns: 5,
        ),
      ],
      closedPaths: {
        1,
        2,
      },
    ),
    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 17
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 17,
    name: 'Kolam Crossing',
    region: 'Tamil Nadu',
    style: 'Kolam-Inspired Geometry',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 5,
    gridColumns: 5,
    dots: LevelDataHelpers.gridDots(
      rows: 5,
      columns: 5,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.mainDiagonal(
          gridSize: 5,
        ),
        LevelDataHelpers.reverseDiagonal(
          gridSize: 5,
        ),
        ...LevelDataHelpers.centerCrossPaths(
          rows: 5,
          columns: 5,
        ),
        LevelDataHelpers.diamondPath(
          rows: 5,
          columns: 5,
        ),
      ],
      closedPaths: {
        5,
      },
    ),
    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 18
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 18,
    name: 'Petal Mandap',
    region: 'Karnataka',
    style: 'Rangavalli-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 5,
    gridColumns: 5,
    dots: LevelDataHelpers.gridDots(
      rows: 5,
      columns: 5,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 5,
          columns: 5,
        ),

        // Top petal.
        [
          3,
          9,
          13,
          7,
        ],

        // Right petal.
        [
          9,
          15,
          19,
          13,
        ],

        // Bottom petal.
        [
          13,
          19,
          23,
          17,
        ],

        // Left petal.
        [
          7,
          13,
          17,
          11,
        ],
      ],
      closedPaths: {
        1,
        2,
        3,
        4,
        5,
      },
    ),
    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 19
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 19,
    name: 'Spiral Muggu',
    region: 'Andhra Pradesh',
    style: 'Muggu-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 5,
    gridColumns: 5,
    dots: LevelDataHelpers.gridDots(
      rows: 5,
      columns: 5,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Long continuous beginner challenge.
        LevelDataHelpers.spiralPath(
          rows: 5,
          columns: 5,
        ),

        // A second recognizable shape helps teach
        // switching between long and short paths.
        LevelDataHelpers.diamondPath(
          rows: 5,
          columns: 5,
        ),
      ],
      closedPaths: {
        2,
      },
    ),
    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 20
  // ---------------------------------------------------------------------------

  RangoliLevel(
    id: 20,
    name: 'First Mandala',
    region: 'Pan-India',
    style: 'Mandala Rangoli',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 5,
    gridColumns: 5,
    dots: LevelDataHelpers.gridDots(
      rows: 5,
      columns: 5,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Outer border.
        LevelDataHelpers.perimeterPath(
          rows: 5,
          columns: 5,
        ),

        // Inner border.
        LevelDataHelpers.perimeterPath(
          rows: 5,
          columns: 5,
          inset: 1,
        ),

        // Central diamond.
        LevelDataHelpers.diamondPath(
          rows: 5,
          columns: 5,
        ),

        // Diagonal symmetry.
        LevelDataHelpers.mainDiagonal(
          gridSize: 5,
        ),

        LevelDataHelpers.reverseDiagonal(
          gridSize: 5,
        ),

        // Horizontal and vertical centre lines.
        ...LevelDataHelpers.centerCrossPaths(
          rows: 5,
          columns: 5,
        ),
      ],
      closedPaths: {
        1,
        2,
        3,
      },
    ),
    rewardCoins: 15,
  ),
];