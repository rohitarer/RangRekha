import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _pulseController;

  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.88,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutBack,
      ),
    );

    _pulseAnimation = Tween<double>(
      begin: 0.97,
      end: 1.03,
    ).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    _entranceController.forward();

    _navigateToHome();
  }

  Future<void> _navigateToHome() async {
    await Future<void>.delayed(AppSizes.splashDuration);

    if (!mounted) return;

    await Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (
          context,
          animation,
          secondaryAnimation,
        ) {
          return const HomeScreen();
        },
        transitionDuration: const Duration(milliseconds: 550),
        reverseTransitionDuration: const Duration(milliseconds: 350),
        transitionsBuilder: (
          context,
          animation,
          secondaryAnimation,
          child,
        ) {
          final fade = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          );

          final scale = Tween<double>(
            begin: 1.03,
            end: 1,
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
          );

          return FadeTransition(
            opacity: fade,
            child: ScaleTransition(
              scale: scale,
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: AppColors.splashGradient,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const _BackgroundDecoration(),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.spaceLG,
                ),
                child: Column(
                  children: [
                    const Spacer(flex: 3),

                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: ScaleTransition(
                        scale: _scaleAnimation,
                        child: AnimatedBuilder(
                          animation: _pulseAnimation,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: _pulseAnimation.value,
                              child: child,
                            );
                          },
                          child: Image.asset(
                            'assets/images/branding/'
                            'rr_full_logo_lockup.png',
                            width:
                                MediaQuery.sizeOf(context).width * 0.88,
                            fit: BoxFit.contain,
                            errorBuilder: (
                              context,
                              error,
                              stackTrace,
                            ) {
                              return const _FallbackLogo();
                            },
                          ),
                        ),
                      ),
                    ),

                    const Spacer(flex: 2),

                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: const _LoadingSection(),
                    ),

                    const SizedBox(
                      height: AppSizes.spaceXL,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingSection extends StatelessWidget {
  const _LoadingSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppColors.gold,
          ),
        ),

        const SizedBox(
          height: AppSizes.spaceMD,
        ),

        Text(
          'Draw • Discover • Create',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.white.withValues(
                  alpha: 0.78,
                ),
                fontWeight: FontWeight.w500,
                letterSpacing: 1.1,
              ),
        ),
      ],
    );
  }
}

class _FallbackLogo extends StatelessWidget {
  const _FallbackLogo();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/branding/rr_logo_mark.png',
          width: 130,
          height: 130,
          fit: BoxFit.contain,
        ),

        const SizedBox(
          height: AppSizes.spaceMD,
        ),

        Image.asset(
          'assets/images/branding/rr_wordmark.png',
          width: 240,
          fit: BoxFit.contain,
        ),
      ],
    );
  }
}

class _BackgroundDecoration extends StatelessWidget {
  const _BackgroundDecoration();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _SplashDecorationPainter(),
        size: Size.infinite,
      ),
    );
  }
}

class _SplashDecorationPainter extends CustomPainter {
  static const List<Offset> _dots = [
    Offset(0.10, 0.14),
    Offset(0.20, 0.09),
    Offset(0.87, 0.16),
    Offset(0.92, 0.30),
    Offset(0.08, 0.72),
    Offset(0.17, 0.84),
    Offset(0.88, 0.77),
    Offset(0.78, 0.90),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()
      ..color = AppColors.gold.withValues(
        alpha: 0.20,
      );

    final ringPaint = Paint()
      ..color = AppColors.magenta.withValues(
        alpha: 0.10,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (var i = 0; i < _dots.length; i++) {
      final point = Offset(
        _dots[i].dx * size.width,
        _dots[i].dy * size.height,
      );

      canvas.drawCircle(
        point,
        i.isEven ? 4 : 3,
        dotPaint,
      );

      if (i % 3 == 0) {
        canvas.drawCircle(
          point,
          13,
          ringPaint,
        );
      }
    }

    final decorativePaint = Paint()
      ..color = AppColors.teal.withValues(
        alpha: 0.055,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final center = Offset(
      size.width / 2,
      size.height * 0.44,
    );

    for (var i = 0; i < 8; i++) {
      final angle = (math.pi * 2 / 8) * i;

      canvas.save();
      canvas.translate(
        center.dx,
        center.dy,
      );
      canvas.rotate(angle);

      final rect = Rect.fromCenter(
        center: const Offset(0, -155),
        width: 36,
        height: 90,
      );

      canvas.drawOval(
        rect,
        decorativePaint,
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(
    covariant CustomPainter oldDelegate,
  ) {
    return false;
  }
}