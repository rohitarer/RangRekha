import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

/// Visual state of one Rangoli board dot.
enum RangoliDotVisualState {
  /// Normal board dot.
  idle,

  /// This dot is currently a legal drawing target.
  available,

  /// Player has just snapped onto this dot.
  snapped,

  /// Dot belongs to an already completed path.
  completed,

  /// Dot is temporarily highlighted by a hint.
  hint,
}

/// Flame component used to render one Rangoli dot.
///
/// This component is visual only.
///
/// Game rules remain inside:
/// - DrawingController
/// - ValidationController
/// - SnappingSystem
class DotComponent extends PositionComponent {
  DotComponent({
    required this.dotId,
    required Vector2 position,
    this.baseRadius = 4.5,
    this.isAnchor = true,
    RangoliDotVisualState initialState =
        RangoliDotVisualState.idle,
  })  : _visualState = initialState,
        super(
          position: position,
          size: Vector2.all(
            baseRadius * 6,
          ),
          anchor: Anchor.center,
        );

  final int dotId;

  final double baseRadius;

  final bool isAnchor;

  RangoliDotVisualState _visualState;

  double _pulseTime = 0.0;

  /// Primary RangRekha colors.
  static const Color _purple =
      Color(0xFF4A2B8C);

  static const Color _deepPurple =
      Color(0xFF2B0B63);

  static const Color _magenta =
      Color(0xFFD94C8E);

  static const Color _gold =
      Color(0xFFF6B73C);

  static const Color _teal =
      Color(0xFF20C7C9);

  static const Color _ivory =
      Color(0xFFFFF7E8);

  RangoliDotVisualState get visualState =>
      _visualState;

  bool get isAvailable =>
      _visualState ==
      RangoliDotVisualState.available;

  bool get isSnapped =>
      _visualState ==
      RangoliDotVisualState.snapped;

  bool get isCompleted =>
      _visualState ==
      RangoliDotVisualState.completed;

  bool get isHinted =>
      _visualState ==
      RangoliDotVisualState.hint;

  /// Changes the visible state of this dot.
  void setVisualState(
    RangoliDotVisualState value,
  ) {
    if (_visualState == value) {
      return;
    }

    _visualState = value;

    if (!_shouldPulse) {
      _pulseTime = 0.0;
    }
  }

  void markIdle() {
    setVisualState(
      RangoliDotVisualState.idle,
    );
  }

  void markAvailable() {
    setVisualState(
      RangoliDotVisualState.available,
    );
  }

  void markSnapped() {
    setVisualState(
      RangoliDotVisualState.snapped,
    );
  }

  void markCompleted() {
    setVisualState(
      RangoliDotVisualState.completed,
    );
  }

  void markHinted() {
    setVisualState(
      RangoliDotVisualState.hint,
    );
  }

  bool get _shouldPulse {
    return _visualState ==
            RangoliDotVisualState.available ||
        _visualState ==
            RangoliDotVisualState.snapped ||
        _visualState ==
            RangoliDotVisualState.hint;
  }

  @override
  void update(
    double dt,
  ) {
    super.update(dt);

    if (_shouldPulse) {
      _pulseTime += dt;

      if (_pulseTime >
          math.pi * 200) {
        _pulseTime = 0.0;
      }
    }
  }

  @override
  void render(
    Canvas canvas,
  ) {
    super.render(canvas);

    final center = Offset(
      size.x / 2,
      size.y / 2,
    );

    final pulse =
        _shouldPulse
            ? (math.sin(
                      _pulseTime * 4.5,
                    ) +
                    1.0) /
                2.0
            : 0.0;

    _drawGlow(
      canvas: canvas,
      center: center,
      pulse: pulse,
    );

    _drawOuterRing(
      canvas: canvas,
      center: center,
      pulse: pulse,
    );

    _drawDot(
      canvas: canvas,
      center: center,
      pulse: pulse,
    );
  }

  void _drawGlow({
    required Canvas canvas,
    required Offset center,
    required double pulse,
  }) {
    if (!_shouldPulse) {
      return;
    }

    final color =
        _stateColor;

    final radius =
        baseRadius *
        (2.2 + (pulse * 0.7));

    final opacity =
        0.10 + (pulse * 0.10);

    final paint = Paint()
      ..color = _withOpacity(
        color,
        opacity,
      )
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      center,
      radius,
      paint,
    );
  }

  void _drawOuterRing({
    required Canvas canvas,
    required Offset center,
    required double pulse,
  }) {
    if (_visualState ==
        RangoliDotVisualState.idle) {
      return;
    }

    final radius =
        baseRadius *
        (1.55 + (pulse * 0.12));

    final paint = Paint()
      ..color = _withOpacity(
        _stateColor,
        0.55,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(
      center,
      radius,
      paint,
    );
  }

  void _drawDot({
    required Canvas canvas,
    required Offset center,
    required double pulse,
  }) {
    final radius =
        _dotRadius(
      pulse,
    );

    final fillPaint = Paint()
      ..color = _stateColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final borderPaint = Paint()
      ..color = _borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth =
          _visualState ==
                  RangoliDotVisualState.snapped
              ? 2.0
              : 1.2
      ..isAntiAlias = true;

    canvas.drawCircle(
      center,
      radius,
      fillPaint,
    );

    canvas.drawCircle(
      center,
      radius,
      borderPaint,
    );

    if (_visualState ==
        RangoliDotVisualState.snapped) {
      _drawSnapCenter(
        canvas,
        center,
        radius,
      );
    }
  }

  void _drawSnapCenter(
    Canvas canvas,
    Offset center,
    double radius,
  ) {
    final paint = Paint()
      ..color = _ivory
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(
      center,
      radius * 0.34,
      paint,
    );
  }

  double _dotRadius(
    double pulse,
  ) {
    switch (_visualState) {
      case RangoliDotVisualState.idle:
        return isAnchor
            ? baseRadius
            : baseRadius * 0.75;

      case RangoliDotVisualState.available:
        return baseRadius *
            (1.08 + (pulse * 0.10));

      case RangoliDotVisualState.snapped:
        return baseRadius * 1.25;

      case RangoliDotVisualState.completed:
        return baseRadius * 1.05;

      case RangoliDotVisualState.hint:
        return baseRadius *
            (1.15 + (pulse * 0.12));
    }
  }

  Color get _stateColor {
    switch (_visualState) {
      case RangoliDotVisualState.idle:
        return _withOpacity(
          _deepPurple,
          isAnchor ? 0.72 : 0.42,
        );

      case RangoliDotVisualState.available:
        return _teal;

      case RangoliDotVisualState.snapped:
        return _magenta;

      case RangoliDotVisualState.completed:
        return _purple;

      case RangoliDotVisualState.hint:
        return _gold;
    }
  }

  Color get _borderColor {
    switch (_visualState) {
      case RangoliDotVisualState.idle:
        return _withOpacity(
          _purple,
          0.35,
        );

      case RangoliDotVisualState.available:
        return _deepPurple;

      case RangoliDotVisualState.snapped:
        return _deepPurple;

      case RangoliDotVisualState.completed:
        return _deepPurple;

      case RangoliDotVisualState.hint:
        return _magenta;
    }
  }

  Color _withOpacity(
    Color color,
    double opacity,
  ) {
    final alpha =
        (opacity.clamp(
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
