import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';

import '../../core/constants/game_constants.dart';
import '../../models/rangoli_fill_region.dart';
import '../../models/rangoli_level.dart';
import '../controllers/coloring_controller.dart';
import '../controllers/drawing_controller.dart';
import '../effects/celebration_effect.dart';
import '../effects/completion_effect.dart';
import '../effects/powder_effect.dart';
import '../systems/path_validation_system.dart';
import 'dot_component.dart';
import 'rangoli_fill_component.dart';
import 'stroke_component.dart';

typedef RangoliDotSnappedCallback = void Function(int dotId);

typedef RangoliStrokeFinishedCallback =
    void Function(PathValidationResult result);

typedef RangoliLevelCompletedCallback = void Function();

/// Current gameplay phase shown by the board.
enum RangoliBoardPhase { drawing, coloring, complete }

/// Main playable Flame board for one Rangoli level.
///
/// Responsibilities:
/// - render the Rangoli drawing surface
/// - create and synchronize dot components
/// - render the active finger stroke
/// - render successfully completed strokes
/// - render and hit-test colorable Rangoli regions
/// - transition from drawing into coloring
/// - translate Flame drag events into DrawingController calls
/// - display difficulty-based automatic dot guidance
/// - display snap powder effects
/// - display path completion effects
/// - display coloring feedback
/// - display full-level celebration only after required coloring is complete
///
/// Game rules remain inside:
/// - DrawingController
/// - ColoringController
/// - ValidationController
/// - PathValidationSystem
class RangoliBoard extends PositionComponent with DragCallbacks {
  RangoliBoard({
    required this.level,
    required this.drawingController,
    required Size boardSize,
    Vector2? position,
    ColoringController? coloringController,
    this.onDotSnapped,
    this.onStrokeFinished,
    this.onFillResult,
    this.onLevelCompleted,
  }) : assert(
         coloringController == null || coloringController.level.id == level.id,
       ),
       _coloringController =
           coloringController ?? ColoringController(level: level),
       _ownsColoringController = coloringController == null,
       super(
         position: position ?? Vector2.zero(),
         size: Vector2(boardSize.width, boardSize.height),
         anchor: Anchor.topLeft,
       );

  final RangoliLevel level;

  final DrawingController drawingController;

  final ColoringController _coloringController;

  final bool _ownsColoringController;

  final RangoliDotSnappedCallback? onDotSnapped;

  final RangoliStrokeFinishedCallback? onStrokeFinished;

  final RangoliFillResultCallback? onFillResult;

  final RangoliLevelCompletedCallback? onLevelCompleted;

  final Map<int, RangoliFillComponent> _fillComponents =
      <int, RangoliFillComponent>{};

  final Map<int, DotComponent> _dotComponents = <int, DotComponent>{};

  final Map<int, StrokeComponent> _completedStrokeComponents =
      <int, StrokeComponent>{};

  /// Explicit player-requested hint dots.
  ///
  /// These are intentionally separate from automatic
  /// difficulty guidance. A rewarded hint should still work
  /// even on Master levels.
  final Set<int> _hintDotIds = <int>{};

  StrokeComponent? _activeStrokeComponent;

  int? _activePointerId;

  bool _completionNotified = false;

  static const Color _boardColor = Color(0xFFFFF7E8);

  static const Color _boardSurface = Color(0xFFFFFDFC);

  static const Color _purple = Color(0xFF4A2B8C);

  static const Color _magenta = Color(0xFFD94C8E);

  static const Color _gold = Color(0xFFF6B73C);

  static const Color _guideColor = Color(0xFFE8DCCB);

  Size get boardSize => Size(size.x, size.y);

  StrokeComponent? get activeStrokeComponent => _activeStrokeComponent;

  Map<int, DotComponent> get dotComponents =>
      Map<int, DotComponent>.unmodifiable(_dotComponents);

  Map<int, RangoliFillComponent> get fillComponents =>
      Map<int, RangoliFillComponent>.unmodifiable(_fillComponents);

