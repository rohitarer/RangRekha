import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

/// Large one-shot celebration shown after the entire
/// Rangoli level has been completed.
///
/// This effect is intentionally canvas-based and lightweight
/// so it remains suitable for low/mid-range Android devices.
///
/// Use CompletionEffect for individual path completion.
/// Use CelebrationEffect only for full level completion.
class CelebrationEffect extends PositionComponent {
  CelebrationEffect({
    required Vector2 position,
    double duration = 1.8,
    double radius = 120.0,
    int particleCount = 42,
    int? randomSeed,
  })  : _duration = duration.clamp(
          0.8,
          3.0,
        ),
        _radius = radius.clamp(
          60.0,
          220.0,
        ),
        _particleCount = particleCount.clamp(
          16,
          80,
        ),
        _random = math.Random(
          randomSeed,
        ),
        super(
          position: position,
          size: Vector2.zero(),
          anchor: Anchor.center,
        );

  final double _duration;
  final double _radius;
  final int _particleCount;
  final math.Random _random;

  final List<_CelebrationParticle>
      _particles =
      <_CelebrationParticle>[];

  final List<_CelebrationSparkle>
      _sparkles =
      <_CelebrationSparkle>[];

  double _elapsed = 0.0;

  bool _initialized = false;

  static const List<Color> _colors =
      <Color>[
    Color(0xFF4A2B8C),
    Color(0xFFD94C8E),
    Color(0xFFF6B73C),
    Color(0xFFF06A4D),
    Color(0xFF20C7C9),
  ];

  static const Color _ivory =
      Color(0xFFFFF7E8);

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

    _createParticles();
    _createSparkles();

