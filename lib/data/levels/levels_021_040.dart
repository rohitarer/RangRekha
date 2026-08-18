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

/// Easy campaign: Levels 21–40.
///
/// Cultural families:
///
/// 21–30
/// Bengal Alpana & Mithila Aripana
///
/// 31–36
/// Odisha Jhoti / Chita / Muruja
///
/// 37–38
/// Chhattisgarh ritual Chauk
///
/// 39
/// Madhya Pradesh Dhingna
///
/// 40
/// Purulia Bandna ritual floor-art inspired court
///
/// IMPORTANT:
///
/// Region/tradition is cultural identity only.
/// It is NOT being used to imply cultural difficulty.
///
/// These levels currently use deterministic dot/path geometry.
///
/// The future Python/vector production pipeline will replace simplified
/// polygonal approximations with:
/// - smooth lotus petals
/// - rice-paste curves
/// - fish and bird outlines
/// - bamboo forms
/// - paddy sheaves
/// - Jhoti vines
/// - richer ritual geometry
///
/// while preserving the same RangoliLevel architecture.
final List<RangoliLevel> levels021To040 = [
  // ===========================================================================
  // FAMILY 3 — BENGAL ALPANA & MITHILA ARIPANA
  // ===========================================================================

  // ---------------------------------------------------------------------------
  // LEVEL 21 — KOSA LOTUS ALPANA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 21,
    name: 'Kosa Lotus Alpana',
    region: 'Mithila',
    style: 'Aripana-Inspired Lotus',
    difficulty: RangoliDifficulty.easy,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(
      rows: 5,
      columns: 5,
      anchorDotIds: const {3},
    ),

    /// Four lotus petals around central dot 13.
    ///
    /// Production Python geometry will replace the polygonal petals
    /// with smooth rice-paste lotus forms.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Top petal.
        [3, 9, 13, 7],

        // Right petal.
        [9, 15, 19, 13],

        // Bottom petal.
        [13, 19, 23, 17],

        // Left petal.
        [7, 13, 17, 11],
      ],
      closedPaths: const {1, 2, 3, 4},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 15,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 22 — LAKSHMI LOTUS ALPANA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 22,
    name: 'Lakshmi Lotus Alpana',
    region: 'West Bengal',
    style: 'Lakshmi Puja Alpana-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(
      rows: 5,
      columns: 5,
      anchorDotIds: const {3},
    ),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        /// Outer lotus enclosure.
        [3, 9, 15, 19, 23, 17, 11, 7],

        /// Inner lotus geometry.
        [3, 9, 13, 7],
        [9, 15, 19, 13],
        [13, 19, 23, 17],
        [7, 13, 17, 11],
      ],
      closedPaths: const {1, 2, 3, 4, 5},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 15,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 23 — PADDY-LEAF ALPANA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 23,
    name: 'Paddy-Leaf Alpana',
    region: 'West Bengal',
    style: 'Harvest Alpana-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(
      rows: 5,
      columns: 5,
      anchorDotIds: const {3},
    ),

    /// Central paddy stalk and paired leaf/grain accents.
    paths: LevelDataHelpers.pathsFromSequences([
      // Main stalk.
      [3, 8, 13, 18, 23],

      // Upper leaves.
      [7, 8, 9],

      // Middle leaves.
      [11, 13, 15],

      // Lower leaves.
      [17, 18, 19],

      // Grain accents.
      [2, 8, 4],
      [12, 18, 14],
    ]),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 15,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 24 — TRINITY-LINE ARIPANA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 24,
    name: 'Trinity-Line Aripana',
    region: 'Mithila',
    style: 'Aripana-Inspired Ritual Geometry',
    difficulty: RangoliDifficulty.easy,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(rows: 5, columns: 5),

    /// Three structural layers:
    /// - outer ritual frame
    /// - diamond
    /// - central crossing axis
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 5, columns: 5, inset: 1),

        LevelDataHelpers.diamondPath(rows: 5, columns: 5),

        LevelDataHelpers.rowPath(row: 2, rows: 5, columns: 5),

        LevelDataHelpers.columnPath(column: 2, rows: 5, columns: 5),
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 15,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 25 — SEVEN-LOTUS POND
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 25,
    name: 'Seven-Lotus Pond',
    region: 'Mithila',
    style: 'Wedding Aripana-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(rows: 5, columns: 5),

    /// Seven compact lotus/petal units.
    ///
    /// These are gameplay abstractions. Python will later generate
    /// visibly distinct lotus blossoms rather than these polygon loops.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // North-west bloom.
        [1, 7, 3],

        // North-east bloom.
        [3, 9, 5],

        // West bloom.
        [7, 13, 11],

        // Central bloom.
        [8, 14, 18, 12],

        // East bloom.
        [15, 13, 9],

        // South-west bloom.
        [21, 17, 23],

        // South-east bloom.
        [23, 19, 25],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 7},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 15,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 26 — TWIN FISH ARIPANA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 26,
    name: 'Twin Fish Aripana',
    region: 'Mithila',
    style: 'Wedding Aripana-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(rows: 5, columns: 5),

    /// Two simplified fish outlines.
    ///
    /// Figurative production contours will be generated later with
    /// curves, while keeping them split into manageable gameplay paths.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Upper / left-oriented fish.
        [2, 7, 13, 17, 22, 16, 11, 6],

        // Lower / right-oriented fish.
        [4, 9, 14, 19, 24, 18, 13, 8],

        // Tail/detail strokes.
        [6, 1, 7],
        [19, 25, 18],
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 16,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 27 — TWIN BIRDS ARIPANA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 27,
    name: 'Twin Birds Aripana',
    region: 'Mithila',
    style: 'Wedding Aripana-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(rows: 5, columns: 5),

    /// Mirrored bird-like bodies/wings.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Left bird body.
        [2, 7, 13, 12, 6],

        // Right bird body.
        [4, 9, 13, 14, 10],

        // Left tail.
        [6, 11, 16],

        // Right tail.
        [10, 15, 20],

        // Shared lower ornamental line.
        [16, 18, 20],
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 16,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 28 — BAMBOO GROVE ARIPANA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 28,
    name: 'Bamboo Grove Aripana',
    region: 'Mithila',
    style: 'Wedding Aripana-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(rows: 5, columns: 5),

    /// Open vertical stalks and diagonal leaf groups.
    paths: LevelDataHelpers.pathsFromSequences([
      // Three bamboo stalks.
      [2, 7, 12, 17, 22],
      [3, 8, 13, 18, 23],
      [4, 9, 14, 19, 24],

      // Leaves.
      [7, 1],
      [7, 3],

      [13, 9],
      [13, 17],

      [19, 15],
      [19, 25],
    ]),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 16,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 29 — CIRCULAR VOID ALPANA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 29,
    name: 'Circular Void Alpana',
    region: 'Mithila',
    style: 'Ritual Alpana-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(rows: 5, columns: 5),

    /// Two closed structures surrounding an intentionally empty center.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [3, 9, 15, 19, 23, 17, 11, 7],

        [8, 14, 18, 12],

        // Four orientation accents.
        [3, 8],
        [15, 14],
        [23, 18],
        [11, 12],
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 16,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 30 — WEDDING ARIPANA COURT
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 30,
    name: 'Wedding Aripana Court',
    region: 'Mithila',
    style: 'Wedding Aripana-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Larger ritual court combining enclosure, inner geometry
    /// and symmetric orientation lines.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 6, columns: 6),

        LevelDataHelpers.perimeterPath(rows: 6, columns: 6, inset: 1),

        // Central diamond.
        [9, 17, 28, 20],

        // Diagonal orientation lines.
        [1, 8, 15, 22, 29, 36],

        [6, 11, 16, 21, 26, 31],
      ],
      closedPaths: const {1, 2, 3},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 17,
  ),

  // ===========================================================================
  // FAMILY 4 — ODISHA JHOTI / CHITA / MURUJA + CENTRAL RITUAL FLOORS
  // ===========================================================================

  // ---------------------------------------------------------------------------
  // LEVEL 31 — PADDY-SHEAF JHOTI
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 31,
    name: 'Paddy-Sheaf Jhoti',
    region: 'Odisha',
    style: 'Jhoti-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(
      rows: 5,
      columns: 5,
      anchorDotIds: const {3},
    ),

    /// Central paddy stem with paired sheaf strokes.
    paths: LevelDataHelpers.pathsFromSequences([
      [3, 8, 13, 18, 23],

      [2, 8, 4],

      [7, 13, 9],

      [12, 18, 14],

      [17, 23, 19],

      [1, 7],
      [5, 9],
    ]),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 17,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 32 — LAKSHMI RICE PYRAMID
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 32,
    name: 'Lakshmi Rice Pyramid',
    region: 'Odisha',
    style: 'Lakshmi Puja Jhoti-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(rows: 5, columns: 5),

    /// Layered triangular/pyramidal ritual geometry.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Upper tier.
        [3, 7, 9],

        // Middle tier.
        [7, 11, 15, 9],

        // Lower tier.
        [11, 21, 25, 15],

        // Central axis.
        [3, 8, 13, 18, 23],
      ],
      closedPaths: const {1, 2, 3},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 17,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 33 — SHIVA-SHAKTI DOT CHITA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 33,
    name: 'Shiva-Shakti Dot Chita',
    region: 'Odisha',
    style: 'Durga Puja Chita-Inspired Geometry',
    difficulty: RangoliDifficulty.easy,
    gridRows: 5,
    gridColumns: 5,

    dots: LevelDataHelpers.gridDots(rows: 5, columns: 5),

    /// Respectful abstract ritual geometry.
    ///
    /// No deity figure or literal sacred icon is rendered here.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Outer diamond.
        [3, 15, 23, 11],

        // Inner diamond.
        [8, 14, 18, 12],

        // Vertical axis.
        [3, 8, 13, 18, 23],

        // Horizontal axis.
        [11, 12, 13, 14, 15],
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 17,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 34 — TULSI MURUJA MANDALA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 34,
    name: 'Tulsi Muruja Mandala',
    region: 'Odisha',
    style: 'Kartik Muruja-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Muruja supports richer powdered-color treatment than
    /// the predominantly white Jhoti/Chita levels.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 6, columns: 6),

        LevelDataHelpers.perimeterPath(rows: 6, columns: 6, inset: 1),

        // Central ritual square.
        [15, 16, 22, 21],

        // Symmetric directional axes.
        [3, 10, 17, 24, 33],

        [4, 9, 16, 23, 34],
      ],
      closedPaths: const {1, 2, 3},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    /// First colored production level in this cultural band.
    ///
    /// We currently color only a clearly enclosed central region.
    /// Python can later create richer Muruja petals/rings using
    /// several non-overlapping fill polygons.
    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'tulsi_muruja_center',
        dotIds: const [15, 16, 22, 21],
        rows: 6,
        columns: 6,
        targetColorValue: _magenta,
      ),
    ],

    allowedColorValues: const [_magenta, _turmeric, _vermilion, _teal, _gold],

    rewardCoins: 18,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 35 — MARRIAGE-POT CHITA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 35,
    name: 'Marriage-Pot Chita',
    region: 'Odisha',
    style: 'Wedding Chita-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Abstract pot-like ceremonial outline.
    ///
    /// This avoids turning a sacred ritual object into a literal cartoon
    /// illustration while keeping a recognizable vessel topology.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Main vessel body.
        [9, 10, 16, 22, 28, 27, 21, 15],

        // Neck.
        [15, 16],

        // Upper rim.
        [9, 10],

        // Base.
        [27, 28],

        // Side ceremonial accents.
        [8, 15, 20],

        [11, 16, 23],
      ],
      closedPaths: const {1},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 18,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 36 — THRESHOLD JHOTI VINE
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 36,
    name: 'Threshold Jhoti Vine',
    region: 'Odisha',
    style: 'Jhoti-Inspired Threshold Vine',
    difficulty: RangoliDifficulty.easy,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Open vegetal vine grammar.
    ///
    /// Exact composition is a tradition-grounded game adaptation.
    paths: LevelDataHelpers.pathsFromSequences([
      // Main winding stem.
      [2, 9, 16, 23, 30, 35],

      // Alternating leaves.
      [9, 3],

      [9, 14],

      [16, 11],

      [16, 21],

      [23, 18],

      [23, 28],

      [30, 25],

      [30, 36],
    ]),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 18,
  ),

  // ===========================================================================
  // CHHATTISGARH CHAUK
  // ===========================================================================

  // ---------------------------------------------------------------------------
  // LEVEL 37 — LAKSHMI JAGAR CHAUK
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 37,
    name: 'Lakshmi Jagar Chauk',
    region: 'Chhattisgarh',
    style: 'Lakshmi Jagar Chauk-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Ritual square-within-square structure.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 6, columns: 6),

        LevelDataHelpers.perimeterPath(rows: 6, columns: 6, inset: 1),

        [15, 16, 22, 21],

        // Ritual axes.
        [3, 9, 15, 21, 27, 33],

        [4, 10, 16, 22, 28, 34],
      ],
      closedPaths: const {1, 2, 3},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 18,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 38 — PADDY-LAKSHMI CHAUK
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 38,
    name: 'Paddy-Lakshmi Chauk',
    region: 'Chhattisgarh',
    style: 'Harvest Chauk-Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Ritual enclosure.
        LevelDataHelpers.perimeterPath(rows: 6, columns: 6, inset: 1),

        // Central paddy stems.
        [3, 9, 15, 21, 27, 33],

        [4, 10, 16, 22, 28, 34],

        // Grain/leaf branches.
        [9, 8],

        [10, 11],

        [15, 14],

        [16, 17],

        [21, 20],

        [22, 23],

        [27, 26],

        [28, 29],
      ],
      closedPaths: const {1},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 18,
  ),

  // ===========================================================================
  // CENTRAL/EASTERN RITUAL FLOOR TRADITIONS
  // ===========================================================================

  // ---------------------------------------------------------------------------
  // LEVEL 39 — DHINGNA WEDDING GRID
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 39,
    name: 'Dhingna Wedding Grid',
    region: 'Madhya Pradesh',
    style: 'Dhingna-Inspired Wedding Geometry',
    difficulty: RangoliDifficulty.easy,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Angular grid-and-enclosure language.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 6, columns: 6),

        LevelDataHelpers.perimeterPath(rows: 6, columns: 6, inset: 1),

        // Interior grid.
        LevelDataHelpers.rowPath(row: 2, rows: 6, columns: 6),

        LevelDataHelpers.rowPath(row: 3, rows: 6, columns: 6),

        LevelDataHelpers.columnPath(column: 2, rows: 6, columns: 6),

        LevelDataHelpers.columnPath(column: 3, rows: 6, columns: 6),

        // Central diamond.
        [9, 17, 28, 20],
      ],
      closedPaths: const {1, 2, 7},
    ),

    /// Closest current renderer to traditional white geometry
    /// against a red/earth ground.
    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 19,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 40 — BANDNA FERTILITY COURT
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 40,
    name: 'Bandna Fertility Court',
    region: 'Purulia, West Bengal',
    style: 'Bandna Ritual Floor-Art Inspired',
    difficulty: RangoliDifficulty.easy,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Easy-band capstone.
    ///
    /// This is a game-adapted ritual court composition rather than a claim
    /// that this exact polygon sequence is a canonical Bandna design.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Outer court.
        LevelDataHelpers.perimeterPath(rows: 6, columns: 6),

        // Inner enclosure.
        LevelDataHelpers.perimeterPath(rows: 6, columns: 6, inset: 1),

        // Central field.
        [15, 16, 22, 21],

        // Opposing diagonal structures.
        [2, 9, 16, 23, 30, 35],

        [5, 10, 15, 20, 25, 32],

        // Horizontal ritual bands.
        LevelDataHelpers.rowPath(row: 2, rows: 6, columns: 6),

        LevelDataHelpers.rowPath(row: 3, rows: 6, columns: 6, reversed: true),
      ],
      closedPaths: const {1, 2, 3},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 20,
  ),
];