  ColoringController get coloringController => _coloringController;

  bool get isDrawing => drawingController.isDrawing;

  RangoliBoardPhase get phase {
    if (!drawingController.isLevelComplete) {
      return RangoliBoardPhase.drawing;
    }

    if (level.requiresColoring && !_coloringController.isComplete) {
      return RangoliBoardPhase.coloring;
    }

    return RangoliBoardPhase.complete;
  }

  bool get isColoring => phase == RangoliBoardPhase.coloring;

  bool get isComplete => phase == RangoliBoardPhase.complete;

  GameplayGuidance get gameplayGuidance =>
      GameConstants.guidanceForLevel(level.id);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    await _createFillRegions();

    await _createActiveStroke();

    await _createDots();

    _syncFromController();

    _syncColoringFromController();
  }

  @override
  void onMount() {
    super.onMount();

    drawingController.addListener(_syncFromController);

    _coloringController.addListener(_syncColoringFromController);

    _syncFromController();

    _syncColoringFromController();
  }

  @override
  void onRemove() {
    drawingController.removeListener(_syncFromController);

    _coloringController.removeListener(_syncColoringFromController);

    if (drawingController.isDrawing) {
      drawingController.cancelStroke();
    }

    _activePointerId = null;

    if (_ownsColoringController) {
      _coloringController.dispose();
    }

    super.onRemove();
  }

  Future<void> _createFillRegions() async {
    if (level.fillRegions.isEmpty) {
      return;
    }

    final components = <RangoliFillComponent>[];

    final componentBoardSize = Vector2(size.x, size.y);

    for (final region in level.fillRegions) {
      final component = RangoliFillComponent(
        region: region,
        coloringController: _coloringController,
        boardSize: componentBoardSize,
        interactionEnabled: false,
        priority: 10,
        onFillResult: _handleFillResult,
      );

      _fillComponents[region.id] = component;

      components.add(component);
    }

    await addAll(components);
  }

  Future<void> _createActiveStroke() async {
    final stroke = StrokeComponent(
      boardSize: boardSize,
      initialState: RangoliStrokeVisualState.active,
      strokeWidth: 5.0,
    );

    stroke.priority = 30;

    _activeStrokeComponent = stroke;

    await add(stroke);
  }

  Future<void> _createDots() async {
    final components = <DotComponent>[];

    for (final dot in level.dots) {
      final point = dot.toOffset(boardSize);

      final component = DotComponent(
        dotId: dot.id,
        position: Vector2(point.dx, point.dy),
        baseRadius: _dotRadiusForBoard(),
        isAnchor: dot.isAnchor,
      );

      component.priority = 40;

      _dotComponents[dot.id] = component;

      components.add(component);
    }

    await addAll(components);
  }

  double _dotRadiusForBoard() {
    final shortestSide = size.x < size.y ? size.x : size.y;

    final radius = shortestSide * 0.014;

    return radius.clamp(3.5, 6.5).toDouble();
  }

  @override
  void render(Canvas canvas) {
    _drawBoardBackground(canvas);

    _drawSubtleGuides(canvas);

    super.render(canvas);
  }

  void _drawBoardBackground(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);

    final radius = Radius.circular(
      (size.x * 0.055).clamp(18.0, 32.0).toDouble(),
    );

    final rRect = RRect.fromRectAndRadius(rect, radius);

    final shadowPath = Path()..addRRect(rRect);

    canvas.drawShadow(shadowPath, const Color(0x33000000), 8, false);

    final backgroundPaint = Paint()
      ..color = _boardSurface
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawRRect(rRect, backgroundPaint);

    final innerRect = rect.deflate(4);

    if (innerRect.width > 0 && innerRect.height > 0) {
      final innerRadius = Radius.circular(
        (radius.x - 4).clamp(1.0, radius.x).toDouble(),
      );

      final innerPaint = Paint()
        ..color = _boardColor
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;

      canvas.drawRRect(
        RRect.fromRectAndRadius(innerRect, innerRadius),
        innerPaint,
      );
    }

    final borderPaint = Paint()
      ..color = _withOpacity(_purple, 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..isAntiAlias = true;

    canvas.drawRRect(rRect, borderPaint);
  }

  /// Very subtle structural board guides.
  ///
  /// These are not path hints. They only help players understand
  /// the board grid and remain intentionally faint.
  void _drawSubtleGuides(Canvas canvas) {
    if (level.gridRows < 2 || level.gridColumns < 2) {
      return;
    }

    final paint = Paint()
      ..color = _withOpacity(_guideColor, 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..isAntiAlias = true;

    for (var column = 1; column < level.gridColumns; column++) {
      final x = size.x * (column / level.gridColumns);

      canvas.drawLine(Offset(x, 0), Offset(x, size.y), paint);
    }

    for (var row = 1; row < level.gridRows; row++) {
      final y = size.y * (row / level.gridRows);

      canvas.drawLine(Offset(0, y), Offset(size.x, y), paint);
    }
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);

    if (_activePointerId != null || drawingController.isLevelComplete) {
      return;
    }

    final local = event.localPosition;

    final started = drawingController.startStroke(
      touchPoint: Offset(local.x, local.y),
      boardSize: boardSize,
    );

    if (!started) {
      return;
    }

    _activePointerId = event.pointerId;

    final dotId = drawingController.lastSnappedDotId;

    if (dotId != null) {
      _handleDotSnapped(dotId);
    }

    event.handled = true;

    _syncFromController();
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (_activePointerId != event.pointerId || !drawingController.isDrawing) {
      return;
    }

    final beforeDotId = drawingController.lastSnappedDotId;

    final local = event.localEndPosition;

    drawingController.updateStroke(
      touchPoint: Offset(local.x, local.y),
      boardSize: boardSize,
    );

    final afterDotId = drawingController.lastSnappedDotId;

    if (afterDotId != null && afterDotId != beforeDotId) {
      _handleDotSnapped(afterDotId);
    }

    event.handled = true;

    _syncFromController();
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);

    if (_activePointerId != event.pointerId) {
      return;
    }

    _activePointerId = null;

    if (!drawingController.isDrawing) {
      return;
    }

    final result = drawingController.finishStroke(boardSize: boardSize);

    event.handled = true;

    _syncFromController();

    if (result.isValid) {
      _showPathCompletionEffect(result);
    }

    onStrokeFinished?.call(result);

    if (result.isValid && drawingController.isLevelComplete) {
      _syncColoringFromController();

      _notifyOverallCompletionIfReady();
    }
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);

    if (_activePointerId != event.pointerId) {
      return;
    }

    _activePointerId = null;

    drawingController.cancelStroke();

    event.handled = true;

    _syncFromController();
  }

  /// Called whenever the player successfully reaches a dot.
  ///
  /// Visual effect stays inside the board.
  /// Audio/haptics stay outside through [onDotSnapped].
  void _handleDotSnapped(int dotId) {
    _showPowderAtDot(dotId);

    onDotSnapped?.call(dotId);
  }

  /// Small powder burst when snapping onto a valid dot.
  void _showPowderAtDot(int dotId) {
    final dot = level.dotById(dotId);

    if (dot == null) {
      return;
    }

    final point = dot.toOffset(boardSize);

    final effect = PowderEffect(
      position: Vector2(point.dx, point.dy),
      color: _magenta,
      particleCount: 14,
      spreadRadius: _powderRadius(),
      duration: 0.52,
    );

    effect.priority = 60;

    add(effect);
  }

  /// Shows feedback around the center of a successfully
  /// completed Rangoli path.
  void _showPathCompletionEffect(PathValidationResult result) {
    final pathId = result.matchedPathId;

    if (pathId == null) {
      return;
    }

    final stroke = drawingController.completedStrokeForPath(pathId);

    if (stroke == null || stroke.points.isEmpty) {
      return;
    }

    final center = _centerOfPoints(stroke.points);

    final effect = CompletionEffect(
      position: Vector2(center.dx, center.dy),
      color: _purple,
      duration: 0.72,
      maxRadius: _completionRadius(),
      sparkleCount: 10,
    );

    effect.priority = 70;

    add(effect);
  }

  /// Called after one color-region fill attempt.
  ///
  /// The controller already owns correctness and mistake state.
  /// The board owns only visual feedback and overall completion.
  void _handleFillResult(RangoliFillRegion region, ColoringFillResult result) {
    if (result == ColoringFillResult.correct) {
      _showFillCompletionEffect(region);
    }

    onFillResult?.call(region, result);

    _syncColoringFromController();

    _notifyOverallCompletionIfReady();
  }

  /// Small completion pulse at the center of a correctly
  /// colored region.
  void _showFillCompletionEffect(RangoliFillRegion region) {
    final points = region.outerBoundaryForSize(boardSize);

    if (points.isEmpty) {
      return;
    }

    final center = _centerOfPoints(points);

    final effect = CompletionEffect(
      position: Vector2(center.dx, center.dy),
      color: Color(region.targetColorValue),
      duration: 0.56,
      maxRadius: (_completionRadius() * 0.72).clamp(20.0, 44.0).toDouble(),
      sparkleCount: 7,
    );

    effect.priority = 70;

    add(effect);
  }

  /// Finishes the level only after:
  ///
  /// 1. all required drawing paths are complete, and
  /// 2. all required color regions are correct.
  ///
  /// Legacy drawing-only levels still complete immediately
  /// after their final valid path.
  void _notifyOverallCompletionIfReady() {
    if (_completionNotified || !_isOverallComplete) {
      return;
    }

    _completionNotified = true;

    _syncFillInteractionState();

    _showLevelCelebration();

    onLevelCompleted?.call();
  }

  bool get _isOverallComplete {
    if (!drawingController.isLevelComplete) {
      return false;
    }

    if (!level.requiresColoring) {
      return true;
    }

    return _coloringController.isComplete;
  }

  /// Full-board celebration after the entire level
  /// has been completed.
  void _showLevelCelebration() {
    final shortestSide = size.x < size.y ? size.x : size.y;

    final celebration = CelebrationEffect(
      position: Vector2(size.x / 2, size.y / 2),
      duration: 1.8,
      radius: (shortestSide * 0.38).clamp(80.0, 160.0).toDouble(),
      particleCount: 42,
    );

    celebration.priority = 100;

    add(celebration);

    final powder = PowderEffect(
      position: Vector2(size.x / 2, size.y / 2),
      color: _gold,
      particleCount: 30,
      spreadRadius: (shortestSide * 0.20).clamp(40.0, 90.0).toDouble(),
      duration: 0.9,
    );

    powder.priority = 95;

    add(powder);
  }

  double _powderRadius() {
    final shortestSide = size.x < size.y ? size.x : size.y;

    return (shortestSide * 0.08).clamp(22.0, 38.0).toDouble();
  }

  double _completionRadius() {
    final shortestSide = size.x < size.y ? size.x : size.y;

    return (shortestSide * 0.12).clamp(34.0, 54.0).toDouble();
  }

  Offset _centerOfPoints(List<Offset> points) {
    if (points.isEmpty) {
      return Offset(size.x / 2, size.y / 2);
    }

    var minimumX = points.first.dx;

    var maximumX = points.first.dx;

    var minimumY = points.first.dy;

    var maximumY = points.first.dy;

    for (final point in points.skip(1)) {
      if (point.dx < minimumX) {
        minimumX = point.dx;
      }

      if (point.dx > maximumX) {
        maximumX = point.dx;
      }

      if (point.dy < minimumY) {
        minimumY = point.dy;
      }

      if (point.dy > maximumY) {
        maximumY = point.dy;
      }
    }

    return Offset((minimumX + maximumX) / 2, (minimumY + maximumY) / 2);
  }

  // ---------------------------------------------------------------------------
  // Explicit hints
  // ---------------------------------------------------------------------------

  /// Shows a temporary explicit hint on selected board dots.
  ///
  /// Explicit hints ignore automatic difficulty restrictions.
  /// Therefore rewarded hints still work on Hard and Master.
  void showHint(Iterable<int> dotIds) {
    _hintDotIds
      ..clear()
      ..addAll(dotIds.where(_dotComponents.containsKey));

    _syncDotStates();
  }

  void showNextPathHint() {
    showHint(drawingController.nextHintDotIds);
  }

  void clearHint() {
    if (_hintDotIds.isEmpty) {
      return;
    }

    _hintDotIds.clear();

    _syncDotStates();
  }

  /// Cancels only the active finger stroke.
  void cancelCurrentStroke() {
    _activePointerId = null;

    drawingController.cancelStroke();

    _syncFromController();
  }

  /// Completely resets the board and current level attempt.
  void restartLevel() {
    _activePointerId = null;

    _hintDotIds.clear();

    _completionNotified = false;

    drawingController.restartLevel();

    _coloringController.resetColoring();

    _removeTemporaryEffects();

    _syncFromController();

    _syncColoringFromController();
  }

  /// Removes any effects still running when Replay is pressed.
  void _removeTemporaryEffects() {
    final effects = children
        .where(
          (component) =>
              component is PowderEffect ||
              component is CompletionEffect ||
              component is CelebrationEffect,
        )
        .toList();

    for (final effect in effects) {
      effect.removeFromParent();
    }
  }

  // ---------------------------------------------------------------------------
  // Controller synchronization
  // ---------------------------------------------------------------------------

  void _syncFromController() {
    if (!isLoaded) {
      return;
    }

    _syncActiveStroke();

    _syncCompletedStrokes();

    _syncDotStates();

    _syncFillInteractionState();

    if (!drawingController.isLevelComplete) {
      _completionNotified = false;
    }
  }

  void _syncColoringFromController() {
    if (!isLoaded) {
      return;
    }

    _syncFillComponents();

    _syncFillInteractionState();

    if (!_isOverallComplete) {
      _completionNotified = false;
    }
  }

  void _syncFillComponents() {
    if (_fillComponents.isEmpty) {
      return;
    }

    final currentBoardSize = Vector2(size.x, size.y);

    for (final component in _fillComponents.values) {
      component.setBoardSize(currentBoardSize);
    }
  }

  void _syncFillInteractionState() {
    if (_fillComponents.isEmpty) {
      return;
    }

    final enabled =
        drawingController.isLevelComplete &&
        level.requiresColoring &&
        !_coloringController.isComplete;

    for (final component in _fillComponents.values) {
      component.interactionEnabled = enabled;
    }
  }

  void _syncActiveStroke() {
    final active = _activeStrokeComponent;

    if (active == null) {
      return;
    }

    active.setBoardSize(boardSize);

    if (!drawingController.isDrawing) {
      active.clearPoints();

      return;
    }

    active.setPoints(drawingController.currentStrokePoints);
  }

  void _syncCompletedStrokes() {
    final validPathIds = drawingController.completedStrokes
        .map((stroke) => stroke.pathId)
        .toSet();

    final obsoleteIds = _completedStrokeComponents.keys
        .where((id) => !validPathIds.contains(id))
        .toList();

    for (final id in obsoleteIds) {
      final component = _completedStrokeComponents.remove(id);

      component?.removeFromParent();
    }

    for (final stroke in drawingController.completedStrokes) {
      final existing = _completedStrokeComponents[stroke.pathId];

      if (existing != null) {
        existing
          ..setBoardSize(boardSize)
          ..setPoints(stroke.points)
          ..setClosed(stroke.isClosed);

        continue;
      }

      final component = StrokeComponent(
        boardSize: boardSize,
        points: stroke.points,
        initialState: RangoliStrokeVisualState.completed,
        isClosed: stroke.isClosed,
        strokeWidth: 5.5,
      );

      component.priority = 20;

      _completedStrokeComponents[stroke.pathId] = component;

      add(component);
    }
  }

  // ---------------------------------------------------------------------------
  // Difficulty-based automatic guidance
  // ---------------------------------------------------------------------------

  /// Returns the subset of controller-approved dots that should
  /// actually be highlighted automatically for this difficulty.
  ///
  /// The DrawingController still owns what is legally drawable.
  /// This method changes only what the player can SEE as guidance.
  ///
  /// Beginner:
  /// - starting dots visible
  /// - next dots visible while drawing
  ///
  /// Easy:
  /// - starting dots visible
  /// - next dots visible while drawing
  ///
  /// Medium:
  /// - starting dots visible
  /// - no next-dot assistance
  ///
  /// Hard:
  /// - only minimal starting guidance
  /// - no next-dot assistance
  ///
  /// Master:
  /// - no automatic guidance
  Set<int> _automaticGuidanceDotIds(Iterable<int> allowedDotIds) {
    if (drawingController.isLevelComplete) {
      return <int>{};
    }

    final allowed = allowedDotIds.toSet();

    if (allowed.isEmpty) {
      return <int>{};
    }

    // While the finger is drawing, only Beginner and Easy
    // automatically reveal legal next dots.
    if (drawingController.isDrawing) {
      if (!GameConstants.showAutomaticNextDotGuidance(level.id)) {
        return <int>{};
      }

      return allowed;
    }

    // Before drawing starts, Master shows no automatic starts.
    if (!GameConstants.showAutomaticStartGuidance(level.id)) {
      return <int>{};
    }

    // Hard uses only minimal starting guidance.
    if (gameplayGuidance == GameplayGuidance.minimal) {
      return _minimalStartGuidance(allowed);
    }

    // Beginner, Easy and Medium may show the available
    // starting positions.
    return allowed;
  }

  /// Hard levels should give the player only a small nudge.
  ///
  /// Prefer explicitly marked anchor dots. If the level dataset
  /// does not contain an allowed anchor, reveal only one legal
  /// starting dot rather than lighting the entire board.
  Set<int> _minimalStartGuidance(Set<int> allowedDotIds) {
    final anchorIds = allowedDotIds.where((dotId) {
      final dot = level.dotById(dotId);

      return dot?.isAnchor == true;
    }).toSet();

    if (anchorIds.isNotEmpty) {
      return anchorIds;
    }

    if (allowedDotIds.isEmpty) {
      return <int>{};
    }

    final ordered = allowedDotIds.toList()..sort();

    return <int>{ordered.first};
  }

  void _syncDotStates() {
    if (_dotComponents.isEmpty) {
      return;
    }

    final currentDotIds = drawingController.currentDotIds.toSet();

    final allowedDotIds = drawingController.allowedDotIds;

    final automaticGuidanceDotIds = _automaticGuidanceDotIds(allowedDotIds);

    final completedDotIds = <int>{};

    for (final stroke in drawingController.completedStrokes) {
      completedDotIds.addAll(stroke.dotIds);
    }

    for (final entry in _dotComponents.entries) {
      final dotId = entry.key;

      final component = entry.value;

      // Active snapped dots always have highest priority.
      if (currentDotIds.contains(dotId)) {
        component.markSnapped();

        continue;
      }

      // Explicit user-requested hints always show,
      // including Hard and Master.
      if (_hintDotIds.contains(dotId)) {
        component.markHinted();

        continue;
      }

      // Difficulty-controlled automatic guidance.
      if (automaticGuidanceDotIds.contains(dotId)) {
        component.markAvailable();

        continue;
      }

      // Previously completed path dots remain visibly complete.
      if (completedDotIds.contains(dotId)) {
        component.markCompleted();

        continue;
      }

      component.markIdle();
    }
  }

  Color _withOpacity(Color color, double opacity) {
    final alpha = (opacity.clamp(0.0, 1.0) * 255).round();

    return color.withAlpha(alpha);
  }
}
