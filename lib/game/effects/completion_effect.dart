import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

/// Lightweight visual effect shown when a valid Rangoli path
/// is successfully completed.
///
/// Intended flow:
///
/// valid path
///     ↓
/// CompletionEffect
///     ↓
/// powder + glow + expanding rings
///
/// This is deliberately lightweight so it performs well on
/// low and mid-range Android devices.
class CompletionEffect extends PositionComponent {
  CompletionEffect({
    required Vector2 position,
    Color color = const Color(0xFF4A2B8C),
    double duration = 0.75,
    double maxRadius = 42.0,
    int sparkleCount = 10,
    int? randomSeed,
  })  : _color = color,
        _duration = duration.clamp(
          0.2,
          2.0,
        ),
        _maxRadius = maxRadius.clamp(
          12.0,
          100.0,
        ),
        _sparkleCount = sparkleCount.clamp(
          4,
          30,
        ),
        _random = math.Random(
          randomSeed,
        ),
        super(
          position: position,
          size: Vector2.zero(),
          anchor: Anchor.center,
        );

  final Color _color;

  final double _duration;

  final double _maxRadius;

  final int _sparkleCount;

  final math.Random _random;

  final List<_CompletionSparkle>
      _sparkles =
      <_CompletionSparkle>[];

  double _elapsed = 0.0;

  bool _initialized = false;

  double get progress {
    if (_duration <= 0) {
      return 1.0;
    }

    return (_elapsed / _duration)
        .clamp(
          0.0,
          1.0,
        );
  }

  bool get isFinished =>
      progress >= 1.0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _createSparkles();

