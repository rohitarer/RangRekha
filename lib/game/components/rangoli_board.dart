import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';

import '../../core/constants/game_constants.dart';
import '../../models/rangoli_fill_region.dart';
import '../../models/rangoli_level.dart';
import '../../models/rangoli_path.dart';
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

enum RangoliBoardPhase { drawing, coloring, complete }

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

  final Set<int> _hintDotIds = <int>{};

  StrokeComponent? _activeStrokeComponent;

  SpriteComponent? _bottlePointer;

  int? _activePointerId;

  bool _completionNotified = false;

  bool _submissionCelebrationShown = false;

  static const Color _gold = Color(0xFFF6B73C);

  static const Color _teal = Color(0xFF20C7C9);

  static const Color _riceWhite = Color(0xFFF8F4EC);

  static const String _bottleAsset = 'ui/rangoli_bottle.png';

  static const double _bottleWidth = 38.0;

  static const double _bottleHeight = 82.0;

  static const double _bottleAngle = -2.60;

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

    await _createBottlePointer();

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

    _hideBottlePointer();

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
      materialStyle: level.materialStyle,
    );

    stroke.priority = 30;

    _activeStrokeComponent = stroke;

    await add(stroke);
  }

  Future<void> _createBottlePointer() async {
    try {
      final sprite = await Sprite.load(_bottleAsset);

      final component = SpriteComponent(
        sprite: sprite,
        size: Vector2(_bottleWidth, _bottleHeight),
        anchor: Anchor.bottomCenter,
        angle: _bottleAngle,
        priority: 90,
      );

      component.opacity = 0;

      _bottlePointer = component;

      await add(component);
    } catch (_) {
      _bottlePointer = null;
    }
  }

  void _showBottlePointer(Vector2 touchPoint) {
    final pointer = _bottlePointer;

    if (pointer == null) {
      return;
    }

    pointer
      ..position.setValues(touchPoint.x, touchPoint.y)
      ..tint(_bottleTintColor)
      ..opacity = 0.96;
  }

  Offset _bottleTipForFinger(Vector2 fingerPoint) {
    final tipOffsetX = _bottleHeight * math.sin(_bottleAngle);

    final tipOffsetY = -_bottleHeight * math.cos(_bottleAngle);

    return Offset(fingerPoint.x + tipOffsetX, fingerPoint.y + tipOffsetY);
  }

  bool _tryStartStrokeAtTip(Offset tipPoint) {
    if (drawingController.isDrawing) {
      return true;
    }

    final started = drawingController.startStroke(
      touchPoint: tipPoint,
      boardSize: boardSize,
    );

    if (started) {
      final dotId = drawingController.lastSnappedDotId;

      if (dotId != null) {
        _handleDotSnapped(dotId);
      }
    }

    _syncFromController();

    return started;
  }

  void _hideBottlePointer() {
    final pointer = _bottlePointer;

    if (pointer == null) {
      return;
    }

    pointer.opacity = 0;
  }

  Future<void> _createDots() async {
    final components = <DotComponent>[];

    for (final dot in level.dots) {
      if (!dot.isVisible) {
        continue;
      }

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

    final radius = shortestSide * 0.0105;

    return radius.clamp(3.2, 4.6).toDouble();
  }

  @override
  void render(Canvas canvas) {
    _drawBoardBackground(canvas);

    _drawStaticLinework(canvas);

    _drawGuidanceMarkers(canvas);

    super.render(canvas);
  }

  void _drawBoardBackground(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);

    final radius = Radius.circular(
      (size.x * 0.052).clamp(18.0, 28.0).toDouble(),
    );

    final rRect = RRect.fromRectAndRadius(rect, radius);

    final shadowPath = Path()..addRRect(rRect);

    canvas.drawShadow(shadowPath, const Color(0x26000000), 6, false);

    final shellPaint = Paint()
      ..color = _boardSurfaceColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawRRect(rRect, shellPaint);

    final innerRect = rect.deflate(3);

    if (innerRect.width <= 0 || innerRect.height <= 0) {
      return;
    }

    final innerRadius = Radius.circular(
      (radius.x - 3).clamp(1.0, radius.x).toDouble(),
    );
    final innerRRect = RRect.fromRectAndRadius(innerRect, innerRadius);

    final materialPaint = Paint()
      ..color = _boardMaterialColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawRRect(innerRRect, materialPaint);

    final shortestSide = math.min(innerRect.width, innerRect.height);

    final atmospherePaint = Paint()
      ..shader = Gradient.radial(
        Offset(
          innerRect.left + innerRect.width * 0.46,
          innerRect.top + innerRect.height * 0.40,
        ),
        shortestSide * 0.78,
        <Color>[
          _withOpacity(_boardEdgeColor, 0.065),
          const Color(0x00000000),
          const Color(0x18000000),
        ],
        <double>[0.0, 0.62, 1.0],
      )
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawRRect(innerRRect, atmospherePaint);

    canvas.save();
    canvas.clipRRect(innerRRect);

    final speckPaint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    for (var index = 0; index < 42; index++) {
      final xRatio = ((index * 37 + 11) % 101) / 101.0;
      final yRatio = ((index * 61 + 23) % 103) / 103.0;

      speckPaint.color = _withOpacity(
        _boardTextureColor,
        0.018 + ((index % 3) * 0.008),
      );

      canvas.drawCircle(
        Offset(
          innerRect.left + (innerRect.width * xRatio),
          innerRect.top + (innerRect.height * yRatio),
        ),
        0.35 + ((index % 4) * 0.12),
        speckPaint,
      );
    }

    canvas.restore();

    final edgePaint = Paint()
      ..color = _withOpacity(_boardEdgeColor, 0.13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..isAntiAlias = true;

    canvas.drawRRect(innerRRect, edgePaint);
  }

  void _drawGuidanceMarkers(Canvas canvas) {
    if (drawingController.isLevelComplete) {
      return;
    }

    final automaticIds = _automaticGuidanceDotIds(
      drawingController.allowedDotIds,
    );
    final guidanceIds = <int>{...automaticIds, ..._hintDotIds};

    if (guidanceIds.isEmpty) {
      return;
    }

    final currentIds = drawingController.currentDotIds.toSet();
    final completedIds = <int>{};

    for (final stroke in drawingController.completedStrokes) {
      completedIds.addAll(stroke.dotIds);
    }

    final baseRadius = _dotRadiusForBoard();

    for (final dotId in guidanceIds) {
      if (currentIds.contains(dotId) || completedIds.contains(dotId)) {
        continue;
      }

      final dot = level.dotById(dotId);

      if (dot == null) {
        continue;
      }

      final point = dot.toOffset(boardSize);
      final isHint = _hintDotIds.contains(dotId);
      final ringRadius = baseRadius * (isHint ? 1.45 : 1.25);

      final haloPaint = Paint()
        ..color = _withOpacity(_teal, isHint ? 0.10 : 0.065)
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;

      canvas.drawCircle(point, ringRadius * 1.38, haloPaint);

      final ringPaint = Paint()
        ..color = _withOpacity(_teal, isHint ? 0.85 : 0.62)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isHint ? 1.15 : 0.95
        ..isAntiAlias = true;

      canvas.drawCircle(point, ringRadius, ringPaint);

      if (!dot.isVisible) {
        final centerPaint = Paint()
          ..color = _withOpacity(_riceWhite, 0.88)
          ..style = PaintingStyle.fill
          ..isAntiAlias = true;

        canvas.drawCircle(point, baseRadius * 0.42, centerPaint);
      }
    }
  }

  void _drawStaticLinework(Canvas canvas) {
    for (final path in level.paths.where((path) => path.isStaticLinework)) {
      final points = _pointsForStaticPath(path);

      if (points.length < 2) {
        continue;
      }

      final paint = Paint()
        ..color = _withOpacity(_staticLineworkColor, 0.96)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (5.2 * path.strokeWidthMultiplier)
            .clamp(2.5, 7.0)
            .toDouble()
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true;

      final canvasPath = Path()..moveTo(points.first.dx, points.first.dy);

      for (final point in points.skip(1)) {
        canvasPath.lineTo(point.dx, point.dy);
      }

      if (path.isClosed) {
        canvasPath.close();
      }

      canvas.drawPath(canvasPath, paint);
    }
  }

  List<Offset> _pointsForStaticPath(RangoliPath path) {
    if (path.hasVectorGeometry) {
      return path
          .sampleVectorGeometry(stepsPerSegment: 64)
          .map((point) => point.toOffset(boardSize))
          .toList(growable: false);
    }

    final points = <Offset>[];

    for (final dotId in path.dotIds) {
      final dot = level.dotById(dotId);

      if (dot == null) {
        continue;
      }

      points.add(dot.toOffset(boardSize));
    }

    return points;
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);

    if (_activePointerId != null || drawingController.isLevelComplete) {
      return;
    }

    final local = event.localPosition;

    _activePointerId = event.pointerId;

    _showBottlePointer(local);

    final tipPoint = _bottleTipForFinger(local);

    _tryStartStrokeAtTip(tipPoint);

    event.handled = true;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (_activePointerId != event.pointerId) {
      return;
    }

    final local = event.localEndPosition;

    _showBottlePointer(local);

    final tipPoint = _bottleTipForFinger(local);

    if (!drawingController.isDrawing) {
      _tryStartStrokeAtTip(tipPoint);

      event.handled = true;

      return;
    }

    final beforeDotId = drawingController.lastSnappedDotId;

    drawingController.updateStroke(touchPoint: tipPoint, boardSize: boardSize);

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

    _hideBottlePointer();

    event.handled = true;

    if (!drawingController.isDrawing) {
      return;
    }

    final result = drawingController.finishStroke(boardSize: boardSize);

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

    _hideBottlePointer();

    if (drawingController.isDrawing) {
      drawingController.cancelStroke();
    }

    event.handled = true;

    _syncFromController();
  }

  void _handleDotSnapped(int dotId) {
    _showPowderAtDot(dotId);

    onDotSnapped?.call(dotId);
  }

  void _showPowderAtDot(int dotId) {
    final dot = level.dotById(dotId);

    if (dot == null) {
      return;
    }

    final point = dot.toOffset(boardSize);

    final effect = PowderEffect(
      position: Vector2(point.dx, point.dy),
      color: _materialEffectColor,
      particleCount: _snapPowderParticleCount,
      spreadRadius: _snapPowderRadius(),
      duration: _snapPowderDuration,
    );

    effect.priority = 60;

    add(effect);
  }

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
      color: _pathCompletionEffectColor,
      duration: 0.72,
      maxRadius: _completionRadius(),
      sparkleCount: 10,
    );

    effect.priority = 70;

    add(effect);
  }

  void _handleFillResult(RangoliFillRegion region, ColoringFillResult result) {
    if (result == ColoringFillResult.correct) {
      _showFillCompletionEffect(region);
    }

    onFillResult?.call(region, result);

    _syncColoringFromController();

    _notifyOverallCompletionIfReady();
  }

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

  void _notifyOverallCompletionIfReady() {
    if (_completionNotified || !_isOverallComplete) {
      return;
    }

    _completionNotified = true;

    _syncFillInteractionState();

    onLevelCompleted?.call();
  }

  bool showSubmissionCelebration() {
    if (!_isOverallComplete) {
      return false;
    }

    if (_submissionCelebrationShown) {
      return true;
    }

    _submissionCelebrationShown = true;

    _showLevelCelebration();

    return true;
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

  int get _snapPowderParticleCount {
    switch (level.materialStyle) {
      case RangoliMaterialStyle.riceFlour:
      case RangoliMaterialStyle.ricePaste:
      case RangoliMaterialStyle.whiteOnGeru:
        return 4;

      case RangoliMaterialStyle.coloredPowder:
        return 6;

      case RangoliMaterialStyle.flowerPetals:
        return 7;
    }
  }

  double get _snapPowderDuration {
    switch (level.materialStyle) {
      case RangoliMaterialStyle.riceFlour:
      case RangoliMaterialStyle.ricePaste:
      case RangoliMaterialStyle.whiteOnGeru:
        return 0.18;

      case RangoliMaterialStyle.coloredPowder:
      case RangoliMaterialStyle.flowerPetals:
        return 0.26;
    }
  }

  double _snapPowderRadius() {
    final shortestSide = size.x < size.y ? size.x : size.y;

    return (shortestSide * 0.020).clamp(5.0, 9.0).toDouble();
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

  void showHint(Iterable<int> dotIds) {
    _hintDotIds.clear();

    final currentDotIds = drawingController.currentDotIds.toSet();
    final completedDotIds = <int>{};

    for (final stroke in drawingController.completedStrokes) {
      completedDotIds.addAll(stroke.dotIds);
    }

    for (final dotId in dotIds) {
      if (level.dotById(dotId) == null ||
          currentDotIds.contains(dotId) ||
          completedDotIds.contains(dotId)) {
        continue;
      }

      _hintDotIds.add(dotId);

      break;
    }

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

  void cancelCurrentStroke() {
    _activePointerId = null;

    _hideBottlePointer();

    drawingController.cancelStroke();

    _syncFromController();
  }

  void restartLevel() {
    _activePointerId = null;

    _hideBottlePointer();

    _hintDotIds.clear();

    _completionNotified = false;

    _submissionCelebrationShown = false;

    drawingController.restartLevel();

    _coloringController.resetColoring();

    _removeTemporaryEffects();

    _syncFromController();

    _syncColoringFromController();
  }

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

    active
      ..setBoardSize(boardSize)
      ..setMaterialStyle(level.materialStyle);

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
          ..setClosed(stroke.isClosed)
          ..setMaterialStyle(level.materialStyle);

        continue;
      }

      final component = StrokeComponent(
        boardSize: boardSize,
        points: stroke.points,
        initialState: RangoliStrokeVisualState.completed,
        isClosed: stroke.isClosed,
        strokeWidth: 5.5,
        materialStyle: level.materialStyle,
      );

      component.priority = 20;

      _completedStrokeComponents[stroke.pathId] = component;

      add(component);
    }
  }

  Set<int> _automaticGuidanceDotIds(Iterable<int> allowedDotIds) {
    if (drawingController.isLevelComplete) {
      return <int>{};
    }

    if (level.id > 5) {
      return <int>{};
    }

    final allowed = allowedDotIds
        .where((dotId) => level.dotById(dotId) != null)
        .toSet();

    if (allowed.isEmpty) {
      return <int>{};
    }

    if (drawingController.isDrawing) {
      if (!GameConstants.showAutomaticNextDotGuidance(level.id)) {
        return <int>{};
      }

      return allowed;
    }

    if (!GameConstants.showAutomaticStartGuidance(level.id)) {
      return <int>{};
    }

    if (gameplayGuidance == GameplayGuidance.minimal) {
      return _minimalStartGuidance(allowed);
    }

    return allowed;
  }

  Set<int> _minimalStartGuidance(Set<int> allowedDotIds) {
    if (allowedDotIds.isEmpty) {
      return <int>{};
    }

    final visibleAnchorIds = allowedDotIds.where((dotId) {
      final dot = level.dotById(dotId);

      return dot?.isVisible == true && dot?.isAnchor == true;
    }).toList()..sort();

    if (visibleAnchorIds.isNotEmpty) {
      return <int>{visibleAnchorIds.first};
    }

    final anchorIds = allowedDotIds.where((dotId) {
      final dot = level.dotById(dotId);

      return dot?.isAnchor == true;
    }).toList()..sort();

    if (anchorIds.isNotEmpty) {
      return <int>{anchorIds.first};
    }

    final ordered = allowedDotIds.toList()..sort();

    return <int>{ordered.first};
  }

  void _syncDotStates() {
    if (_dotComponents.isEmpty) {
      return;
    }

    final currentDotIds = drawingController.currentDotIds.toSet();
    final completedDotIds = <int>{};

    for (final stroke in drawingController.completedStrokes) {
      completedDotIds.addAll(stroke.dotIds);
    }

    for (final entry in _dotComponents.entries) {
      final dotId = entry.key;
      final component = entry.value;

      if (currentDotIds.contains(dotId)) {
        component.markSnapped();

        continue;
      }

      if (completedDotIds.contains(dotId)) {
        component.markCompleted();

        continue;
      }

      component.markIdle();
    }
  }

  Color get _bottleTintColor {
    switch (level.materialStyle) {
      case RangoliMaterialStyle.riceFlour:
      case RangoliMaterialStyle.ricePaste:
      case RangoliMaterialStyle.whiteOnGeru:
        return _riceWhite;

      case RangoliMaterialStyle.coloredPowder:
        final selected = _coloringController.selectedColorValue;

        if (selected != null) {
          return Color(selected);
        }

        final colors = level.allowedColorValues;

        if (colors.isNotEmpty) {
          return Color(colors.first);
        }

        return _gold;

      case RangoliMaterialStyle.flowerPetals:
        return _gold;
    }
  }

  Color get _boardMaterialColor {
    switch (level.materialStyle) {
      case RangoliMaterialStyle.riceFlour:
        return const Color(0xFF5A392B);

      case RangoliMaterialStyle.ricePaste:
        return const Color(0xFF624438);

      case RangoliMaterialStyle.coloredPowder:
        return const Color(0xFF5B4638);

      case RangoliMaterialStyle.flowerPetals:
        return const Color(0xFF493E35);

      case RangoliMaterialStyle.whiteOnGeru:
        return const Color(0xFF9A4432);
    }
  }

  Color get _boardSurfaceColor {
    switch (level.materialStyle) {
      case RangoliMaterialStyle.riceFlour:
        return const Color(0xFF4B3026);

      case RangoliMaterialStyle.ricePaste:
        return const Color(0xFF51372F);

      case RangoliMaterialStyle.coloredPowder:
        return const Color(0xFF4A392F);

      case RangoliMaterialStyle.flowerPetals:
        return const Color(0xFF3C342E);

      case RangoliMaterialStyle.whiteOnGeru:
        return const Color(0xFF7E3427);
    }
  }

  Color get _boardEdgeColor {
    switch (level.materialStyle) {
      case RangoliMaterialStyle.riceFlour:
      case RangoliMaterialStyle.ricePaste:
      case RangoliMaterialStyle.whiteOnGeru:
        return _riceWhite;

      case RangoliMaterialStyle.coloredPowder:
      case RangoliMaterialStyle.flowerPetals:
        return _gold;
    }
  }

  Color get _boardTextureColor {
    switch (level.materialStyle) {
      case RangoliMaterialStyle.riceFlour:
      case RangoliMaterialStyle.ricePaste:
      case RangoliMaterialStyle.whiteOnGeru:
        return _riceWhite;

      case RangoliMaterialStyle.coloredPowder:
      case RangoliMaterialStyle.flowerPetals:
        return _gold;
    }
  }

  Color get _staticLineworkColor {
    switch (level.materialStyle) {
      case RangoliMaterialStyle.riceFlour:
      case RangoliMaterialStyle.ricePaste:
      case RangoliMaterialStyle.whiteOnGeru:
        return _riceWhite;

      case RangoliMaterialStyle.coloredPowder:
        return _gold;

      case RangoliMaterialStyle.flowerPetals:
        return _gold;
    }
  }

  Color get _materialEffectColor {
    switch (level.materialStyle) {
      case RangoliMaterialStyle.riceFlour:
      case RangoliMaterialStyle.ricePaste:
      case RangoliMaterialStyle.whiteOnGeru:
        return _riceWhite;

      case RangoliMaterialStyle.coloredPowder:
        return _gold;

      case RangoliMaterialStyle.flowerPetals:
        return _gold;
    }
  }

  Color get _pathCompletionEffectColor {
    switch (level.materialStyle) {
      case RangoliMaterialStyle.riceFlour:
      case RangoliMaterialStyle.ricePaste:
      case RangoliMaterialStyle.whiteOnGeru:
        return _teal;

      case RangoliMaterialStyle.coloredPowder:
      case RangoliMaterialStyle.flowerPetals:
        return _gold;
    }
  }

  Color _withOpacity(Color color, double opacity) {
    final alpha = (opacity.clamp(0.0, 1.0) * 255).round();

    return color.withAlpha(alpha);
  }
}
