import '../../models/rangoli_level.dart';
import 'level_data_helpers.dart';

final List<RangoliLevel> levels041To060 = [
  // ---------------------------------------------------------------------------
  // LEVEL 41
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 41,
    name: 'Lotus Window',
    region: 'West Bengal',
    style: 'Alpana-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,
    dots: LevelDataHelpers.gridDots(
      rows: 6,
      columns: 6,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [3, 10, 16, 15, 9],
        [4, 11, 17, 16, 10],
        [20, 15, 16, 22, 27],
        [21, 16, 17, 23, 28],
        [8, 15, 22, 29],
        [11, 16, 21, 26],
        [14, 15, 16, 22, 21, 20],
      ],
      closedPaths: {1, 2, 3, 4, 7},
    ),
    rewardCoins: 20,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 42
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 42,
    name: 'Muggu Crossing',
    region: 'Andhra Pradesh',
    style: 'Muggu-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,
    dots: LevelDataHelpers.gridDots(
      rows: 6,
      columns: 6,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [1, 8, 15, 22, 29, 36],
        [6, 11, 16, 21, 26, 31],
        [3, 10, 17, 24, 33],
        [4, 9, 16, 23, 34],
        [13, 14, 15, 16, 17, 18],
        [19, 20, 21, 22, 23, 24],
        [8, 15, 22, 29],
        [11, 16, 21, 26],
      ],
    ),
    rewardCoins: 20,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 43
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 43,
    name: 'Diamond Courtyard',
    region: 'Rajasthan',
    style: 'Chowk-Inspired Geometry',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,
    dots: LevelDataHelpers.gridDots(
      rows: 6,
      columns: 6,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 6,
          columns: 6,
        ),
        [3, 12, 24, 34, 25, 13],
        [9, 17, 29, 27, 20, 8],
        [15, 16, 22, 21],
        [10, 17, 22, 15],
      ],
      closedPaths: {1, 2, 3, 4, 5},
    ),
    rewardCoins: 20,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 44
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 44,
    name: 'Rangavalli Weave',
    region: 'Karnataka',
    style: 'Rangavalli-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,
    dots: LevelDataHelpers.gridDots(
      rows: 6,
      columns: 6,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [2, 9, 16, 23, 30],
        [5, 10, 15, 20, 25, 32],
        [7, 14, 21, 28, 35],
        [12, 17, 22, 27, 32],
        [3, 10, 17, 24, 33],
        [4, 9, 16, 23, 34],
        [14, 15, 16, 22, 21, 20],
      ],
      closedPaths: {7},
    ),
    rewardCoins: 20,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 45
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 45,
    name: 'Festival Mandala',
    region: 'Gujarat',
    style: 'Festival Rangoli',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,
    dots: LevelDataHelpers.gridDots(
      rows: 6,
      columns: 6,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 6,
          columns: 6,
        ),
        [8, 9, 10, 11, 17, 23, 29, 28, 27, 26, 20, 14],
        [15, 16, 22, 21],
        [3, 10, 17, 24, 33],
        [4, 9, 16, 23, 34],
        [13, 18, 24, 30, 35, 31, 25, 19],
      ],
      closedPaths: {1, 2, 3, 6},
    ),
    rewardCoins: 22,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 46
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 46,
    name: 'Seven Dot Bloom',
    region: 'Maharashtra',
    style: 'Dot Rangoli',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,
    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.12,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [4, 11, 18, 25, 32, 39, 46],
        [22, 23, 24, 25, 26, 27, 28],
        [1, 9, 17, 25, 33, 41, 49],
        [7, 13, 19, 25, 31, 37, 43],
      ],
    ),
    rewardCoins: 22,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 47
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 47,
    name: 'Kolam Starfield',
    region: 'Tamil Nadu',
    style: 'Pulli Kolam-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,
    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.12,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [4, 12, 20, 28, 36, 44],
        [8, 16, 24, 32, 40, 48],
        [1, 9, 17, 25, 33, 41, 49],
        [7, 13, 19, 25, 31, 37, 43],
        [22, 23, 24, 25, 26, 27, 28],
        [4, 11, 18, 25, 32, 39, 46],
      ],
    ),
    rewardCoins: 22,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 48
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 48,
    name: 'Aripan Flower',
    region: 'Bihar',
    style: 'Aripan-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,
    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.12,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [17, 18, 25, 24],
        [18, 19, 26, 25],
        [24, 25, 32, 31],
        [25, 26, 33, 32],
        [11, 18, 25, 32, 39],
        [23, 24, 25, 26, 27],
        [9, 17, 25, 33, 41],
        [13, 19, 25, 31, 37],
      ],
      closedPaths: {1, 2, 3, 4},
    ),
    rewardCoins: 22,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 49
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 49,
    name: 'Jhoti Wheel',
    region: 'Odisha',
    style: 'Jhoti Chita-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,
    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.12,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [4, 11, 18, 25, 32, 39, 46],
        [22, 23, 24, 25, 26, 27, 28],
        [9, 17, 25, 33, 41],
        [13, 19, 25, 31, 37],
        [17, 18, 19, 26, 33, 32, 31, 24],
        [10, 18, 26, 32, 38, 30, 24, 16],
      ],
      closedPaths: {5, 6},
    ),
    rewardCoins: 22,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 50
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 50,
    name: 'Halfway Mandala',
    region: 'Pan-India',
    style: 'Mandala Rangoli',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,
    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.12,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 7,
          columns: 7,
        ),
        [9, 10, 11, 12, 13, 20, 27, 34, 41, 40, 39, 38, 37, 30, 23, 16],
        [17, 18, 19, 26, 33, 32, 31, 24],
        [4, 11, 18, 25, 32, 39, 46],
        [22, 23, 24, 25, 26, 27, 28],
        [1, 9, 17, 25, 33, 41, 49],
        [7, 13, 19, 25, 31, 37, 43],
      ],
      closedPaths: {1, 2, 3},
    ),
    rewardCoins: 25,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 51
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 51,
    name: 'Temple Flower',
    region: 'Karnataka',
    style: 'Rangavalli-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,
    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.12,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [4, 11, 18, 25, 32, 39, 46],
        [22, 23, 24, 25, 26, 27, 28],
        [9, 17, 25, 33, 41],
        [13, 19, 25, 31, 37],
        [11, 17, 18, 12],
        [18, 24, 25, 19],
        [25, 31, 32, 26],
        [32, 38, 39, 33],
      ],
      closedPaths: {5, 6, 7, 8},
    ),
    rewardCoins: 25,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 52
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 52,
    name: 'Muggu Labyrinth',
    region: 'Telangana',
    style: 'Muggu-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,
    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.12,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [2, 10, 18, 26, 34, 42],
        [6, 12, 18, 24, 30, 36, 44],
        [8, 16, 24, 32, 40, 48],
        [14, 20, 26, 32, 38, 44],
        [4, 11, 18, 25, 32, 39, 46],
        [22, 23, 24, 25, 26, 27, 28],
      ],
    ),
    rewardCoins: 25,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 53
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 53,
    name: 'Alpana Layers',
    region: 'West Bengal',
    style: 'Alpana-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,
    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.12,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 7,
          columns: 7,
        ),
        [9, 10, 11, 12, 13, 20, 27, 34, 41, 40, 39, 38, 37, 30, 23, 16],
        [17, 18, 19, 26, 33, 32, 31, 24],
        [18, 25, 32],
        [24, 25, 26],
        [11, 18, 25, 32, 39],
      ],
      closedPaths: {1, 2, 3},
    ),
    rewardCoins: 25,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 54
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 54,
    name: 'Diamond Blossom',
    region: 'Gujarat',
    style: 'Geometric Rangoli',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,
    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.12,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [4, 13, 28, 46, 37, 22],
        [8, 19, 34, 48, 31, 16],
        [10, 18, 26, 32, 38, 30, 24, 16],
        [11, 19, 27, 33, 39, 31, 23, 17],
        [18, 19, 26, 33, 32, 31, 24, 17],
      ],
      closedPaths: {1, 2, 3, 4, 5},
    ),
    rewardCoins: 25,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 55
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 55,
    name: 'Courtyard Spiral',
    region: 'Rajasthan',
    style: 'Chowk-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,
    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.12,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 7,
          columns: 7,
        ),
        [9, 10, 11, 12, 13, 20, 27, 34, 41, 40, 39, 38, 37, 30, 23, 16],
        [17, 18, 19, 26, 33, 32, 31, 24],
        [18, 25, 32],
        [24, 25, 26],
        [17, 25, 33],
        [19, 25, 31],
      ],
      closedPaths: {1, 2, 3},
    ),
    rewardCoins: 25,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 56
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 56,
    name: 'Seven Petal Grid',
    region: 'Kerala',
    style: 'Floral Rangoli-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,
    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.12,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [11, 18, 19, 12],
        [18, 25, 26, 19],
        [25, 32, 33, 26],
        [24, 31, 32, 25],
        [17, 24, 25, 18],
        [10, 17, 18, 11],
        [16, 24, 32, 40],
        [12, 20, 28, 36],
      ],
      closedPaths: {1, 2, 3, 4, 5, 6},
    ),
    rewardCoins: 27,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 57
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 57,
    name: 'Rice Flour Maze',
    region: 'Odisha',
    style: 'Jhoti Chita-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,
    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.12,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [1, 2, 3, 4, 11, 18, 25, 32, 39, 46, 47, 48, 49],
        [7, 6, 5, 4, 13, 20, 27, 34, 41, 44, 43],
        [8, 9, 10, 17, 24, 31, 38, 39, 40],
        [14, 13, 12, 19, 26, 33, 40, 41, 42],
        [18, 19, 26, 33, 32, 31, 24, 17],
      ],
      closedPaths: {5},
    ),
    rewardCoins: 27,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 58
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 58,
    name: 'Kolam Crown',
    region: 'Tamil Nadu',
    style: 'Pulli Kolam-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,
    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.12,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [1, 9, 17, 25, 33, 41, 49],
        [7, 13, 19, 25, 31, 37, 43],
        [4, 11, 18, 25, 32, 39, 46],
        [22, 23, 24, 25, 26, 27, 28],
        [2, 10, 18, 26, 34, 42],
        [6, 12, 18, 24, 30, 36, 44],
        [8, 16, 24, 32, 40, 48],
        [14, 20, 26, 32, 38, 44],
      ],
    ),
    rewardCoins: 27,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 59
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 59,
    name: 'Festival Labyrinth',
    region: 'Madhya Pradesh',
    style: 'Geometric Rangoli',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,
    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.12,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 7,
          columns: 7,
        ),
        [9, 10, 11, 12, 13, 20, 27, 34, 41, 40, 39, 38, 37, 30, 23, 16],
        [17, 18, 19, 26, 33, 32, 31, 24],
        [1, 9, 17, 25, 33, 41, 49],
        [7, 13, 19, 25, 31, 37, 43],
        [4, 11, 18, 25, 32, 39, 46],
        [22, 23, 24, 25, 26, 27, 28],
      ],
      closedPaths: {1, 2, 3},
    ),
    rewardCoins: 28,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 60
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 60,
    name: 'Medium Masterpiece',
    region: 'Pan-India',
    style: 'Mandala Rangoli',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,
    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.11,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 7,
          columns: 7,
        ),
        [9, 10, 11, 12, 13, 20, 27, 34, 41, 40, 39, 38, 37, 30, 23, 16],
        [17, 18, 19, 26, 33, 32, 31, 24],
        [1, 9, 17, 25, 33, 41, 49],
        [7, 13, 19, 25, 31, 37, 43],
        [4, 11, 18, 25, 32, 39, 46],
        [22, 23, 24, 25, 26, 27, 28],
        [2, 10, 18, 26, 34, 42],
        [6, 12, 18, 24, 30, 36, 44],
        [10, 18, 26, 32, 38, 30, 24, 16],
        [11, 19, 27, 33, 39, 31, 23, 17],
      ],
      closedPaths: {1, 2, 3, 10, 11},
    ),
    rewardCoins: 30,
  ),
];
