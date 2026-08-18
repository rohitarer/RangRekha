import '../../models/rangoli_fill_region.dart';
import '../../models/rangoli_level.dart';
import 'level_data_helpers.dart';

// -----------------------------------------------------------------------------
// Production palettes
// -----------------------------------------------------------------------------

const int _powderWhite = 0xFFFFF7E8;
const int _turmeric = 0xFFE9A72F;
const int _vermilion = 0xFFC84B31;
const int _magenta = 0xFFD94C8E;
const int _teal = 0xFF20C7C9;
const int _gold = 0xFFF6B73C;
const int _coral = 0xFFF06A4D;
const int _purple = 0xFF4A2B8C;
const int _leafGreen = 0xFF4F8A3C;

/// Master campaign: Levels 81–100.
///
/// Cultural families:
///
/// 81–90
/// Nature / auspicious living motifs
///
/// 91–100
/// Grand ritual geometry and campaign capstones
///
/// Board progression:
///
/// 81–94
/// - 9x9
///
/// 95–100
/// - 10x10
///
/// IMPORTANT:
///
/// Difficulty is gameplay difficulty only.
/// It is not a statement about the cultural traditions represented.
///
/// Several designs in this final band are explicitly adaptations rather
/// than claimed canonical historical floor patterns.
///
/// Levels 99 and 100 are intentionally MODERN COMPOSITES.
///
/// Current paths are deterministic gameplay topology.
///
/// The later Python/vector production pipeline will refine:
/// - lotus curves
/// - fish contours
/// - bird silhouettes
/// - bamboo leaves
/// - peacock forms
/// - tree branches
/// - owl geometry
/// - paddy sheaves
/// - Aipan ornament
/// - Sanjhi stencil detail
/// - Sikku curves around pulli dots
/// - floral Pookkalam regions
///
/// while preserving the same RangoliLevel architecture.
final List<RangoliLevel> levels081To100 = [
  // ===========================================================================
  // FAMILY 9 — NATURE / AUSPICIOUS LIVING MOTIFS
  // ===========================================================================

  // ---------------------------------------------------------------------------
  // LEVEL 81 — LOTUS POND
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 81,
    name: 'Lotus Pond',
    region: 'Mithila / West Bengal',
    style: 'Aripana / Alpana-Inspired Lotus',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,

    dots: LevelDataHelpers.gridDots(rows: 9, columns: 9, padding: 0.08),

    /// A large enclosed pond with eight lotus-like cells.
    ///
    /// Production Python geometry will replace the current polygonal
    /// cells with smooth rice-paste lotus petals.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Pond enclosure.
        LevelDataHelpers.perimeterPath(rows: 9, columns: 9, inset: 1),

        // North-west petal.
        [31, 32, 41, 40],

        // North petal.
        [22, 23, 32, 31],

        // North-east petal.
        [23, 24, 33, 32],

        // East petal.
        [32, 33, 42, 41],

        // South-east petal.
        [41, 42, 51, 50],

        // South petal.
        [50, 51, 60, 59],

        // South-west petal.
        [49, 50, 59, 58],

        // West petal.
        [40, 41, 50, 49],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 7, 8, 9},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 45,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 82 — PAIRED FISH
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 82,
    name: 'Paired Fish',
    region: 'Mithila / West Bengal',
    style: 'Aripana / Alpana-Inspired Fish Motif',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,

    dots: LevelDataHelpers.gridDots(rows: 9, columns: 9, padding: 0.08),

    /// Two mirrored fish-like closed bodies plus open tail details.
    ///
    /// Python will later convert these into smooth figurative outlines.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Left fish.
        [21, 29, 37, 46, 56, 66, 58, 49, 40, 31],

        // Mirrored right fish.
        LevelDataHelpers.mirrorHorizontally(
          sequence: const [21, 29, 37, 46, 56, 66, 58, 49, 40, 31],
          rows: 9,
          columns: 9,
        ),

        // Left tail/detail.
        [21, 11, 20],

        // Right tail/detail.
        LevelDataHelpers.mirrorHorizontally(
          sequence: const [21, 11, 20],
          rows: 9,
          columns: 9,
        ),
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 45,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 83 — SERPENT PAIR
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 83,
    name: 'Serpent Pair',
    region: 'Mithila / Eastern Bihar',
    style: 'Aripana-Inspired Serpent Adaptation',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,

    dots: LevelDataHelpers.gridDots(rows: 9, columns: 9, padding: 0.08),

    /// IMPORTANT:
    ///
    /// The regional serpent vocabulary is tradition-grounded, but this exact
    /// game composition is an adaptation rather than a claimed canonical
    /// floor pattern.
    ///
    /// Python should turn the long paths into smooth paired serpent curves.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Left serpent.
        [2, 12, 22, 32, 42, 52, 62, 72, 80],

        // Right serpent.
        LevelDataHelpers.mirrorHorizontally(
          sequence: const [2, 12, 22, 32, 42, 52, 62, 72, 80],
          rows: 9,
          columns: 9,
        ),

        // Left abstract head ornament.
        [2, 3, 13, 12],

        // Right abstract head ornament.
        LevelDataHelpers.mirrorHorizontally(
          sequence: const [2, 3, 13, 12],
          rows: 9,
          columns: 9,
        ),
      ],
      closedPaths: const {3, 4},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 45,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 84 — TWIN BIRDS
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 84,
    name: 'Twin Birds',
    region: 'Mithila / West Bengal',
    style: 'Aripana / Alpana-Inspired Bird Motif',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,

    dots: LevelDataHelpers.gridDots(rows: 9, columns: 9, padding: 0.08),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Left bird body.
        [20, 29, 39, 49, 58, 66, 57, 47, 38, 28],

        // Right bird body.
        LevelDataHelpers.mirrorHorizontally(
          sequence: const [20, 29, 39, 49, 58, 66, 57, 47, 38, 28],
          rows: 9,
          columns: 9,
        ),

        // Left wing.
        [29, 39, 38, 28],

        // Right wing.
        LevelDataHelpers.mirrorHorizontally(
          sequence: const [29, 39, 38, 28],
          rows: 9,
          columns: 9,
        ),

        // Left tail.
        [57, 65, 73],

        // Right tail.
        LevelDataHelpers.mirrorHorizontally(
          sequence: const [57, 65, 73],
          rows: 9,
          columns: 9,
        ),
      ],
      closedPaths: const {1, 2, 3, 4},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 45,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 85 — BAMBOO GROVE
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 85,
    name: 'Bamboo Grove',
    region: 'Mithila',
    style: 'Aripana-Inspired Bamboo Motif',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,

    dots: LevelDataHelpers.gridDots(rows: 9, columns: 9, padding: 0.08),

    /// Three tall bamboo stalks with repeated leaf branches.
    paths: LevelDataHelpers.pathsFromSequences([
      // Left stalk.
      [3, 12, 21, 30, 39, 48, 57, 66, 75],

      // Center stalk.
      [5, 14, 23, 32, 41, 50, 59, 68, 77],

      // Right stalk.
      [7, 16, 25, 34, 43, 52, 61, 70, 79],

      // Left leaves.
      [21, 11],

      [30, 22],

      [48, 56],

      [57, 67],

      // Center leaves.
      [23, 13],

      [32, 24],

      [50, 58],

      [59, 69],

      // Right leaves.
      [25, 17],

      [34, 26],

      [52, 60],

      [61, 71],
    ]),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 50,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 86 — PEACOCK COURT
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 86,
    name: 'Peacock Court',
    region: 'Mathura–Vrindavan / Rajasthan',
    style: 'Peacock Floor-Art Inspired',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,

    dots: LevelDataHelpers.gridDots(rows: 9, columns: 9, padding: 0.075),

    /// Tradition-grounded adaptation.
    ///
    /// Python will replace this geometric scaffold with a graceful
    /// peacock body and fan-shaped plume while preserving the trace topology.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Court enclosure.
        LevelDataHelpers.perimeterPath(rows: 9, columns: 9, inset: 1),

        // Peacock body.
        [31, 32, 42, 52, 60, 59, 49, 40],

        // Tail/plume rays.
        [40, 30, 20, 10],

        [40, 29, 19],

        [49, 38, 27],

        [49, 48, 47],

        [59, 67, 75],

        [60, 69, 78],

        // Court base.
        [28, 37, 46, 55, 64, 73],
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'peacock_body',
        dotIds: const [31, 32, 42, 52, 60, 59, 49, 40],
        rows: 9,
        columns: 9,
        targetColorValue: _teal,
      ),
    ],

    allowedColorValues: const [_teal, _magenta, _gold, _purple, _coral],

    rewardCoins: 50,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 87 — TREE-OF-LIFE COURT
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 87,
    name: 'Tree-of-Life Court',
    region: 'West Bengal',
    style: 'Bengal-Inspired Tree Court',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 9,

    dots: LevelDataHelpers.gridDots(rows: 10, columns: 9, padding: 0.075),

    /// The exact floor-art composition is a Bengal-inspired adaptation.
    ///
    /// It should not be presented as a canonical named Alpana pattern.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Court.
        LevelDataHelpers.perimeterPath(rows: 9, columns: 9, inset: 1),

        // Crown/canopy.
        [12, 22, 32, 24, 16, 14],

        // Trunk.
        [14, 23, 32, 41, 50, 59, 68, 77],

        // Left branches.
        [32, 21, 11],

        [41, 30, 20],

        [50, 39, 29],

        // Right branches.
        [32, 25, 17],

        [41, 34, 26],

        [50, 43, 35],

        // Roots.
        [68, 76, 84],

        [68, 78, 86],
      ],
      closedPaths: const {1, 2},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 50,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 88 — OWL AND LOTUS
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 88,
    name: 'Owl and Lotus',
    region: 'West Bengal',
    style: 'Lakshmi Puja Alpana-Inspired',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,

    dots: LevelDataHelpers.gridDots(rows: 9, columns: 9, padding: 0.075),

    /// The owl/lotus association is used respectfully as an abstract
    /// geometric composition.
    ///
    /// The exact floor pattern should be labelled inspired/adapted.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Court.
        LevelDataHelpers.perimeterPath(rows: 9, columns: 9, inset: 1),

        // Abstract owl body.
        [31, 32, 42, 51, 60, 59, 49, 40],

        // Left eye/face cell.
        [31, 32, 41, 40],

        // Right eye/face cell.
        [32, 33, 42, 41],

        // Lotus base left.
        [58, 59, 68, 67],

        // Lotus base center.
        [59, 60, 69, 68],

        // Lotus base right.
        [60, 61, 70, 69],

        // Symmetric wing accents.
        [40, 38, 28],

        [42, 44, 36],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 7},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 50,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 89 — PADDY HARVEST WHEEL
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 89,
    name: 'Paddy Harvest Wheel',
    region: 'Odisha',
    style: 'Harvest Jhoti / Muruja-Inspired',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,

    dots: LevelDataHelpers.gridDots(rows: 9, columns: 9, padding: 0.075),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Harvest wheel.
        [23, 33, 43, 51, 59, 49, 39, 31],

        // Eight paddy/ray structures.
        [23, 14, 5],

        [33, 25, 17],

        [43, 44, 45],

        [51, 61, 71],

        [59, 68, 77],

        [49, 57, 65],

        [39, 38, 37],

        [31, 21, 11],

        // Central grain field.
        [40, 41, 50, 49],
      ],
      closedPaths: const {1, 10},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 55,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 90 — GAJALAKSHMI LOTUS COURT
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 90,
    name: 'Gajalakshmi Lotus Court',
    region: 'Mithila',
    style: 'Gajalakshmi-Inspired Lotus Court',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,

    dots: LevelDataHelpers.gridDots(rows: 9, columns: 9, padding: 0.07),

    /// IMPORTANT:
    ///
    /// This is a Mithila-inspired game adaptation.
    /// The exact floor composition is not presented as canonical.
    ///
    /// No literal goddess depiction is used.
    /// Paired outer contours abstract the gaja/elephant presence while
    /// the central lotus remains the visual focus.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Outer court.
        LevelDataHelpers.perimeterPath(rows: 9, columns: 9),

        // Inner court.
        LevelDataHelpers.perimeterPath(rows: 9, columns: 9, inset: 1),

        // Lotus petals.
        [23, 32, 41, 40],

        [33, 42, 41, 32],

        [41, 50, 59, 58],

        [40, 41, 50, 49],

        // Left abstract gaja contour.
        [2, 11, 20, 29, 38, 47, 56],

        // Right abstract gaja contour.
        LevelDataHelpers.mirrorHorizontally(
          sequence: const [2, 11, 20, 29, 38, 47, 56],
          rows: 9,
          columns: 9,
        ),

        // Upper ceremonial axis.
        [5, 14, 23],

        // Lower ceremonial axis.
        [59, 68, 77],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6},
    ),

    materialStyle: RangoliMaterialStyle.ricePaste,

    rewardCoins: 60,
  ),

  // ===========================================================================
  // FAMILY 10 — GRAND RITUAL GEOMETRY & CAPSTONES
  // ===========================================================================

  // ---------------------------------------------------------------------------
  // LEVEL 91 — ASHTADAL GRAND LOTUS
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 91,
    name: 'Ashtadal Grand Lotus',
    region: 'Kumaon / Mithila',
    style: 'Ashtadal Lotus-Inspired',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,

    dots: LevelDataHelpers.gridDots(rows: 9, columns: 9, padding: 0.07),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Ritual enclosure.
        LevelDataHelpers.perimeterPath(rows: 9, columns: 9, inset: 1),

        // Eight petals.
        [22, 23, 32, 31],

        [23, 24, 33, 32],

        [32, 33, 42, 41],

        [41, 42, 51, 50],

        [50, 51, 60, 59],

        [49, 50, 59, 58],

        [40, 41, 50, 49],

        [31, 32, 41, 40],

        // Inner lotus heart.
        [32, 42, 50, 40],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 7, 8, 9, 10},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 60,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 92 — NAV DURGA NINE-DOT CHOWKI
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 92,
    name: 'Nav Durga Nine-Dot Chowki',
    region: 'Kumaon',
    style: 'Nav Durga Aipan Chowki',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,

    dots: LevelDataHelpers.gridDots(rows: 9, columns: 9, padding: 0.07),

    /// Geometric chowki only.
    ///
    /// No deity figures are depicted.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Three nested chowki boundaries.
        LevelDataHelpers.perimeterPath(rows: 9, columns: 9),

        LevelDataHelpers.perimeterPath(rows: 9, columns: 9, inset: 1),

        LevelDataHelpers.perimeterPath(rows: 9, columns: 9, inset: 2),

        // Nine-field structure.
        LevelDataHelpers.rowPath(row: 3, rows: 9, columns: 9),

        LevelDataHelpers.rowPath(row: 4, rows: 9, columns: 9),

        LevelDataHelpers.rowPath(row: 5, rows: 9, columns: 9, reversed: true),

        LevelDataHelpers.columnPath(column: 3, rows: 9, columns: 9),

        LevelDataHelpers.columnPath(column: 4, rows: 9, columns: 9),

        LevelDataHelpers.columnPath(
          column: 5,
          rows: 9,
          columns: 9,
          reversed: true,
        ),

        // Center.
        [32, 33, 42, 41],
      ],
      closedPaths: const {1, 2, 3, 10},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 60,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 93 — SARASWATI CHOWKI GRAND
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 93,
    name: 'Saraswati Chowki Grand',
    region: 'Kumaon',
    style: 'Saraswati Aipan Chowki',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,

    dots: LevelDataHelpers.gridDots(rows: 9, columns: 9, padding: 0.065),

    /// Respectful abstract ritual geometry.
    ///
    /// No deity representation is needed for gameplay.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        ...LevelDataHelpers.concentricPerimeters(rows: 9, columns: 9),

        LevelDataHelpers.mainDiagonal(gridSize: 9),

        LevelDataHelpers.reverseDiagonal(gridSize: 9),

        LevelDataHelpers.rowPath(row: 4, rows: 9, columns: 9),

        LevelDataHelpers.columnPath(column: 4, rows: 9, columns: 9),

        // Central chowki diamond.
        [23, 43, 59, 39],
      ],
      closedPaths: const {1, 2, 3, 4, 9},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 65,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 94 — LAKSHMI AIPAN COURT
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 94,
    name: 'Lakshmi Aipan Court',
    region: 'Kumaon',
    style: 'Lakshmi Aipan-Inspired',
    difficulty: RangoliDifficulty.master,
    gridRows: 9,
    gridColumns: 9,

    dots: LevelDataHelpers.gridDots(rows: 9, columns: 9, padding: 0.065),

    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Main chowki.
        LevelDataHelpers.perimeterPath(rows: 9, columns: 9),

        LevelDataHelpers.perimeterPath(rows: 9, columns: 9, inset: 1),

        // Central lotus.
        [23, 32, 41, 40],

        [33, 42, 41, 32],

        [41, 50, 59, 58],

        [40, 41, 50, 49],

        // Abstract inward Padchinh pairs.
        [74, 66, 58],

        [80, 70, 60],

        [56, 48, 40],

        [62, 52, 42],

        // Ritual axes.
        LevelDataHelpers.mainDiagonal(gridSize: 9),

        LevelDataHelpers.reverseDiagonal(gridSize: 9),
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 65,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 95 — SAPTARISHI CEREMONY GRID
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 95,
    name: 'Saptarishi Ceremony Grid',
    region: 'Kumaon',
    style: 'Aipan-Inspired Ceremony Grid',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 10,

    dots: LevelDataHelpers.gridDots(rows: 10, columns: 10, padding: 0.06),

    /// IMPORTANT:
    ///
    /// This exact named composition is a Kumaon-inspired game adaptation.
    /// It should not be presented as a fully sourced canonical historical
    /// Aipan pattern.
    ///
    /// Seven enclosed cells form the gameplay's seven-point ritual field.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Outer ceremony court.
        LevelDataHelpers.perimeterPath(rows: 10, columns: 10, inset: 1),

        // Seven enclosed fields.
        [23, 24, 34, 33],

        [26, 27, 37, 36],

        [43, 44, 54, 53],

        [46, 47, 57, 56],

        [63, 64, 74, 73],

        [66, 67, 77, 76],

        [45, 46, 56, 55],

        // Diagonal ceremonial structure.
        LevelDataHelpers.mainDiagonal(gridSize: 10),

        LevelDataHelpers.reverseDiagonal(gridSize: 10),
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 7, 8},
    ),

    materialStyle: RangoliMaterialStyle.whiteOnGeru,

    rewardCoins: 70,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 96 — SANJHI PEACOCK MANDALA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 96,
    name: 'Sanjhi Peacock Mandala',
    region: 'Mathura–Vrindavan',
    style: 'Sanjhi-Inspired Peacock Mandala',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 10,

    dots: LevelDataHelpers.gridDots(rows: 10, columns: 10, padding: 0.055),

    /// Stencil-inspired peacock composition.
    ///
    /// Python will later refine the tail into a delicate Sanjhi-style
    /// cut-stencil silhouette.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Outer stencil frames.
        LevelDataHelpers.perimeterPath(rows: 10, columns: 10),

        LevelDataHelpers.perimeterPath(rows: 10, columns: 10, inset: 1),

        // Peacock body.
        [34, 35, 45, 56, 66, 65, 55, 44],

        // Tail fan.
        [44, 33, 22, 11],

        [44, 32, 21],

        [55, 43, 31],

        [65, 74, 83, 92],

        [66, 77, 88, 99],

        [56, 67, 78, 89],

        // Central mandala field.
        [45, 46, 56, 55],
      ],
      closedPaths: const {1, 2, 3, 10},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'sanjhi_peacock_body',
        dotIds: const [34, 35, 45, 56, 66, 65, 55, 44],
        rows: 10,
        columns: 10,
        targetColorValue: _teal,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 2,
        label: 'sanjhi_mandala_center',
        dotIds: const [45, 46, 56, 55],
        rows: 10,
        columns: 10,
        targetColorValue: _gold,
      ),
    ],

    allowedColorValues: const [_teal, _gold, _magenta, _purple, _coral],

    rewardCoins: 70,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 97 — SINGLE-ORBIT SIKKU KNOT
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 97,
    name: 'Single-Orbit Sikku Knot',
    region: 'Tamil Nadu',
    style: 'Sikku Kolam-Inspired',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 10,

    dots: LevelDataHelpers.gridDots(rows: 10, columns: 10, padding: 0.055),

    /// CRITICAL PRODUCTION REQUIREMENT:
    ///
    /// This level contains exactly ONE continuous closed orbit.
    ///
    /// The current dot ordering is only the deterministic control topology
    /// required by the straight-line gameplay engine.
    ///
    /// It must NOT be rendered by Python as a generic snake.
    ///
    /// The production renderer must transform this control sequence into a
    /// genuine smooth sikku/chikku-style orbit weaving around the pulli dots.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        [
          1,
          2,
          3,
          4,
          5,
          6,
          7,
          8,
          9,
          10,

          20,
          19,
          18,
          17,
          16,
          15,
          14,
          13,
          12,

          22,
          23,
          24,
          25,
          26,
          27,
          28,
          29,
          30,

          40,
          39,
          38,
          37,
          36,
          35,
          34,
          33,
          32,

          42,
          43,
          44,
          45,
          46,
          47,
          48,
          49,
          50,

          60,
          59,
          58,
          57,
          56,
          55,
          54,
          53,
          52,

          62,
          63,
          64,
          65,
          66,
          67,
          68,
          69,
          70,

          80,
          79,
          78,
          77,
          76,
          75,
          74,
          73,
          72,

          82,
          83,
          84,
          85,
          86,
          87,
          88,
          89,
          90,

          100,
          99,
          98,
          97,
          96,
          95,
          94,
          93,
          92,
          91,

          81,
          71,
          61,
          51,
          41,
          31,
          21,
          11,
        ],
      ],
      closedPaths: const {1},
    ),

    materialStyle: RangoliMaterialStyle.riceFlour,

    rewardCoins: 75,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 98 — GRAND ONAM FLORAL RINGS
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 98,
    name: 'Grand Onam Floral Rings',
    region: 'Kerala',
    style: 'Grand Onam Pookkalam',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 10,

    dots: LevelDataHelpers.gridDots(rows: 10, columns: 10, padding: 0.05),

    /// Pookkalam Master-level capstone.
    ///
    /// Production artwork should show actual flower-petal material
    /// arranged into rich concentric bands.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Five floral bands.
        ...LevelDataHelpers.concentricPerimeters(rows: 10, columns: 10),

        // Four central floral cells.
        [34, 35, 45, 44],

        [36, 37, 47, 46],

        [54, 55, 65, 64],

        [56, 57, 67, 66],

        // Heart.
        [45, 46, 56, 55],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 7, 8, 9, 10},
    ),

    materialStyle: RangoliMaterialStyle.flowerPetals,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'onam_center',
        dotIds: const [45, 46, 56, 55],
        rows: 10,
        columns: 10,
        targetColorValue: _gold,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 2,
        label: 'onam_north_west',
        dotIds: const [34, 35, 45, 44],
        rows: 10,
        columns: 10,
        targetColorValue: _turmeric,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 3,
        label: 'onam_north_east',
        dotIds: const [36, 37, 47, 46],
        rows: 10,
        columns: 10,
        targetColorValue: _coral,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 4,
        label: 'onam_south_west',
        dotIds: const [54, 55, 65, 64],
        rows: 10,
        columns: 10,
        targetColorValue: _magenta,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 5,
        label: 'onam_south_east',
        dotIds: const [56, 57, 67, 66],
        rows: 10,
        columns: 10,
        targetColorValue: _leafGreen,
      ),
    ],

    allowedColorValues: const [
      _powderWhite,
      _gold,
      _turmeric,
      _coral,
      _magenta,
      _leafGreen,
      _purple,
    ],

    rewardCoins: 80,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 99 — REGIONAL HERITAGE MANDALA
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 99,
    name: 'Regional Heritage Mandala',
    region: 'Modern Indian Composite',
    style: 'Modern Composite Heritage Rangoli',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 10,

    dots: LevelDataHelpers.gridDots(rows: 10, columns: 10, padding: 0.05),

    /// EXPLICIT MODERN COMPOSITE.
    ///
    /// This level intentionally combines geometric ideas inspired by
    /// multiple Indian floor-art traditions.
    ///
    /// It must NOT be described as:
    /// - ancient
    /// - canonical
    /// - one traditional national Rangoli
    ///
    /// The goal is a respectful modern campaign synthesis.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // Five framing layers.
        ...LevelDataHelpers.concentricPerimeters(rows: 10, columns: 10),

        // Four central petal fields.
        [34, 35, 45, 44],

        [36, 37, 47, 46],

        [54, 55, 65, 64],

        [56, 57, 67, 66],

        // Central heart.
        [45, 46, 56, 55],

        // Cross-cultural geometric axes.
        LevelDataHelpers.mainDiagonal(gridSize: 10),

        LevelDataHelpers.reverseDiagonal(gridSize: 10),

        LevelDataHelpers.rowPath(row: 4, rows: 10, columns: 10),

        LevelDataHelpers.rowPath(row: 5, rows: 10, columns: 10, reversed: true),

        LevelDataHelpers.columnPath(column: 4, rows: 10, columns: 10),

        LevelDataHelpers.columnPath(
          column: 5,
          rows: 10,
          columns: 10,
          reversed: true,
        ),
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 7, 8, 9, 10},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'heritage_center',
        dotIds: const [45, 46, 56, 55],
        rows: 10,
        columns: 10,
        targetColorValue: _gold,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 2,
        label: 'heritage_north_west',
        dotIds: const [34, 35, 45, 44],
        rows: 10,
        columns: 10,
        targetColorValue: _magenta,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 3,
        label: 'heritage_north_east',
        dotIds: const [36, 37, 47, 46],
        rows: 10,
        columns: 10,
        targetColorValue: _teal,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 4,
        label: 'heritage_south_west',
        dotIds: const [54, 55, 65, 64],
        rows: 10,
        columns: 10,
        targetColorValue: _coral,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 5,
        label: 'heritage_south_east',
        dotIds: const [56, 57, 67, 66],
        rows: 10,
        columns: 10,
        targetColorValue: _purple,
      ),
    ],

    allowedColorValues: const [
      _gold,
      _magenta,
      _teal,
      _coral,
      _purple,
      _turmeric,
      _vermilion,
    ],

    rewardCoins: 90,
  ),

  // ---------------------------------------------------------------------------
  // LEVEL 100 — BHARAT THRESHOLD MASTERPIECE
  // ---------------------------------------------------------------------------
  RangoliLevel(
    id: 100,
    name: 'Bharat Threshold Masterpiece',
    region: 'Modern Indian Composite',
    style: 'Modern Composite Threshold Rangoli',
    difficulty: RangoliDifficulty.master,
    gridRows: 10,
    gridColumns: 10,

    dots: LevelDataHelpers.gridDots(rows: 10, columns: 10, padding: 0.045),

    /// FINAL CAMPAIGN LEVEL.
    ///
    /// EXPLICIT MODERN COMPOSITE.
    ///
    /// This design celebrates the player's journey through several
    /// regionally distinct Indian floor-art traditions.
    ///
    /// It must NOT be described as:
    ///
    /// - an ancient national Rangoli
    /// - a canonical Bharat pattern
    /// - one historically universal Indian tradition
    ///
    /// It is a new RangRekha game composition.
    ///
    /// It deliberately avoids unrelated sacred symbols and literal
    /// deity imagery.
    paths: LevelDataHelpers.pathsFromSequences(
      [
        // ---------------------------------------------------------------------
        // 1–5: grand threshold frames.
        // ---------------------------------------------------------------------
        ...LevelDataHelpers.concentricPerimeters(rows: 10, columns: 10),

        // ---------------------------------------------------------------------
        // 6–9: central four-petal celebration geometry.
        // ---------------------------------------------------------------------
        [34, 35, 45, 44],

        [36, 37, 47, 46],

        [54, 55, 65, 64],

        [56, 57, 67, 66],

        // ---------------------------------------------------------------------
        // 10: center.
        // ---------------------------------------------------------------------
        [45, 46, 56, 55],

        // ---------------------------------------------------------------------
        // 11–12: grand diagonal symmetry.
        // ---------------------------------------------------------------------
        LevelDataHelpers.mainDiagonal(gridSize: 10),

        LevelDataHelpers.reverseDiagonal(gridSize: 10),

        // ---------------------------------------------------------------------
        // 13–14: horizontal center bands.
        // ---------------------------------------------------------------------
        LevelDataHelpers.rowPath(row: 4, rows: 10, columns: 10),

        LevelDataHelpers.rowPath(row: 5, rows: 10, columns: 10, reversed: true),

        // ---------------------------------------------------------------------
        // 15–16: vertical center bands.
        // ---------------------------------------------------------------------
        LevelDataHelpers.columnPath(column: 4, rows: 10, columns: 10),

        LevelDataHelpers.columnPath(
          column: 5,
          rows: 10,
          columns: 10,
          reversed: true,
        ),

        // ---------------------------------------------------------------------
        // 17–20: four threshold-direction structures.
        // ---------------------------------------------------------------------
        [5, 15, 25, 35, 45],

        [6, 16, 26, 36, 46],

        [55, 65, 75, 85, 95],

        [56, 66, 76, 86, 96],
      ],
      closedPaths: const {1, 2, 3, 4, 5, 6, 7, 8, 9, 10},
    ),

    materialStyle: RangoliMaterialStyle.coloredPowder,

    fillRegions: [
      LevelDataHelpers.gridPolygonFillRegion(
        id: 1,
        label: 'bharat_center',
        dotIds: const [45, 46, 56, 55],
        rows: 10,
        columns: 10,
        targetColorValue: _gold,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 2,
        label: 'bharat_north_west',
        dotIds: const [34, 35, 45, 44],
        rows: 10,
        columns: 10,
        targetColorValue: _magenta,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 3,
        label: 'bharat_north_east',
        dotIds: const [36, 37, 47, 46],
        rows: 10,
        columns: 10,
        targetColorValue: _teal,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 4,
        label: 'bharat_south_west',
        dotIds: const [54, 55, 65, 64],
        rows: 10,
        columns: 10,
        targetColorValue: _coral,
      ),

      LevelDataHelpers.gridPolygonFillRegion(
        id: 5,
        label: 'bharat_south_east',
        dotIds: const [56, 57, 67, 66],
        rows: 10,
        columns: 10,
        targetColorValue: _purple,
      ),
    ],

    allowedColorValues: const [
      _gold,
      _magenta,
      _teal,
      _coral,
      _purple,
      _turmeric,
      _vermilion,
    ],

    rewardCoins: 100,
  ),
];
