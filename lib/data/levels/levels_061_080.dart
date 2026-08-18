import '../../models/rangoli_fill_region.dart';
import '../../models/rangoli_level.dart';
import 'level_data_helpers.dart';

// -----------------------------------------------------------------------------
// Natural flower palette — Kerala Pookkalam
// -----------------------------------------------------------------------------

const int _thumbaWhite = 0xFFFFF7E8;
const int _flowerYellow = 0xFFF6C445;
const int _flowerOrange = 0xFFF28C28;
const int _flowerRed = 0xFFD94C4C;
const int _flowerPink = 0xFFD94C8E;
const int _leafGreen = 0xFF4F8A3C;
const int _flowerPurple = 0xFF7A4DA8;

// -----------------------------------------------------------------------------
// Festival Rangoli palette
// -----------------------------------------------------------------------------

const int _turmeric = 0xFFE9A72F;
const int _vermilion = 0xFFC84B31;
const int _magenta = 0xFFD94C8E;
const int _teal = 0xFF20C7C9;
const int _gold = 0xFFF6B73C;
const int _coral = 0xFFF06A4D;
const int _purple = 0xFF4A2B8C;

/// Hard campaign: Levels 61–80.
///
/// Cultural families:
///
/// 61–70
/// Kerala Pookkalam / Onam floral floor art
///
/// 71–80
/// Festival narrative Rangoli adaptations
///
/// IMPORTANT:
///
/// Difficulty comes from puzzle complexity.
/// It is NOT a statement about the complexity or importance of
/// any cultural tradition.
///
/// Levels 61–70 intentionally use:
///
/// [RangoliMaterialStyle.flowerPetals]
///
/// Pookkalam should visually read as arranged flowers,
/// not as generic colored powder.
///
/// Levels 71–80 use game-adapted festival compositions.
/// Where the exact floor-art composition is not authoritatively sourced,
/// comments explicitly identify it as an adaptation.
///
/// Current dot paths are deterministic gameplay topology.
/// The Python/vector production pipeline will later refine:
///
/// - circular floral bands
/// - organic petals
/// - curved diya forms
/// - kalasha silhouettes
/// - harvest stalks
/// - flowing Ganapati-inspired curves
///
/// while preserving the same RangoliLevel architecture.
final List<RangoliLevel> levels061To080 = [
  // ===========================================================================
  // FAMILY 7 — KERALA POOKKALAM
  // ===========================================================================

  // ---------------------------------------------------------------------------
  // LEVEL 61 — ATHAM THUMBA RING
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 61,
    name: 'Atham Thumba Ring',
    region: 'Kerala',
    style: 'Atham Pookkalam-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 7,
    gridColumns: 7,

    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.12,
      anchorDotIds: const {18},
    ),

    /// Atham begins the Onam Pookkalam progression.
    ///
    /// This level intentionally starts relatively restrained:
    /// one floral ring and four simple petal structures.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Compact floral ring.
        LevelDataHelpers.perimeterPath(rows: 7, columns: 7, inset: 2),

        // North petal.
        [11, 18, 25, 17],

        // East petal.
        [19, 26, 25, 18],

        // South petal.
        [25, 33, 39, 32],

        // West petal.
        [17, 25, 31, 24],
      ],
      closedPaths: const {1, 2, 3, 4, 5},
    ),

    materialStyle: RangoliMaterialStyle.flowerPetals,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'atham_north_petals',
        dotIds: const [11, 18, 25, 17],
        rows: 7,
        columns: 7,
        targetColorValue: _thumbaWhite,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 2,
        label: 'atham_south_petals',
        dotIds: const [25, 33, 39, 32],
        rows: 7,
        columns: 7,
        targetColorValue: _flowerYellow,
      ),
    ],

    allowedColorValues: const [_thumbaWhite, _flowerYellow, _flowerOrange],

    rewardCoins: 30,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 62 — CHITHIRA WHITE RING
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 62,
    name: 'Chithira White Ring',
    region: 'Kerala',
    style: 'Chithira Pookkalam-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 7,
    gridColumns: 7,

    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.12,
      anchorDotIds: const {11},
    ),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Outer floral enclosure.
        LevelDataHelpers.perimeterPath(rows: 7, columns: 7, inset: 1),

        // Inner floral ring.
        LevelDataHelpers.perimeterPath(rows: 7, columns: 7, inset: 2),

        // Four central petals.
        [11, 18, 25, 17],

        [19, 26, 25, 18],

        [25, 33, 39, 32],

        [17, 25, 31, 24],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6},
    ),

    materialStyle: RangoliMaterialStyle.flowerPetals,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'chithira_north_white',
        dotIds: const [11, 18, 25, 17],
        rows: 7,
        columns: 7,
        targetColorValue: _thumbaWhite,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 2,
        label: 'chithira_east_white',
        dotIds: const [19, 26, 25, 18],
        rows: 7,
        columns: 7,
        targetColorValue: _thumbaWhite,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 3,
        label: 'chithira_south_yellow',
        dotIds: const [25, 33, 39, 32],
        rows: 7,
        columns: 7,
        targetColorValue: _flowerYellow,
      ),
    ],

    allowedColorValues: const [_thumbaWhite, _flowerYellow, _flowerOrange],

    rewardCoins: 30,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 63 — GROWING ONAM BLOOM
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 63,
    name: 'Growing Onam Bloom',
    region: 'Kerala',
    style: 'Onam Pookkalam-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 7,
    gridColumns: 7,

    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.11,
      anchorDotIds: const {4},
    ),

    /// Represents the progressive growth of the Pookkalam.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        ...LevelDataHelpers.concentricPerimeters(rows: 7, columns: 7),

        // Central flower.
        [11, 18, 25, 17],

        [19, 26, 25, 18],

        [25, 33, 39, 32],

        [17, 25, 31, 24],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 7},
    ),

    materialStyle: RangoliMaterialStyle.flowerPetals,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'onam_upper_left_bloom',
        dotIds: const [17, 18, 25, 24],
        rows: 7,
        columns: 7,
        targetColorValue: _flowerYellow,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 2,
        label: 'onam_upper_right_bloom',
        dotIds: const [18, 19, 26, 25],
        rows: 7,
        columns: 7,
        targetColorValue: _flowerOrange,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 3,
        label: 'onam_lower_left_bloom',
        dotIds: const [24, 25, 32, 31],
        rows: 7,
        columns: 7,
        targetColorValue: _flowerRed,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 4,
        label: 'onam_lower_right_bloom',
        dotIds: const [25, 26, 33, 32],
        rows: 7,
        columns: 7,
        targetColorValue: _flowerPink,
      ),
    ],

    allowedColorValues: const [
      _thumbaWhite,
      _flowerYellow,
      _flowerOrange,
      _flowerRed,
      _flowerPink,
    ],

    rewardCoins: 30,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 64 — FLORAL SUNBURST
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 64,
    name: 'Floral Sunburst',
    region: 'Kerala',
    style: 'Pookkalam-Inspired Sunburst',
    difficulty: RangoliDifficulty.hard,
    gridRows: 7,
    gridColumns: 7,

    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.11,
      anchorDotIds: const {4},
    ),

    /// Tradition-grounded adaptation.
    ///
    /// The exact sunburst composition is a game design rather than
    /// a claim of one canonical historical Pookkalam pattern.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 7, columns: 7, inset: 1),

        LevelDataHelpers.diamondPath(rows: 7, columns: 7, inset: 1),

        // Horizontal floral axis.
        LevelDataHelpers.rowPath(row: 3, rows: 7, columns: 7),

        // Vertical floral axis.
        LevelDataHelpers.columnPath(column: 3, rows: 7, columns: 7),

        // Diagonal rays.
        LevelDataHelpers.mainDiagonal(gridSize: 7),

        LevelDataHelpers.reverseDiagonal(gridSize: 7),

        // Central flower.
        [18, 26, 32, 24],
      ],
      closedPaths: const {1, 2, 7},
    ),

    materialStyle: RangoliMaterialStyle.flowerPetals,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'sunburst_center',
        dotIds: const [18, 26, 32, 24],
        rows: 7,
        columns: 7,
        targetColorValue: _flowerYellow,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 2,
        label: 'sunburst_north_west',
        dotIds: const [17, 18, 25, 24],
        rows: 7,
        columns: 7,
        targetColorValue: _flowerOrange,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 3,
        label: 'sunburst_south_east',
        dotIds: const [25, 26, 33, 32],
        rows: 7,
        columns: 7,
        targetColorValue: _flowerRed,
      ),
    ],

    allowedColorValues: const [
      _flowerYellow,
      _flowerOrange,
      _flowerRed,
      _flowerPink,
      _thumbaWhite,
    ],

    rewardCoins: 30,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 65 — MOOLAKKALAM SQUARE
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 65,
    name: 'Moolakkalam Square',
    region: 'Kerala',
    style: 'Onam Moolakkalam-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 7,
    gridColumns: 7,

    dots: LevelDataHelpers.gridDots(
      rows: 7,
      columns: 7,
      padding: 0.11,
      anchorDotIds: const {8},
    ),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        ...LevelDataHelpers.concentricPerimeters(rows: 7, columns: 7),

        LevelDataHelpers.rowPath(row: 3, rows: 7, columns: 7),

        LevelDataHelpers.columnPath(column: 3, rows: 7, columns: 7),

        // Central square.
        [17, 19, 33, 31],

        // Inner diamond.
        [18, 26, 32, 24],
      ],
      closedPaths: const {1, 2, 3, 6, 7},
    ),

    materialStyle: RangoliMaterialStyle.flowerPetals,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'moolakkalam_north_west',
        dotIds: const [17, 18, 25, 24],
        rows: 7,
        columns: 7,
        targetColorValue: _flowerYellow,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 2,
        label: 'moolakkalam_north_east',
        dotIds: const [18, 19, 26, 25],
        rows: 7,
        columns: 7,
        targetColorValue: _flowerOrange,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 3,
        label: 'moolakkalam_south_west',
        dotIds: const [24, 25, 32, 31],
        rows: 7,
        columns: 7,
        targetColorValue: _flowerRed,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 4,
        label: 'moolakkalam_south_east',
        dotIds: const [25, 26, 33, 32],
        rows: 7,
        columns: 7,
        targetColorValue: _flowerPink,
      ),
    ],

    allowedColorValues: const [
      _flowerYellow,
      _flowerOrange,
      _flowerRed,
      _flowerPink,
      _thumbaWhite,
    ],

    rewardCoins: 32,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 66 — UMBRELLA-CENTRED POOKKALAM
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 66,
    name: 'Umbrella-Centred Pookkalam',
    region: 'Kerala',
    style: 'Onam Pookkalam-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,

    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.10,
      anchorDotIds: const {4},
    ),

    /// Floral field with a highly abstract central umbrella motif.
    ///
    /// Production vectors will create smooth canopy geometry.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        ...LevelDataHelpers.concentricPerimeters(rows: 8, columns: 8),

        // Umbrella canopy.
        [18, 27, 36, 29, 22],

        // Umbrella stem.
        [29, 37, 45, 53],

        // Central floral cell.
        [28, 29, 37, 36],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 7},
    ),

    materialStyle: RangoliMaterialStyle.flowerPetals,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'umbrella_center',
        dotIds: const [28, 29, 37, 36],
        rows: 8,
        columns: 8,
        targetColorValue: _flowerYellow,
      ),
    ],

    allowedColorValues: const [
      _flowerYellow,
      _flowerOrange,
      _flowerRed,
      _flowerPink,
      _leafGreen,
      _thumbaWhite,
    ],

    rewardCoins: 32,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 67 — MAHABALI WELCOME CIRCLE
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 67,
    name: 'Mahabali Welcome Circle',
    region: 'Kerala',
    style: 'Onam Welcome Pookkalam-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,

    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.10,
      anchorDotIds: const {4},
    ),

    /// Floral welcome composition.
    ///
    /// This does not depict Mahabali as a figure.
    /// The design communicates welcome using concentric floral geometry.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        ...LevelDataHelpers.concentricPerimeters(rows: 8, columns: 8),

        // Large internal floral diamond.
        [4, 32, 60, 25],

        // Middle floral diamond.
        [12, 31, 52, 34],

        // Center.
        [28, 29, 37, 36],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 7},
    ),

    materialStyle: RangoliMaterialStyle.flowerPetals,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'welcome_center',
        dotIds: const [28, 29, 37, 36],
        rows: 8,
        columns: 8,
        targetColorValue: _flowerOrange,
      ),
    ],

    allowedColorValues: const [
      _flowerYellow,
      _flowerOrange,
      _flowerRed,
      _flowerPink,
      _leafGreen,
      _thumbaWhite,
    ],

    rewardCoins: 32,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 68 — THRIKKAKARAPPAN POOKKALAM
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 68,
    name: 'Thrikkakarappan Pookkalam',
    region: 'Kerala',
    style: 'Onam Pookkalam-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,

    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.10,
      anchorDotIds: const {4},
    ),

    /// Respectful abstract central ceremonial geometry.
    ///
    /// No deity or ritual figure is literally illustrated.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        ...LevelDataHelpers.concentricPerimeters(rows: 8, columns: 8),

        // Central ceremonial enclosure.
        [20, 21, 29, 37, 45, 44, 36, 28],

        // Inner cell.
        [28, 29, 37, 36],

        // Vertical orientation.
        [5, 13, 21, 29, 37, 45, 53, 61],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6},
    ),

    materialStyle: RangoliMaterialStyle.flowerPetals,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'thrikkakarappan_center',
        dotIds: const [28, 29, 37, 36],
        rows: 8,
        columns: 8,
        targetColorValue: _flowerRed,
      ),
    ],

    allowedColorValues: const [
      _thumbaWhite,
      _flowerYellow,
      _flowerOrange,
      _flowerRed,
      _flowerPink,
      _leafGreen,
    ],

    rewardCoins: 32,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 69 — TEN-STEP POOKKALAM
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 69,
    name: 'Ten-Step Pookkalam',
    region: 'Kerala',
    style: 'Onam Pookkalam Progression',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,

    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
      anchorDotIds: const {1},
    ),

    /// Represents the cumulative growth of the Onam floral arrangement.
    ///
    /// Current gameplay uses four geometric ring layers plus
    /// internal floral structures. Python will later render many
    /// visually distinct floral bands without requiring ten separate
    /// gameplay strokes.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        ...LevelDataHelpers.concentricPerimeters(rows: 8, columns: 8),

        LevelDataHelpers.mainDiagonal(gridSize: 8),

        LevelDataHelpers.reverseDiagonal(gridSize: 8),

        LevelDataHelpers.rowPath(row: 3, rows: 8, columns: 8),

        LevelDataHelpers.rowPath(row: 4, rows: 8, columns: 8, reversed: true),

        LevelDataHelpers.columnPath(column: 3, rows: 8, columns: 8),

        LevelDataHelpers.columnPath(
          column: 4,
          rows: 8,
          columns: 8,
          reversed: true,
        ),

        // Central bloom.
        [28, 29, 37, 36],
      ],
      closedPaths: const {1, 2, 3, 4, 11},
    ),

    materialStyle: RangoliMaterialStyle.flowerPetals,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'ten_step_center',
        dotIds: const [28, 29, 37, 36],
        rows: 8,
        columns: 8,
        targetColorValue: _flowerYellow,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 2,
        label: 'ten_step_north_west',
        dotIds: const [19, 20, 28, 27],
        rows: 8,
        columns: 8,
        targetColorValue: _flowerOrange,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 3,
        label: 'ten_step_south_east',
        dotIds: const [37, 38, 46, 45],
        rows: 8,
        columns: 8,
        targetColorValue: _flowerPink,
      ),
    ],

    allowedColorValues: const [
      _thumbaWhite,
      _flowerYellow,
      _flowerOrange,
      _flowerRed,
      _flowerPink,
      _leafGreen,
      _flowerPurple,
    ],

    rewardCoins: 32,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 70 — THIRUVONAM GRAND POOKKALAM
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 70,
    name: 'Thiruvonam Grand Pookkalam',
    region: 'Kerala',
    style: 'Grand Onam Pookkalam',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,

    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
      anchorDotIds: const {1},
    ),

    /// Pookkalam-family capstone.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        ...LevelDataHelpers.concentricPerimeters(rows: 8, columns: 8),

        // Floral star structure.
        [4, 13, 22, 31, 40, 47, 54, 61],

        LevelDataHelpers.mirrorHorizontally(
          sequence: const [4, 13, 22, 31, 40],
          rows: 8,
          columns: 8,
        ),

        LevelDataHelpers.mainDiagonal(gridSize: 8),

        LevelDataHelpers.reverseDiagonal(gridSize: 8),

        LevelDataHelpers.rowPath(row: 3, rows: 8, columns: 8),

        LevelDataHelpers.rowPath(row: 4, rows: 8, columns: 8, reversed: true),

        // Central floral cell.
        [28, 29, 37, 36],
      ],
      closedPaths: const {1, 2, 3, 4, 11},
    ),

    materialStyle: RangoliMaterialStyle.flowerPetals,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'thiruvonam_center',
        dotIds: const [28, 29, 37, 36],
        rows: 8,
        columns: 8,
        targetColorValue: _flowerYellow,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 2,
        label: 'thiruvonam_north_west',
        dotIds: const [19, 20, 28, 27],
        rows: 8,
        columns: 8,
        targetColorValue: _flowerOrange,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 3,
        label: 'thiruvonam_north_east',
        dotIds: const [21, 22, 30, 29],
        rows: 8,
        columns: 8,
        targetColorValue: _flowerRed,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 4,
        label: 'thiruvonam_south_west',
        dotIds: const [35, 36, 44, 43],
        rows: 8,
        columns: 8,
        targetColorValue: _flowerPink,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 5,
        label: 'thiruvonam_south_east',
        dotIds: const [37, 38, 46, 45],
        rows: 8,
        columns: 8,
        targetColorValue: _flowerPurple,
      ),
    ],

    allowedColorValues: const [
      _thumbaWhite,
      _flowerYellow,
      _flowerOrange,
      _flowerRed,
      _flowerPink,
      _leafGreen,
      _flowerPurple,
    ],

    rewardCoins: 35,
  ),

  // ===========================================================================
  // FAMILY 8 — FESTIVAL NARRATIVE ADAPTATIONS
  // ===========================================================================

  // ---------------------------------------------------------------------------
  // LEVEL 71 — DIWALI DIYA LOTUS
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 71,
    name: 'Diwali Diya Lotus',
    region: 'Pan-India',
    style: 'Diwali Festival Rangoli',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,

    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
      anchorDotIds: const {4},
    ),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Lotus petals.
        [20, 21, 29, 28],

        [21, 22, 30, 29],

        [28, 29, 37, 36],

        [29, 30, 38, 37],

        [36, 37, 45, 44],

        [35, 36, 44, 43],

        // Diya/ray structure.
        [4, 12, 20],

        [61, 53, 45],

        [25, 27, 35],

        [40, 38, 46],

        // Outer celebration enclosure.
        LevelDataHelpers.perimeterPath(rows: 8, columns: 8, inset: 1),
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 11},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'diwali_lotus_north_west',
        dotIds: const [20, 21, 29, 28],
        rows: 8,
        columns: 8,
        targetColorValue: _magenta,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 2,
        label: 'diwali_lotus_north_east',
        dotIds: const [21, 22, 30, 29],
        rows: 8,
        columns: 8,
        targetColorValue: _coral,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 3,
        label: 'diwali_lotus_center',
        dotIds: const [28, 29, 37, 36],
        rows: 8,
        columns: 8,
        targetColorValue: _gold,
      ),
    ],

    allowedColorValues: const [
      _gold,
      _coral,
      _magenta,
      _teal,
      _purple,
      _vermilion,
    ],

    rewardCoins: 35,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 72 — GUDI GATEWAY
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 72,
    name: 'Gudi Gateway',
    region: 'Maharashtra',
    style: 'Gudi Padwa Rangoli-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,

    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
      anchorDotIds: const {17},
    ),

    /// Tradition-grounded festival adaptation.
    ///
    /// This exact floor-art gateway composition is a game design.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Left gateway post.
        [17, 25, 33, 41, 49, 57],

        // Right gateway post.
        [24, 32, 40, 48, 56, 64],

        // Gateway top.
        [17, 10, 4, 5, 13, 24],

        // Gudi-inspired diagonal banner.
        [12, 21, 30, 39],

        // Lower threshold.
        [49, 50, 51, 52, 53, 54, 55, 56],

        // Central diamond.
        [28, 30, 38, 36],
      ],
      closedPaths: const {6},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'gudi_gateway_center',
        dotIds: const [28, 30, 38, 36],
        rows: 8,
        columns: 8,
        targetColorValue: _gold,
      ),
    ],

    allowedColorValues: const [_gold, _vermilion, _magenta, _teal, _purple],

    rewardCoins: 35,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 73 — GANAPATI CURVE
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 73,
    name: 'Ganapati Curve',
    region: 'Maharashtra',
    style: 'Ganesh Chaturthi Rangoli-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,

    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
      anchorDotIds: const {11},
    ),

    /// Respectful abstract curve.
    ///
    /// This is NOT a literal deity illustration.
    ///
    /// The Python stage should create an elegant elephant-head-inspired
    /// sweeping curve while preserving this puzzle topology.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Main sweeping contour.
        [11, 19, 27, 28, 29, 38, 46, 54, 53, 44, 36],

        // Ear-like abstract loop.
        [20, 21, 29, 28],

        // Inner curl.
        [36, 37, 38, 30, 22],

        // Base ornamental line.
        [43, 44, 45, 46],

        // Small upper orientation accent.
        [12, 13, 21],
      ],
      closedPaths: const {2},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'ganapati_abstract_ear',
        dotIds: const [20, 21, 29, 28],
        rows: 8,
        columns: 8,
        targetColorValue: _coral,
      ),
    ],

    allowedColorValues: const [_coral, _gold, _magenta, _purple, _teal],

    rewardCoins: 35,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 74 — SEVEN-HORSE SUN WHEEL
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 74,
    name: 'Seven-Horse Sun Wheel',
    region: 'Maharashtra / South India',
    style: 'Rath Saptami Rangoli-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,

    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
      anchorDotIds: const {20},
    ),

    /// Abstract solar composition.
    ///
    /// The seven outward paths symbolize seven rays for gameplay purposes.
    /// No literal horses are depicted.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Solar wheel.
        [20, 21, 30, 38, 45, 44, 35, 27],

        // Seven abstract rays.
        [20, 11, 3],

        [21, 13, 6],

        [30, 23, 16],

        [38, 39, 40],

        [45, 54, 63],

        [44, 52, 59],

        [35, 34, 33],

        // Central field.
        [28, 29, 37, 36],
      ],
      closedPaths: const {1, 9},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'rath_saptami_sun_center',
        dotIds: const [28, 29, 37, 36],
        rows: 8,
        columns: 8,
        targetColorValue: _gold,
      ),
    ],

    allowedColorValues: const [_gold, _turmeric, _vermilion, _coral, _magenta],

    rewardCoins: 35,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 75 — VARA LAKSHMI KALASHA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 75,
    name: 'Vara Lakshmi Kalasha',
    region: 'Karnataka',
    style: 'Vara Mahalakshmi Festival Rangoli-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,

    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
      anchorDotIds: const {20},
    ),

    /// Respectful abstract kalasha topology.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Vessel body.
        [20, 21, 30, 38, 46, 45, 44, 35, 27],

        // Neck.
        [27, 28, 29, 30],

        // Base.
        [44, 45, 46],

        // Upper leaf-like accents.
        [20, 12, 5],

        [21, 13, 6],

        [27, 18, 10],

        [30, 23, 15],

        // Central lotus field.
        [28, 29, 37, 36],
      ],
      closedPaths: const {1, 8},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'kalasha_center',
        dotIds: const [28, 29, 37, 36],
        rows: 8,
        columns: 8,
        targetColorValue: _magenta,
      ),
    ],

    allowedColorValues: const [_magenta, _gold, _vermilion, _teal, _purple],

    rewardCoins: 38,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 76 — GOWRI FLORAL SEAT
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 76,
    name: 'Gowri Floral Seat',
    region: 'Karnataka',
    style: 'Gowri Habba Rangoli-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,

    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
      anchorDotIds: const {20},
    ),

    /// Tradition-grounded festival adaptation.
    ///
    /// This creates an abstract floral seat and does not depict
    /// a deity figure.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 8, columns: 8, inset: 1),

        // Eight central petal cells.
        [19, 20, 28, 27],

        [20, 21, 29, 28],

        [21, 22, 30, 29],

        [27, 28, 36, 35],

        [29, 30, 38, 37],

        [35, 36, 44, 43],

        [36, 37, 45, 44],

        [37, 38, 46, 45],

        // Central seat.
        [28, 29, 37, 36],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 7, 8, 9, 10},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'gowri_flower_north_west',
        dotIds: const [19, 20, 28, 27],
        rows: 8,
        columns: 8,
        targetColorValue: _gold,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 2,
        label: 'gowri_flower_north_east',
        dotIds: const [21, 22, 30, 29],
        rows: 8,
        columns: 8,
        targetColorValue: _magenta,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 3,
        label: 'gowri_flower_south_west',
        dotIds: const [35, 36, 44, 43],
        rows: 8,
        columns: 8,
        targetColorValue: _teal,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 4,
        label: 'gowri_flower_south_east',
        dotIds: const [37, 38, 46, 45],
        rows: 8,
        columns: 8,
        targetColorValue: _coral,
      ),
    ],

    allowedColorValues: const [_gold, _magenta, _teal, _coral, _purple],

    rewardCoins: 38,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 77 — HOLI COLOUR CHAKRA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 77,
    name: 'Holi Colour Chakra',
    region: 'North India / Pan-India',
    style: 'Holi Festival Rangoli-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,

    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
      anchorDotIds: const {1},
    ),

    /// Modern festival adaptation emphasizing color and radial motion.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        ...LevelDataHelpers.concentricPerimeters(rows: 8, columns: 8),

        LevelDataHelpers.mainDiagonal(gridSize: 8),

        LevelDataHelpers.reverseDiagonal(gridSize: 8),

        LevelDataHelpers.rowPath(row: 3, rows: 8, columns: 8),

        LevelDataHelpers.rowPath(row: 4, rows: 8, columns: 8, reversed: true),

        LevelDataHelpers.columnPath(column: 3, rows: 8, columns: 8),

        LevelDataHelpers.columnPath(
          column: 4,
          rows: 8,
          columns: 8,
          reversed: true,
        ),

        // Center.
        [28, 29, 37, 36],
      ],
      closedPaths: const {1, 2, 3, 4, 11},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'holi_center',
        dotIds: const [28, 29, 37, 36],
        rows: 8,
        columns: 8,
        targetColorValue: _gold,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 2,
        label: 'holi_north_west',
        dotIds: const [19, 20, 28, 27],
        rows: 8,
        columns: 8,
        targetColorValue: _magenta,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 3,
        label: 'holi_north_east',
        dotIds: const [21, 22, 30, 29],
        rows: 8,
        columns: 8,
        targetColorValue: _teal,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 4,
        label: 'holi_south_west',
        dotIds: const [35, 36, 44, 43],
        rows: 8,
        columns: 8,
        targetColorValue: _coral,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 5,
        label: 'holi_south_east',
        dotIds: const [37, 38, 46, 45],
        rows: 8,
        columns: 8,
        targetColorValue: _purple,
      ),
    ],

    allowedColorValues: const [
      _gold,
      _magenta,
      _teal,
      _coral,
      _purple,
      _vermilion,
    ],

    rewardCoins: 38,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 78 — CHHATH SUN ARGHYA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 78,
    name: 'Chhath Sun Arghya',
    region: 'Bihar / Eastern Uttar Pradesh',
    style: 'Chhath Festival Rangoli-Inspired',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,

    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
      anchorDotIds: const {20},
    ),

    /// Respectful festival adaptation focused on:
    /// - sun
    /// - rays
    /// - water/horizon geometry
    ///
    /// No deity figure is depicted.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Sun wheel.
        [20, 21, 30, 38, 45, 44, 35, 27],

        // Rays.
        [20, 11, 3],

        [21, 13, 6],

        [30, 23, 16],

        [35, 34, 33],

        // Water/horizon bands.
        LevelDataHelpers.rowPath(row: 5, rows: 8, columns: 8),

        LevelDataHelpers.rowPath(row: 6, rows: 8, columns: 8, reversed: true),

        // Central sun field.
        [28, 29, 37, 36],
      ],
      closedPaths: const {1, 8},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'chhath_sun_center',
        dotIds: const [28, 29, 37, 36],
        rows: 8,
        columns: 8,
        targetColorValue: _gold,
      ),
    ],

    allowedColorValues: const [_gold, _turmeric, _vermilion, _magenta, _teal],

    rewardCoins: 40,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 79 — SANKRANTI HARVEST SUN
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 79,
    name: 'Sankranti Harvest Sun',
    region: 'Andhra Pradesh / Telangana',
    style: 'Sankranti Muggu-Inspired Festival Rangoli',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,

    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.09,
      anchorDotIds: const {20},
    ),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Central sun.
        [20, 21, 30, 38, 45, 44, 35, 27],

        // Left harvest stalk.
        [9, 17, 25, 33, 41, 49, 57],

        // Right harvest stalk.
        [16, 24, 32, 40, 48, 56, 64],

        // Left leaves/grain.
        [17, 10],

        [25, 18],

        [33, 26],

        [41, 34],

        // Right leaves/grain.
        [24, 15],

        [32, 23],

        [40, 31],

        [48, 39],

        // Sun center.
        [28, 29, 37, 36],
      ],
      closedPaths: const {1, 12},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'sankranti_sun_center',
        dotIds: const [28, 29, 37, 36],
        rows: 8,
        columns: 8,
        targetColorValue: _gold,
      ),
    ],

    allowedColorValues: const [
      _gold,
      _turmeric,
      _vermilion,
      _magenta,
      _teal,
      _coral,
    ],

    rewardCoins: 40,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 80 — BIHU SPRING COURTYARD
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 80,
    name: 'Bihu Spring Courtyard',
    region: 'Assam',
    style: 'Rongali Bihu-Inspired Modern Floor-Art',
    difficulty: RangoliDifficulty.hard,
    gridRows: 8,
    gridColumns: 8,

    dots: LevelDataHelpers.gridDots(
      rows: 8,
      columns: 8,
      padding: 0.08,
      anchorDotIds: const {1},
    ),

    /// IMPORTANT:
    ///
    /// This is explicitly a modern game adaptation inspired by
    /// Rongali Bihu spring/celebration context.
    ///
    /// We are NOT claiming this exact composition is an
    /// authoritative traditional Assamese floor-art motif.
    ///
    /// Hard-band capstone combines:
    /// - courtyard frames
    /// - floral center
    /// - spring/leaf branches
    /// - symmetric celebration geometry
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Outer courtyard.
        LevelDataHelpers.perimeterPath(rows: 8, columns: 8),

        // Inner courtyard.
        LevelDataHelpers.perimeterPath(rows: 8, columns: 8, inset: 1),

        // Floral enclosure.
        LevelDataHelpers.perimeterPath(rows: 8, columns: 8, inset: 2),

        // Four central petals.
        [19, 20, 28, 27],

        [21, 22, 30, 29],

        [35, 36, 44, 43],

        [37, 38, 46, 45],

        // Spring branches.
        [1, 10, 19, 28],

        [8, 15, 22, 29],

        [64, 55, 46, 37],

        [57, 50, 43, 36],

        // Central field.
        [28, 29, 37, 36],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 7, 12},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'bihu_center',
        dotIds: const [28, 29, 37, 36],
        rows: 8,
        columns: 8,
        targetColorValue: _gold,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 2,
        label: 'bihu_north_west',
        dotIds: const [19, 20, 28, 27],
        rows: 8,
        columns: 8,
        targetColorValue: _magenta,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 3,
        label: 'bihu_north_east',
        dotIds: const [21, 22, 30, 29],
        rows: 8,
        columns: 8,
        targetColorValue: _teal,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 4,
        label: 'bihu_south_west',
        dotIds: const [35, 36, 44, 43],
        rows: 8,
        columns: 8,
        targetColorValue: _coral,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 5,
        label: 'bihu_south_east',
        dotIds: const [37, 38, 46, 45],
        rows: 8,
        columns: 8,
        targetColorValue: _purple,
      ),
    ],

    allowedColorValues: const [
      _gold,
      _magenta,
      _teal,
      _coral,
      _purple,
      _vermilion,
    ],

    rewardCoins: 45,
  ),
];
