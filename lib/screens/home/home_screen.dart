import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../state/progress_controller.dart';
import '../../widgets/coin_counter.dart';
import '../levels/level_map_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _playController;
  late final AnimationController _floatController;

  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _playScaleAnimation;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 750,
      ),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(
        0,
        0.08,
      ),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutCubic,
      ),
    );

    _playController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 1300,
      ),
    )..repeat(
        reverse: true,
      );

    _playScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.035,
    ).animate(
      CurvedAnimation(
        parent: _playController,
        curve: Curves.easeInOut,
      ),
    );

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 2600,
      ),
    )..repeat(
        reverse: true,
      );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _playController.dispose();
    _floatController.dispose();

    super.dispose();
  }

  void _onPlayPressed() {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (
          context,
          animation,
          secondaryAnimation,
        ) {
          return const LevelMapScreen();
        },
        transitionDuration: const Duration(
          milliseconds: 450,
        ),
        reverseTransitionDuration: const Duration(
          milliseconds: 350,
        ),
        transitionsBuilder: (
          context,
          animation,
          secondaryAnimation,
          child,
        ) {
          final fadeAnimation = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          );

          final slideAnimation = Tween<Offset>(
            begin: const Offset(
              0.06,
              0,
            ),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
          );

          return FadeTransition(
            opacity: fadeAnimation,
            child: SlideTransition(
              position: slideAnimation,
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _onSettingsPressed() {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (
          context,
          animation,
          secondaryAnimation,
        ) {
          return const SettingsScreen();
        },
        transitionDuration: const Duration(
          milliseconds: 400,
        ),
        reverseTransitionDuration: const Duration(
          milliseconds: 300,
        ),
        transitionsBuilder: (
          context,
          animation,
          secondaryAnimation,
          child,
        ) {
          final fadeAnimation = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          );

          final slideAnimation = Tween<Offset>(
            begin: const Offset(
              0.05,
              0,
            ),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
          );

          return FadeTransition(
            opacity: fadeAnimation,
            child: SlideTransition(
              position: slideAnimation,
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _HomeBackground(),

          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spaceLG,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(
                        height: AppSizes.spaceSM,
                      ),

                      _TopBar(
                        onSettingsPressed:
                            _onSettingsPressed,
                      ),

                      const Spacer(),

                      _buildBranding(),

                      const SizedBox(
                        height: AppSizes.spaceXL,
                      ),

                      const _PlayerStats(),

                      const SizedBox(
                        height: AppSizes.spaceXL,
                      ),

                      _buildPlayButton(),

                      const SizedBox(
                        height: AppSizes.spaceMD,
                      ),

                      Text(
                        'Continue your Rangoli journey',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(
                              color:
                                  AppColors.textSecondary,
                              fontWeight:
                                  FontWeight.w500,
                            ),
                      ),

                      const Spacer(),

                      _JourneyPreview(
                        onTap: _onPlayPressed,
                      ),

                      const SizedBox(
                        height: AppSizes.spaceLG,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBranding() {
    return AnimatedBuilder(
      animation: _floatController,
      builder: (
        context,
        child,
      ) {
        final offset = math.sin(
              _floatController.value * math.pi,
            ) *
            5;

        return Transform.translate(
          offset: Offset(
            0,
            -offset,
          ),
          child: child,
        );
      },
      child: Column(
        children: [
          Image.asset(
            'assets/images/branding/rr_logo_mark.png',
            width: 115,
            height: 115,
            fit: BoxFit.contain,
          ),

          const SizedBox(
            height: AppSizes.spaceSM,
          ),

          Image.asset(
            'assets/images/branding/rr_wordmark.png',
            width: 240,
            fit: BoxFit.contain,
          ),

          const SizedBox(
            height: AppSizes.spaceXS,
          ),

          Text(
            'RANGOLI PUZZLE',
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2.4,
                ),
          ),
        ],
      ),
    );
  }

  /// Keep the original hero PLAY button.
  Widget _buildPlayButton() {
    return ScaleTransition(
      scale: _playScaleAnimation,
      child: GestureDetector(
        onTap: _onPlayPressed,
        child: Container(
          height: AppSizes.playButtonHeight,
          constraints: const BoxConstraints(
            minWidth: AppSizes.playButtonMinWidth,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spaceXXL,
          ),
          decoration: BoxDecoration(
            gradient: AppColors.playButtonGradient,
            borderRadius: AppSizes.buttonRadius,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(
                  alpha: 0.30,
                ),
                blurRadius: 20,
                offset: const Offset(
                  0,
                  9,
                ),
              ),
              BoxShadow(
                color: AppColors.magenta.withValues(
                  alpha: 0.18,
                ),
                blurRadius: 28,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.play_arrow_rounded,
                color: AppColors.white,
                size: 34,
              ),

              const SizedBox(
                width: AppSizes.spaceXS,
              ),

              Text(
                'PLAY',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.6,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.onSettingsPressed,
  });

  final VoidCallback onSettingsPressed;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Consumer<ProgressController>(
      builder: (
        context,
        progressController,
        child,
      ) {
        return Row(
          children: [
            if (progressController.isLoading)
              const _CoinCounterLoading()
            else
              CoinCounter(
                coins: progressController.totalCoins,
                compact: true,
              ),

            const Spacer(),

            Material(
              color: AppColors.surface.withValues(
                alpha: 0.92,
              ),
              elevation: 2,
              shadowColor:
                  AppColors.deepPurple.withValues(
                alpha: 0.12,
              ),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onSettingsPressed,
                child: const SizedBox(
                  width: AppSizes.iconButtonSize,
                  height: AppSizes.iconButtonSize,
                  child: Icon(
                    Icons.settings_rounded,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CoinCounterLoading extends StatelessWidget {
  const _CoinCounterLoading();

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width: 78,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(
          AppSizes.radiusXL,
        ),
        border: Border.all(
          color: AppColors.divider,
        ),
      ),
      alignment: Alignment.center,
      child: const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _PlayerStats extends StatelessWidget {
  const _PlayerStats();

  @override
  Widget build(
    BuildContext context,
  ) {
    return Consumer<ProgressController>(
      builder: (
        context,
        progressController,
        child,
      ) {
        if (progressController.isLoading) {
          return const _PlayerStatsLoading();
        }

        return Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.flag_rounded,
                iconColor: AppColors.primary,
                value:
                    '${progressController.currentLevel}',
                label: 'LEVEL',
              ),
            ),

            const SizedBox(
              width: AppSizes.spaceSM,
            ),

            Expanded(
              child: _StatCard(
                icon: Icons.star_rounded,
                iconColor: AppColors.gold,
                value:
                    '${progressController.totalStars}',
                label: 'STARS',
              ),
            ),

            const SizedBox(
              width: AppSizes.spaceSM,
            ),

            Expanded(
              child: _StatCard(
                icon:
                    progressController.isCampaignComplete
                        ? Icons
                            .workspace_premium_rounded
                        : Icons
                            .auto_awesome_rounded,
                iconColor:
                    progressController.isCampaignComplete
                        ? AppColors.gold
                        : AppColors.teal,
                value:
                    '${progressController.completedLevels}',
                label: 'DONE',
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PlayerStatsLoading extends StatelessWidget {
  const _PlayerStatsLoading();

  @override
  Widget build(
    BuildContext context,
  ) {
    return Row(
      children: List.generate(
        3,
        (
          index,
        ) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index < 2
                    ? AppSizes.spaceSM
                    : 0,
              ),
              child: Container(
                height: 82,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(
                    AppSizes.radiusLG,
                  ),
                  border: Border.all(
                    color: AppColors.divider,
                  ),
                ),
                alignment: Alignment.center,
                child: const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spaceXS,
        vertical: AppSizes.spaceSM,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(
          alpha: 0.90,
        ),
        borderRadius: BorderRadius.circular(
          AppSizes.radiusLG,
        ),
        border: Border.all(
          color: AppColors.white.withValues(
            alpha: 0.70,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withValues(
              alpha: 0.07,
            ),
            blurRadius: 15,
            offset: const Offset(
              0,
              6,
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: iconColor,
            size: AppSizes.iconMD,
          ),

          const SizedBox(
            height: AppSizes.spaceXXS,
          ),

          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(
                  color: AppColors.deepPurple,
                  fontWeight: FontWeight.w800,
                ),
          ),

          Text(
            label,
            maxLines: 1,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _JourneyPreview extends StatelessWidget {
  const _JourneyPreview({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Consumer<ProgressController>(
      builder: (
        context,
        progressController,
        child,
      ) {
        if (progressController.isLoading) {
          return const SizedBox(
            height: 80,
          );
        }

        final completed =
            progressController.completedLevels;

        final title = completed == 0
            ? 'Your journey begins'
            : progressController.isCampaignComplete
                ? 'Journey complete'
                : 'Level ${progressController.currentLevel} awaits';

        final subtitle =
            progressController.isCampaignComplete
                ? 'You mastered all 100 Rangolis'
                : '$completed of 100 Rangolis completed';

        final progress =
            progressController.campaignProgress.clamp(
          0.0,
          1.0,
        );

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(
              AppSizes.radiusLG,
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(
                AppSizes.spaceMD,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(
                  alpha: 0.88,
                ),
                borderRadius: BorderRadius.circular(
                  AppSizes.radiusLG,
                ),
                border: Border.all(
                  color: AppColors.gold.withValues(
                    alpha: 0.24,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color:
                        AppColors.deepPurple.withValues(
                      alpha: 0.05,
                    ),
                    blurRadius: 18,
                    offset: const Offset(
                      0,
                      6,
                    ),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      gradient:
                          AppColors.rewardGradient,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      progressController
                              .isCampaignComplete
                          ? Icons
                              .workspace_premium_rounded
                          : Icons
                              .auto_awesome_rounded,
                      color: AppColors.white,
                    ),
                  ),

                  const SizedBox(
                    width: AppSizes.spaceMD,
                  ),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow:
                              TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                color:
                                    AppColors.deepPurple,
                                fontWeight:
                                    FontWeight.w700,
                              ),
                        ),

                        const SizedBox(
                          height: 2,
                        ),

                        Text(
                          subtitle,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: AppColors
                                    .textSecondary,
                              ),
                        ),

                        const SizedBox(
                          height: 7,
                        ),

                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(
                            20,
                          ),
                          child:
                              LinearProgressIndicator(
                            value: progress,
                            minHeight: 5,
                            backgroundColor:
                                AppColors.divider,
                            valueColor:
                                const AlwaysStoppedAnimation<
                                    Color>(
                              AppColors.teal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(
                    width: AppSizes.spaceSM,
                  ),

                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Richer premium background.
///
/// Still intentionally subtle so the logo and PLAY button remain
/// the visual focus.
class _HomeBackground extends StatelessWidget {
  const _HomeBackground();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [
            0.0,
            0.28,
            0.58,
            0.82,
            1.0,
          ],
          colors: [
            // Light lavender top
            Color(0xFFE9DAFF),

            // Soft violet
            Color(0xFFDCC4FF),

            // Main lavender
            Color(0xFFCDB0F5),

            // Slightly deeper purple
            Color(0xFFBE9AE8),

            // Warm purple bottom
            Color(0xFFD4B9F3),
          ],
        ),
      ),
      child: CustomPaint(
        painter: _HomeBackgroundPainter(),
      ),
    );
  }
}

class _HomeBackgroundPainter extends CustomPainter {
  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    _draw3DGlows(
      canvas,
      size,
    );

    _drawTopRangoli(
      canvas,
      size,
    );

    _drawBottomRangoli(
      canvas,
      size,
    );

    _drawFloatingShapes(
      canvas,
      size,
    );

    _drawLogoHalo(
      canvas,
      size,
    );

    _drawDecorativeDots(
      canvas,
      size,
    );

    _drawBottomDepth(
      canvas,
      size,
    );
  }

  void _draw3DGlows(
    Canvas canvas,
    Size size,
  ) {
    _drawGlow(
      canvas,
      center: Offset(
        size.width * 0.50,
        size.height * 0.27,
      ),
      radius: size.width * 0.58,
      innerColor: const Color(
        0xFFF7EFFF,
      ),
      outerColor: AppColors.primary,
      innerAlpha: 0.45,
      outerAlpha: 0.05,
    );

    _drawGlow(
      canvas,
      center: Offset(
        size.width * 1.02,
        size.height * 0.52,
      ),
      radius: size.width * 0.50,
      innerColor: AppColors.magenta,
      outerColor: AppColors.deepPurple,
      innerAlpha: 0.16,
      outerAlpha: 0.04,
    );

    _drawGlow(
      canvas,
      center: Offset(
        -size.width * 0.05,
        size.height * 0.76,
      ),
      radius: size.width * 0.52,
      innerColor: const Color(
        0xFFF2C6FF,
      ),
      outerColor: AppColors.primary,
      innerAlpha: 0.22,
      outerAlpha: 0.03,
    );
  }

  void _drawGlow(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color innerColor,
    required Color outerColor,
    required double innerAlpha,
    required double outerAlpha,
  }) {
    final rect = Rect.fromCircle(
      center: center,
      radius: radius,
    );

    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          innerColor.withValues(
            alpha: innerAlpha,
          ),
          innerColor.withValues(
            alpha: innerAlpha * 0.45,
          ),
          outerColor.withValues(
            alpha: outerAlpha,
          ),
          Colors.transparent,
        ],
        stops: const [
          0.0,
          0.38,
          0.72,
          1.0,
        ],
      ).createShader(
        rect,
      );

    canvas.drawCircle(
      center,
      radius,
      paint,
    );
  }

  void _drawTopRangoli(
    Canvas canvas,
    Size size,
  ) {
    final shadowPaint = Paint()
      ..color = AppColors.deepPurple.withValues(
        alpha: 0.12,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..isAntiAlias = true;

    final highlightPaint = Paint()
      ..color = Colors.white.withValues(
        alpha: 0.20,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..isAntiAlias = true;

    final purplePaint = Paint()
      ..color = AppColors.primary.withValues(
        alpha: 0.18,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..isAntiAlias = true;

    final center = Offset(
      -24,
      size.height * 0.19,
    );

    /// Dark offset gives the Rangoli a lifted / embossed look.
    _drawFlower(
      canvas,
      center: center +
          const Offset(
            5,
            7,
          ),
      radius: 108,
      petals: 8,
      paint: shadowPaint,
    );

    _drawFlower(
      canvas,
      center: center,
      radius: 108,
      petals: 8,
      paint: purplePaint,
    );

    _drawFlower(
      canvas,
      center: center -
          const Offset(
            2,
            3,
          ),
      radius: 102,
      petals: 8,
      paint: highlightPaint,
    );
  }

  void _drawBottomRangoli(
    Canvas canvas,
    Size size,
  ) {
    final shadowPaint = Paint()
      ..color = AppColors.deepPurple.withValues(
        alpha: 0.13,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..isAntiAlias = true;

    final mainPaint = Paint()
      ..color = AppColors.magenta.withValues(
        alpha: 0.16,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..isAntiAlias = true;

    final highlightPaint = Paint()
      ..color = Colors.white.withValues(
        alpha: 0.16,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..isAntiAlias = true;

    final center = Offset(
      size.width + 22,
      size.height * 0.72,
    );

    _drawFlower(
      canvas,
      center: center +
          const Offset(
            6,
            8,
          ),
      radius: 145,
      petals: 10,
      paint: shadowPaint,
    );

    _drawFlower(
      canvas,
      center: center,
      radius: 145,
      petals: 10,
      paint: mainPaint,
    );

    _drawFlower(
      canvas,
      center: center -
          const Offset(
            2,
            3,
          ),
      radius: 138,
      petals: 10,
      paint: highlightPaint,
    );
  }

  void _drawLogoHalo(
    Canvas canvas,
    Size size,
  ) {
    final center = Offset(
      size.width * 0.50,
      size.height * 0.31,
    );

    final outerShadow = Paint()
      ..color = AppColors.deepPurple.withValues(
        alpha: 0.10,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..isAntiAlias = true;

    final outerPaint = Paint()
      ..color = AppColors.primary.withValues(
        alpha: 0.10,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..isAntiAlias = true;

    final highlightPaint = Paint()
      ..color = Colors.white.withValues(
        alpha: 0.22,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..isAntiAlias = true;

    final radius =
        size.width * 0.32;

    canvas.drawCircle(
      center +
          const Offset(
            3,
            5,
          ),
      radius,
      outerShadow,
    );

    canvas.drawCircle(
      center,
      radius,
      outerPaint,
    );

    canvas.drawCircle(
      center -
          const Offset(
            1,
            2,
          ),
      radius - 5,
      highlightPaint,
    );

    for (var i = 0; i < 12; i++) {
      final angle =
          (math.pi * 2 / 12) * i;

      final position = Offset(
        center.dx +
            math.cos(angle) *
                radius,
        center.dy +
            math.sin(angle) *
                radius,
      );

      _drawRaisedDot(
        canvas,
        position,
        radius: 3,
        color: AppColors.gold,
      );
    }
  }

  void _drawFloatingShapes(
    Canvas canvas,
    Size size,
  ) {
    final shapes = <_FloatingCircle>[
      _FloatingCircle(
        position: Offset(
          size.width * 0.10,
          size.height * 0.42,
        ),
        radius: 13,
        color: AppColors.magenta,
      ),
      _FloatingCircle(
        position: Offset(
          size.width * 0.91,
          size.height * 0.35,
        ),
        radius: 18,
        color: AppColors.gold,
      ),
      _FloatingCircle(
        position: Offset(
          size.width * 0.07,
          size.height * 0.62,
        ),
        radius: 9,
        color: AppColors.teal,
      ),
      _FloatingCircle(
        position: Offset(
          size.width * 0.91,
          size.height * 0.57,
        ),
        radius: 11,
        color: AppColors.magenta,
      ),
      _FloatingCircle(
        position: Offset(
          size.width * 0.17,
          size.height * 0.84,
        ),
        radius: 15,
        color: AppColors.gold,
      ),
    ];

    for (final shape in shapes) {
      _draw3DCircle(
        canvas,
        shape,
      );
    }
  }

  void _draw3DCircle(
    Canvas canvas,
    _FloatingCircle circle,
  ) {
    final shadowPaint = Paint()
      ..color = AppColors.deepPurple.withValues(
        alpha: 0.16,
      )
      ..isAntiAlias = true;

    canvas.drawCircle(
      circle.position +
          const Offset(
            3,
            5,
          ),
      circle.radius,
      shadowPaint,
    );

    final bounds = Rect.fromCircle(
      center: circle.position,
      radius: circle.radius,
    );

    final gradientPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(
          -0.45,
          -0.50,
        ),
        radius: 1.0,
        colors: [
          Colors.white.withValues(
            alpha: 0.65,
          ),
          circle.color.withValues(
            alpha: 0.45,
          ),
          circle.color.withValues(
            alpha: 0.18,
          ),
        ],
        stops: const [
          0.0,
          0.42,
          1.0,
        ],
      ).createShader(
        bounds,
      )
      ..isAntiAlias = true;

    canvas.drawCircle(
      circle.position,
      circle.radius,
      gradientPaint,
    );

    canvas.drawCircle(
      circle.position -
          Offset(
            circle.radius * 0.3,
            circle.radius * 0.35,
          ),
      circle.radius * 0.16,
      Paint()
        ..color = Colors.white.withValues(
          alpha: 0.50,
        )
        ..isAntiAlias = true,
    );
  }

  void _drawDecorativeDots(
    Canvas canvas,
    Size size,
  ) {
    const positions = [
      Offset(0.08, 0.12),
      Offset(0.90, 0.14),
      Offset(0.15, 0.30),
      Offset(0.84, 0.28),
      Offset(0.08, 0.51),
      Offset(0.93, 0.47),
      Offset(0.11, 0.73),
      Offset(0.88, 0.79),
      Offset(0.29, 0.92),
      Offset(0.76, 0.93),
    ];

    for (var i = 0; i < positions.length; i++) {
      final position = positions[i];

      final color = switch (i % 3) {
        0 => AppColors.gold,
        1 => AppColors.magenta,
        _ => AppColors.primary,
      };

      _drawRaisedDot(
        canvas,
        Offset(
          position.dx *
              size.width,
          position.dy *
              size.height,
        ),
        radius:
            i.isEven ? 2.8 : 2.0,
        color: color,
      );
    }
  }

  void _drawRaisedDot(
    Canvas canvas,
    Offset position, {
    required double radius,
    required Color color,
  }) {
    canvas.drawCircle(
      position +
          const Offset(
            1.5,
            2,
          ),
      radius,
      Paint()
        ..color = AppColors.deepPurple.withValues(
          alpha: 0.18,
        )
        ..isAntiAlias = true,
    );

    canvas.drawCircle(
      position,
      radius,
      Paint()
        ..color = color.withValues(
          alpha: 0.45,
        )
        ..isAntiAlias = true,
    );

    canvas.drawCircle(
      position -
          const Offset(
            0.6,
            0.8,
          ),
      radius * 0.35,
      Paint()
        ..color = Colors.white.withValues(
          alpha: 0.65,
        )
        ..isAntiAlias = true,
    );
  }

  void _drawBottomDepth(
    Canvas canvas,
    Size size,
  ) {
    final rect = Rect.fromLTWH(
      0,
      size.height * 0.72,
      size.width,
      size.height * 0.28,
    );

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          AppColors.deepPurple.withValues(
            alpha: 0.025,
          ),
          AppColors.deepPurple.withValues(
            alpha: 0.09,
          ),
        ],
      ).createShader(
        rect,
      );

    canvas.drawRect(
      rect,
      paint,
    );
  }

  void _drawFlower(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required int petals,
    required Paint paint,
  }) {
    for (var i = 0; i < petals; i++) {
      final angle =
          (math.pi * 2 / petals) * i;

      canvas.save();

      canvas.translate(
        center.dx,
        center.dy,
      );

      canvas.rotate(
        angle,
      );

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            0,
            -radius * 0.48,
          ),
          width:
              radius * 0.30,
          height:
              radius * 0.84,
        ),
        paint,
      );

      canvas.restore();
    }

    canvas.drawCircle(
      center,
      radius * 0.17,
      paint,
    );

    canvas.drawCircle(
      center,
      radius * 0.08,
      paint,
    );
  }

  @override
  bool shouldRepaint(
    covariant CustomPainter oldDelegate,
  ) {
    return false;
  }
}

class _FloatingCircle {
  const _FloatingCircle({
    required this.position,
    required this.radius,
    required this.color,
  });

  final Offset position;
  final double radius;
  final Color color;
}