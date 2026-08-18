import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/level_repository.dart';
import '../../models/rangoli_level.dart';
import '../../state/progress_controller.dart';
import '../../widgets/level_button.dart';
import '../gameplay/gameplay_screen.dart';

class LevelMapScreen extends StatefulWidget {
  const LevelMapScreen({
    super.key,
  });

  @override
  State<LevelMapScreen> createState() =>
      _LevelMapScreenState();
}

class _LevelMapScreenState
    extends State<LevelMapScreen> {
  final ScrollController _scrollController =
      ScrollController();

  final LevelRepository _levelRepository =
      LevelRepository.instance;

  int? _lastAutoScrolledLevel;

  @override
  void dispose() {
    _scrollController.dispose();

    super.dispose();
  }

  LevelButtonState _stateForLevel(
    RangoliLevel level,
    ProgressController progressController,
  ) {
    if (progressController.isLevelCompleted(
      level.id,
    )) {
      return LevelButtonState.completed;
    }

    if (level.id ==
        progressController.currentLevel) {
      return LevelButtonState.current;
    }

    if (progressController.isLevelUnlocked(
      level.id,
    )) {
      return LevelButtonState.unlocked;
    }

    return LevelButtonState.locked;
  }

  List<_MapLevel> _buildLevels(
    ProgressController progressController,
  ) {
    return _levelRepository.levels
        .map(
          (level) => _MapLevel(
            data: level,
            stars:
                progressController.starsForLevel(
              level.id,
            ),
            state: _stateForLevel(
              level,
              progressController,
            ),
          ),
        )
        .toList(
          growable: false,
        );
  }

  String _rangeForDifficulty(
    RangoliDifficulty difficulty,
  ) {
    final matching =
        _levelRepository.levelsByDifficulty(
      difficulty,
    );

    if (matching.isEmpty) {
      return '';
    }

    return 'Levels ${matching.first.id} – ${matching.last.id}';
  }

  void _scrollToCurrentLevel(
    int currentLevel,
  ) {
    if (!_scrollController.hasClients) {
      return;
    }

    final currentIndex =
        _levelRepository.levels.indexWhere(
      (level) =>
          level.id == currentLevel,
    );

    if (currentIndex < 0) {
      return;
    }

    const itemHeight = 126.0;
    const sectionHeaderHeight = 86.0;

    var sectionCount = 0;

    for (
      var index = 0;
      index <= currentIndex;
      index++
    ) {
      if (index == 0 ||
          _levelRepository
                  .levels[index]
                  .difficulty !=
              _levelRepository
                  .levels[index - 1]
                  .difficulty) {
        sectionCount++;
      }
    }

    final offset = math.max(
      0,
      (currentIndex * itemHeight) +
          (sectionCount *
              sectionHeaderHeight) -
          160,
    );

    final maxScrollExtent =
        _scrollController
            .position
            .maxScrollExtent;

    _scrollController.animateTo(
      offset
          .toDouble()
          .clamp(
            0.0,
            maxScrollExtent,
          ),
      duration:
          const Duration(
        milliseconds: 700,
      ),
      curve:
          Curves.easeOutCubic,
    );
  }

  void _openLevel(
    _MapLevel level,
  ) {
    if (level.state ==
        LevelButtonState.locked) {
      _showLockedMessage(
        level.number,
      );

      return;
    }

    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (
          context,
          animation,
          secondaryAnimation,
        ) {
          return GameplayScreen(
            levelNumber:
                level.data.id,
            gridSize:
                level.data.gridRows,
            referenceAsset:
                level.data.referenceAsset,
          );
        },
        transitionDuration:
            const Duration(
          milliseconds: 400,
        ),
        reverseTransitionDuration:
            const Duration(
          milliseconds: 300,
        ),
        transitionsBuilder: (
          context,
          animation,
          secondaryAnimation,
          child,
        ) {
          final fadeAnimation =
              CurvedAnimation(
            parent:
                animation,
            curve:
                Curves.easeOut,
          );

          final scaleAnimation =
              Tween<double>(
            begin: 0.96,
            end: 1.0,
          ).animate(
            CurvedAnimation(
              parent:
                  animation,
              curve:
                  Curves.easeOutCubic,
            ),
          );

          return FadeTransition(
            opacity:
                fadeAnimation,
            child:
                ScaleTransition(
              scale:
                  scaleAnimation,
              child:
                  child,
            ),
          );
        },
      ),
    );
  }

  void _showLockedMessage(
    int level,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content:
              Text(
            'Complete the previous Rangoli to unlock Level $level',
          ),
        ),
      );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final progressController =
        context.watch<
            ProgressController>();

    final levels =
        _buildLevels(
      progressController,
    );

    if (!progressController.isLoading &&
        _lastAutoScrolledLevel !=
            progressController
                .currentLevel) {
      _lastAutoScrolledLevel =
          progressController.currentLevel;

      WidgetsBinding.instance
          .addPostFrameCallback(
        (_) {
          if (!mounted) {
            return;
          }

          _scrollToCurrentLevel(
            progressController
                .currentLevel,
          );
        },
      );
    }

    return Scaffold(
      backgroundColor:
          AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(
            child:
                _LevelMapBackground(),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(
                  context,
                  progressController,
                ),
                const SizedBox(
                  height:
                      AppSizes.spaceSM,
                ),
                _buildProgressCard(
                  context,
                  progressController,
                ),
                const SizedBox(
                  height:
                      AppSizes.spaceSM,
                ),
                Expanded(
                  child:
                      _buildJourney(
                    levels,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ProgressController progressController,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        horizontal:
            AppSizes.spaceMD,
        vertical:
            AppSizes.spaceXS,
      ),
      child: Row(
        children: [
          _CircularButton(
            icon:
                Icons.arrow_back_rounded,
            onTap: () =>
                Navigator.of(context)
                    .pop(),
          ),

          const SizedBox(
            width:
                AppSizes.spaceMD,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Rangoli Journey',
                  style:
                      Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(
                            color:
                                AppColors
                                    .deepPurple,
                            fontWeight:
                                FontWeight
                                    .w700,
                          ),
                ),
                Text(
                  'Master all ${_levelRepository.levelCount} Rangolis',
                  style:
                      Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(
                            color:
                                AppColors
                                    .textSecondary,
                          ),
                ),
              ],
            ),
          ),

          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal:
                  AppSizes.spaceSM,
              vertical:
                  AppSizes.spaceXS,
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
            ),
            child: Row(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                const Icon(
                  Icons.star_rounded,
                  color:
                      AppColors.gold,
                  size: 20,
                ),
                const SizedBox(
                  width: 4,
                ),
                Text(
                  '${progressController.totalStars}',
                  style:
                      const TextStyle(
                    color:
                        AppColors
                            .textPrimary,
                    fontWeight:
                        FontWeight
                            .w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(
    BuildContext context,
    ProgressController progressController,
  ) {
    final totalLevels =
        _levelRepository.levelCount;

    final progress =
        totalLevels == 0
            ? 0.0
            : (progressController
                        .completedLevels /
                    totalLevels)
                .clamp(
                  0.0,
                  1.0,
                );

    return Padding(
      padding:
          const EdgeInsets.symmetric(
        horizontal:
            AppSizes.spaceLG,
      ),
      child: Container(
        padding:
            const EdgeInsets.all(
          AppSizes.spaceMD,
        ),
        decoration:
            BoxDecoration(
          color:
              AppColors.surface,
          borderRadius:
              BorderRadius.circular(
            AppSizes.radiusLG,
          ),
          border:
              Border.all(
            color:
                AppColors.primary
                    .withValues(
              alpha: 0.10,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color:
                  AppColors
                      .deepPurple
                      .withValues(
                alpha: 0.07,
              ),
              blurRadius: 16,
              offset:
                  const Offset(
                0,
                6,
              ),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  'Your Journey',
                  style:
                      Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                            fontWeight:
                                FontWeight
                                    .w700,
                          ),
                ),

                const Spacer(),

                Text(
                  '${progressController.completedLevels} / $totalLevels',
                  style:
                      Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(
                            color:
                                AppColors
                                    .primary,
                            fontWeight:
                                FontWeight
                                    .w700,
                          ),
                ),
              ],
            ),

            const SizedBox(
              height:
                  AppSizes.spaceSM,
            ),

            ClipRRect(
              borderRadius:
                  BorderRadius.circular(
                20,
              ),
              child:
                  LinearProgressIndicator(
                value:
                    progress,
                minHeight:
                    AppSizes
                        .progressBarHeight,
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
    );
  }

  Widget _buildJourney(
    List<_MapLevel> levels,
  ) {
    return ListView.builder(
      controller:
          _scrollController,
      physics:
          const BouncingScrollPhysics(),
      padding:
          const EdgeInsets.only(
        top:
            AppSizes.spaceMD,
        bottom:
            AppSizes.spaceXXXL,
      ),
      itemCount:
          levels.length,
      itemBuilder: (
        context,
        index,
      ) {
        final level =
            levels[index];

        return Column(
          children: [
            if (_shouldShowSectionHeader(
              index,
              levels,
            ))
              _SectionHeader(
                title:
                    level.difficulty,
                rangeText:
                    _rangeForDifficulty(
                  level.data
                      .difficulty,
                ),
              ),

            _JourneyLevelItem(
              level:
                  level,
              alignment:
                  _alignmentForIndex(
                index,
              ),
              nextAlignment:
                  index <
                          levels.length -
                              1
                      ? _alignmentForIndex(
                          index + 1,
                        )
                      : null,
              isLast:
                  index ==
                      levels.length -
                          1,
              onTap: () =>
                  _openLevel(
                level,
              ),
            ),
          ],
        );
      },
    );
  }

  bool _shouldShowSectionHeader(
    int index,
    List<_MapLevel> levels,
  ) {
    if (index == 0) {
      return true;
    }

    return levels[index]
            .data
            .difficulty !=
        levels[index - 1]
            .data
            .difficulty;
  }

  double _alignmentForIndex(
    int index,
  ) {
    /// Repeating curved path:
    ///
    /// left → center → right → center
    switch (index % 4) {
      case 0:
        return -0.62;

      case 1:
        return -0.15;

      case 2:
        return 0.62;

      default:
        return 0.15;
    }
  }
}

class _JourneyLevelItem
    extends StatelessWidget {
  const _JourneyLevelItem({
    required this.level,
    required this.alignment,
    required this.nextAlignment,
    required this.isLast,
    required this.onTap,
  });

  final _MapLevel level;

  final double alignment;

  final double? nextAlignment;

  final bool isLast;

  final VoidCallback onTap;

  @override
  Widget build(
    BuildContext context,
  ) {
    const height =
        126.0;

    return SizedBox(
      height:
          height,
      child: LayoutBuilder(
        builder: (
          context,
          constraints,
        ) {
          final centerX =
              _xFromAlignment(
            constraints.maxWidth,
            alignment,
          );

          final nextCenterX =
              nextAlignment == null
                  ? centerX
                  : _xFromAlignment(
                      constraints
                          .maxWidth,
                      nextAlignment!,
                    );

          return Stack(
            clipBehavior:
                Clip.none,
            children: [
              if (!isLast)
                Positioned.fill(
                  child:
                      CustomPaint(
                    painter:
                        _JourneyConnectorPainter(
                      startX:
                          centerX,
                      endX:
                          nextCenterX,
                      isCompleted:
                          level.state ==
                              LevelButtonState
                                  .completed,
                    ),
                  ),
                ),

              Align(
                alignment:
                    Alignment(
                  alignment,
                  -0.30,
                ),
                child:
                    LevelButton(
                  levelNumber:
                      level.number,
                  state:
                      level.state,
                  stars:
                      level.stars,
                  size:
                      level.state ==
                              LevelButtonState
                                  .current
                          ? AppSizes
                              .currentLevelNodeSize
                          : AppSizes
                              .levelNodeSize,
                  showStars:
                      true,
                  onPressed:
                      onTap,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  double _xFromAlignment(
    double width,
    double alignment,
  ) {
    return ((alignment + 1) /
            2) *
        width;
  }
}

class _SectionHeader
    extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.rangeText,
  });

  final String title;

  final String rangeText;

  @override
  Widget build(
    BuildContext context,
  ) {
    final icon =
        switch (title) {
      'Beginner' =>
        Icons.spa_rounded,
      'Easy' =>
        Icons.local_florist_rounded,
      'Medium' =>
        Icons.auto_awesome_rounded,
      'Hard' =>
        Icons.whatshot_rounded,
      _ =>
        Icons.workspace_premium_rounded,
    };

    return Padding(
      padding:
          const EdgeInsets.fromLTRB(
        AppSizes.spaceLG,
        AppSizes.spaceLG,
        AppSizes.spaceLG,
        AppSizes.spaceSM,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration:
                BoxDecoration(
              gradient:
                  AppColors.primaryGradient,
              shape:
                  BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color:
                      AppColors
                          .primary
                          .withValues(
                    alpha: 0.20,
                  ),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Icon(
              icon,
              color:
                  AppColors.gold,
              size: 22,
            ),
          ),

          const SizedBox(
            width:
                AppSizes.spaceSM,
          ),

          Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style:
                    Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                          color:
                              AppColors
                                  .deepPurple,
                          fontWeight:
                              FontWeight
                                  .w700,
                        ),
              ),
              Text(
                rangeText,
                style:
                    Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(
                          color:
                              AppColors
                                  .textSecondary,
                        ),
              ),
            ],
          ),

          const SizedBox(
            width:
                AppSizes.spaceMD,
          ),

          const Expanded(
            child:
                Divider(),
          ),
        ],
      ),
    );
  }
}

class _JourneyConnectorPainter
    extends CustomPainter {
  const _JourneyConnectorPainter({
    required this.startX,
    required this.endX,
    required this.isCompleted,
  });

  final double startX;

  final double endX;

  final bool isCompleted;

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final paint =
        Paint()
          ..color =
              isCompleted
                  ? AppColors.gold
                      .withValues(
                      alpha: 0.65,
                    )
                  : AppColors
                      .rangoliDotInactive
                      .withValues(
                      alpha: 0.65,
                    )
          ..strokeWidth = 4
          ..style =
              PaintingStyle.stroke
          ..strokeCap =
              StrokeCap.round
          ..isAntiAlias = true;

    final path =
        Path();

    path.moveTo(
      startX,
      70,
    );

    path.cubicTo(
      startX,
      size.height * 0.82,
      endX,
      size.height * 0.18,
      endX,
      size.height,
    );

    canvas.drawPath(
      path,
      paint,
    );

    final dotPaint =
        Paint()
          ..color =
              paint.color
          ..isAntiAlias = true;

    const dotCount = 5;

    for (
      var i = 1;
      i <= dotCount;
      i++
    ) {
      final t =
          i /
          (dotCount + 1);

      final point =
          _cubicPoint(
        t,
        Offset(
          startX,
          70,
        ),
        Offset(
          startX,
          size.height * 0.82,
        ),
        Offset(
          endX,
          size.height * 0.18,
        ),
        Offset(
          endX,
          size.height,
        ),
      );

      canvas.drawCircle(
        point,
        2.2,
        dotPaint,
      );
    }
  }

  Offset _cubicPoint(
    double t,
    Offset p0,
    Offset p1,
    Offset p2,
    Offset p3,
  ) {
    final oneMinusT =
        1 - t;

    return Offset(
      oneMinusT *
              oneMinusT *
              oneMinusT *
              p0.dx +
          3 *
              oneMinusT *
              oneMinusT *
              t *
              p1.dx +
          3 *
              oneMinusT *
              t *
              t *
              p2.dx +
          t *
              t *
              t *
              p3.dx,
      oneMinusT *
              oneMinusT *
              oneMinusT *
              p0.dy +
          3 *
              oneMinusT *
              oneMinusT *
              t *
              p1.dy +
          3 *
              oneMinusT *
              t *
              t *
              p2.dy +
          t *
              t *
              t *
              p3.dy,
    );
  }

  @override
  bool shouldRepaint(
    covariant _JourneyConnectorPainter
        oldDelegate,
  ) {
    return oldDelegate.startX !=
            startX ||
        oldDelegate.endX !=
            endX ||
        oldDelegate.isCompleted !=
            isCompleted;
  }
}

class _LevelMapBackground
    extends StatelessWidget {
  const _LevelMapBackground();

  @override
  Widget build(
    BuildContext context,
  ) {
    return CustomPaint(
      painter:
          _LevelMapBackgroundPainter(),
    );
  }
}

class _LevelMapBackgroundPainter
    extends CustomPainter {
  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final purplePaint =
        Paint()
          ..color =
              AppColors.primary
                  .withValues(
            alpha: 0.035,
          )
          ..style =
              PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..isAntiAlias = true;

    final goldPaint =
        Paint()
          ..color =
              AppColors.gold
                  .withValues(
            alpha: 0.11,
          )
          ..isAntiAlias = true;

    _drawRangoliFlower(
      canvas,
      Offset(
        size.width * 0.04,
        size.height * 0.28,
      ),
      70,
      purplePaint,
    );

    _drawRangoliFlower(
      canvas,
      Offset(
        size.width * 0.96,
        size.height * 0.70,
      ),
      95,
      purplePaint,
    );

    const dots = [
      Offset(
        0.08,
        0.12,
      ),
      Offset(
        0.90,
        0.18,
      ),
      Offset(
        0.12,
        0.48,
      ),
      Offset(
        0.88,
        0.51,
      ),
      Offset(
        0.17,
        0.78,
      ),
      Offset(
        0.82,
        0.90,
      ),
    ];

    for (final dot in dots) {
      canvas.drawCircle(
        Offset(
          dot.dx *
              size.width,
          dot.dy *
              size.height,
        ),
        3,
        goldPaint,
      );
    }
  }

  void _drawRangoliFlower(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    for (
      var i = 0;
      i < 8;
      i++
    ) {
      final angle =
          math.pi *
          2 *
          i /
          8;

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
          center:
              Offset(
            0,
            -radius * 0.45,
          ),
          width:
              radius * 0.28,
          height:
              radius * 0.80,
        ),
        paint,
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(
    covariant CustomPainter
        oldDelegate,
  ) {
    return false;
  }
}

class _CircularButton
    extends StatelessWidget {
  const _CircularButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;

  final VoidCallback onTap;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Material(
      color:
          AppColors.surface,
      shape:
          const CircleBorder(),
      elevation: 2,
      shadowColor:
          AppColors.deepPurple
              .withValues(
        alpha: 0.15,
      ),
      child: InkWell(
        onTap:
            onTap,
        customBorder:
            const CircleBorder(),
        child: SizedBox(
          width:
              AppSizes.iconButtonSize,
          height:
              AppSizes.iconButtonSize,
          child: Icon(
            icon,
            color:
                AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _MapLevel {
  const _MapLevel({
    required this.data,
    required this.stars,
    required this.state,
  });

  final RangoliLevel data;

  final int stars;

  final LevelButtonState state;

  int get number =>
      data.id;

  String get difficulty =>
      data.difficultyLabel;
}