    _initialized = true;
  }

  void _createParticles() {
    _particles.clear();

    for (
      var index = 0;
      index < _particleCount;
      index++
    ) {
      final angle =
          _random.nextDouble() *
          math.pi *
          2;

      final speed =
          _randomRange(
        _radius * 0.65,
        _radius * 1.35,
      );

      final velocity = Offset(
        math.cos(angle) * speed,
        math.sin(angle) * speed,
      );

      final particle =
          _CelebrationParticle(
        position: Offset.zero,
        velocity: velocity,
        color: _colors[
            _random.nextInt(
          _colors.length,
        )],
        radius: _randomRange(
          1.8,
          4.3,
        ),
        lifetime: _randomRange(
          _duration * 0.55,
          _duration * 0.95,
        ),
        delay: _randomRange(
          0.0,
          0.18,
        ),
        gravity: _randomRange(
          30.0,
          65.0,
        ),
        drag: _randomRange(
          0.8,
          1.7,
        ),
        rotation:
            _random.nextDouble() *
            math.pi *
            2,
        rotationSpeed:
            _randomRange(
          -5.0,
          5.0,
        ),
        shape:
            _random.nextBool()
                ? _ParticleShape.circle
                : _ParticleShape.diamond,
      );

      _particles.add(
        particle,
      );
    }
  }

  void _createSparkles() {
    _sparkles.clear();

    const sparkleCount = 14;

    for (
      var index = 0;
      index < sparkleCount;
      index++
    ) {
      final angle =
          (math.pi * 2) *
              (index /
                  sparkleCount) +
          _randomRange(
            -0.15,
            0.15,
          );

      _sparkles.add(
        _CelebrationSparkle(
          angle: angle,
          distance: _randomRange(
            _radius * 0.45,
            _radius * 0.95,
          ),
          size: _randomRange(
            2.0,
            4.5,
          ),
          delay: _randomRange(
            0.05,
            0.55,
          ),
          lifetime: _randomRange(
            0.45,
            0.85,
          ),
          color: _colors[
              _random.nextInt(
            _colors.length,
          )],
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

    for (final particle
        in _particles) {
      particle.update(
        dt: dt,
        globalTime: _elapsed,
      );
    }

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

    _drawCentralGlow(
      canvas,
    );

    _drawRings(
      canvas,
    );

    _drawParticles(
      canvas,
    );

    _drawSparkles(
      canvas,
    );
  }

  void _drawCentralGlow(
    Canvas canvas,
  ) {
    final t =
        progress;

    if (t > 0.65) {
      return;
    }

    final localT =
        (t / 0.65)
            .clamp(
              0.0,
              1.0,
            );

    final radius =
        _lerp(
      10.0,
      _radius * 0.55,
      _easeOutCubic(
        localT,
      ),
    );

    final opacity =
        (1.0 - localT) *
        0.24;

    final paint = Paint()
      ..color = _withOpacity(
        const Color(
          0xFFF6B73C,
        ),
        opacity,
      )
      ..style =
          PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(
      Offset.zero,
      radius,
      paint,
    );

    final centerPaint = Paint()
      ..color = _withOpacity(
        _ivory,
        (1.0 - localT) *
            0.55,
      )
      ..style =
          PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(
      Offset.zero,
      radius * 0.22,
      centerPaint,
    );
  }

  void _drawRings(
    Canvas canvas,
  ) {
    final t =
        progress;

    _drawRing(
      canvas: canvas,
      localT: t,
      radiusMultiplier: 0.9,
      color: const Color(
        0xFF4A2B8C,
      ),
      opacity: 0.55,
    );

    const secondDelay = 0.12;

    if (t > secondDelay) {
      final secondT =
          ((t - secondDelay) /
                  (1.0 -
                      secondDelay))
              .clamp(
                0.0,
                1.0,
              );

      _drawRing(
        canvas: canvas,
        localT: secondT,
        radiusMultiplier: 0.72,
        color: const Color(
          0xFFD94C8E,
        ),
        opacity: 0.42,
      );
    }

    const thirdDelay = 0.24;

    if (t > thirdDelay) {
      final thirdT =
          ((t - thirdDelay) /
                  (1.0 -
                      thirdDelay))
              .clamp(
                0.0,
                1.0,
              );

      _drawRing(
        canvas: canvas,
        localT: thirdT,
        radiusMultiplier: 0.55,
        color: const Color(
          0xFFF6B73C,
        ),
        opacity: 0.34,
      );
    }
  }

  void _drawRing({
    required Canvas canvas,
    required double localT,
    required double radiusMultiplier,
    required Color color,
    required double opacity,
  }) {
    final eased =
        _easeOutCubic(
      localT,
    );

    final radius =
        _radius *
        radiusMultiplier *
        eased;

    final fade =
        1.0 -
        localT;

    final paint = Paint()
      ..color = _withOpacity(
        color,
        fade * opacity,
      )
      ..style =
          PaintingStyle.stroke
      ..strokeWidth =
          _lerp(
        3.5,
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

  void _drawParticles(
    Canvas canvas,
  ) {
    for (final particle
        in _particles) {
      if (!particle.isVisible(
        _elapsed,
      )) {
        continue;
      }

      final opacity =
          particle.opacity(
        _elapsed,
      );

      final scale =
          particle.scale(
        _elapsed,
      );

      canvas.save();

      canvas.translate(
        particle.position.dx,
        particle.position.dy,
      );

      canvas.rotate(
        particle.rotation,
      );

      switch (particle.shape) {
        case _ParticleShape.circle:
          _drawCircleParticle(
            canvas: canvas,
            particle: particle,
            opacity: opacity,
            scale: scale,
          );

        case _ParticleShape.diamond:
          _drawDiamondParticle(
            canvas: canvas,
            particle: particle,
            opacity: opacity,
            scale: scale,
          );
      }

      canvas.restore();
    }
  }

  void _drawCircleParticle({
    required Canvas canvas,
    required _CelebrationParticle particle,
    required double opacity,
    required double scale,
  }) {
    final paint = Paint()
      ..color = _withOpacity(
        particle.color,
        opacity,
      )
      ..style =
          PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(
      Offset.zero,
      particle.radius *
          scale,
      paint,
    );
  }

  void _drawDiamondParticle({
    required Canvas canvas,
    required _CelebrationParticle particle,
    required double opacity,
    required double scale,
  }) {
    final radius =
        particle.radius *
        scale;

    final path = Path()
      ..moveTo(
        0,
        -radius * 1.5,
      )
      ..lineTo(
        radius,
        0,
      )
      ..lineTo(
        0,
        radius * 1.5,
      )
      ..lineTo(
        -radius,
        0,
      )
      ..close();

    final paint = Paint()
      ..color = _withOpacity(
        particle.color,
        opacity,
      )
      ..style =
          PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawPath(
      path,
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

      final t =
          (age /
                  sparkle.lifetime)
              .clamp(
                0.0,
                1.0,
              );

      final eased =
          _easeOutCubic(
        t,
      );

      final point = Offset(
        math.cos(
              sparkle.angle,
            ) *
            sparkle.distance *
            eased,
        math.sin(
              sparkle.angle,
            ) *
            sparkle.distance *
            eased,
      );

      final opacity =
          math.sin(
                math.pi * t,
              )
              .clamp(
                0.0,
                1.0,
              );

      final size =
          sparkle.size *
          (0.65 +
              (0.35 *
                  opacity));

      _drawSparkle(
        canvas: canvas,
        center: point,
        size: size,
        opacity: opacity,
        color: sparkle.color,
      );
    }
  }

  void _drawSparkle({
    required Canvas canvas,
    required Offset center,
    required double size,
    required double opacity,
    required Color color,
  }) {
    final glowPaint = Paint()
      ..color = _withOpacity(
        color,
        opacity * 0.16,
      )
      ..style =
          PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(
      center,
      size * 2.4,
      glowPaint,
    );

    final linePaint = Paint()
      ..color = _withOpacity(
        _ivory,
        opacity,
      )
      ..style =
          PaintingStyle.stroke
      ..strokeWidth =
          (size * 0.42)
              .clamp(
                0.8,
                1.8,
              )
              .toDouble()
      ..strokeCap =
          StrokeCap.round
      ..isAntiAlias = true;

    canvas.drawLine(
      Offset(
        center.dx - size,
        center.dy,
      ),
      Offset(
        center.dx + size,
        center.dy,
      ),
      linePaint,
    );

    canvas.drawLine(
      Offset(
        center.dx,
        center.dy - size,
      ),
      Offset(
        center.dx,
        center.dy + size,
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

enum _ParticleShape {
  circle,
  diamond,
}

class _CelebrationParticle {
  _CelebrationParticle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.radius,
    required this.lifetime,
    required this.delay,
    required this.gravity,
    required this.drag,
    required this.rotation,
    required this.rotationSpeed,
    required this.shape,
  });

  Offset position;
  Offset velocity;

  final Color color;

  final double radius;
  final double lifetime;
  final double delay;
  final double gravity;
  final double drag;

  double rotation;
  final double rotationSpeed;

  final _ParticleShape shape;

  double _age = 0.0;

  bool _started = false;

  void update({
    required double dt,
    required double globalTime,
  }) {
    if (globalTime < delay) {
      return;
    }

    if (!_started) {
      _started = true;
      _age = 0.0;
    }

    if (_age >= lifetime) {
      return;
    }

    _age += dt;

    final dragFactor =
        math.exp(
      -drag * dt,
    );

    velocity = Offset(
      velocity.dx *
          dragFactor,
      (velocity.dy *
              dragFactor) +
          (gravity * dt),
    );

    position = Offset(
      position.dx +
          (velocity.dx * dt),
      position.dy +
          (velocity.dy * dt),
    );

    rotation +=
        rotationSpeed * dt;
  }

  bool isVisible(
    double globalTime,
  ) {
    return globalTime >= delay &&
        _age < lifetime;
  }

  double opacity(
    double globalTime,
  ) {
    if (!isVisible(
      globalTime,
    )) {
      return 0.0;
    }

    final t =
        (_age / lifetime)
            .clamp(
              0.0,
              1.0,
            );

    if (t < 0.12) {
      return (t / 0.12)
          .clamp(
            0.0,
            1.0,
          );
    }

    return (1.0 -
            ((t - 0.12) /
                0.88))
        .clamp(
          0.0,
          1.0,
        );
  }

  double scale(
    double globalTime,
  ) {
    if (!isVisible(
      globalTime,
    )) {
      return 0.0;
    }

    final t =
        (_age / lifetime)
            .clamp(
              0.0,
              1.0,
            );

    return 1.0 -
        (t * 0.45);
  }
}

class _CelebrationSparkle {
  const _CelebrationSparkle({
    required this.angle,
    required this.distance,
    required this.size,
    required this.delay,
    required this.lifetime,
    required this.color,
  });

  final double angle;
  final double distance;
  final double size;
  final double delay;
  final double lifetime;
  final Color color;
}
