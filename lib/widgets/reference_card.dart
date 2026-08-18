import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_sizes.dart';
import '../models/rangoli_level.dart';

/// Reusable reference preview card for a Rangoli level.
///
/// The actual Rangoli PNG can remain transparent.
/// A temporary preview surface is placed behind transparent reference assets
/// so rice-flour / white Rangoli artwork remains clearly visible.
class ReferenceCard extends StatelessWidget {
  const ReferenceCard({
    super.key,
    required this.level,
    this.referenceAsset,
    this.compact = false,
  });

  final RangoliLevel level;

  /// Optional fallback reference image.
  ///
  /// The level's own reference asset always takes priority.
  final String? referenceAsset;

  final bool compact;

  String? get resolvedReferenceAsset => level.referenceAsset ?? referenceAsset;

  @override
  Widget build(BuildContext context) {
    final previewSize = compact ? 72.0 : 90.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? AppSizes.spaceXS : AppSizes.spaceSM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLG),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.28)),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withValues(alpha: 0.07),
            blurRadius: 15,
            offset: const Offset(0, 5),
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

          SizedBox(width: compact ? AppSizes.spaceSM : AppSizes.spaceMD),

          Expanded(
            child: _ReferenceDetails(level: level, compact: compact),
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
      padding: const EdgeInsets.all(5),

      /// IMPORTANT:
      ///
      /// This is NOT part of the Rangoli image.
      ///
      /// The PNG stays completely transparent.
      /// This dark temporary preview surface only makes white/rice-flour
      /// artwork visible inside the app.
      decoration: BoxDecoration(
        color: const Color(0xFF5A392B),
        borderRadius: BorderRadius.circular(AppSizes.radiusMD),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.22)),
      ),

      clipBehavior: Clip.antiAlias,

      child: asset != null
          ? Image.asset(
              asset!,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.contain,

              /// Keep transparent pixels transparent.
              filterQuality: FilterQuality.high,

              errorBuilder: (context, error, stackTrace) {
                debugPrint('ReferenceCard failed to load asset: $asset');

                debugPrint('ReferenceCard asset error: $error');

                return CustomPaint(
                  painter: _ReferencePainter(level: level),
                  child: const SizedBox.expand(),
                );
              },
            )
          : CustomPaint(
              painter: _ReferencePainter(level: level),
              child: const SizedBox.expand(),
            ),
    );
  }
}

class _ReferenceDetails extends StatelessWidget {
  const _ReferenceDetails({required this.level, required this.compact});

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
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.deepPurple,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 3),

        Text(
          '${level.region} • ${level.style}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),

        if (!compact) ...[
          const SizedBox(height: 3),

          Text(
            '${level.dotCount} dots • '
            '${level.pathCount} '
            '${level.pathCount == 1 ? 'path' : 'paths'}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

/// Lightweight fallback preview.
///
/// This is shown only when:
///
/// - the level has no reference asset, or
/// - Flutter fails to load the supplied reference asset.
///
/// Production Rangoli levels should ultimately use their generated
/// reference PNG/SVG instead.
class _ReferencePainter extends CustomPainter {
  const _ReferencePainter({required this.level});

  final RangoliLevel level;

  @override
  void paint(Canvas canvas, Size size) {
    /// Since the fallback is also displayed over a dark preview surface,
    /// use light rice-flour-like strokes here.
    final strokePaint = Paint()
      ..color = const Color(0xFFFFF7E8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final accentPaint = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final dotPaint = Paint()
      ..color = AppColors.coral
      ..isAntiAlias = true;

    for (var pathIndex = 0; pathIndex < level.paths.length; pathIndex++) {
      final pathData = level.paths[pathIndex];

      if (pathData.dotIds.length < 2) {
        continue;
      }

      final firstDot = level.dotById(pathData.dotIds.first);

      if (firstDot == null) {
        continue;
      }

      final firstPoint = firstDot.toOffset(size);

      final path = Path()..moveTo(firstPoint.dx, firstPoint.dy);

      for (final dotId in pathData.dotIds.skip(1)) {
        final dot = level.dotById(dotId);

        if (dot == null) {
          continue;
        }

        final point = dot.toOffset(size);

        path.lineTo(point.dx, point.dy);
      }

      if (pathData.isClosed) {
        path.close();
      }

      canvas.drawPath(path, pathIndex.isEven ? strokePaint : accentPaint);
    }

    final densityScale = (7 / math.max(level.gridRows, level.gridColumns))
        .clamp(0.55, 1.0)
        .toDouble();

    final dotRadius = 1.7 * densityScale;

    for (final dot in level.dots) {
      canvas.drawCircle(dot.toOffset(size), dotRadius, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ReferencePainter oldDelegate) {
    return oldDelegate.level != level;
  }
}
