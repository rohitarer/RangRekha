import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_sizes.dart';
import '../models/rangoli_level.dart';
import '../models/rangoli_path.dart';

class ReferenceCard extends StatelessWidget {
  const ReferenceCard({
    super.key,
    required this.level,
    this.referenceAsset,
    this.compact = false,
  });

  final RangoliLevel level;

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
        5,
      ),
      decoration: BoxDecoration(
        color: const Color(
          0xFF5A392B,
        ),
        borderRadius: BorderRadius.circular(
          AppSizes.radiusMD,
        ),
        border: Border.all(
          color: AppColors.gold.withValues(
            alpha: 0.22,
          ),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: asset != null
          ? Image.asset(
              asset!,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              errorBuilder: (
                context,
                error,
                stackTrace,
              ) {
                debugPrint(
                  'ReferenceCard failed to load asset: $asset',
                );

                debugPrint(
                  'ReferenceCard asset error: $error',
                );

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

  int get _visibleDotCount {
    return level.dots
        .where(
          (dot) => dot.isVisible,
        )
        .length;
  }

  int get _requiredGameplayPathCount {
    return level.paths
        .where(
          (path) =>
              path.isGameplay &&
              path.isRequired,
        )
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final visibleDotCount =
        _visibleDotCount;

    final gameplayPathCount =
        _requiredGameplayPathCount;

    return Column(
      mainAxisAlignment:
          MainAxisAlignment.center,
      crossAxisAlignment:
          CrossAxisAlignment.start,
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
                color:
                    AppColors.textSecondary,
              ),
        ),
        if (!compact) ...[
          const SizedBox(
            height: 3,
          ),
          Text(
            '$visibleDotCount '
            '${visibleDotCount == 1 ? 'dot' : 'dots'} • '
            '$gameplayPathCount '
            '${gameplayPathCount == 1 ? 'path' : 'paths'}',
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(
                  color: AppColors.primary,
                  fontWeight:
                      FontWeight.w600,
                ),
          ),
        ],
      ],
    );
  }
}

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
    final primaryPaint = Paint()
      ..color = const Color(
        0xFFFFF7E8,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final staticPaint = Paint()
      ..color = const Color(
        0xFFFFF7E8,
      ).withValues(
        alpha: 0.88,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final guidePaint = Paint()
      ..color = AppColors.gold.withValues(
        alpha: 0.45,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final dotPaint = Paint()
      ..color = AppColors.coral
      ..isAntiAlias = true;

    for (final pathData
        in level.paths) {
      final points = _pathPoints(
        pathData,
        size,
      );

      if (points.length < 2) {
        continue;
      }

      final path = Path()
        ..moveTo(
          points.first.dx,
          points.first.dy,
        );

      for (final point
          in points.skip(1)) {
        path.lineTo(
          point.dx,
          point.dy,
        );
      }

      if (pathData.isClosed) {
        path.close();
      }

      final Paint paint;

      switch (pathData.purpose) {
        case RangoliPathPurpose.gameplay:
          paint = primaryPaint;

        case RangoliPathPurpose.staticLinework:
          paint = staticPaint;

        case RangoliPathPurpose.guide:
          paint = guidePaint;
      }

      canvas.drawPath(
        path,
        paint,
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
      if (!dot.isVisible) {
        continue;
      }

      canvas.drawCircle(
        dot.toOffset(
          size,
        ),
        dotRadius,
        dotPaint,
      );
    }
  }

  List<Offset> _pathPoints(
    RangoliPath path,
    Size size,
  ) {
    if (path.hasVectorGeometry) {
      return path
          .sampleVectorGeometry(
            stepsPerSegment: 32,
          )
          .map(
            (point) =>
                point.toOffset(
              size,
            ),
          )
          .toList(
            growable: false,
          );
    }

    final points =
        <Offset>[];

    for (final dotId
        in path.dotIds) {
      final dot =
          level.dotById(
        dotId,
      );

      if (dot == null) {
        continue;
      }

      points.add(
        dot.toOffset(
          size,
        ),
      );
    }

    return points;
  }

  @override
  bool shouldRepaint(
    covariant _ReferencePainter oldDelegate,
  ) {
    return oldDelegate.level != level;
  }
}