import '../../models/rangoli_fill_region.dart';
import '../../models/rangoli_level.dart';
import 'level_data_helpers.dart';

// -----------------------------------------------------------------------------
// Production palette
// -----------------------------------------------------------------------------

const int _turmeric = 0xFFE9A72F;
const int _vermilion = 0xFFC84B31;
const int _magenta = 0xFFD94C8E;
const int _teal = 0xFF20C7C9;
const int _gold = 0xFFF6B73C;

/// Beginner campaign: Levels 1–20.
///
/// Production cultural families:
///
/// 1–10
/// Auspicious Threshold Foundations
///
/// 11–20
/// South Indian Dot Traditions
///
/// IMPORTANT:
///
/// These levels now use the researched production identities.
///
/// The current path geometry is still the deterministic Flutter gameplay
/// representation. Curved kolam/sikku/neli geometry will later be replaced
/// by the Python/vector production pipeline while preserving the same
/// RangoliLevel data architecture.
///
/// Difficulty remains Beginner for all Levels 1–20. Region/tradition is
/// cultural identity only and is not tied to difficulty.
final List<RangoliLevel> levels001To020 = [
  // ===========================================================================
  // FAMILY 1 — AUSPICIOUS THRESHOLD FOUNDATIONS
  // ===========================================================================

  // ---------------------------------------------------------------------------
  // LEVEL 1 — THRESHOLD DIAMOND
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 1,
    name: 'Threshold Diamond',
    region: 'Pan-India',
    style: 'Threshold Rangoli-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 3,
    gridColumns: 3,

    /// A1 gameplay anchor.
    ///
    /// This is a tutorial/gameplay adaptation, not a claim that
    /// traditional Rangoli requires a prescribed start point.
    dots: LevelDataHelpers.gridDots(
      rows: 3,
      columns: 3,
      anchorDotIds: const {2},
    ),

    /// Logical grid:
    ///
    /// 1   2   3
    /// 4   5   6
    /// 7   8   9
    ///
    /// Main closed topology:
    ///
    /// 2 → 6 → 8 → 4 → close
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [2, 6, 8, 4],
      ],
      closedPaths: const {1},
    ),

    /// Predominantly white rice-flour threshold geometry.
    ///
    /// No mandatory colored region is used here because the researched
    /// production design is intentionally a simple white threshold motif.
    materialStyle: RangoliMaterialStyle.riceFlour,

    /// Python-generated transparent production reference.
    referenceAsset:
        'assets/images/rangoli/references/level_001_threshold_diamond.png',

    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 2 — FOUR-DIRECTION CROSS
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 2,
    name: 'Four-Direction Cross',
    region: 'South India / Pan-India',
    style: 'Threshold Rangoli Geometry',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 3,
    gridColumns: 3,

    dots: LevelDataHelpers.gridDots(
      rows: 3,
      columns: 3,
      anchorDotIds: const {2, 4},
    ),

    paths: LevelDataHelpers.pathsFromSequences([
      [2, 5, 8],
      [4, 5, 6],
    ]),

    materialStyle: RangoliMaterialStyle.riceFlour,

    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 3 — LOTUS BUD
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 3,
    name: 'Lotus Bud',
    region: 'Bengal / Mithila',
    style: 'Alpana / Aripana-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 3,
    gridColumns: 3,

    dots: LevelDataHelpers.gridDots(
      rows: 3,
      columns: 3,
      anchorDotIds: const {2},
    ),

    /// Four simple game-adapted petals around the center.
    ///
    /// Python production geometry will later convert these triangular
    /// gameplay petals into smoother rice-paste lotus forms.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [2, 5, 6],
        [6, 5, 8],
        [8, 5, 4],
        [4, 5, 2],
      ],
      closedPaths: const {1, 2, 3, 4},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 4 — DIYA HALO
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 4,
    name: 'Diya Halo',
    region: 'Pan-India',
    style: 'Festival Rangoli-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 3,
    gridColumns: 3,

    dots: LevelDataHelpers.gridDots(
      rows: 3,
      columns: 3,
      anchorDotIds: const {2},
    ),

    /// Closed central halo plus simple radial construction.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [2, 6, 8, 4],
        [2, 5, 8],
        [4, 5, 6],
      ],
      closedPaths: const {1},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    /// First interactive coloring tutorial.
    ///
    /// The single diamond is intentionally simple so we can verify:
    ///
    /// draw
    /// → palette appears
    /// → tap region
    /// → correct color
    /// → completion
    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'diya_halo_center',
        dotIds: const [2, 6, 8, 4],
        rows: 3,
        columns: 3,
        targetColorValue: _turmeric,
      ),
    ],

    allowedColorValues: const [_turmeric, _vermilion, _magenta],

    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 5 — RICE-GRAIN GARLAND
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 5,
    name: 'Rice-Grain Garland',
    region: 'Pan-India',
    style: 'Rice-Flour Threshold Motif',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 3,
    gridColumns: 3,

    dots: LevelDataHelpers.gridDots(rows: 3, columns: 3),

    /// Four paired open grain/leaf-like strokes.
    paths: LevelDataHelpers.pathsFromSequences([
      [1, 5, 2],
      [3, 5, 6],
      [9, 5, 8],
      [7, 5, 4],
    ]),

    materialStyle: RangoliMaterialStyle.riceFlour,

    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 6 — DOORSTEP LOTUS
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 6,
    name: 'Doorstep Lotus',
    region: 'West Bengal',
    style: 'Alpana-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,

    dots: LevelDataHelpers.gridDots(rows: 4, columns: 4),

    /// Four closed petals surrounding the center.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [2, 6, 7, 3],
        [7, 8, 12, 11],
        [10, 14, 15, 11],
        [5, 9, 10, 6],
      ],
      closedPaths: const {1, 2, 3, 4},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 7 — LAKSHMI FOOTSTEPS
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 7,
    name: 'Lakshmi Footsteps',
    region: 'West Bengal',
    style: 'Lakshmi Puja Alpana-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,

    dots: LevelDataHelpers.gridDots(rows: 4, columns: 4),

    /// Abstract inward-moving paired marks.
    ///
    /// These are deliberately geometric rather than literal anatomical
    /// footprints. Production artwork can make the ritual reference clearer
    /// while remaining respectful and puzzle-readable.
    paths: LevelDataHelpers.pathsFromSequences([
      [1, 6],
      [4, 7],
      [13, 10],
      [16, 11],
      [5, 10],
      [8, 11],
    ]),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 8 — SACRED RICE COURTYARD
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 8,
    name: 'Sacred Rice Courtyard',
    region: 'Chhattisgarh',
    style: 'Chauk-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,

    dots: LevelDataHelpers.gridDots(rows: 4, columns: 4),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 4, columns: 4),
        [6, 7, 11, 10],
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 9 — SURYA WHEEL
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 9,
    name: 'Surya Wheel',
    region: 'Maharashtra / South India',
    style: 'Festival Rangoli-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,

    dots: LevelDataHelpers.gridDots(rows: 4, columns: 4),

    /// Symmetric outer solar form + central square + four rays.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [2, 8, 15, 9],
        [6, 7, 11, 10],
        [2, 6],
        [8, 7],
        [15, 11],
        [9, 10],
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    /// Color only the compact central solar field.
    ///
    /// We intentionally avoid overlapping fill regions while the first
    /// version of the coloring engine is being proven.
    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'surya_center',
        dotIds: const [6, 7, 11, 10],
        rows: 4,
        columns: 4,
        targetColorValue: _turmeric,
      ),
    ],

    allowedColorValues: const [_turmeric, _vermilion, _magenta],

    rewardCoins: 10,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 10 — WELCOME MANDALA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 10,
    name: 'Welcome Mandala',
    region: 'Pan-India',
    style: 'Celebration Rangoli-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,

    dots: LevelDataHelpers.gridDots(rows: 4, columns: 4),

    /// Outer frame + inner frame + diagonal structure.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 4, columns: 4),
        [6, 7, 11, 10],
        LevelDataHelpers.mainDiagonal(gridSize: 4),
        LevelDataHelpers.reverseDiagonal(gridSize: 4),
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'welcome_center',
        dotIds: const [6, 7, 11, 10],
        rows: 4,
        columns: 4,
        targetColorValue: _magenta,
      ),
    ],

    allowedColorValues: const [_magenta, _gold, _teal, _turmeric],

    rewardCoins: 12,
  ),

  // ===========================================================================
  // FAMILY 2 — SOUTH INDIAN DOT TRADITIONS
  // ===========================================================================

  // ---------------------------------------------------------------------------
  // LEVEL 11 — NER-PULLI CROSS
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 11,
    name: 'Ner-Pulli Cross',
    region: 'Tamil Nadu',
    style: 'Pulli Kolam-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,

    dots: LevelDataHelpers.gridDots(rows: 4, columns: 4),

    /// Straight-packed dot exercise before curved sikku construction.
    paths: LevelDataHelpers.pathsFromSequences([
      [2, 6, 10, 14],
      [5, 6, 7, 8],
    ]),

    materialStyle: RangoliMaterialStyle.riceFlour,

    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 12 — SIMPLE SIKKU LOOP
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 12,
    name: 'Simple Sikku Loop',
    region: 'Tamil Nadu',
    style: 'Sikku Kolam-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,

    dots: LevelDataHelpers.gridDots(
      rows: 4,
      columns: 4,
      anchorDotIds: const {2},
    ),

    /// Temporary polygonal gameplay topology.
    ///
    /// Python production geometry will replace these straight segments with
    /// a smooth loop weaving around the pulli dots.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [2, 3, 8, 12, 15, 14, 9, 5],
      ],
      closedPaths: const {1},
    ),

    materialStyle: RangoliMaterialStyle.riceFlour,

    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 13 — KAMBI KNOT
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 13,
    name: 'Kambi Knot',
    region: 'Tamil Nadu',
    style: 'Kambi Kolam-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,

    dots: LevelDataHelpers.gridDots(rows: 4, columns: 4),

    /// Two crossing closed circuits.
    ///
    /// These are deterministic gameplay stand-ins until the vector generator
    /// introduces proper curved kambi crossings.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [1, 6, 3, 8, 16, 11, 14, 9],
        [4, 7, 2, 5, 13, 10, 15, 12],
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.riceFlour,

    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 14 — TWIN-LOOP KOLAM
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 14,
    name: 'Twin-Loop Kolam',
    region: 'Tamil Nadu',
    style: 'Pulli Kolam-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,

    dots: LevelDataHelpers.gridDots(rows: 4, columns: 4),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        [1, 6, 10, 13, 9, 5],
        [4, 7, 11, 16, 12, 8],
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.riceFlour,

    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 15 — PONGAL SURYA KOLAM
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 15,
    name: 'Pongal Surya Kolam',
    region: 'Tamil Nadu',
    style: 'Pongal Kolam-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 4,
    gridColumns: 4,

    dots: LevelDataHelpers.gridDots(rows: 4, columns: 4),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        /// Solar perimeter.
        [2, 3, 8, 12, 15, 14, 9, 5],

        /// Vertical solar axis.
        [2, 6, 11, 15],

        /// Horizontal solar axis.
        [5, 6, 7, 8],
      ],
      closedPaths: const {1},
    ),

    /// Primarily rice-flour linework.
    ///
    /// Restrained color accents can be introduced later by the production
    /// renderer without requiring a full colored-powder gameplay phase.
    materialStyle: RangoliMaterialStyle.riceFlour,

    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 16 — SUGARCANE GATE MUGGU
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 16,
    name: 'Sugarcane Gate Muggu',
    region: 'Andhra Pradesh / Tamil Nadu',
    style: 'Sankranti / Pongal Muggu-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(rows: 5, columns: 5),

    /// Two open sugarcane/stalk structures and central closed motif.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [1, 6, 11, 16, 21],
        [5, 10, 15, 20, 25],
        LevelDataHelpers.diamondPath(rows: 5, columns: 5),
      ],
      closedPaths: const {3},
    ),

    materialStyle: RangoliMaterialStyle.riceFlour,

    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 17 — EIGHT-PETAL PULLI
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 17,
    name: 'Eight-Petal Pulli',
    region: 'Tamil Nadu',
    style: 'Pulli Kolam-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(rows: 5, columns: 5),

    /// Eight repeated game-adapted petals around center dot 13.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [3, 9, 13],
        [9, 15, 13],
        [15, 19, 13],
        [19, 23, 13],
        [23, 17, 13],
        [17, 11, 13],
        [11, 7, 13],
        [7, 3, 13],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 7, 8},
    ),

    materialStyle: RangoliMaterialStyle.riceFlour,

    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 18 — CURVED NELI KOLAM
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 18,
    name: 'Curved Neli Kolam',
    region: 'Tamil Nadu',
    style: 'Neli Kolam-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(rows: 5, columns: 5),

    /// IMPORTANT:
    ///
    /// The name intentionally anticipates the production vector version.
    /// These polygonal loops are temporary gameplay topology.
    ///
    /// Python will later provide curved control geometry while preserving
    /// the closed-loop requirements.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [3, 9, 15, 19, 23, 17, 11, 7],
        [8, 14, 18, 12],
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.riceFlour,

    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 19 — SANKRANTI STAR MUGGU
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 19,
    name: 'Sankranti Star Muggu',
    region: 'Andhra Pradesh / Telangana',
    style: 'Sankranti Muggu-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(rows: 5, columns: 5),

    /// Layered star/sun axes.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        /// Outer diamond.
        [3, 15, 23, 11],

        /// Inner rotated square.
        [7, 9, 19, 17],

        /// Horizontal axis.
        LevelDataHelpers.rowPath(row: 2, rows: 5, columns: 5),

        /// Vertical axis.
        LevelDataHelpers.columnPath(column: 2, rows: 5, columns: 5),
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.riceFlour,

    rewardCoins: 12,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 20 — BEGINNER SIKKU MANDALA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 20,
    name: 'Beginner Sikku Mandala',
    region: 'Tamil Nadu',
    style: 'Sikku Kolam-Inspired',
    difficulty: RangoliDifficulty.beginner,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(
      rows: 5,
      columns: 5,
      anchorDotIds: const {3},
    ),

    /// Beginner capstone.
    ///
    /// Both loops are closed. Production Python geometry should turn this
    /// into a visually convincing sikku-style orbit rather than a generic
    /// geometric ring.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [3, 9, 15, 19, 23, 17, 11, 7],
        [8, 14, 18, 12],
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.riceFlour,

    rewardCoins: 15,
  ),
];
