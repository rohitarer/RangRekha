import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';

import '../../models/rangoli_fill_region.dart';
import '../controllers/coloring_controller.dart';

/// Called after the player attempts to fill this region.
///
/// The board can use this later for:
/// - haptics
/// - sound
/// - powder effects
/// - mistake feedback
/// - completion checks
typedef RangoliFillResultCallback =
    void Function(RangoliFillRegion region, ColoringFillResult result);

/// Flame component representing one interactive Rangoli fill region.
///
/// One component = one [RangoliFillRegion].
///
/// The region:
/// - renders the color currently applied by [ColoringController]
/// - performs precise polygon hit testing
/// - supports holes using even-odd path filling
/// - can be enabled only after the drawing phase is complete
///
/// Important:
///
/// This component does NOT decide what the correct color is.
/// That responsibility belongs to:
///
/// [RangoliFillRegion.targetColorValue]
///
/// and runtime correctness is handled by [ColoringController].
class RangoliFillComponent extends PositionComponent with TapCallbacks {
  RangoliFillComponent({
    required this.region,
    required this.coloringController,
    required Vector2 boardSize,
    this.onFillResult,
    this.interactionEnabled = false,
    int priority = -20,
  }) : super(size: Vector2(boardSize.x, boardSize.y), priority: priority);

  /// Canonical geometry for this region.
  final RangoliFillRegion region;

  /// Runtime coloring state.
  final ColoringController coloringController;

  /// Optional feedback callback.
  final RangoliFillResultCallback? onFillResult;

  Path? _cachedRegionPath;

  double? _cachedWidth;
  double? _cachedHeight;

  // ---------------------------------------------------------------------------
  // INTERACTION STATE
  // ---------------------------------------------------------------------------

  /// Whether the player can currently tap this region.
  ///
  /// During the drawing phase this should remain false.
  ///
  /// Once all drawing paths are complete, the board can enable every
  /// fill-region component.
  bool interactionEnabled;

  // ---------------------------------------------------------------------------
  // RENDERING
  // ---------------------------------------------------------------------------

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final colorValue = coloringController.colorForRegion(region.id);

    // Unfilled regions remain transparent.
    //
    // Their boundary is normally already represented by completed
    // Rangoli strokes, so we do not draw another outline here.
    if (colorValue == null) {
      return;
    }

    final path = _regionPath();

    final paint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true
      ..color = Color(colorValue).withValues(alpha: _fillOpacity);

    canvas.drawPath(path, paint);
  }

  // ---------------------------------------------------------------------------
  // TAP HANDLING
  // ---------------------------------------------------------------------------

  @override
  void onTapUp(TapUpEvent event) {
    if (!interactionEnabled) {
      return;
    }

    final result = coloringController.fillRegion(region.id);

    onFillResult?.call(region, result);
  }

  /// Flame normally performs rectangular hit testing for a
  /// [PositionComponent].
  ///
  /// Fill regions are not rectangles, so we override this and test against
  /// the real polygon geometry instead.
  ///
  /// Holes are automatically excluded because [_regionPath] uses
  /// [PathFillType.evenOdd].
  @override
  bool containsLocalPoint(Vector2 point) {
    if (!interactionEnabled) {
      return false;
    }

    if (!super.containsLocalPoint(point)) {
      return false;
    }

    final path = _regionPath();

    return path.contains(Offset(point.x, point.y));
  }

  // ---------------------------------------------------------------------------
  // BOARD SIZE
  // ---------------------------------------------------------------------------

  /// Updates this region when the board changes dimensions.
  ///
  /// The canonical geometry stays normalized from 0.0 to 1.0, so only the
  /// rendered path cache needs to be rebuilt.
  void setBoardSize(Vector2 boardSize) {
    if (size.x == boardSize.x && size.y == boardSize.y) {
      return;
    }

    size = Vector2(boardSize.x, boardSize.y);

    _invalidatePathCache();
  }

  // ---------------------------------------------------------------------------
  // REGION STATE HELPERS
  // ---------------------------------------------------------------------------

  bool get isFilled {
    return coloringController.isRegionFilled(region.id);
  }

  bool get isCorrect {
    return coloringController.isRegionCorrect(region.id);
  }

  bool get isIncorrect {
    return coloringController.isRegionIncorrect(region.id);
  }

  int? get appliedColorValue {
    return coloringController.colorForRegion(region.id);
  }

  // ---------------------------------------------------------------------------
  // MATERIAL RENDERING
  // ---------------------------------------------------------------------------

  /// Current basic renderer intentionally uses subtle transparency.
  ///
  /// Later, when the Python production-design pipeline is ready, this
  /// component can be expanded with material-specific rendering:
  ///
  /// coloredPowder:
  /// - pigment grain
  /// - small edge scatter
  ///
  /// riceFlour / ricePaste:
  /// - predominantly white
  /// - slightly uneven handmade edge
  ///
  /// flowerPetals:
  /// - denser organic texture
  ///
  /// whiteOnGeru:
  /// - opaque white treatment against a geru/red board
  ///
  /// Geometry does not need to change when those visual effects are added.
  double get _fillOpacity {
    switch (coloringController.materialStyle) {
      case RangoliMaterialStyle.coloredPowder:
        return 0.90;

      case RangoliMaterialStyle.riceFlour:
        return 0.92;

      case RangoliMaterialStyle.ricePaste:
        return 0.94;

      case RangoliMaterialStyle.flowerPetals:
        return 0.96;

      case RangoliMaterialStyle.whiteOnGeru:
        return 0.95;
    }
  }

  // ---------------------------------------------------------------------------
  // PATH GEOMETRY
  // ---------------------------------------------------------------------------

  Path _regionPath() {
    final currentWidth = size.x;
    final currentHeight = size.y;

    final cachedPath = _cachedRegionPath;

    if (cachedPath != null &&
        _cachedWidth == currentWidth &&
        _cachedHeight == currentHeight) {
      return cachedPath;
    }

    final canvasSize = Size(currentWidth, currentHeight);

    final path = Path()..fillType = PathFillType.evenOdd;

    final outerPoints = region.outerBoundaryForSize(canvasSize);

    if (outerPoints.length >= 3) {
      path.addPolygon(outerPoints, true);
    }

    for (final hole in region.holesForSize(canvasSize)) {
      if (hole.length < 3) {
        continue;
      }

      path.addPolygon(hole, true);
    }

    _cachedRegionPath = path;
    _cachedWidth = currentWidth;
    _cachedHeight = currentHeight;

    return path;
  }

  void _invalidatePathCache() {
    _cachedRegionPath = null;
    _cachedWidth = null;
    _cachedHeight = null;
  }
}
