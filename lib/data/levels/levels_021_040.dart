import '../../models/rangoli_level.dart';
import 'level_data_helpers.dart';

final List<RangoliLevel> levels021To040 = [
  // ---------------------------------------------------------------------------
  // LEVEL 21
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 21,
    name: 'Lotus Cross',
    region: 'West Bengal',
    style: 'Alpana-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 5,
    gridColumns: 5,
    dots: LevelDataHelpers.gridDots(
      rows: 5,
      columns: 5,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [3, 8, 13, 18, 23],
        [11, 12, 13, 14, 15],
        [7, 13, 19],
        [9, 13, 17],
      ],
    ),
    rewardCoins: 15,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 22
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 22,
    name: 'Four Courtyards',
    region: 'Rajasthan',
    style: 'Chowk-Inspired Geometry',
    difficulty: RangoliDifficulty.easy,
    gridRows: 5,
    gridColumns: 5,
    dots: LevelDataHelpers.gridDots(
      rows: 5,
      columns: 5,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [1, 3, 13, 11],
        [3, 5, 15, 13],
        [11, 13, 23, 21],
        [13, 15, 25, 23],
      ],
      closedPaths: {1, 2, 3, 4},
    ),
    rewardCoins: 15,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 23
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 23,
    name: 'Diamond Garland',
    region: 'Gujarat',
    style: 'Geometric Rangoli',
    difficulty: RangoliDifficulty.easy,
    gridRows: 5,
    gridColumns: 5,
    dots: LevelDataHelpers.gridDots(
      rows: 5,
      columns: 5,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [3, 9, 15, 19, 23, 17, 11, 7],
        [8, 14, 18, 12],
      ],
      closedPaths: {1, 2},
    ),
    rewardCoins: 15,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 24
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 24,
    name: 'Muggu Window',
    region: 'Andhra Pradesh',
    style: 'Muggu-Inspired',
    difficulty: RangoliDifficulty.easy,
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
        [7, 8, 9, 14, 19, 18, 17, 12],
        [3, 13, 23],
        [11, 13, 15],
      ],
      closedPaths: {1, 2},
    ),
    rewardCoins: 15,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 25
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 25,
    name: 'Kolam Star',
    region: 'Tamil Nadu',
    style: 'Pulli Kolam-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 5,
    gridColumns: 5,
    dots: LevelDataHelpers.gridDots(
      rows: 5,
      columns: 5,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [3, 9, 15, 19, 23, 17, 11, 7],
        [1, 7, 13, 19, 25],
        [5, 9, 13, 17, 21],
      ],
      closedPaths: {1},
    ),
    rewardCoins: 15,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 26
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 26,
    name: 'Six Dot Bloom',
    region: 'Maharashtra',
    style: 'Dot Rangoli',
    difficulty: RangoliDifficulty.easy,
    gridRows: 6,
    gridColumns: 6,
    dots: LevelDataHelpers.gridDots(
      rows: 6,
      columns: 6,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [3, 10, 17, 24, 33],
        [4, 9, 16, 23, 34],
        [13, 14, 15, 16, 17, 18],
        [19, 20, 21, 22, 23, 24],
      ],
    ),
    rewardCoins: 16,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 27
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 27,
    name: 'Twin Frames',
    region: 'Karnataka',
    style: 'Rangavalli-Inspired',
    difficulty: RangoliDifficulty.easy,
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
      ],
      closedPaths: {1, 2},
    ),
    rewardCoins: 16,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 28
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 28,
    name: 'River Diamond',
    region: 'Assam',
    style: 'Regional Floor-Motif Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 6,
    gridColumns: 6,
    dots: LevelDataHelpers.gridDots(
      rows: 6,
      columns: 6,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [3, 10, 17, 24, 29, 34],
        [4, 9, 16, 23, 28, 33],
        [8, 15, 22, 29],
        [11, 16, 21, 26],
      ],
    ),
    rewardCoins: 16,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 29
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 29,
    name: 'Temple Steps',
    region: 'Odisha',
    style: 'Jhoti Chita-Inspired Geometry',
    difficulty: RangoliDifficulty.easy,
    gridRows: 6,
    gridColumns: 6,
    dots: LevelDataHelpers.gridDots(
      rows: 6,
      columns: 6,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [2, 3, 4, 10, 16, 22, 28, 34],
        [5, 11, 17, 23, 29, 35],
        [13, 14, 15, 16, 17, 18],
        [19, 20, 21, 22, 23, 24],
      ],
    ),
    rewardCoins: 16,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 30
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 30,
    name: 'Festival Wheel',
    region: 'Pan-India',
    style: 'Festival Rangoli',
    difficulty: RangoliDifficulty.easy,
    gridRows: 6,
    gridColumns: 6,
    dots: LevelDataHelpers.gridDots(
      rows: 6,
      columns: 6,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [3, 10, 17, 24, 29, 34],
        [4, 9, 16, 23, 28, 33],
        [8, 15, 22, 29],
        [11, 16, 21, 26],
        [14, 15, 16, 22, 21, 20],
      ],
      closedPaths: {5},
    ),
    rewardCoins: 17,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 31
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 31,
    name: 'Aripan Petals',
    region: 'Bihar',
    style: 'Aripan-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 6,
    gridColumns: 6,
    dots: LevelDataHelpers.gridDots(
      rows: 6,
      columns: 6,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [9, 10, 16, 15],
        [10, 11, 17, 16],
        [15, 16, 22, 21],
        [16, 17, 23, 22],
        [8, 15, 22, 29],
        [11, 16, 21, 26],
      ],
      closedPaths: {1, 2, 3, 4},
    ),
    rewardCoins: 17,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 32
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 32,
    name: 'Coastal Flower',
    region: 'Goa',
    style: 'Floral Rangoli',
    difficulty: RangoliDifficulty.easy,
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
        [16, 17, 24, 23, 22],
        [15, 16, 22, 21, 20],
        [8, 15, 22, 29],
      ],
      closedPaths: {1, 2, 3, 4},
    ),
    rewardCoins: 17,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 33
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 33,
    name: 'Double Lotus',
    region: 'West Bengal',
    style: 'Alpana-Inspired Floral',
    difficulty: RangoliDifficulty.easy,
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
      ],
      closedPaths: {1, 2, 3, 4},
    ),
    rewardCoins: 17,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 34
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 34,
    name: 'Rangavalli Knot',
    region: 'Karnataka',
    style: 'Rangavalli-Inspired',
    difficulty: RangoliDifficulty.easy,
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
      ],
    ),
    rewardCoins: 17,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 35
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 35,
    name: 'Muggu Lantern',
    region: 'Telangana',
    style: 'Muggu-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 6,
    gridColumns: 6,
    dots: LevelDataHelpers.gridDots(
      rows: 6,
      columns: 6,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [3, 10, 17, 24, 33],
        [4, 9, 16, 23, 34],
        [8, 15, 22, 29],
        [11, 16, 21, 26],
        [14, 15, 16, 22, 21, 20],
        [15, 16, 17, 23, 22, 21],
      ],
      closedPaths: {5, 6},
    ),
    rewardCoins: 18,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 36
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 36,
    name: 'Kolam Garden',
    region: 'Tamil Nadu',
    style: 'Pulli Kolam-Inspired',
    difficulty: RangoliDifficulty.easy,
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
      ],
    ),
    rewardCoins: 18,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 37
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 37,
    name: 'Golden Courtyard',
    region: 'Uttar Pradesh',
    style: 'Chowk Purana-Inspired',
    difficulty: RangoliDifficulty.easy,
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
        [3, 17, 34, 20],
      ],
      closedPaths: {1, 2, 3, 4},
    ),
    rewardCoins: 18,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 38
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 38,
    name: 'Layered Diamond',
    region: 'Madhya Pradesh',
    style: 'Geometric Rangoli',
    difficulty: RangoliDifficulty.easy,
    gridRows: 6,
    gridColumns: 6,
    dots: LevelDataHelpers.gridDots(
      rows: 6,
      columns: 6,
    ),
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [3, 12, 24, 34, 25, 13],
        [9, 17, 29, 27, 20, 8],
        [10, 16, 22, 28],
        [11, 17, 23, 29],
        [14, 15, 16, 22, 21, 20],
      ],
      closedPaths: {1, 2, 5},
    ),
    rewardCoins: 18,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 39
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 39,
    name: 'Festival Weave',
    region: 'Punjab',
    style: 'Festive Floor-Art Inspired',
    difficulty: RangoliDifficulty.easy,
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
    rewardCoins: 19,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 40
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 40,
    name: 'Easy Mandala',
    region: 'Pan-India',
    style: 'Mandala Rangoli',
    difficulty: RangoliDifficulty.easy,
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
        [8, 15, 22, 29],
        [11, 16, 21, 26],
        [13, 18, 24, 30, 35, 31, 25, 19],
      ],
      closedPaths: {1, 2, 3, 8},
    ),
    rewardCoins: 20,
  ),
];