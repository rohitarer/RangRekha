import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_sizes.dart';

/// Reusable 0–3 star display used across RangRekha.
///
/// Supports:
/// - completed level stars
/// - level-map stars
/// - completion dialog stars
/// - optional reveal animation
/// - custom size and spacing
class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.stars,
    this.maxStars = 3,
    this.size,
    this.spacing = 2,
    this.animate = false,
    this.showEmptyStars = true,
    this.earnedColor = AppColors.gold,
    this.emptyColor = AppColors.rangoliDotInactive,
  }) : assert(
          maxStars > 0,
          'maxStars must be greater than zero.',
        );

  final int stars;

  final int maxStars;

  final double? size;

  final double spacing;

  final bool animate;

  final bool showEmptyStars;

  final Color earnedColor;

  final Color emptyColor;

  int get safeStars =>
      stars.clamp(
        0,
        maxStars,
      );

  double get starSize =>
      size ??
      AppSizes.starSizeLarge;

  @override
  Widget build(
    BuildContext context,
  ) {
    final count =
        showEmptyStars
            ? maxStars
            : safeStars;

    if (count <= 0) {
      return const SizedBox.shrink();
    }

    return Semantics(
      label:
          '$safeStars out of $maxStars stars',
      child: Row(
        mainAxisSize:
            MainAxisSize.min,
        children:
            List.generate(
          count,
          _buildStar,
        ),
      ),
    );
  }

  Widget _buildStar(
    int index,
  ) {
    final earned =
        index < safeStars;

    final star =
        Padding(
      padding:
          EdgeInsets.symmetric(
        horizontal:
            spacing / 2,
      ),
      child: Icon(
        earned
            ? Icons.star_rounded
            : Icons
                .star_border_rounded,
        size:
            starSize,
        color:
            earned
                ? earnedColor
                : emptyColor,
      ),
    );

    if (!animate) {
      return star;
    }

    return TweenAnimationBuilder<
        double>(
      tween:
          Tween<double>(
        begin: 0.0,
        end: 1.0,
      ),
      duration:
          Duration(
        milliseconds:
            420 +
            (index * 110),
      ),
      curve:
          Curves.elasticOut,
      builder: (
        context,
        value,
        child,
      ) {
        return Transform.scale(
          scale:
              value,
          child:
              Opacity(
            opacity:
                value
                    .clamp(
                      0.0,
                      1.0,
                    ),
            child:
                child,
          ),
        );
      },
      child:
          star,
    );
  }
}