    _initialized = true;
  }

  void _createSparkles() {
    _sparkles.clear();

    for (
      var index = 0;
      index < _sparkleCount;
      index++
    ) {
      final angle =
          (math.pi * 2) *
          (index / _sparkleCount) +
          _randomRange(
            -0.18,
            0.18,
          );

      final distance =
          _randomRange(
        _maxRadius * 0.45,
        _maxRadius,
      );

      final startDelay =
          _randomRange(
        0.0,
        _duration * 0.18,
      );

      final lifetime =
          _randomRange(
        _duration * 0.45,
        _duration * 0.8,
      );

      final size =
          _randomRange(
        1.4,
        3.2,
      );

      _sparkles.add(
        _CompletionSparkle(
          angle: angle,
          distance: distance,
          delay: startDelay,
          lifetime: lifetime,
          size: size,
        ),
      );
    }
  }

  @override
  void update(
    double dt,
  ) {
    super.update(dt);

    if (!_initialized ||
        dt <= 0) {
      return;
    }

    _elapsed += dt;

    if (_elapsed >=
        _duration) {
      removeFromParent();
    }
  }

  @override
  void render(
    Canvas canvas,
  ) {
    super.render(canvas);

    if (!_initialized) {
      return;
    }

    final t =
        progress;

    _drawGlow(
      canvas,
      t,
    );

    _drawFirstRing(
      canvas,
      t,
    );

    _drawSecondRing(
      canvas,
      t,
    );

    _drawCenterFlash(
      canvas,
      t,
    );

    _drawSparkles(
      canvas,
    );
  }

  void _drawGlow(
    Canvas canvas,
    double t,
  ) {
    final eased =
        _easeOutCubic(
      t,
    );

    final radius =
        _maxRadius *
        (0.35 +
            (eased * 0.75));

    final opacity =
        (1.0 - t) * 0.18;

    final paint = Paint()
      ..color = _withOpacity(
        _color,
        opacity,
      )
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(
      Offset.zero,
      radius,
      paint,
    );
  }

  void _drawFirstRing(
    Canvas canvas,
    double t,
  ) {
    final eased =
        _easeOutCubic(
      t,
    );

    final radius =
        _maxRadius *
        eased;

    final opacity =
        (1.0 - t)
            .clamp(
              0.0,
              1.0,
            );

    final paint = Paint()
      ..color = _withOpacity(
        _color,
        opacity * 0.75,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth =
          _lerp(
        3.0,
        1.0,
        t,
      )
      ..isAntiAlias = true;

    canvas.drawCircle(
      Offset.zero,
      radius,
      paint,
    );
  }

  void _drawSecondRing(
    Canvas canvas,
    double t,
  ) {
    const delay = 0.18;

    if (t <= delay) {
      return;
    }

    final localT =
        ((t - delay) /
                (1.0 - delay))
            .clamp(
              0.0,
              1.0,
            );

    final eased =
        _easeOutCubic(
      localT,
    );

    final radius =
        _maxRadius *
        0.82 *
        eased;

    final opacity =
        1.0 - localT;

    final paint = Paint()
      ..color = _withOpacity(
        _color,
        opacity * 0.42,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth =
          _lerp(
        2.0,
        0.8,
        localT,
      )
      ..isAntiAlias = true;

    canvas.drawCircle(
      Offset.zero,
      radius,
      paint,
    );
  }

  void _drawCenterFlash(
    Canvas canvas,
    double t,
  ) {
    if (t > 0.42) {
      return;
    }

    final localT =
        (t / 0.42)
            .clamp(
              0.0,
              1.0,
            );

    final radius =
        _lerp(
      4.0,
      _maxRadius * 0.28,
      _easeOutCubic(
        localT,
      ),
    );

    final opacity =
        1.0 - localT;

    final paint = Paint()
      ..color = _withOpacity(
        const Color(
          0xFFFFF7E8,
        ),
        opacity * 0.72,
      )
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(
      Offset.zero,
      radius,
      paint,
    );
  }

  void _drawSparkles(
    Canvas canvas,
  ) {
    for (final sparkle
        in _sparkles) {
      final age =
          _elapsed -
          sparkle.delay;

      if (age < 0 ||
          age >
              sparkle.lifetime) {
        continue;
      }

      final life =
          (age /
                  sparkle.lifetime)
              .clamp(
                0.0,
                1.0,
              );

      final eased =
          _easeOutCubic(
        life,
      );

      final distance =
          sparkle.distance *
          eased;

      final point = Offset(
        math.cos(
              sparkle.angle,
            ) *
            distance,
        math.sin(
              sparkle.angle,
            ) *
            distance,
      );

      final opacity =
          (1.0 - life)
              .clamp(
                0.0,
                1.0,
              );

      final scale =
          _lerp(
        1.0,
        0.35,
        life,
      );

      _drawSparkle(
        canvas: canvas,
        center: point,
        radius:
            sparkle.size *
            scale,
        opacity:
            opacity,
      );
    }
  }

  void _drawSparkle({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double opacity,
  }) {
    final glowPaint = Paint()
      ..color = _withOpacity(
        _color,
        opacity * 0.16,
      )
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(
      center,
      radius * 2.2,
      glowPaint,
    );

    final paint = Paint()
      ..color = _withOpacity(
        _color,
        opacity,
      )
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    canvas.drawCircle(
      center,
      radius * 0.65,
      paint,
    );

    final linePaint = Paint()
      ..color = _withOpacity(
        const Color(
          0xFFFFF7E8,
        ),
        opacity * 0.9,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth =
          (radius * 0.45)
              .clamp(
                0.7,
                1.5,
              )
              .toDouble()
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    canvas.drawLine(
      Offset(
        center.dx -
            radius,
        center.dy,
      ),
      Offset(
        center.dx +
            radius,
        center.dy,
      ),
      linePaint,
    );

    canvas.drawLine(
      Offset(
        center.dx,
        center.dy -
            radius,
      ),
      Offset(
        center.dx,
        center.dy +
            radius,
      ),
      linePaint,
    );
  }

  double _randomRange(
    double minimum,
    double maximum,
  ) {
    return minimum +
        (_random.nextDouble() *
            (maximum -
                minimum));
  }

  static double _lerp(
    double start,
    double end,
    double t,
  ) {
    final safeT =
        t.clamp(
      0.0,
      1.0,
    );

    return start +
        ((end - start) *
            safeT);
  }

  static double _easeOutCubic(
    double t,
  ) {
    final safeT =
        t.clamp(
      0.0,
      1.0,
    );

    final inverse =
        1.0 - safeT;

    return 1.0 -
        (inverse *
            inverse *
            inverse);
  }

  static Color _withOpacity(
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

class _CompletionSparkle {
  const _CompletionSparkle({
    required this.angle,
    required this.distance,
    required this.delay,
    required this.lifetime,
    required this.size,
  });

  final double angle;

  final double distance;

  final double delay;

  final double lifetime;

  final double size;
}
