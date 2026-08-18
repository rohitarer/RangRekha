import 'dart:ui';

import 'package:flame/components.dart';

/// Visual state of a Rangoli stroke.
enum RangoliStrokeVisualState {
  /// Stroke currently following the player's finger.
  active,

  /// Successfully validated Rangoli path.
  completed,

  /// Temporary path shown by a hint.
  hint,
}

/// Flame component responsible for rendering Rangoli strokes.
///
/// Gameplay and validation rules remain inside:
/// - DrawingController
/// - ValidationController
/// - PathValidationSystem
class StrokeComponent extends PositionComponent {
  StrokeComponent({
    required Size boardSize,
    List<Offset> points = const <Offset>[],
    RangoliStrokeVisualState initialState =
        RangoliStrokeVisualState.active,
    bool isClosed = false,
    double strokeWidth = 5.0,
  })  : _points = List<Offset>.from(points),
        _visualState = initialState,
        _isClosed = isClosed,
        _strokeWidth = strokeWidth,
        super(
          position: Vector2.zero(),
          size: Vector2(
            boardSize.width,
            boardSize.height,
          ),
          anchor: Anchor.topLeft,
        );

  final List<Offset> _points;

  RangoliStrokeVisualState _visualState;

  bool _isClosed;

  double _strokeWidth;

  static const Color _purple =
      Color(0xFF4A2B8C);

  static const Color _magenta =
      Color(0xFFD94C8E);

  static const Color _gold =
      Color(0xFFF6B73C);

  static const Color _ivory =
      Color(0xFFFFF7E8);

  List<Offset> get points =>
      List<Offset>.unmodifiable(
        _points,
      );

  RangoliStrokeVisualState get visualState =>
      _visualState;

  bool get isClosed =>
      _isClosed;

  double get strokeWidth =>
      _strokeWidth;

  bool get isEmpty =>
      _points.isEmpty;

  bool get hasDrawablePath =>
      _points.length >= 2;

  /// Replaces all points currently rendered.
  void setPoints(
    Iterable<Offset> value,
  ) {
    _points
      ..clear()
      ..addAll(
        value.where(
          _isFinitePoint,
        ),
      );
  }

  /// Adds one point to the stroke.
  void addPoint(
    Offset point,
  ) {
    if (!_isFinitePoint(point)) {
      return;
    }

    _points.add(point);
  }

  /// Removes all points.
  void clearPoints() {
    _points.clear();
  }

  void setVisualState(
    RangoliStrokeVisualState value,
  ) {
    _visualState = value;
  }

  void setClosed(
    bool value,
  ) {
    _isClosed = value;
  }

  void setStrokeWidth(
    double value,
  ) {
    if (!value.isFinite ||
        value <= 0) {
      return;
    }

    _strokeWidth = value;
  }

  /// Updates dimensions when the board size changes.
  void setBoardSize(
    Size boardSize,
  ) {
    if (boardSize.width <= 0 ||
        boardSize.height <= 0 ||
        !boardSize.width.isFinite ||
        !boardSize.height.isFinite) {
      return;
    }

    size.setValues(
      boardSize.width,
      boardSize.height,
    );
  }

  @override
  void render(
    Canvas canvas,
  ) {
    super.render(canvas);

    if (_points.length < 2) {
      return;
    }

    final path =
        _buildSmoothPath();

    _drawOuterStroke(
      canvas,
      path,
    );

    _drawMainStroke(
      canvas,
      path,
    );

    if (_visualState ==
        RangoliStrokeVisualState.completed) {
      _drawCompletedHighlight(
        canvas,
        path,
      );
    }

    if (_visualState ==
        RangoliStrokeVisualState.active) {
      _drawActiveTip(
        canvas,
      );
    }
  }

  /// Creates a smooth curve through the recorded points.
  Path _buildSmoothPath() {
    final path = Path();

    path.moveTo(
      _points.first.dx,
      _points.first.dy,
    );

    if (_points.length == 2) {
      path.lineTo(
        _points.last.dx,
        _points.last.dy,
      );
    } else {
      for (
        var index = 1;
        index < _points.length - 1;
        index++
      ) {
        final current =
            _points[index];

        final next =
            _points[index + 1];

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

      path.lineTo(
        _points.last.dx,
        _points.last.dy,
      );
    }

    if (_isClosed &&
        _points.length >= 3) {
      path.close();
    }

    return path;
  }

  /// Soft wider stroke underneath the main line.
  void _drawOuterStroke(
    Canvas canvas,
    Path path,
  ) {
    final paint = Paint()
      ..color = _withOpacity(
        _stateColor,
        _visualState ==
                RangoliStrokeVisualState.active
            ? 0.16
            : 0.20,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth =
          _strokeWidth * 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    canvas.drawPath(
      path,
      paint,
    );
  }

  /// Main visible Rangoli line.
  void _drawMainStroke(
    Canvas canvas,
    Path path,
  ) {
    final paint = Paint()
      ..color = _stateColor
      ..style = PaintingStyle.stroke
      ..strokeWidth =
          _strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    canvas.drawPath(
      path,
      paint,
    );
  }

  /// Adds a subtle highlight to completed paths.
  void _drawCompletedHighlight(
    Canvas canvas,
    Path path,
  ) {
    final highlightWidth =
        (_strokeWidth * 0.22)
            .clamp(
              0.8,
              2.0,
            )
            .toDouble();

    final paint = Paint()
      ..color = _withOpacity(
        _ivory,
        0.30,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth =
          highlightWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    canvas.drawPath(
      path,
      paint,
    );
  }

  /// Draws a marker at the current finger position.
  void _drawActiveTip(
    Canvas canvas,
  ) {
    if (_points.isEmpty) {
      return;
    }

    final point =
        _points.last;

    final glowPaint = Paint()
      ..color = _withOpacity(
        _magenta,
        0.18,
      )
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final centerPaint = Paint()
      ..color = _magenta
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(
      point,
      _strokeWidth * 1.25,
      glowPaint,
    );

    canvas.drawCircle(
      point,
      _strokeWidth * 0.42,
      centerPaint,
    );
  }

  Color get _stateColor {
    switch (_visualState) {
      case RangoliStrokeVisualState.active:
        return _magenta;

      case RangoliStrokeVisualState.completed:
        return _purple;

      case RangoliStrokeVisualState.hint:
        return _gold;
    }
  }

  static bool _isFinitePoint(
    Offset point,
  ) {
    return point.dx.isFinite &&
        point.dy.isFinite;
  }

  Color _withOpacity(
    Color color,
    double opacity,
  ) {
    final alpha =
        (opacity
                    .clamp(
                      0.0,
                      1.0,
                    ) *
                255)
            .round();

    return color.withAlpha(
      alpha,
    );
  }
}