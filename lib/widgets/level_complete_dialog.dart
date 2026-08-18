import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_sizes.dart';
import 'game_button.dart';
import 'star_rating.dart';

class LevelCompleteDialog extends StatelessWidget {
  const LevelCompleteDialog({
    super.key,
    required this.levelNumber,
    required this.stars,
    required this.coinsEarned,
    required this.onNext,
    required this.onReplay,
    required this.onHome,
    this.referenceAsset,
    this.score,
    this.mistakes,
    this.hintsUsed,
  });

  final int levelNumber;
  final int stars;
  final int coinsEarned;

  final String? referenceAsset;

  final int? score;
  final int? mistakes;
  final int? hintsUsed;

  final VoidCallback onNext;
  final VoidCallback onReplay;
  final VoidCallback onHome;

  bool get isFinalLevel =>
      levelNumber >= 100;

  int get safeStars =>
      stars
          .clamp(
            1,
            3,
          )
          .toInt();

  int? get safeScore {
    final value = score;

    if (value == null) {
      return null;
    }

    return value
        .clamp(
          0,
          100,
        )
        .toInt();
  }

  int get safeMistakes =>
      math.max(
        mistakes ?? 0,
        0,
      );

  int get safeHintsUsed =>
      math.max(
        hintsUsed ?? 0,
        0,
      );

  int get safeCoinsEarned =>
      math.max(
        coinsEarned,
        0,
      );

  bool get hasPerformanceData =>
      score != null ||
      mistakes != null ||
      hintsUsed != null;

  bool get isPerfectClear =>
      safeStars == 3 &&
      safeMistakes == 0 &&
      safeHintsUsed == 0 &&
      (safeScore == null ||
          safeScore == 100);

