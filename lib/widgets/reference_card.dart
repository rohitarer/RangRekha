import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_sizes.dart';
import '../models/rangoli_level.dart';

/// Reusable reference preview card for a Rangoli level.
///
/// Used to show:
/// - level name
/// - region/style
/// - dot/path counts
/// - reference asset when available
/// - lightweight generated preview as fallback
class ReferenceCard extends StatelessWidget {
  const ReferenceCard({
    super.key,
    required this.level,
    this.referenceAsset,
    this.compact = false,
  });

  final RangoliLevel level;

  /// Optional fallback image.
  ///
  /// The level's own reference asset takes priority.
  final String? referenceAsset;

  final bool compact;

  String? get resolvedReferenceAsset =>
      level.referenceAsset ?? referenceAsset;

  @override
  Widget build(BuildContext context) {
    final previewSize =
        compact ? 72.0 : 90.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        compact
            ? AppSizes.spaceXS
            : AppSizes.spaceSM,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(
          AppSizes.radiusLG,
        ),
        border: Border.all(
          color: AppColors.gold.withValues(
            alpha: 0.28,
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
              5,
            ),
          ),
        ],
      ),
      child: Row(
        children: [
          _ReferencePreview(
            level: level,
            asset: resolvedReferenceAsset,
            size: previewSize,
          ),
          SizedBox(
            width: compact
                ? AppSizes.spaceSM
                : AppSizes.spaceMD,
          ),
          Expanded(
            child: _ReferenceDetails(
              level: level,
              compact: compact,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferencePreview extends StatelessWidget {
  const _ReferencePreview({
    required this.level,
    required this.asset,
    required this.size,
  });

  final RangoliLevel level;
  final String? asset;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(
        7,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(
          AppSizes.radiusMD,
        ),
        border: Border.all(
          color: AppColors.primary.withValues(
            alpha: 0.08,
          ),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: asset != null
          ? Image.asset(
              asset!,
              fit: BoxFit.contain,
              errorBuilder: (
                context,
                error,
                stackTrace,
              ) {
                return CustomPaint(
                  painter: _ReferencePainter(
                    level: level,
                  ),
                  child: const SizedBox.expand(),
                );
              },
            )
          : CustomPaint(
              painter: _ReferencePainter(
                level: level,
              ),
              child: const SizedBox.expand(),
            ),
    );
  }
}

class _ReferenceDetails extends StatelessWidget {
  const _ReferenceDetails({
    required this.level,
    required this.compact,
  });

  final RangoliLevel level;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          level.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(
                color: AppColors.deepPurple,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(
          height: 3,
        ),
        Text(
          '${level.region} • ${level.style}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
        if (!compact) ...[
          const SizedBox(
            height: 3,
          ),
          Text(
            '${level.dotCount} dots • ${level.pathCount} paths',
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ],
    );
  }
}

/// Lightweight fallback preview when no real Rangoli
/// reference asset exists yet.
class _ReferencePainter extends CustomPainter {
  const _ReferencePainter({
    required this.level,
  });

  final RangoliLevel level;

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final strokePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final accentPaint = Paint()
      ..color = AppColors.magenta.withValues(
        alpha: 0.72,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final dotPaint = Paint()
      ..color = AppColors.gold.withValues(
        alpha: 0.85,
      )
      ..isAntiAlias = true;

    for (var pathIndex = 0;
        pathIndex < level.paths.length;
        pathIndex++) {
      final pathData =
          level.paths[pathIndex];

      if (pathData.dotIds.length < 2) {
        continue;
      }

      final firstDot = level.dotById(
        pathData.dotIds.first,
      );

      if (firstDot == null) {
        continue;
      }

      final firstPoint =
          firstDot.toOffset(
        size,
      );

      final path = Path()
        ..moveTo(
          firstPoint.dx,
          firstPoint.dy,
        );

      for (final dotId
          in pathData.dotIds.skip(1)) {
        final dot =
            level.dotById(dotId);

        if (dot == null) {
          continue;
        }

        final point =
            dot.toOffset(size);

        path.lineTo(
          point.dx,
          point.dy,
        );
      }

      if (pathData.isClosed) {
        path.close();
      }

      canvas.drawPath(
        path,
        pathIndex.isEven
            ? strokePaint
            : accentPaint,
      );
    }

    final densityScale =
        (7 /
                math.max(
                  level.gridRows,
                  level.gridColumns,
                ))
            .clamp(
              0.55,
              1.0,
            )
            .toDouble();

    final dotRadius =
        1.7 * densityScale;

    for (final dot in level.dots) {
      canvas.drawCircle(
        dot.toOffset(size),
        dotRadius,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _ReferencePainter oldDelegate,
  ) {
    return oldDelegate.level != level;
  }
}
