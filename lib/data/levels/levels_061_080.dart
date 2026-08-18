import '../../models/rangoli_level.dart';
import 'level_data_helpers.dart';

final List<RangoliLevel> levels061To080 = [
  // ---------------------------------------------------------------------------
  // LEVEL 61
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 61,
    name: 'Eight Dot Bloom',
    region: 'Maharashtra',
    style: 'Dot Rangoli',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.10,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [4, 12, 20, 28, 36, 44, 52, 60],
        [5, 13, 21, 29, 37, 45, 53, 61],
        [25, 26, 27, 28, 29, 30, 31, 32],
        [33, 34, 35, 36, 37, 38, 39, 40],
        [1, 10, 19, 28, 37, 46, 55, 64],
        [8, 15, 22, 29, 36, 43, 50, 57],
      ],
    ),
    rewardCoins: 30,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 62
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 62,
    name: 'Kolam Crossing',
    region: 'Tamil Nadu',
    style: 'Pulli Kolam-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.10,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [1, 10, 19, 28, 37, 46, 55, 64],
        [8, 15, 22, 29, 36, 43, 50, 57],
        [4, 12, 20, 28, 36, 44, 52, 60],
        [5, 13, 21, 29, 37, 45, 53, 61],
        [25, 26, 27, 28, 29, 30, 31, 32],
        [33, 34, 35, 36, 37, 38, 39, 40],
        [10, 19, 28, 37, 46, 55],
        [15, 22, 29, 36, 43, 50],
      ],
    ),
    rewardCoins: 30,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 63
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 63,
    name: 'Muggu Chamber',
    region: 'Andhra Pradesh',
    style: 'Muggu-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.10,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 8,
          columns: 8,
        ),
        [
          10, 11, 12, 13, 14, 15,
          23, 31, 39, 47, 55, 54,
          53, 52, 51, 50, 42, 34,
          26, 18,
        ],
        [
          19, 20, 21, 22,
          30, 38, 46, 45,
          44, 43, 35, 27,
        ],
        [28, 29, 37, 36],
      ],
      closedPaths: {1, 2, 3, 4},
    ),
    rewardCoins: 30,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 64
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 64,
    name: 'Rangavalli Knot',
    region: 'Karnataka',
    style: 'Rangavalli-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.10,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [2, 11, 20, 29, 38, 47, 56],
        [7, 14, 21, 28, 35, 42, 49, 58],
        [9, 18, 27, 36, 45, 54, 63],
        [16, 23, 30, 37, 44, 51, 58],
        [4, 13, 22, 31, 40],
        [5, 12, 19, 26, 33],
        [25, 26, 27, 28, 29, 30, 31, 32],
        [33, 34, 35, 36, 37, 38, 39, 40],
      ],
    ),
    rewardCoins: 30,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 65
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 65,
    name: 'Alpana Lotus',
    region: 'West Bengal',
    style: 'Alpana-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.10,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [20, 21, 29, 28],
        [21, 22, 30, 29],
        [28, 29, 37, 36],
        [29, 30, 38, 37],
        [27, 28, 36, 35],
        [30, 31, 39, 38],
        [12, 21, 30, 39, 48],
        [17, 26, 35, 44, 53],
        [15, 22, 29, 36, 43, 50],
        [10, 19, 28, 37, 46, 55],
      ],
      closedPaths: {1, 2, 3, 4, 5, 6},
    ),
    rewardCoins: 32,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 66
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 66,
    name: 'Jhoti Maze',
    region: 'Odisha',
    style: 'Jhoti Chita-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.10,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [
          1, 2, 3, 4, 12, 20, 28,
          36, 44, 52, 60, 61, 62, 63, 64,
        ],
        [
          8, 7, 6, 5, 13, 21, 29,
          37, 45, 53, 57, 58, 59,
        ],
        [
          9, 10, 11, 19, 27, 35,
          43, 51, 52, 53, 54, 55,
        ],
        [
          16, 15, 14, 22, 30, 38,
          46, 50, 49,
        ],
        [
          20, 21, 22, 30,
          38, 37, 36, 28,
        ],
      ],
      closedPaths: {5},
    ),
    rewardCoins: 32,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 67
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 67,
    name: 'Aripan Wheel',
    region: 'Bihar',
    style: 'Aripan-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.10,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [4, 12, 20, 28, 36, 44, 52, 60],
        [5, 13, 21, 29, 37, 45, 53, 61],
        [25, 26, 27, 28, 29, 30, 31, 32],
        [33, 34, 35, 36, 37, 38, 39, 40],
        [19, 20, 28, 27],
        [21, 22, 30, 29],
        [35, 36, 44, 43],
        [37, 38, 46, 45],
        [20, 29, 38, 45, 36, 27],
      ],
      closedPaths: {5, 6, 7, 8, 9},
    ),
    rewardCoins: 32,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 68
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 68,
    name: 'Desert Mandala',
    region: 'Rajasthan',
    style: 'Geometric Rangoli',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.10,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 8,
          columns: 8,
        ),
        [
          10, 11, 12, 13, 14, 15,
          23, 31, 39, 47, 55, 54,
          53, 52, 51, 50, 42, 34,
          26, 18,
        ],
        [
          19, 20, 21, 22,
          30, 38, 46, 45,
          44, 43, 35, 27,
        ],
        [20, 29, 38, 45, 36, 27],
        [21, 28, 35, 44, 37, 30],
      ],
      closedPaths: {1, 2, 3, 4, 5},
    ),
    rewardCoins: 32,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 69
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 69,
    name: 'Garba Geometry',
    region: 'Gujarat',
    style: 'Festival Rangoli',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.10,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [1, 10, 19, 28, 37, 46, 55, 64],
        [8, 15, 22, 29, 36, 43, 50, 57],
        [4, 12, 20, 28, 36, 44, 52, 60],
        [5, 13, 21, 29, 37, 45, 53, 61],
        [17, 18, 19, 20, 21, 22, 23, 24],
        [41, 42, 43, 44, 45, 46, 47, 48],
        [4, 13, 22, 31, 40],
        [25, 34, 43, 52, 61],
      ],
    ),
    rewardCoins: 32,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 70
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 70,
    name: 'Hard Mandala',
    region: 'Pan-India',
    style: 'Mandala Rangoli',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.10,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 8,
          columns: 8,
        ),
        [
          10, 11, 12, 13, 14, 15,
          23, 31, 39, 47, 55, 54,
          53, 52, 51, 50, 42, 34,
          26, 18,
        ],
        [
          19, 20, 21, 22,
          30, 38, 46, 45,
          44, 43, 35, 27,
        ],
        [1, 10, 19, 28, 37, 46, 55, 64],
        [8, 15, 22, 29, 36, 43, 50, 57],
        [4, 12, 20, 28, 36, 44, 52, 60],
        [5, 13, 21, 29, 37, 45, 53, 61],
        [20, 29, 38, 45, 36, 27],
        [21, 28, 35, 44, 37, 30],
      ],
      closedPaths: {1, 2, 3, 8, 9},
    ),
    rewardCoins: 35,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 71
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 71,
    name: 'Temple Lattice',
    region: 'Karnataka',
    style: 'Rangavalli-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [2, 11, 20, 29, 38, 47, 56],
        [7, 14, 21, 28, 35, 42, 49, 58],
        [9, 18, 27, 36, 45, 54, 63],
        [16, 23, 30, 37, 44, 51, 58],
        [3, 12, 21, 30, 39, 48],
        [6, 13, 20, 27, 34, 41],
        [17, 26, 35, 44, 53, 62],
        [24, 31, 38, 45, 52, 59],
        [28, 29, 37, 36],
      ],
      closedPaths: {9},
    ),
    rewardCoins: 35,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 72
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 72,
    name: 'Muggu Flower Maze',
    region: 'Telangana',
    style: 'Muggu-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [4, 12, 20, 28, 36, 44, 52, 60],
        [5, 13, 21, 29, 37, 45, 53, 61],
        [25, 26, 27, 28, 29, 30, 31, 32],
        [33, 34, 35, 36, 37, 38, 39, 40],
        [19, 20, 28, 27],
        [21, 22, 30, 29],
        [27, 28, 36, 35],
        [29, 30, 38, 37],
        [35, 36, 44, 43],
        [37, 38, 46, 45],
      ],
      closedPaths: {5, 6, 7, 8, 9, 10},
    ),
    rewardCoins: 35,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 73
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 73,
    name: 'Coastal Star',
    region: 'Goa',
    style: 'Festival Rangoli',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [4, 13, 22, 31, 40],
        [5, 12, 19, 26, 33],
        [25, 34, 43, 52, 61],
        [32, 39, 46, 53, 60],
        [1, 10, 19, 28, 37, 46, 55, 64],
        [8, 15, 22, 29, 36, 43, 50, 57],
        [17, 26, 35, 44, 53, 62],
        [24, 31, 38, 45, 52, 59],
        [20, 29, 38, 45, 36, 27],
      ],
      closedPaths: {9},
    ),
    rewardCoins: 35,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 74
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 74,
    name: 'Rice Flour Crown',
    region: 'Odisha',
    style: 'Jhoti Chita-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 8,
          columns: 8,
        ),
        [2, 3, 4, 12, 20, 28, 36, 44, 52, 60, 61, 62, 63],
        [7, 6, 5, 13, 21, 29, 37, 45, 53, 57, 58],
        [10, 11, 19, 27, 35, 43, 51, 52, 53, 54],
        [15, 14, 22, 30, 38, 46, 50, 49],
        [20, 21, 29, 37, 36, 28],
      ],
      closedPaths: {1, 6},
    ),
    rewardCoins: 35,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 75
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 75,
    name: 'Grand Kolam',
    region: 'Tamil Nadu',
    style: 'Pulli Kolam-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [1, 10, 19, 28, 37, 46, 55, 64],
        [8, 15, 22, 29, 36, 43, 50, 57],
        [2, 11, 20, 29, 38, 47, 56],
        [7, 14, 21, 28, 35, 42, 49, 58],
        [9, 18, 27, 36, 45, 54, 63],
        [16, 23, 30, 37, 44, 51, 58],
        [4, 12, 20, 28, 36, 44, 52, 60],
        [5, 13, 21, 29, 37, 45, 53, 61],
        [25, 26, 27, 28, 29, 30, 31, 32],
        [33, 34, 35, 36, 37, 38, 39, 40],
      ],
    ),
    rewardCoins: 38,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 76
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 76,
    name: 'Grand Aripan',
    region: 'Bihar',
    style: 'Aripan-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 8,
          columns: 8,
        ),
        [
          10, 11, 12, 13, 14, 15,
          23, 31, 39, 47, 55, 54,
          53, 52, 51, 50, 42, 34,
          26, 18,
        ],
        [19, 20, 21, 22, 30, 38, 46, 45, 44, 43, 35, 27],
        [20, 21, 29, 28],
        [21, 22, 30, 29],
        [28, 29, 37, 36],
        [29, 30, 38, 37],
        [35, 36, 44, 43],
        [37, 38, 46, 45],
      ],
      closedPaths: {1, 2, 3, 4, 5, 6, 7, 8, 9},
    ),
    rewardCoins: 38,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 77
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 77,
    name: 'Festival Fortress',
    region: 'Punjab',
    style: 'Festive Floor-Art Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 8,
          columns: 8,
        ),
        [
          10, 11, 12, 13, 14, 15,
          23, 31, 39, 47, 55, 54,
          53, 52, 51, 50, 42, 34,
          26, 18,
        ],
        [
          19, 20, 21, 22,
          30, 38, 46, 45,
          44, 43, 35, 27,
        ],
        [1, 10, 19, 28, 37, 46, 55, 64],
        [8, 15, 22, 29, 36, 43, 50, 57],
        [4, 12, 20, 28, 36, 44, 52, 60],
        [5, 13, 21, 29, 37, 45, 53, 61],
      ],
      closedPaths: {1, 2, 3},
    ),
    rewardCoins: 38,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 78
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 78,
    name: 'Eightfold Lotus',
    region: 'West Bengal',
    style: 'Alpana-Inspired Floral',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [19, 20, 28, 27],
        [20, 21, 29, 28],
        [21, 22, 30, 29],
        [27, 28, 36, 35],
        [29, 30, 38, 37],
        [35, 36, 44, 43],
        [36, 37, 45, 44],
        [37, 38, 46, 45],
        [4, 12, 20, 28, 36, 44, 52, 60],
        [5, 13, 21, 29, 37, 45, 53, 61],
        [25, 26, 27, 28, 29, 30, 31, 32],
        [33, 34, 35, 36, 37, 38, 39, 40],
      ],
      closedPaths: {1, 2, 3, 4, 5, 6, 7, 8},
    ),
    rewardCoins: 40,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 79
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 79,
    name: 'Hard Labyrinth',
    region: 'Madhya Pradesh',
    style: 'Geometric Rangoli',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 8,
          columns: 8,
        ),
        [
          10, 11, 12, 13, 14, 15,
          23, 31, 39, 47, 55, 54,
          53, 52, 51, 50, 42, 34,
          26, 18,
        ],
        [
          19, 20, 21, 22,
          30, 38, 46, 45,
          44, 43, 35, 27,
        ],
        [1, 10, 19, 28, 37, 46, 55, 64],
        [8, 15, 22, 29, 36, 43, 50, 57],
        [2, 11, 20, 29, 38, 47, 56],
        [7, 14, 21, 28, 35, 42, 49, 58],
        [20, 29, 38, 45, 36, 27],
        [21, 28, 35, 44, 37, 30],
      ],
      closedPaths: {1, 2, 3, 8, 9},
    ),
    rewardCoins: 40,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 80
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 80,
    name: 'Hard Masterpiece',
    region: 'Pan-India',
    style: 'Grand Mandala Rangoli',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,
    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.08,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 8,
          columns: 8,
        ),
        [
          10, 11, 12, 13, 14, 15,
          23, 31, 39, 47, 55, 54,
          53, 52, 51, 50, 42, 34,
          26, 18,
        ],
        [
          19, 20, 21, 22,
          30, 38, 46, 45,
          44, 43, 35, 27,
        ],
        [1, 10, 19, 28, 37, 46, 55, 64],
        [8, 15, 22, 29, 36, 43, 50, 57],
        [4, 12, 20, 28, 36, 44, 52, 60],
        [5, 13, 21, 29, 37, 45, 53, 61],
        [25, 26, 27, 28, 29, 30, 31, 32],
        [33, 34, 35, 36, 37, 38, 39, 40],
        [20, 29, 38, 45, 36, 27],
        [21, 28, 35, 44, 37, 30],
        [2, 11, 20, 29, 38, 47, 56],
        [7, 14, 21, 28, 35, 42, 49, 58],
      ],
      closedPaths: {1, 2, 3, 10, 11},
    ),
    rewardCoins: 45,
  ),
];
