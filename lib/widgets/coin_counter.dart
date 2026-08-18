import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_sizes.dart';

/// Reusable coin display used across RangRekha.
///
/// Suitable for:
/// - Home screen
/// - Level map
/// - Gameplay header
/// - Rewards UI
class CoinCounter extends StatelessWidget {
  const CoinCounter({
    super.key,
    required this.coins,
    this.compact = false,
    this.showPlusButton = false,
    this.onPlusPressed,
  });

  final int coins;

  final bool compact;

  final bool showPlusButton;

  final VoidCallback? onPlusPressed;

  int get safeCoins =>
      coins < 0 ? 0 : coins;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Semantics(
      label: '$safeCoins coins',
      child: Container(
        padding:
            EdgeInsets.symmetric(
          horizontal:
              compact
                  ? AppSizes.spaceSM
                  : AppSizes.spaceMD,
          vertical:
              compact ? 6 : 8,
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
                  AppColors.gold.withValues(
                alpha: 0.18,
              ),
              blurRadius: 10,
              offset:
                  const Offset(
                0,
                4,
              ),
            ),
          ],
        ),
        child: Row(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            Icon(
              Icons
                  .monetization_on_rounded,
              color:
                  AppColors.white,
              size:
                  compact ? 18 : 21,
            ),

            const SizedBox(
              width: 6,
            ),

            Text(
              _formatCoins(
                safeCoins,
              ),
              style:
                  Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(
                        color:
                            AppColors.white,
                        fontWeight:
                            FontWeight.w800,
                      ),
            ),

            if (showPlusButton) ...[
              const SizedBox(
                width: 7,
              ),
              _AddCoinButton(
                onPressed:
                    onPlusPressed,
                compact:
                    compact,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatCoins(
    int value,
  ) {
    if (value >= 1000000) {
      final amount =
          value / 1000000;

      return '${_trimNumber(amount)}M';
    }

    if (value >= 1000) {
      final amount =
          value / 1000;

      return '${_trimNumber(amount)}K';
    }

    return '$value';
  }

  String _trimNumber(
    double value,
  ) {
    if (value >= 100) {
      return value
          .toStringAsFixed(0);
    }

    if (value >= 10) {
      return value
          .toStringAsFixed(1)
          .replaceFirst(
            RegExp(r'\.0$'),
            '',
          );
    }

    return value
        .toStringAsFixed(1)
        .replaceFirst(
          RegExp(r'\.0$'),
          '',
        );
  }
}

class _AddCoinButton
    extends StatelessWidget {
  const _AddCoinButton({
    required this.onPressed,
    required this.compact,
  });

  final VoidCallback? onPressed;

  final bool compact;

  @override
  Widget build(
    BuildContext context,
  ) {
    final size =
        compact ? 22.0 : 26.0;

    return Material(
      color:
          AppColors.white.withValues(
        alpha: 0.20,
      ),
      shape:
          const CircleBorder(),
      child: InkWell(
        onTap:
            onPressed,
        customBorder:
            const CircleBorder(),
        child: SizedBox(
          width:
              size,
          height:
              size,
          child:
              const Icon(
            Icons.add_rounded,
            color:
                AppColors.white,
            size: 17,
          ),
        ),
      ),
    );
  }
}
