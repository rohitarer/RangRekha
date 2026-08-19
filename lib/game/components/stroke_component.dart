import 'dart:ui';

import 'package:flame/components.dart';

import '../../models/rangoli_fill_region.dart';

enum RangoliStrokeVisualState { active, completed, hint }

class StrokeComponent extends PositionComponent {
  StrokeComponent({
    required Size boardSize,
    List<Offset> points = const <Offset>[],
    RangoliStrokeVisualState initialState = RangoliStrokeVisualState.active,
    bool isClosed = false,
    double strokeWidth = 5.0,
    RangoliMaterialStyle materialStyle = RangoliMaterialStyle.riceFlour,
  }) : _points = List<Offset>.from(points.where(_isFinitePoint)),
       _visualState = initialState,
       _isClosed = isClosed,
       _strokeWidth = strokeWidth,
       _materialStyle = materialStyle,
       super(
         position: Vector2.zero(),
         size: Vector2(boardSize.width, boardSize.height),
         anchor: Anchor.topLeft,
       );

  final List<Offset> _points;

  RangoliStrokeVisualState _visualState;

  bool _isClosed;

  double _strokeWidth;

  RangoliMaterialStyle _materialStyle;

  static const Color _purple = Color(0xFF4A2B8C);

  static const Color _magenta = Color(0xFFD94C8E);

  static const Color _gold = Color(0xFFF6B73C);

  static const Color _teal = Color(0xFF20C7C9);

  static const Color _riceWhite = Color(0xFFF8F4EC);

  static const Color _riceHighlight = Color(0xFFFFFBF4);

  static const Color _pasteWhite = Color(0xFFFFF9F0);

  static const Color _petalGold = Color(0xFFF6B73C);

  List<Offset> get points => List<Offset>.unmodifiable(_points);

  RangoliStrokeVisualState get visualState => _visualState;

  bool get isClosed => _isClosed;

  double get strokeWidth => _strokeWidth;

  RangoliMaterialStyle get materialStyle => _materialStyle;

  bool get isEmpty => _points.isEmpty;

  bool get hasDrawablePath => _points.length >= 2;

  void setPoints(Iterable<Offset> value) {
    _points
      ..clear()
      ..addAll(value.where(_isFinitePoint));
  }

  void addPoint(Offset point) {
    if (!_isFinitePoint(point)) {
      return;
    }

    _points.add(point);
  }

  void clearPoints() {
    _points.clear();
  }

  void setVisualState(RangoliStrokeVisualState value) {
    _visualState = value;
  }

  void setClosed(bool value) {
    _isClosed = value;
  }

  void setStrokeWidth(double value) {
    if (!value.isFinite || value <= 0) {
      return;
    }

    _strokeWidth = value;
  }

  void setMaterialStyle(RangoliMaterialStyle value) {
    _materialStyle = value;
  }

  void setBoardSize(Size boardSize) {
    if (boardSize.width <= 0 ||
        boardSize.height <= 0 ||
        !boardSize.width.isFinite ||
        !boardSize.height.isFinite) {
      return;
    }

    size.setValues(boardSize.width, boardSize.height);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (_points.isEmpty) {
      return;
    }

    if (_points.length >= 2) {
      final path = _buildSmoothPath();

      _drawOuterStroke(canvas, path);

      _drawMainStroke(canvas, path);

      if (_visualState == RangoliStrokeVisualState.completed) {
        _drawCompletedHighlight(canvas, path);
      }
    }

    if (_visualState == RangoliStrokeVisualState.active) {
      _drawActiveTip(canvas, _points.last);
    }
  }

  Path _buildSmoothPath() {
    final path = Path();

    path.moveTo(_points.first.dx, _points.first.dy);

    if (_points.length == 2) {
      path.lineTo(_points.last.dx, _points.last.dy);
    } else {
      for (var index = 1; index < _points.length - 1; index++) {
        final current = _points[index];

        final next = _points[index + 1];

        final midpoint = Offset(
          (current.dx + next.dx) / 2,
          (current.dy + next.dy) / 2,
        );

        path.quadraticBezierTo(
          current.dx,
          current.dy,
          midpoint.dx,
          midpoint.dy,
        );
      }

      path.lineTo(_points.last.dx, _points.last.dy);
    }

    if (_isClosed &&
        _visualState != RangoliStrokeVisualState.active &&
        _points.length >= 3) {
      path.close();
    }

    return path;
  }

  bool get _isRiceFlourLike {
    switch (_materialStyle) {
      case RangoliMaterialStyle.riceFlour:
      case RangoliMaterialStyle.ricePaste:
      case RangoliMaterialStyle.whiteOnGeru:
        return true;

      case RangoliMaterialStyle.coloredPowder:
      case RangoliMaterialStyle.flowerPetals:
        return false;
    }
  }