  @override
  Widget build(
    BuildContext context,
  ) {
    final screenSize =
        MediaQuery.sizeOf(
      context,
    );

    final availableHeight =
        math.max(
      0.0,
      screenSize.height - 48,
    );

    return Center(
      child: Material(
        color:
            AppColors.transparent,
        child: ConstrainedBox(
          constraints:
              BoxConstraints(
            maxWidth: 420,
            maxHeight:
                availableHeight,
          ),
          child: Container(
            width:
                math.min(
              math.max(
                screenSize.width - 40,
                0,
              ),
              420,
            ),
            decoration:
                BoxDecoration(
              color:
                  AppColors.surface,
              borderRadius:
                  BorderRadius.circular(
                AppSizes.radiusXL,
              ),
              border:
                  Border.all(
                color:
                    AppColors.gold
                        .withValues(
                  alpha: 0.35,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color:
                      AppColors
                          .deepPurple
                          .withValues(
                    alpha: 0.28,
                  ),
                  blurRadius: 30,
                  offset:
                      const Offset(
                    0,
                    16,
                  ),
                ),
              ],
            ),
            child:
                ClipRRect(
              borderRadius:
                  BorderRadius.circular(
                AppSizes.radiusXL,
              ),
              child:
                  SingleChildScrollView(
                padding:
                    const EdgeInsets.all(
                  AppSizes.spaceLG,
                ),
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [
                    const _CelebrationHeader(),

                    const SizedBox(
                      height:
                          AppSizes.spaceSM,
                    ),

                    Text(
                      isFinalLevel
                          ? 'Journey Complete!'
                          : 'Rangoli Complete!',
                      textAlign:
                          TextAlign.center,
                      style:
                          Theme.of(
                        context,
                      )
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                color:
                                    AppColors
                                        .deepPurple,
                                fontWeight:
                                    FontWeight
                                        .w800,
                              ),
                    ),

                    const SizedBox(
                      height: 4,
                    ),

                    Text(
                      isFinalLevel
                          ? 'Level $levelNumber • Mastered'
                          : 'Level $levelNumber',
                      textAlign:
                          TextAlign.center,
                      style:
                          Theme.of(
                        context,
                      )
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color:
                                    AppColors
                                        .textSecondary,
                                fontWeight:
                                    FontWeight
                                        .w600,
                              ),
                    ),

                    if (isPerfectClear) ...[
                      const SizedBox(
                        height:
                            AppSizes.spaceSM,
                      ),
                      const _PerfectClearBadge(),
                    ],

                    const SizedBox(
                      height:
                          AppSizes.spaceMD,
                    ),

                    _buildRangoliPreview(),

                    const SizedBox(
                      height:
                          AppSizes.spaceMD,
                    ),

                    StarRating(
                      stars:
                          safeStars,
                      maxStars: 3,
                      size:
                          AppSizes.starSizeLarge,
                      spacing: 8,
                      animate: true,
                    ),

                    const SizedBox(
                      height:
                          AppSizes.spaceSM,
                    ),

                    _StarMessage(
                      stars:
                          safeStars,
                      isPerfect:
                          isPerfectClear,
                    ),

                    if (hasPerformanceData) ...[
                      const SizedBox(
                        height:
                            AppSizes.spaceMD,
                      ),
                      _PerformanceSummary(
                        score:
                            safeScore,
                        mistakes:
                            safeMistakes,
                        hintsUsed:
                            safeHintsUsed,
                      ),
                    ],

                    const SizedBox(
                      height:
                          AppSizes.spaceMD,
                    ),

                    _CoinReward(
                      coinsEarned:
                          safeCoinsEarned,
                    ),

                    const SizedBox(
                      height:
                          AppSizes.spaceLG,
                    ),

                    GameButton(
                      label:
                          isFinalLevel
                              ? 'BACK TO MAP'
                              : 'NEXT LEVEL',
                      icon:
                          isFinalLevel
                              ? Icons
                                  .map_rounded
                              : Icons
                                  .arrow_forward_rounded,
                      style:
                          GameButtonStyle.primary,
                      onPressed:
                          onNext,
                      height: 52,
                    ),

                    const SizedBox(
                      height:
                          AppSizes.spaceXS,
                    ),

                    GameButton(
                      label:
                          'REPLAY',
                      icon:
                          Icons.replay_rounded,
                      style:
                          GameButtonStyle.outline,
                      onPressed:
                          onReplay,
                      height: 50,
                    ),

                    const SizedBox(
                      height: 2,
                    ),

                    TextButton.icon(
                      onPressed:
                          onHome,
                      icon:
                          const Icon(
                        Icons.home_rounded,
                      ),
                      label:
                          const Text(
                        'HOME',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRangoliPreview() {
    return Container(
      width: 118,
      height: 118,
      padding:
          const EdgeInsets.all(
        12,
      ),
      decoration:
          BoxDecoration(
        color:
            AppColors.surfaceSoft,
        shape:
            BoxShape.circle,
        border:
            Border.all(
          color:
              AppColors.gold
                  .withValues(
            alpha: 0.35,
          ),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color:
                AppColors.gold
                    .withValues(
              alpha: 0.10,
            ),
            blurRadius: 20,
          ),
        ],
      ),
      child:
          referenceAsset != null
              ? Image.asset(
                  referenceAsset!,
                  fit:
                      BoxFit.contain,
                  errorBuilder: (
                    context,
                    error,
                    stackTrace,
                  ) {
                    return const _CompletionRangoliPreview();
                  },
                )
              : const _CompletionRangoliPreview(),
    );
  }
}

class _PerformanceSummary
    extends StatelessWidget {
  const _PerformanceSummary({
    required this.score,
    required this.mistakes,
    required this.hintsUsed,
  });

  final int? score;
  final int mistakes;
  final int hintsUsed;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width:
          double.infinity,
      padding:
          const EdgeInsets.symmetric(
        horizontal:
            AppSizes.spaceMD,
        vertical:
            AppSizes.spaceSM,
      ),
      decoration:
          BoxDecoration(
        color:
            AppColors.surfaceSoft,
        borderRadius:
            BorderRadius.circular(
          AppSizes.radiusLG,
        ),
        border:
            Border.all(
          color:
              AppColors.primary
                  .withValues(
            alpha: 0.08,
          ),
        ),
      ),
      child: Row(
        children: [
          if (score != null) ...[
            Expanded(
              child:
                  _ResultMetric(
                icon:
                    Icons.speed_rounded,
                value:
                    '$score',
                label:
                    'Score',
                color:
                    AppColors.primary,
              ),
            ),

            const _MetricDivider(),
          ],

          Expanded(
            child:
                _ResultMetric(
              icon:
                  Icons.close_rounded,
              value:
                  '$mistakes',
              label:
                  mistakes == 1
                      ? 'Mistake'
                      : 'Mistakes',
              color:
                  mistakes == 0
                      ? AppColors.teal
                      : AppColors.coral,
            ),
          ),

          const _MetricDivider(),

          Expanded(
            child:
                _ResultMetric(
              icon:
                  Icons
                      .lightbulb_rounded,
              value:
                  '$hintsUsed',
              label:
                  hintsUsed == 1
                      ? 'Hint'
                      : 'Hints',
              color:
                  hintsUsed == 0
                      ? AppColors.teal
                      : AppColors.gold,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultMetric
    extends StatelessWidget {
  const _ResultMetric({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Column(
      mainAxisSize:
          MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 19,
          color: color,
        ),

        const SizedBox(
          height: 2,
        ),

        Text(
          value,
          style:
              Theme.of(
            context,
          )
                  .textTheme
                  .titleMedium
                  ?.copyWith(
                    color:
                        AppColors
                            .deepPurple,
                    fontWeight:
                        FontWeight.w800,
                  ),
        ),

        Text(
          label,
          maxLines: 1,
          overflow:
              TextOverflow.ellipsis,
          style:
              Theme.of(
            context,
          )
                  .textTheme
                  .labelSmall
                  ?.copyWith(
                    color:
                        AppColors
                            .textSecondary,
                    fontWeight:
                        FontWeight.w600,
                  ),
        ),
      ],
    );
  }
}

class _MetricDivider
    extends StatelessWidget {
  const _MetricDivider();

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width: 1,
      height: 38,
      margin:
          const EdgeInsets.symmetric(
        horizontal: 5,
      ),
      color:
          AppColors.deepPurple
              .withValues(
        alpha: 0.08,
      ),
    );
  }
}

class _PerfectClearBadge
    extends StatelessWidget {
  const _PerfectClearBadge();

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal:
            AppSizes.spaceMD,
        vertical: 6,
      ),
      decoration:
          BoxDecoration(
        gradient:
            AppColors.rewardGradient,
        borderRadius:
            BorderRadius.circular(
          AppSizes.radiusXL,
        ),
        boxShadow: [
          BoxShadow(
            color:
                AppColors.gold
                    .withValues(
              alpha: 0.20,
            ),
            blurRadius: 12,
            offset:
                const Offset(
              0,
              4,
            ),
          ),
        ],
      ),
      child:
          const Row(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            size: 17,
            color:
                AppColors.white,
          ),

          SizedBox(
            width: 5,
          ),

          Text(
            'PERFECT RANGOLI',
            style:
                TextStyle(
              color:
                  AppColors.white,
              fontWeight:
                  FontWeight.w800,
              fontSize: 12,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _StarMessage
    extends StatelessWidget {
  const _StarMessage({
    required this.stars,
    required this.isPerfect,
  });

  final int stars;
  final bool isPerfect;

  String get message {
    if (isPerfect) {
      return 'Flawless!';
    }

    switch (stars) {
      case 3:
        return 'Beautiful work!';

      case 2:
        return 'Well done!';

      default:
        return 'Rangoli completed!';
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Text(
      message,
      textAlign:
          TextAlign.center,
      style:
          Theme.of(
        context,
      )
              .textTheme
              .labelLarge
              ?.copyWith(
                color:
                    stars == 3
                        ? AppColors.primary
                        : AppColors
                            .textSecondary,
                fontWeight:
                    FontWeight.w700,
              ),
    );
  }
}

class _CoinReward
    extends StatelessWidget {
  const _CoinReward({
    required this.coinsEarned,
  });

  final int coinsEarned;

  @override
  Widget build(
    BuildContext context,
  ) {
    final earnedReward =
        coinsEarned > 0;

    return AnimatedContainer(
      duration:
          const Duration(
        milliseconds: 250,
      ),
      padding:
          const EdgeInsets.symmetric(
        horizontal:
            AppSizes.spaceMD,
        vertical:
            AppSizes.spaceXS,
      ),
      decoration:
          BoxDecoration(
        gradient:
            earnedReward
                ? AppColors
                    .rewardGradient
                : null,
        color:
            earnedReward
                ? null
                : AppColors
                    .surfaceSoft,
        borderRadius:
            BorderRadius.circular(
          AppSizes.radiusXL,
        ),
      ),
      child: Row(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          Icon(
            earnedReward
                ? Icons
                    .monetization_on_rounded
                : Icons
                    .replay_rounded,
            color:
                earnedReward
                    ? AppColors.white
                    : AppColors.coral,
          ),

          const SizedBox(
            width: 6,
          ),

          Text(
            earnedReward
                ? '+$coinsEarned Coins'
                : 'Replay completed',
            style:
                Theme.of(
              context,
            )
                    .textTheme
                    .labelLarge
                    ?.copyWith(
                      color:
                          earnedReward
                              ? AppColors.white
                              : AppColors
                                  .textSecondary,
                      fontWeight:
                          FontWeight.w800,
                    ),
          ),
        ],
      ),
    );
  }
}

class _CelebrationHeader
    extends StatelessWidget {
  const _CelebrationHeader();

  @override
  Widget build(
    BuildContext context,
  ) {
    return const SizedBox(
      height: 38,
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            color:
                AppColors.magenta,
            size: 22,
          ),

          SizedBox(
            width: 16,
          ),

          Icon(
            Icons.celebration_rounded,
            color:
                AppColors.gold,
            size: 34,
          ),

          SizedBox(
            width: 16,
          ),

          Icon(
            Icons.auto_awesome_rounded,
            color:
                AppColors.teal,
            size: 22,
          ),
        ],
      ),
    );
  }
}

class _CompletionRangoliPreview
    extends StatelessWidget {
  const _CompletionRangoliPreview();

  @override
  Widget build(
    BuildContext context,
  ) {
    return CustomPaint(
      painter:
          _CompletionRangoliPainter(),
      child:
          const SizedBox.expand(),
    );
  }
}

class _CompletionRangoliPainter
    extends CustomPainter {
  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final center =
        Offset(
      size.width / 2,
      size.height / 2,
    );

    final linePaint =
        Paint()
          ..color =
              AppColors.primary
          ..style =
              PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap =
              StrokeCap.round
          ..isAntiAlias = true;

    final accentPaint =
        Paint()
          ..color =
              AppColors.magenta
          ..style =
              PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap =
              StrokeCap.round
          ..isAntiAlias = true;

    final centerPaint =
        Paint()
          ..color =
              AppColors.gold
          ..isAntiAlias = true;

    final radius =
        size.shortestSide *
        0.34;

    for (
      var i = 0;
      i < 8;
      i++
    ) {
      final angle =
          (math.pi *
                  2 /
                  8) *
              i;

      final petalCenter =
          Offset(
        center.dx +
            math.cos(
                  angle,
                ) *
                radius *
                0.52,
        center.dy +
            math.sin(
                  angle,
                ) *
                radius *
                0.52,
      );

      canvas.save();

      canvas.translate(
        petalCenter.dx,
        petalCenter.dy,
      );

      canvas.rotate(
        angle +
            math.pi / 2,
      );

      canvas.drawOval(
        Rect.fromCenter(
          center:
              Offset.zero,
          width:
              radius * 0.38,
          height:
              radius * 0.78,
        ),
        i.isEven
            ? linePaint
            : accentPaint,
      );

      canvas.restore();
    }

    canvas.drawCircle(
      center,
      5,
      centerPaint,
    );

    final innerPaint =
        Paint()
          ..color =
              AppColors.teal
          ..style =
              PaintingStyle.stroke
          ..strokeWidth = 2
          ..isAntiAlias = true;

    canvas.drawCircle(
      center,
      radius * 0.25,
      innerPaint,
    );
  }

  @override
  bool shouldRepaint(
    covariant CustomPainter oldDelegate,
  ) {
    return false;
  }
}