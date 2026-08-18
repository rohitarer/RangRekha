import '../../models/rangoli_level.dart';
import 'level_data_helpers.dart';

final List<RangoliLevel> levels081To100 = [
  // ---------------------------------------------------------------------------
  // LEVEL 81
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 81,
    name: 'Nine Dot Bloom',
    region: 'Maharashtra',
    style: 'Dot Rangoli',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,
    dots: LevelDataHelpers.gridDots(
      rows: 9,
      columns: 9,
      padding: 0.08,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [5, 14, 23, 32, 41, 50, 59, 68, 77],
        [37, 38, 39, 40, 41, 42, 43, 44, 45],
        [1, 11, 21, 31, 41, 51, 61, 71, 81],
        [9, 17, 25, 33, 41, 49, 57, 65, 73],
        [21, 22, 23, 24, 25, 34, 43, 52, 61, 60, 59, 58, 57, 48, 39, 30],
      ],
      closedPaths: {5},
    ),
    rewardCoins: 45,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 82
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 82,
    name: 'Master Kolam',
    region: 'Tamil Nadu',
    style: 'Pulli Kolam-Inspired',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,
    dots: LevelDataHelpers.gridDots(
      rows: 9,
      columns: 9,
      padding: 0.08,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [1, 11, 21, 31, 41, 51, 61, 71, 81],
        [9, 17, 25, 33, 41, 49, 57, 65, 73],
        [5, 14, 23, 32, 41, 50, 59, 68, 77],
        [37, 38, 39, 40, 41, 42, 43, 44, 45],
        [2, 12, 22, 32, 42, 52, 62, 72],
        [8, 16, 24, 32, 40, 48, 56, 64, 72],
        [10, 20, 30, 40, 50, 60, 70, 80],
        [18, 26, 34, 42, 50, 58, 66, 74],
      ],
    ),
    rewardCoins: 45,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 83
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 83,
    name: 'Muggu Fortress',
    region: 'Andhra Pradesh',
    style: 'Muggu-Inspired',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,
    dots: LevelDataHelpers.gridDots(
      rows: 9,
      columns: 9,
      padding: 0.08,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 9,
          columns: 9,
        ),
        [
          11, 12, 13, 14, 15, 16, 17,
          26, 35, 44, 53, 62, 71,
          70, 69, 68, 67, 66, 65,
          56, 47, 38, 29, 20,
        ],
        [
          21, 22, 23, 24, 25,
          34, 43, 52, 61,
          60, 59, 58, 57,
          48, 39, 30,
        ],
        [31, 32, 33, 42, 51, 50, 49, 40],
      ],
      closedPaths: {1, 2, 3, 4},
    ),
    rewardCoins: 45,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 84
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 84,
    name: 'Alpana Crown',
    region: 'West Bengal',
    style: 'Alpana-Inspired',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,
    dots: LevelDataHelpers.gridDots(
      rows: 9,
      columns: 9,
      padding: 0.08,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [31, 32, 41, 40],
        [32, 33, 42, 41],
        [40, 41, 50, 49],
        [41, 42, 51, 50],
        [22, 32, 42, 52, 62],
        [20, 30, 40, 50, 60],
        [5, 14, 23, 32, 41, 50, 59, 68, 77],
        [37, 38, 39, 40, 41, 42, 43, 44, 45],
        [1, 11, 21, 31, 41, 51, 61, 71, 81],
        [9, 17, 25, 33, 41, 49, 57, 65, 73],
      ],
      closedPaths: {1, 2, 3, 4},
    ),
    rewardCoins: 45,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 85
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 85,
    name: 'Ninefold Mandala',
    region: 'Pan-India',
    style: 'Mandala Rangoli',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,
    dots: LevelDataHelpers.gridDots(
      rows: 9,
      columns: 9,
      padding: 0.08,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 9,
          columns: 9,
        ),
        [
          11, 12, 13, 14, 15, 16, 17,
          26, 35, 44, 53, 62, 71,
          70, 69, 68, 67, 66, 65,
          56, 47, 38, 29, 20,
        ],
        [
          21, 22, 23, 24, 25,
          34, 43, 52, 61,
          60, 59, 58, 57,
          48, 39, 30,
        ],
        [31, 32, 33, 42, 51, 50, 49, 40],
        [1, 11, 21, 31, 41, 51, 61, 71, 81],
        [9, 17, 25, 33, 41, 49, 57, 65, 73],
        [5, 14, 23, 32, 41, 50, 59, 68, 77],
        [37, 38, 39, 40, 41, 42, 43, 44, 45],
      ],
      closedPaths: {1, 2, 3, 4},
    ),
    rewardCoins: 50,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 86
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 86,
    name: 'Rangavalli Labyrinth',
    region: 'Karnataka',
    style: 'Rangavalli-Inspired',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,
    dots: LevelDataHelpers.gridDots(
      rows: 9,
      columns: 9,
      padding: 0.075,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [2, 12, 22, 32, 42, 52, 62, 72],
        [8, 16, 24, 32, 40, 48, 56, 64, 72],
        [10, 20, 30, 40, 50, 60, 70, 80],
        [18, 26, 34, 42, 50, 58, 66, 74],
        [3, 13, 23, 33, 43, 53, 63, 73],
        [7, 15, 23, 31, 39, 47, 55, 63, 71],
        [19, 29, 39, 49, 59, 69, 79],
        [27, 35, 43, 51, 59, 67, 75],
        [31, 32, 33, 42, 51, 50, 49, 40],
      ],
      closedPaths: {9},
    ),
    rewardCoins: 50,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 87
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 87,
    name: 'Aripan Palace',
    region: 'Bihar',
    style: 'Aripan-Inspired',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,
    dots: LevelDataHelpers.gridDots(
      rows: 9,
      columns: 9,
      padding: 0.075,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 9,
          columns: 9,
        ),
        [
          11, 12, 13, 14, 15, 16, 17,
          26, 35, 44, 53, 62, 71,
          70, 69, 68, 67, 66, 65,
          56, 47, 38, 29, 20,
        ],
        [31, 32, 41, 40],
        [32, 33, 42, 41],
        [40, 41, 50, 49],
        [41, 42, 51, 50],
        [22, 32, 42, 52, 62],
        [20, 30, 40, 50, 60],
        [1, 11, 21, 31, 41, 51, 61, 71, 81],
        [9, 17, 25, 33, 41, 49, 57, 65, 73],
      ],
      closedPaths: {1, 2, 3, 4, 5, 6},
    ),
    rewardCoins: 50,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 88
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 88,
    name: 'Jhoti Royal Maze',
    region: 'Odisha',
    style: 'Jhoti Chita-Inspired',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,
    dots: LevelDataHelpers.gridDots(
      rows: 9,
      columns: 9,
      padding: 0.075,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [
          1, 2, 3, 4, 5,
          14, 23, 32, 41,
          50, 59, 68, 77,
          78, 79, 80, 81,
        ],
        [
          9, 8, 7, 6, 5,
          16, 25, 34, 43,
          52, 61, 70, 73,
          74, 75,
        ],
        [
          10, 11, 12, 21,
          30, 39, 48, 57,
          66, 67, 68, 69, 70,
        ],
        [
          18, 17, 16, 25,
          34, 43, 52, 61,
          64, 65,
        ],
        [
          21, 22, 23, 24, 25,
          34, 43, 52, 61,
          60, 59, 58, 57,
          48, 39, 30,
        ],
        [31, 32, 33, 42, 51, 50, 49, 40],
      ],
      closedPaths: {5, 6},
    ),
    rewardCoins: 50,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 89
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 89,
    name: 'Garba Star Palace',
    region: 'Gujarat',
    style: 'Festival Rangoli',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,
    dots: LevelDataHelpers.gridDots(
      rows: 9,
      columns: 9,
      padding: 0.075,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [1, 11, 21, 31, 41, 51, 61, 71, 81],
        [9, 17, 25, 33, 41, 49, 57, 65, 73],
        [5, 14, 23, 32, 41, 50, 59, 68, 77],
        [37, 38, 39, 40, 41, 42, 43, 44, 45],
        [2, 12, 22, 32, 42, 52, 62, 72],
        [8, 16, 24, 32, 40, 48, 56, 64, 72],
        [10, 20, 30, 40, 50, 60, 70, 80],
        [18, 26, 34, 42, 50, 58, 66, 74],
        [31, 32, 33, 42, 51, 50, 49, 40],
      ],
      closedPaths: {9},
    ),
    rewardCoins: 55,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 90
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 90,
    name: 'Nine Dot Masterpiece',
    region: 'Pan-India',
    style: 'Grand Mandala Rangoli',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,
    dots: LevelDataHelpers.gridDots(
      rows: 9,
      columns: 9,
      padding: 0.07,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 9,
          columns: 9,
        ),
        [
          11, 12, 13, 14, 15, 16, 17,
          26, 35, 44, 53, 62, 71,
          70, 69, 68, 67, 66, 65,
          56, 47, 38, 29, 20,
        ],
        [
          21, 22, 23, 24, 25,
          34, 43, 52, 61,
          60, 59, 58, 57,
          48, 39, 30,
        ],
        [31, 32, 33, 42, 51, 50, 49, 40],
        [1, 11, 21, 31, 41, 51, 61, 71, 81],
        [9, 17, 25, 33, 41, 49, 57, 65, 73],
        [5, 14, 23, 32, 41, 50, 59, 68, 77],
        [37, 38, 39, 40, 41, 42, 43, 44, 45],
        [2, 12, 22, 32, 42, 52, 62, 72],
        [8, 16, 24, 32, 40, 48, 56, 64, 72],
        [10, 20, 30, 40, 50, 60, 70, 80],
        [18, 26, 34, 42, 50, 58, 66, 74],
      ],
      closedPaths: {1, 2, 3, 4},
    ),
    rewardCoins: 60,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 91
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 91,
    name: 'Ten Dot Gateway',
    region: 'Rajasthan',
    style: 'Geometric Rangoli',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 10,
    dots: LevelDataHelpers.gridDots(
      rows: 10,
      columns: 10,
      padding: 0.065,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [1, 12, 23, 34, 45, 56, 67, 78, 89, 100],
        [10, 19, 28, 37, 46, 55, 64, 73, 82, 91],
        [5, 15, 25, 35, 45, 55, 65, 75, 85, 95],
        [6, 16, 26, 36, 46, 56, 66, 76, 86, 96],
        [41, 42, 43, 44, 45, 46, 47, 48, 49, 50],
        [51, 52, 53, 54, 55, 56, 57, 58, 59, 60],
      ],
    ),
    rewardCoins: 60,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 92
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 92,
    name: 'Grand Muggu Grid',
    region: 'Telangana',
    style: 'Muggu-Inspired',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 10,
    dots: LevelDataHelpers.gridDots(
      rows: 10,
      columns: 10,
      padding: 0.065,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 10,
          columns: 10,
        ),
        [
          12, 13, 14, 15, 16, 17, 18, 19,
          29, 39, 49, 59, 69, 79, 89,
          88, 87, 86, 85, 84, 83, 82,
          72, 62, 52, 42, 32, 22,
        ],
        [
          23, 24, 25, 26, 27, 28,
          38, 48, 58, 68, 78,
          77, 76, 75, 74, 73,
          63, 53, 43, 33,
        ],
        [
          34, 35, 36, 37,
          47, 57, 67,
          66, 65, 64,
          54, 44,
        ],
      ],
      closedPaths: {1, 2, 3, 4},
    ),
    rewardCoins: 60,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 93
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 93,
    name: 'Royal Kolam',
    region: 'Tamil Nadu',
    style: 'Pulli Kolam-Inspired',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 10,
    dots: LevelDataHelpers.gridDots(
      rows: 10,
      columns: 10,
      padding: 0.06,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [1, 12, 23, 34, 45, 56, 67, 78, 89, 100],
        [10, 19, 28, 37, 46, 55, 64, 73, 82, 91],
        [2, 13, 24, 35, 46, 57, 68, 79, 90],
        [9, 18, 27, 36, 45, 54, 63, 72, 81, 92],
        [5, 15, 25, 35, 45, 55, 65, 75, 85, 95],
        [6, 16, 26, 36, 46, 56, 66, 76, 86, 96],
        [41, 42, 43, 44, 45, 46, 47, 48, 49, 50],
        [51, 52, 53, 54, 55, 56, 57, 58, 59, 60],
      ],
    ),
    rewardCoins: 65,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 94
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 94,
    name: 'Alpana Palace',
    region: 'West Bengal',
    style: 'Alpana-Inspired Floral',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 10,
    dots: LevelDataHelpers.gridDots(
      rows: 10,
      columns: 10,
      padding: 0.06,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [34, 35, 45, 44],
        [35, 36, 46, 45],
        [45, 46, 56, 55],
        [46, 47, 57, 56],
        [54, 55, 65, 64],
        [55, 56, 66, 65],
        [44, 45, 55, 54],
        [56, 57, 67, 66],
        [5, 15, 25, 35, 45, 55, 65, 75, 85, 95],
        [6, 16, 26, 36, 46, 56, 66, 76, 86, 96],
        [41, 42, 43, 44, 45, 46, 47, 48, 49, 50],
        [51, 52, 53, 54, 55, 56, 57, 58, 59, 60],
      ],
      closedPaths: {1, 2, 3, 4, 5, 6, 7, 8},
    ),
    rewardCoins: 65,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 95
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 95,
    name: 'Tenfold Mandala',
    region: 'Pan-India',
    style: 'Mandala Rangoli',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 10,
    dots: LevelDataHelpers.gridDots(
      rows: 10,
      columns: 10,
      padding: 0.06,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 10,
          columns: 10,
        ),
        [
          12, 13, 14, 15, 16, 17, 18, 19,
          29, 39, 49, 59, 69, 79, 89,
          88, 87, 86, 85, 84, 83, 82,
          72, 62, 52, 42, 32, 22,
        ],
        [
          23, 24, 25, 26, 27, 28,
          38, 48, 58, 68, 78,
          77, 76, 75, 74, 73,
          63, 53, 43, 33,
        ],
        [
          34, 35, 36, 37,
          47, 57, 67,
          66, 65, 64,
          54, 44,
        ],
        [1, 12, 23, 34, 45, 56, 67, 78, 89, 100],
        [10, 19, 28, 37, 46, 55, 64, 73, 82, 91],
        [5, 15, 25, 35, 45, 55, 65, 75, 85, 95],
        [6, 16, 26, 36, 46, 56, 66, 76, 86, 96],
      ],
      closedPaths: {1, 2, 3, 4},
    ),
    rewardCoins: 70,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 96
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 96,
    name: 'Rangavalli Crown',
    region: 'Karnataka',
    style: 'Rangavalli-Inspired',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 10,
    dots: LevelDataHelpers.gridDots(
      rows: 10,
      columns: 10,
      padding: 0.055,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [2, 13, 24, 35, 46, 57, 68, 79, 90],
        [9, 18, 27, 36, 45, 54, 63, 72, 81, 92],
        [3, 14, 25, 36, 47, 58, 69, 80],
        [8, 17, 26, 35, 44, 53, 62, 71, 82],
        [11, 22, 33, 44, 55, 66, 77, 88, 99],
        [20, 29, 38, 47, 56, 65, 74, 83, 92],
        [5, 15, 25, 35, 45, 55, 65, 75, 85, 95],
        [6, 16, 26, 36, 46, 56, 66, 76, 86, 96],
        [34, 35, 36, 37, 47, 57, 67, 66, 65, 64, 54, 44],
      ],
      closedPaths: {9},
    ),
    rewardCoins: 70,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 97
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 97,
    name: 'Grand Aripan Mandala',
    region: 'Bihar',
    style: 'Aripan-Inspired',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 10,
    dots: LevelDataHelpers.gridDots(
      rows: 10,
      columns: 10,
      padding: 0.055,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 10,
          columns: 10,
        ),
        [
          12, 13, 14, 15, 16, 17, 18, 19,
          29, 39, 49, 59, 69, 79, 89,
          88, 87, 86, 85, 84, 83, 82,
          72, 62, 52, 42, 32, 22,
        ],
        [34, 35, 45, 44],
        [35, 36, 46, 45],
        [45, 46, 56, 55],
        [46, 47, 57, 56],
        [54, 55, 65, 64],
        [55, 56, 66, 65],
        [1, 12, 23, 34, 45, 56, 67, 78, 89, 100],
        [10, 19, 28, 37, 46, 55, 64, 73, 82, 91],
      ],
      closedPaths: {1, 2, 3, 4, 5, 6, 7, 8},
    ),
    rewardCoins: 75,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 98
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 98,
    name: 'Master Labyrinth',
    region: 'Madhya Pradesh',
    style: 'Geometric Rangoli',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 10,
    dots: LevelDataHelpers.gridDots(
      rows: 10,
      columns: 10,
      padding: 0.05,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 10,
          columns: 10,
        ),
        [
          12, 13, 14, 15, 16, 17, 18, 19,
          29, 39, 49, 59, 69, 79, 89,
          88, 87, 86, 85, 84, 83, 82,
          72, 62, 52, 42, 32, 22,
        ],
        [
          23, 24, 25, 26, 27, 28,
          38, 48, 58, 68, 78,
          77, 76, 75, 74, 73,
          63, 53, 43, 33,
        ],
        [
          34, 35, 36, 37,
          47, 57, 67,
          66, 65, 64,
          54, 44,
        ],
        [1, 12, 23, 34, 45, 56, 67, 78, 89, 100],
        [10, 19, 28, 37, 46, 55, 64, 73, 82, 91],
        [2, 13, 24, 35, 46, 57, 68, 79, 90],
        [9, 18, 27, 36, 45, 54, 63, 72, 81, 92],
        [5, 15, 25, 35, 45, 55, 65, 75, 85, 95],
        [6, 16, 26, 36, 46, 56, 66, 76, 86, 96],
      ],
      closedPaths: {1, 2, 3, 4},
    ),
    rewardCoins: 80,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 99
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 99,
    name: 'Royal Rangoli',
    region: 'Pan-India',
    style: 'Grand Traditional-Inspired Rangoli',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 10,
    dots: LevelDataHelpers.gridDots(
      rows: 10,
      columns: 10,
      padding: 0.05,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(
          rows: 10,
          columns: 10,
        ),
        [
          12, 13, 14, 15, 16, 17, 18, 19,
          29, 39, 49, 59, 69, 79, 89,
          88, 87, 86, 85, 84, 83, 82,
          72, 62, 52, 42, 32, 22,
        ],
        [
          23, 24, 25, 26, 27, 28,
          38, 48, 58, 68, 78,
          77, 76, 75, 74, 73,
          63, 53, 43, 33,
        ],
        [34, 35, 36, 37, 47, 57, 67, 66, 65, 64, 54, 44],
        [1, 12, 23, 34, 45, 56, 67, 78, 89, 100],
        [10, 19, 28, 37, 46, 55, 64, 73, 82, 91],
        [2, 13, 24, 35, 46, 57, 68, 79, 90],
        [9, 18, 27, 36, 45, 54, 63, 72, 81, 92],
        [3, 14, 25, 36, 47, 58, 69, 80],
        [8, 17, 26, 35, 44, 53, 62, 71, 82],
        [5, 15, 25, 35, 45, 55, 65, 75, 85, 95],
        [6, 16, 26, 36, 46, 56, 66, 76, 86, 96],
      ],
      closedPaths: {1, 2, 3, 4},
    ),
    rewardCoins: 90,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 100
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 100,
    name: 'RangRekha',
    region: 'Pan-India',
    style: 'Grand Master Rangoli',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 10,
    dots: LevelDataHelpers.gridDots(
      rows: 10,
      columns: 10,
      padding: 0.045,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Outer frame.
        LevelDataHelpers.perimeterPath(
          rows: 10,
          columns: 10,
        ),

        // Nested frame 1.
        [
          12, 13, 14, 15, 16, 17, 18, 19,
          29, 39, 49, 59, 69, 79, 89,
          88, 87, 86, 85, 84, 83, 82,
          72, 62, 52, 42, 32, 22,
        ],

        // Nested frame 2.
        [
          23, 24, 25, 26, 27, 28,
          38, 48, 58, 68, 78,
          77, 76, 75, 74, 73,
          63, 53, 43, 33,
        ],

        // Core frame.
        [
          34, 35, 36, 37,
          47, 57, 67,
          66, 65, 64,
          54, 44,
        ],

        // Major diagonals.
        [1, 12, 23, 34, 45, 56, 67, 78, 89, 100],

        [10, 19, 28, 37, 46, 55, 64, 73, 82, 91],

        // Secondary diagonals.
        [2, 13, 24, 35, 46, 57, 68, 79, 90],

        [9, 18, 27, 36, 45, 54, 63, 72, 81, 92],

        [3, 14, 25, 36, 47, 58, 69, 80],

        [8, 17, 26, 35, 44, 53, 62, 71, 82],

        // Vertical center.
        [5, 15, 25, 35, 45, 55, 65, 75, 85, 95],

        [6, 16, 26, 36, 46, 56, 66, 76, 86, 96],

        // Horizontal center.
        [41, 42, 43, 44, 45, 46, 47, 48, 49, 50],

        [51, 52, 53, 54, 55, 56, 57, 58, 59, 60],

        // Central petals.
        [34, 35, 45, 44],
        [35, 36, 46, 45],
        [45, 46, 56, 55],
        [46, 47, 57, 56],
        [54, 55, 65, 64],
        [55, 56, 66, 65],
        [44, 45, 55, 54],
        [56, 57, 67, 66],
      ],
      closedPaths: {
        1,
        2,
        3,
        4,
        15,
        16,
        17,
        18,
        19,
        20,
        21,
        22,
      },
    ),
    rewardCoins: 100,
  ),
];
