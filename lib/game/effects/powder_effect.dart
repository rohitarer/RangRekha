import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

/// Lightweight Rangoli powder particle effect.
///
/// Intended uses:
/// - snapping onto a dot
/// - completing a valid path
/// - small hint feedback
///
/// The effect removes itself automatically after all particles expire.
class PowderEffect extends PositionComponent {
  PowderEffect({
    required Vector2 position,
    Color color = const Color(0xFFD94C8E),
    int particleCount = 18,
    double spreadRadius = 32.0,
    double duration = 0.65,
    int? randomSeed,
  })  : _baseColor = color,
        _particleCount = particleCount.clamp(1, 80),
        _spreadRadius = spreadRadius.clamp(4.0, 120.0),
        _duration = duration.clamp(0.15, 2.0),
        _random = math.Random(randomSeed),
        super(
          position: position,
          size: Vector2.zero(),
          anchor: Anchor.center,
        );

  final Color _baseColor;
  final int _particleCount;
  final double _spreadRadius;
  final double _duration;
  final math.Random _random;

  final List<_PowderParticle> _particles =
      <_PowderParticle>[];

  double _elapsed = 0.0;

  bool _initialized = false;

  /// True while at least one powder particle is visible.
  bool get isActive =>
      _particles.isNotEmpty &&
      _elapsed < _duration;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _createParticles();

    _initialized = true;
  }

  void _createParticles() {
    _particles.clear();

    for (var index = 0;
        index < _particleCount;
        index++) {
      final angle =
          _random.nextDouble() *
          math.pi *
          2;

      final speed =
          _lerp(
        18.0,
        _spreadRadius * 1.85,
        _random.nextDouble(),
      );

      final velocity = Offset(
        math.cos(angle) * speed,
        math.sin(angle) * speed,
      );

      final startingDistance =
          _random.nextDouble() * 4.0;

      final startOffset = Offset(
        math.cos(angle) *
            startingDistance,
        math.sin(angle) *
            startingDistance,
      );

      final radius =
          _lerp(
        1.1,
        3.4,
        _random.nextDouble(),
      );

      final lifetime =
          _duration *
          _lerp(
            0.65,
            1.0,
            _random.nextDouble(),
          );

      final drag =
          _lerp(
        1.7,
        3.2,
        _random.nextDouble(),
      );

      final gravity =
          _lerp(
        5.0,
        18.0,
        _random.nextDouble(),
      );

      final opacity =
          _lerp(
        0.55,
        0.95,
        _random.nextDouble(),
      );

      _particles.add(
        _PowderParticle(
          position:
              startOffset,
          velocity:
              velocity,
          radius:
              radius,
          lifetime:
              lifetime,
          drag:
              drag,
          gravity:
              gravity,
          opacity:
              opacity,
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

    var hasLivingParticles = false;

    for (final particle
        in _particles) {
      if (!particle.isAlive) {
        continue;
      }

      particle.update(dt);

      if (particle.isAlive) {
        hasLivingParticles = true;
      }
    }

    if (!hasLivingParticles ||
        _elapsed >= _duration) {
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

    for (final particle
        in _particles) {
      if (!particle.isAlive) {
        continue;
      }

      _drawParticle(
        canvas,
        particle,
      );
    }
  }

  void _drawParticle(
    Canvas canvas,
    _PowderParticle particle,
  ) {
    final life =
        particle.lifeProgress;

    final fade =
        1.0 -
        _easeOut(
          life,
        );

    final opacity =
        (particle.opacity * fade)
            .clamp(
              0.0,
              1.0,
            );

    if (opacity <= 0) {
      return;
    }

    final radius =
        particle.radius *
        _lerp(
          1.0,
          0.45,
          life,
        );

    final softPaint = Paint()
      ..color = _withOpacity(
        _baseColor,
        opacity * 0.18,
      )
      ..style =
          PaintingStyle.fill
      ..isAntiAlias = true;

    final particlePaint = Paint()
      ..color = _withOpacity(
        _baseColor,
        opacity,
      )
      ..style =
          PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(
      particle.position,
      radius * 1.8,
      softPaint,
    );

    canvas.drawCircle(
      particle.position,
      radius,
      particlePaint,
    );
  }

  static double _lerp(
    double start,
    double end,
    double t,
  ) {
    return start +
        ((end - start) *
            t.clamp(
              0.0,
              1.0,
            ));
  }

  static double _easeOut(
    double t,
  ) {
    final value =
        t.clamp(
      0.0,
      1.0,
    );

    return 1.0 -
        ((1.0 - value) *
            (1.0 - value));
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

class _PowderParticle {
  _PowderParticle({
    required this.position,
    required this.velocity,
    required this.radius,
    required this.lifetime,
    required this.drag,
    required this.gravity,
    required this.opacity,
  });

  Offset position;
  Offset velocity;

  final double radius;
  final double lifetime;
  final double drag;
  final double gravity;
  final double opacity;

  double age = 0.0;

  bool get isAlive =>
      age < lifetime;

  double get lifeProgress {
    if (lifetime <= 0) {
      return 1.0;
    }

    return (age / lifetime)
        .clamp(
          0.0,
          1.0,
        );
  }

  void update(
    double dt,
  ) {
    age += dt;

    if (!isAlive) {
      return;
    }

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
  }
}