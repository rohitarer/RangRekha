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

/// Medium campaign: Levels 41–60.
///
/// Cultural families:
///
/// 41–45
/// Rajasthan Mandana
///
/// 46–50
/// Mathura–Vrindavan Sanjhi
///
/// 51–60
/// Kumaoni Aipan
///
/// IMPORTANT:
///
/// Region/tradition is cultural identity only.
/// It is NOT being used to imply cultural difficulty.
///
/// Current paths are deterministic gameplay topology.
///
/// The later Python/vector production pipeline will refine:
/// - curved vegetal Mandana forms
/// - peacock silhouettes
/// - stencil-like Sanjhi ornament
/// - Aipan lotus geometry
/// - more natural handmade line character
///
/// while keeping the same RangoliLevel structure.
final List<RangoliLevel> levels041To060 = [
  // ===========================================================================
  // FAMILY 5A — RAJASTHAN MANDANA
  // ===========================================================================

  // ---------------------------------------------------------------------------
  // LEVEL 41 — MANDANA CHECKER WEAVE
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 41,
    name: 'Mandana Checker Weave',
    region: 'Rajasthan',
    style: 'Mandana-Inspired Geometry',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Angular enclosed courtyard with an interior checker structure.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 6, columns: 6),

        LevelDataHelpers.perimeterPath(rows: 6, columns: 6, inset: 1),

        LevelDataHelpers.rowPath(row: 2, rows: 6, columns: 6),

        LevelDataHelpers.rowPath(row: 3, rows: 6, columns: 6, reversed: true),

        LevelDataHelpers.columnPath(column: 2, rows: 6, columns: 6),

        LevelDataHelpers.columnPath(
          column: 3,
          rows: 6,
          columns: 6,
          reversed: true,
        ),

        // Central enclosed cell.
        [15, 16, 22, 21],
      ],
      closedPaths: const {1, 2, 7},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 20,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 42 — FLORAL MANDANA COURT
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 42,
    name: 'Floral Mandana Court',
    region: 'Rajasthan',
    style: 'Floral Mandana-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Four central game-adapted petals inside an ochre courtyard.
    ///
    /// Python will later soften these polygons into more natural
    /// vegetal/floral Mandana forms.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 6, columns: 6, inset: 1),

        // Upper-left petal.
        [9, 10, 16, 15],

        // Upper-right petal.
        [10, 11, 17, 16],

        // Lower-left petal.
        [15, 16, 22, 21],

        // Lower-right petal.
        [16, 17, 23, 22],

        // Vertical stem.
        [4, 10, 16, 22, 28, 34],

        // Horizontal stem.
        LevelDataHelpers.rowPath(row: 2, rows: 6, columns: 6),
      ],
      closedPaths: const {1, 2, 3, 4, 5},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 20,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 43 — MANDANA PEACOCK COURT
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 43,
    name: 'Mandana Peacock Court',
    region: 'Rajasthan',
    style: 'Mandana-Inspired Peacock Court',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Tradition-grounded game adaptation.
    ///
    /// The exact production peacock composition is not being presented
    /// as a canonical named historical Mandana pattern.
    ///
    /// Current polygonal structure provides:
    /// - enclosed court
    /// - central body
    /// - symmetric plume/fan lines
    ///
    /// Python will generate the actual graceful peacock silhouette.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 6, columns: 6, inset: 1),

        // Abstract body.
        [15, 16, 23, 28, 27, 20],

        // Upper plume.
        [15, 9, 3],

        [16, 10, 4],

        // Lower plume.
        [20, 26, 32],

        [23, 29, 35],

        // Side flourish.
        [14, 21, 28],

        [17, 22, 27],
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 20,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 44 — MANDANA CREEPER BORDER
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 44,
    name: 'Mandana Creeper Border',
    region: 'Rajasthan',
    style: 'Vegetal Mandana-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Open vine/creeper structures surrounding the central court.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Court boundary.
        LevelDataHelpers.perimeterPath(rows: 6, columns: 6),

        // Top creeper.
        [1, 8, 3, 10, 5, 12, 6],

        // Bottom creeper.
        [31, 26, 33, 28, 35, 30, 36],

        // Left creeper.
        [1, 8, 13, 20, 25, 32, 31],

        // Right creeper.
        [6, 11, 18, 23, 30, 35, 36],
      ],
      closedPaths: const {1},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 20,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 45 — NESTED MANDANA COURTYARD
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 45,
    name: 'Nested Mandana Courtyard',
    region: 'Rajasthan',
    style: 'Mandana Courtyard Geometry',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Three nested rectangular enclosures.
        ...LevelDataHelpers.concentricPerimeters(rows: 6, columns: 6),

        // Opposing diagonal structure.
        [1, 8, 15, 22, 29, 36],

        [6, 11, 16, 21, 26, 31],

        // Central diamond.
        [9, 17, 28, 20],
      ],
      closedPaths: const {1, 2, 3, 6},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 22,
  ),

  // ===========================================================================
  // FAMILY 5B — MATHURA–VRINDAVAN SANJHI
  // ===========================================================================

  // ---------------------------------------------------------------------------
  // LEVEL 46 — SANJHI FLORAL MEDALLION
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 46,
    name: 'Sanjhi Floral Medallion',
    region: 'Mathura–Vrindavan',
    style: 'Sanjhi-Inspired Floral Stencil',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Stencil-like central floral medallion.
    ///
    /// Current geometry is deliberately clean for gameplay.
    /// Python will later introduce the finer Sanjhi cut-stencil character.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 6, columns: 6, inset: 1),

        [9, 10, 16, 15],

        [10, 11, 17, 16],

        [15, 16, 22, 21],

        [16, 17, 23, 22],

        // Central medallion field.
        [15, 16, 22, 21],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'sanjhi_medallion_center',
        dotIds: const [15, 16, 22, 21],
        rows: 6,
        columns: 6,
        targetColorValue: _magenta,
      ),
    ],

    allowedColorValues: const [_magenta, _gold, _turmeric, _teal],

    rewardCoins: 22,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 47 — SANJHI PEACOCK LILA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 47,
    name: 'Sanjhi Peacock Lila',
    region: 'Mathura–Vrindavan',
    style: 'Sanjhi-Inspired Peacock',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Abstract peacock topology with a colored central body
    /// and stencil-like radiating plume guides.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Peacock body.
        [15, 16, 23, 28, 27, 20],

        // Framing medallion.
        LevelDataHelpers.perimeterPath(rows: 6, columns: 6, inset: 1),

        // Plumes.
        [15, 9, 3],

        [16, 10, 4],

        [20, 26, 32],

        [23, 29, 35],
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'peacock_body',
        dotIds: const [15, 16, 23, 28, 27, 20],
        rows: 6,
        columns: 6,
        targetColorValue: _teal,
      ),
    ],

    allowedColorValues: const [_teal, _magenta, _gold, _vermilion],

    rewardCoins: 22,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 48 — SANJHI KRISHNA GATEWAY
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 48,
    name: 'Sanjhi Krishna Gateway',
    region: 'Mathura–Vrindavan',
    style: 'Vaishnava Sanjhi-Inspired Gateway',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Respectful abstract gateway.
    ///
    /// No literal deity figure is used.
    ///
    /// The design references devotional Sanjhi through:
    /// - gateway architecture
    /// - bilateral symmetry
    /// - ornamental panels
    ///
    /// rather than depicting Krishna directly.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Outer gateway.
        [31, 25, 19, 13, 8, 3, 4, 11, 17, 23, 29, 35],

        // Inner gateway.
        [32, 26, 20, 14, 9, 10, 15, 21, 27, 33],

        // Central threshold.
        [15, 16, 22, 21],

        // Central vertical axis.
        [4, 10, 16, 22, 28, 34],

        // Left ornamental panel.
        [14, 15, 21, 20],

        // Right ornamental panel.
        [17, 18, 24, 23],
      ],
      closedPaths: const {3, 5, 6},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    rewardCoins: 22,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 49 — SANJHI TEMPLE LATTICE
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 49,
    name: 'Sanjhi Temple Lattice',
    region: 'Mathura–Vrindavan',
    style: 'Sanjhi-Inspired Stencil Lattice',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 6, columns: 6),

        LevelDataHelpers.perimeterPath(rows: 6, columns: 6, inset: 1),

        LevelDataHelpers.rowPath(row: 2, rows: 6, columns: 6),

        LevelDataHelpers.rowPath(row: 3, rows: 6, columns: 6, reversed: true),

        LevelDataHelpers.columnPath(column: 2, rows: 6, columns: 6),

        LevelDataHelpers.columnPath(
          column: 3,
          rows: 6,
          columns: 6,
          reversed: true,
        ),

        [15, 16, 22, 21],
      ],
      closedPaths: const {1, 2, 7},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'temple_lattice_center',
        dotIds: const [15, 16, 22, 21],
        rows: 6,
        columns: 6,
        targetColorValue: _gold,
      ),
    ],

    allowedColorValues: const [_gold, _magenta, _teal, _vermilion],

    rewardCoins: 22,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 50 — SANJHI DEVOTIONAL MANDALA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 50,
    name: 'Sanjhi Devotional Mandala',
    region: 'Mathura–Vrindavan',
    style: 'Devotional Sanjhi-Inspired Mandala',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,

    dots: LevelDataHelpers.gridDots(rows: 7, columns: 7, padding: 0.12),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        ...LevelDataHelpers.concentricPerimeters(rows: 7, columns: 7),

        LevelDataHelpers.mainDiagonal(gridSize: 7),

        LevelDataHelpers.reverseDiagonal(gridSize: 7),

        LevelDataHelpers.rowPath(row: 3, rows: 7, columns: 7),

        LevelDataHelpers.columnPath(column: 3, rows: 7, columns: 7),

        LevelDataHelpers.diamondPath(rows: 7, columns: 7, inset: 1),

        // Compact central color field.
        [25, 26, 33, 32],
      ],
      closedPaths: const {1, 2, 3, 8, 9},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'devotional_mandala_center',
        dotIds: const [25, 26, 33, 32],
        rows: 7,
        columns: 7,
        targetColorValue: _magenta,
      ),
    ],

    allowedColorValues: const [_magenta, _gold, _turmeric, _teal, _vermilion],

    rewardCoins: 25,
  ),

  // ===========================================================================
  // FAMILY 6 — KUMAONI AIPAN
  // ===========================================================================

  // ---------------------------------------------------------------------------
  // LEVEL 51 — VASUDHARA BORDER
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 51,
    name: 'Vasudhara Border',
    region: 'Kumaon',
    style: 'Aipan Vasudhara-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Repeated white boundary geometry against geru/red ground.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 6, columns: 6),

        LevelDataHelpers.perimeterPath(rows: 6, columns: 6, inset: 1),

        LevelDataHelpers.columnPath(column: 1, rows: 6, columns: 6),

        LevelDataHelpers.columnPath(
          column: 4,
          rows: 6,
          columns: 6,
          reversed: true,
        ),

        LevelDataHelpers.rowPath(row: 1, rows: 6, columns: 6),

        LevelDataHelpers.rowPath(row: 4, rows: 6, columns: 6, reversed: true),
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 25,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 52 — LAKSHMI PADCHINH AIPAN
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 52,
    name: 'Lakshmi Padchinh Aipan',
    region: 'Kumaon',
    style: 'Lakshmi Aipan-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 7, columns: 6),

    /// Abstract inward-moving paired footprint marks.
    ///
    /// The production renderer can later make the Padchinh reference
    /// clearer while keeping gameplay paths respectful and readable.
    paths: LevelDataHelpers.pathsFromSequences([
      [36, 30, 24],

      [42, 34, 26],

      [29, 23, 17],

      [35, 27, 19],

      [22, 16, 10],

      [28, 20, 12],

      // Small paired toe/ornamental marks.
      [24, 25],

      [26, 27],
    ]),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 25,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 53 — ASHTADAL LOTUS
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 53,
    name: 'Ashtadal Lotus',
    region: 'Kumaon',
    style: 'Aipan Ashtadal Lotus',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Eight closed game-adapted lotus petals.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [9, 10, 16, 15],

        [10, 11, 17, 16],

        [16, 17, 23, 22],

        [22, 23, 29, 28],

        [27, 28, 22, 21],

        [20, 21, 27, 26],

        [14, 15, 21, 20],

        [8, 9, 15, 14],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 7, 8},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 25,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 54 — SARASWATI CHOWKI
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 54,
    name: 'Saraswati Chowki',
    region: 'Kumaon',
    style: 'Saraswati Chowki Aipan',
    difficulty: RangoliDifficulty.medium,
    gridRows: 6,
    gridColumns: 6,

    dots: LevelDataHelpers.gridDots(rows: 6, columns: 6),

    /// Respectful ritual geometry rather than deity depiction.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 6, columns: 6, inset: 1),

        // Central chowki.
        [15, 16, 22, 21],

        [1, 8, 15, 22, 29, 36],

        [6, 11, 16, 21, 26, 31],

        LevelDataHelpers.rowPath(row: 2, rows: 6, columns: 6),

        LevelDataHelpers.rowPath(row: 3, rows: 6, columns: 6, reversed: true),
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 25,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 55 — NAV DURGA CHOWKI
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 55,
    name: 'Nav Durga Chowki',
    region: 'Kumaon',
    style: 'Navratri Aipan Chowki',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,

    dots: LevelDataHelpers.gridDots(rows: 7, columns: 7, padding: 0.12),

    /// Nine-field geometric chowki structure.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 7, columns: 7),

        LevelDataHelpers.perimeterPath(rows: 7, columns: 7, inset: 1),

        LevelDataHelpers.perimeterPath(rows: 7, columns: 7, inset: 2),

        LevelDataHelpers.rowPath(row: 2, rows: 7, columns: 7),

        LevelDataHelpers.rowPath(row: 3, rows: 7, columns: 7),

        LevelDataHelpers.rowPath(row: 4, rows: 7, columns: 7, reversed: true),

        LevelDataHelpers.columnPath(column: 2, rows: 7, columns: 7),

        LevelDataHelpers.columnPath(column: 3, rows: 7, columns: 7),

        LevelDataHelpers.columnPath(
          column: 4,
          rows: 7,
          columns: 7,
          reversed: true,
        ),
      ],
      closedPaths: const {1, 2, 3},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 25,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 56 — PANCHAKOSH AIPAN
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 56,
    name: 'Panchakosh Aipan',
    region: 'Kumaon',
    style: 'Panchakosh Aipan-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,

    dots: LevelDataHelpers.gridDots(rows: 7, columns: 7, padding: 0.12),

    /// Nested ritual enclosures and central geometry.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        ...LevelDataHelpers.concentricPerimeters(rows: 7, columns: 7),

        LevelDataHelpers.diamondPath(rows: 7, columns: 7),

        LevelDataHelpers.diamondPath(rows: 7, columns: 7, inset: 1),

        LevelDataHelpers.rowPath(row: 3, rows: 7, columns: 7),

        LevelDataHelpers.columnPath(column: 3, rows: 7, columns: 7),
      ],
      closedPaths: const {1, 2, 3, 4, 5},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 27,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 57 — AIPAN FLORAL CHOWKI
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 57,
    name: 'Aipan Floral Chowki',
    region: 'Kumaon',
    style: 'Floral Aipan Chowki',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,

    dots: LevelDataHelpers.gridDots(rows: 7, columns: 7, padding: 0.12),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 7, columns: 7, inset: 1),

        // Eight central petals.
        [17, 18, 25, 24],

        [18, 19, 26, 25],

        [25, 26, 33, 32],

        [24, 25, 32, 31],

        [11, 18, 19, 12],

        [19, 20, 27, 26],

        [31, 32, 39, 38],

        [16, 17, 24, 23],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 7, 8, 9},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 27,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 58 — WEDDING AIPAN COURT
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 58,
    name: 'Wedding Aipan Court',
    region: 'Kumaon',
    style: 'Wedding Aipan-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,

    dots: LevelDataHelpers.gridDots(rows: 7, columns: 7, padding: 0.12),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        LevelDataHelpers.perimeterPath(rows: 7, columns: 7),

        LevelDataHelpers.perimeterPath(rows: 7, columns: 7, inset: 1),

        // Central four-petal lotus.
        [11, 18, 25, 17],

        [19, 26, 25, 18],

        [25, 33, 39, 32],

        [24, 25, 32, 31],

        LevelDataHelpers.mainDiagonal(gridSize: 7),

        LevelDataHelpers.reverseDiagonal(gridSize: 7),
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 27,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 59 — AIPAN SHRINE GEOMETRY
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 59,
    name: 'Aipan Shrine Geometry',
    region: 'Kumaon',
    style: 'Shrine Aipan-Inspired',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,

    dots: LevelDataHelpers.gridDots(rows: 7, columns: 7, padding: 0.12),

    /// Abstract shrine-like geometry only.
    ///
    /// No literal deity image is required for the puzzle.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        ...LevelDataHelpers.concentricPerimeters(rows: 7, columns: 7),

        // Central vertical axis.
        LevelDataHelpers.columnPath(column: 3, rows: 7, columns: 7),

        // Shrine base.
        LevelDataHelpers.rowPath(row: 4, rows: 7, columns: 7),

        // Gateway sides.
        [9, 16, 23, 30, 37],

        [13, 20, 27, 34, 41],

        LevelDataHelpers.diamondPath(rows: 7, columns: 7, inset: 2),
      ],
      closedPaths: const {1, 2, 3, 8},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 28,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 60 — GRAND KUMAONI AIPAN
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 60,
    name: 'Grand Kumaoni Aipan',
    region: 'Kumaon',
    style: 'Grand Aipan Chowki',
    difficulty: RangoliDifficulty.medium,
    gridRows: 7,
    gridColumns: 7,

    dots: LevelDataHelpers.gridDots(rows: 7, columns: 7, padding: 0.11),

    /// Medium-band capstone combining:
    /// - nested chowki borders
    /// - central lotus
    /// - diamond
    /// - crossing ritual axes
    paths: LevelDataHelpers.pathsFromSequences(
      [
        ...LevelDataHelpers.concentricPerimeters(rows: 7, columns: 7),

        // Four-petal central lotus.
        [11, 18, 25, 17],

        [19, 26, 25, 18],

        [25, 33, 39, 32],

        [24, 25, 32, 31],

        LevelDataHelpers.diamondPath(rows: 7, columns: 7, inset: 1),

        LevelDataHelpers.rowPath(row: 3, rows: 7, columns: 7),

        LevelDataHelpers.columnPath(column: 3, rows: 7, columns: 7),

        LevelDataHelpers.mainDiagonal(gridSize: 7),

        LevelDataHelpers.reverseDiagonal(gridSize: 7),
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 7, 8},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 30,
  ),
];