  double get _renderStrokeWidth {
    if (_visualState == RangoliStrokeVisualState.active && _isRiceFlourLike) {
      return _strokeWidth * 0.86;
    }

    return _strokeWidth;
  }

  double get _renderOuterStrokeWidth {
    if (_visualState == RangoliStrokeVisualState.active && _isRiceFlourLike) {
      return _strokeWidth * 1.12;
    }

    return _renderStrokeWidth * 1.75;
  }

  double get _outerStrokeOpacity {
    if (_visualState == RangoliStrokeVisualState.active) {
      return _isRiceFlourLike ? 0.05 : 0.28;
    }

    return 0.22;
  }

  void _drawOuterStroke(Canvas canvas, Path path) {
    final paint = Paint()
      ..color = _withOpacity(_outerStrokeColor, _outerStrokeOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = _renderOuterStrokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    canvas.drawPath(path, paint);
  }

  void _drawMainStroke(Canvas canvas, Path path) {
    final paint = Paint()
      ..color = _stateColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = _renderStrokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    canvas.drawPath(path, paint);
  }

  void _drawCompletedHighlight(Canvas canvas, Path path) {
    final highlightWidth = (_strokeWidth * 0.20).clamp(0.7, 1.6).toDouble();
    final highlightOpacity = _isRiceFlourLike ? 0.22 : 0.38;

    final paint = Paint()
      ..color = _withOpacity(_completedHighlightColor, highlightOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = highlightWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    canvas.drawPath(path, paint);
  }

  void _drawActiveTip(Canvas canvas, Offset point) {
    final activeStrokeWidth = _renderStrokeWidth;

    final ringPaint = Paint()
      ..color = _withOpacity(_activeFeedbackColor, 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = _isRiceFlourLike ? 0.8 : 1.0
      ..isAntiAlias = true;

    final centerPaint = Paint()
      ..color = _stateColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    if (!_isRiceFlourLike) {
      final glowPaint = Paint()
        ..color = _withOpacity(_activeFeedbackColor, 0.18)
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;

      canvas.drawCircle(point, activeStrokeWidth * 0.8, glowPaint);
    }

    canvas.drawCircle(point, activeStrokeWidth * 0.45, ringPaint);

    canvas.drawCircle(
      point,
      activeStrokeWidth * (_isRiceFlourLike ? 0.18 : 0.20),
      centerPaint,
    );
  }

  Color get _stateColor {
    if (_visualState == RangoliStrokeVisualState.hint) {
      return _gold;
    }

    switch (_materialStyle) {
      case RangoliMaterialStyle.riceFlour:
        return _riceWhite;

      case RangoliMaterialStyle.ricePaste:
        return _pasteWhite;

      case RangoliMaterialStyle.whiteOnGeru:
        return _riceWhite;

      case RangoliMaterialStyle.coloredPowder:
        return _visualState == RangoliStrokeVisualState.active
            ? _magenta
            : _purple;

      case RangoliMaterialStyle.flowerPetals:
        return _petalGold;
    }
  }

  Color get _outerStrokeColor {
    switch (_materialStyle) {
      case RangoliMaterialStyle.riceFlour:
      case RangoliMaterialStyle.ricePaste:
      case RangoliMaterialStyle.whiteOnGeru:
        return _riceWhite;

      case RangoliMaterialStyle.coloredPowder:
        return _stateColor;

      case RangoliMaterialStyle.flowerPetals:
        return _petalGold;
    }
  }

  Color get _completedHighlightColor {
    switch (_materialStyle) {
      case RangoliMaterialStyle.riceFlour:
      case RangoliMaterialStyle.ricePaste:
      case RangoliMaterialStyle.whiteOnGeru:
        return _riceHighlight;

      case RangoliMaterialStyle.coloredPowder:
        return _riceHighlight;

      case RangoliMaterialStyle.flowerPetals:
        return _riceHighlight;
    }
  }

  Color get _activeFeedbackColor {
    switch (_materialStyle) {
      case RangoliMaterialStyle.riceFlour:
      case RangoliMaterialStyle.ricePaste:
      case RangoliMaterialStyle.whiteOnGeru:
        return _teal;

      case RangoliMaterialStyle.coloredPowder:
        return _magenta;

      case RangoliMaterialStyle.flowerPetals:
        return _gold;
    }
  }

  static bool _isFinitePoint(Offset point) {
    return point.dx.isFinite && point.dy.isFinite;
  }

  Color _withOpacity(Color color, double opacity) {
    final alpha = (opacity.clamp(0.0, 1.0) * 255).round();

    return color.withAlpha(alpha);
  }
}
