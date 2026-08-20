import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../state/progress_controller.dart';
import '../gameplay/gameplay_screen.dart';

const Map<int, _DecorPlacement> _decorPlacements = {
  1: _DecorPlacement(
    assetPath: 'assets/images/rangoli/decor/gujurat1.png',
    size: 104,
    rotateX: 0.11,
    rotateZ: -0.04,
  ),
  11: _DecorPlacement(
    assetPath: 'assets/images/rangoli/decor/gujurat2.png',
    size: 118,
    rotateX: 0.13,
    rotateZ: 0.025,
  ),
  17: _DecorPlacement(
    assetPath: 'assets/images/rangoli/decor/gujurat3.png',
    size: 98,
    rotateX: 0.10,
    rotateZ: -0.025,
  ),
  27: _DecorPlacement(
    assetPath: 'assets/images/rangoli/decor/karnataka1.png',
    size: 126,
    rotateX: 0.15,
    rotateZ: 0.04,
  ),
  33: _DecorPlacement(
    assetPath: 'assets/images/rangoli/decor/karnataka2.png',
    size: 108,
    rotateX: 0.12,
    rotateZ: -0.05,
  ),
  43: _DecorPlacement(
    assetPath: 'assets/images/rangoli/decor/karnataka3.png',
    size: 136,
    rotateX: 0.16,
    rotateZ: 0.02,
  ),
  49: _DecorPlacement(
    assetPath: 'assets/images/rangoli/decor/maharashtra1.png',
    size: 112,
    rotateX: 0.13,
    rotateZ: -0.035,
  ),
  59: _DecorPlacement(
    assetPath: 'assets/images/rangoli/decor/maharashtra2.png',
    size: 124,
    rotateX: 0.14,
    rotateZ: 0.05,
  ),
  65: _DecorPlacement(
    assetPath: 'assets/images/rangoli/decor/maharashtra3.png',
    size: 96,
    rotateX: 0.10,
    rotateZ: -0.02,
  ),
  75: _DecorPlacement(
    assetPath: 'assets/images/rangoli/decor/rajasthan1.png',
    size: 132,
    rotateX: 0.15,
    rotateZ: 0.035,
  ),
  81: _DecorPlacement(
    assetPath: 'assets/images/rangoli/decor/rajasthan2.png',
    size: 116,
    rotateX: 0.12,
    rotateZ: -0.045,
  ),
  91: _DecorPlacement(
    assetPath: 'assets/images/rangoli/decor/rajasthan3.png',
    size: 128,
    rotateX: 0.14,
    rotateZ: 0.025,
  ),
};

class LevelMapScreen extends StatefulWidget {
  const LevelMapScreen({super.key});

  @override
  State<LevelMapScreen> createState() => _LevelMapScreenState();
}

class _LevelMapScreenState extends State<LevelMapScreen> {
  final ScrollController _scrollController = ScrollController();

  int? _lastAutoScrolledLevel;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  _LevelState _stateForLevel(int level, ProgressController progressController) {
    if (progressController.isLevelCompleted(level)) {
      return _LevelState.completed;
    }

    if (level == progressController.currentLevel) {
      return _LevelState.current;
    }

    if (progressController.isLevelUnlocked(level)) {
      return _LevelState.unlocked;
    }

    return _LevelState.locked;
  }

  List<_MapLevel> _buildLevels(ProgressController progressController) {
    return List.generate(100, (index) {
      final levelNumber = index + 1;

      return _MapLevel(
        number: levelNumber,
        difficulty: _difficultyForLevel(levelNumber),
        stars: progressController.starsForLevel(levelNumber),
        state: _stateForLevel(levelNumber, progressController),
      );
    });
  }

  static String _difficultyForLevel(int level) {
    if (level <= 20) return 'Beginner';
    if (level <= 40) return 'Easy';
    if (level <= 60) return 'Medium';
    if (level <= 80) return 'Hard';

    return 'Master';
  }

  void _scrollToCurrentLevel(int currentLevel) {
    if (!_scrollController.hasClients) return;

    // Each level occupies roughly this much vertical space.
    const itemHeight = 126.0;

    final offset = math.max(0, (currentLevel - 1) * itemHeight - 160);

    final maxScrollExtent = _scrollController.position.maxScrollExtent;

    _scrollController.animateTo(
      offset.toDouble().clamp(0.0, maxScrollExtent),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
    );
  }

  void _openLevel(_MapLevel level) {
    if (level.state == _LevelState.locked) {
      _showLockedMessage(level.number);
      return;
    }

    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) {
          return GameplayScreen(
            levelNumber: level.number,
            gridSize: _gridSizeForLevel(level.number),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final fadeAnimation = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          );

          final scaleAnimation = Tween<double>(begin: 0.96, end: 1).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          );

          return FadeTransition(
            opacity: fadeAnimation,
            child: ScaleTransition(scale: scaleAnimation, child: child),
          );
        },
      ),
    );
  }

  int _gridSizeForLevel(int level) {
    if (level <= 10) return 3;
    if (level <= 25) return 4;
    if (level <= 45) return 5;
    if (level <= 65) return 6;
    if (level <= 85) return 8;

    return 10;
  }

  void _showLockedMessage(int level) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Complete the previous Rangoli to unlock Level $level'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progressController = context.watch<ProgressController>();

    final levels = _buildLevels(progressController);

    if (!progressController.isLoading &&
        _lastAutoScrolledLevel != progressController.currentLevel) {
      _lastAutoScrolledLevel = progressController.currentLevel;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        _scrollToCurrentLevel(progressController.currentLevel);
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: _LevelMapBackground()),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context, progressController),
                const SizedBox(height: AppSizes.spaceSM),
                _buildProgressCard(context, progressController),
                const SizedBox(height: AppSizes.spaceSM),
                Expanded(child: _buildJourney(levels)),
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spaceMD,
        vertical: AppSizes.spaceXS,
      ),
      child: Row(
        children: [
          _CircularButton(
            icon: Icons.arrow_back_rounded,
            onTap: () => Navigator.of(context).pop(),
          ),

          const SizedBox(width: AppSizes.spaceMD),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rangoli Journey',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.deepPurple,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Master all 100 Rangolis',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spaceSM,
              vertical: AppSizes.spaceXS,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusXL),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                const Icon(Icons.star_rounded, color: AppColors.gold, size: 20),
                const SizedBox(width: 4),
                Text(
                  '${progressController.totalStars}',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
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
    final progress = progressController.campaignProgress;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLG),
      child: Container(
        padding: const EdgeInsets.all(AppSizes.spaceMD),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusLG),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.10)),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepPurple.withValues(alpha: 0.07),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  'Your Journey',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const Spacer(),

                Text(
                  '${progressController.completedLevels} / 100',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSizes.spaceSM),

            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: AppSizes.progressBarHeight,
                backgroundColor: AppColors.divider,
                valueColor: const AlwaysStoppedAnimation(AppColors.teal),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJourney(List<_MapLevel> levels) {
    return ListView.builder(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(
        top: AppSizes.spaceMD,
        bottom: AppSizes.spaceXXXL,
      ),
      itemCount: levels.length,
      itemBuilder: (context, index) {
        final level = levels[index];

        return Column(
          children: [
            if (_shouldShowSectionHeader(level.number))
              _SectionHeader(
                title: level.difficulty,
                levelNumber: level.number,
              ),
            _JourneyLevelItem(
              level: level,
              decorPlacement: _decorPlacements[level.number],
              alignment: _alignmentForIndex(index),
              nextAlignment: index < levels.length - 1
                  ? _alignmentForIndex(index + 1)
                  : null,
              isLast: index == levels.length - 1,
              onTap: () => _openLevel(level),
            ),
          ],
        );
      },
    );
  }

  bool _shouldShowSectionHeader(int level) {
    return level == 1 ||
        level == 21 ||
        level == 41 ||
        level == 61 ||
        level == 81;
  }

  double _alignmentForIndex(int index) {
    // Repeating curved path:
    //
    // left → center → right → center
    //
    // This gives the level map a more organic game-map feel.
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

class _JourneyLevelItem extends StatelessWidget {
  const _JourneyLevelItem({
    required this.level,
    required this.decorPlacement,
    required this.alignment,
    required this.nextAlignment,
    required this.isLast,
    required this.onTap,
  });

  final _MapLevel level;
  final _DecorPlacement? decorPlacement;
  final double alignment;
  final double? nextAlignment;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const height = 126.0;

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final centerX = _xFromAlignment(constraints.maxWidth, alignment);

          final nextCenterX = nextAlignment == null
              ? centerX
              : _xFromAlignment(constraints.maxWidth, nextAlignment!);
          final decorPocket = decorPlacement == null || isLast
              ? null
              : _decorPocketForCurve(
                  width: constraints.maxWidth,
                  height: height,
                  startX: centerX,
                  endX: nextCenterX,
                  requestedSize: decorPlacement!.size,
                );

          return Stack(
            clipBehavior: Clip.none,
            children: [
              if (decorPlacement != null && decorPocket != null)
                Positioned(
                  left: decorPocket.center.dx - decorPocket.size / 2,
                  top: decorPocket.center.dy - decorPocket.size / 2,
                  child: _DecorRangoli(
                    placement: decorPlacement!,
                    size: decorPocket.size,
                    rotateY: decorPocket.isLeft ? 0.025 : -0.025,
                  ),
                ),

              if (!isLast)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _JourneyConnectorPainter(
                      startX: centerX,
                      endX: nextCenterX,
                      isCompleted: level.state == _LevelState.completed,
                    ),
                  ),
                ),

              Align(
                alignment: Alignment(alignment, -0.30),
                child: _LevelNode(level: level, onTap: onTap),
              ),
            ],
          );
        },
      ),
    );
  }

  double _xFromAlignment(double width, double alignment) {
    return ((alignment + 1) / 2) * width;
  }

  _DecorPocket? _decorPocketForCurve({
    required double width,
    required double height,
    required double startX,
    required double endX,
    required double requestedSize,
  }) {
    const curveClearance = 54.0;
    final leftPocketWidth = math.max(
      0.0,
      math.min(startX, endX) - curveClearance,
    );
    final rightPocketStart = math.max(startX, endX) + curveClearance;
    final rightPocketWidth = math.max(0.0, width - rightPocketStart);
    final isLeft = leftPocketWidth > rightPocketWidth;
    final availableWidth = isLeft ? leftPocketWidth : rightPocketWidth;

    if (availableWidth < 90) return null;

    final size = math.min(requestedSize, math.min(140.0, availableWidth - 8));
    final centerX = isLeft
        ? leftPocketWidth / 2
        : rightPocketStart + rightPocketWidth / 2;

    return _DecorPocket(
      center: Offset(centerX, height * 0.72),
      size: size,
      isLeft: isLeft,
    );
  }
}

class _DecorPlacement {
  const _DecorPlacement({
    required this.assetPath,
    required this.size,
    required this.rotateX,
    required this.rotateZ,
  });

  final String assetPath;
  final double size;
  final double rotateX;
  final double rotateZ;
}

class _DecorPocket {
  const _DecorPocket({
    required this.center,
    required this.size,
    required this.isLeft,
  });

  final Offset center;
  final double size;
  final bool isLeft;
}

class _DecorRangoli extends StatelessWidget {
  const _DecorRangoli({
    required this.placement,
    required this.size,
    required this.rotateY,
  });

  final _DecorPlacement placement;
  final double size;
  final double rotateY;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              bottom: size * 0.02,
              child: Container(
                width: size * 0.70,
                height: size * 0.16,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4A2D24).withValues(alpha: 0.18),
                      blurRadius: 20,
                      spreadRadius: 1,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
              ),
            ),
            Transform(
              alignment: Alignment.center,
              transformHitTests: false,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateX(placement.rotateX)
                ..rotateY(rotateY)
                ..rotateZ(placement.rotateZ),
              child: Image.asset(
                placement.assetPath,
                width: size,
                height: size,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelNode extends StatefulWidget {
  const _LevelNode({required this.level, required this.onTap});

  final _MapLevel level;
  final VoidCallback onTap;

  @override
  State<_LevelNode> createState() => _LevelNodeState();
}

class _LevelNodeState extends State<_LevelNode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _pulse = Tween<double>(
      begin: 1,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    if (widget.level.state == _LevelState.current) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _LevelNode oldWidget) {
    super.didUpdateWidget(oldWidget);

    final wasCurrent = oldWidget.level.state == _LevelState.current;
    final isCurrent = widget.level.state == _LevelState.current;

    if (!wasCurrent && isCurrent) {
      _controller.repeat(reverse: true);
    } else if (wasCurrent && !isCurrent) {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCurrent = widget.level.state == _LevelState.current;

    final node = GestureDetector(
      onTap: widget.onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isCurrent
                ? AppSizes.currentLevelNodeSize
                : AppSizes.levelNodeSize,
            height: isCurrent
                ? AppSizes.currentLevelNodeSize
                : AppSizes.levelNodeSize,
            decoration: _nodeDecoration(),
            child: Center(child: _nodeContent(context)),
          ),

          const SizedBox(height: 5),

          _StarRow(
            stars: widget.level.stars,
            locked: widget.level.state == _LevelState.locked,
          ),
        ],
      ),
    );

    if (!isCurrent) {
      return node;
    }

    return ScaleTransition(scale: _pulse, child: node);
  }

  BoxDecoration _nodeDecoration() {
    switch (widget.level.state) {
      case _LevelState.completed:
        return BoxDecoration(
          gradient: AppColors.rewardGradient,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.white, width: 4),
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        );

      case _LevelState.current:
        return BoxDecoration(
          gradient: AppColors.playButtonGradient,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.gold, width: 4),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 22,
              spreadRadius: 2,
            ),
          ],
        );

      case _LevelState.unlocked:
        return BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primary, width: 3),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.14),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        );

      case _LevelState.locked:
        return BoxDecoration(
          color: AppColors.disabled,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepPurple.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        );
    }
  }

  Widget _nodeContent(BuildContext context) {
    if (widget.level.state == _LevelState.locked) {
      return const Icon(
        Icons.lock_rounded,
        color: AppColors.textSecondary,
        size: 26,
      );
    }

    final textColor = widget.level.state == _LevelState.unlocked
        ? AppColors.primary
        : AppColors.white;

    return Text(
      '${widget.level.number}',
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: textColor,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.stars, required this.locked});

  final int stars;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    if (locked) {
      return const SizedBox(height: 16);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        final earned = index < stars;

        return Icon(
          earned ? Icons.star_rounded : Icons.star_border_rounded,
          size: AppSizes.starSizeSmall,
          color: earned ? AppColors.gold : AppColors.rangoliDotInactive,
        );
      }),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.levelNumber});

  final String title;
  final int levelNumber;

  @override
  Widget build(BuildContext context) {
    final icon = switch (title) {
      'Beginner' => Icons.spa_rounded,
      'Easy' => Icons.local_florist_rounded,
      'Medium' => Icons.auto_awesome_rounded,
      'Hard' => Icons.whatshot_rounded,
      _ => Icons.workspace_premium_rounded,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(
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
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.20),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Icon(icon, color: AppColors.gold, size: 22),
          ),

          const SizedBox(width: AppSizes.spaceSM),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.deepPurple,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                _rangeText(levelNumber),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),

          const SizedBox(width: AppSizes.spaceMD),

          const Expanded(child: Divider()),
        ],
      ),
    );
  }

  String _rangeText(int level) {
    if (level == 1) return 'Levels 1 – 20';
    if (level == 21) return 'Levels 21 – 40';
    if (level == 41) return 'Levels 41 – 60';
    if (level == 61) return 'Levels 61 – 80';

    return 'Levels 81 – 100';
  }
}

class _JourneyConnectorPainter extends CustomPainter {
  const _JourneyConnectorPainter({
    required this.startX,
    required this.endX,
    required this.isCompleted,
  });

  final double startX;
  final double endX;
  final bool isCompleted;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isCompleted
          ? AppColors.gold.withValues(alpha: 0.65)
          : AppColors.rangoliDotInactive.withValues(alpha: 0.65)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();

    path.moveTo(startX, 70);

    path.cubicTo(
      startX,
      size.height * 0.82,
      endX,
      size.height * 0.18,
      endX,
      size.height,
    );

    canvas.drawPath(path, paint);

    final dotPaint = Paint()..color = paint.color;

    const dotCount = 5;

    for (var i = 1; i <= dotCount; i++) {
      final t = i / (dotCount + 1);

      final point = _cubicPoint(
        t,
        Offset(startX, 70),
        Offset(startX, size.height * 0.82),
        Offset(endX, size.height * 0.18),
        Offset(endX, size.height),
      );

      canvas.drawCircle(point, 2.2, dotPaint);
    }
  }

  Offset _cubicPoint(double t, Offset p0, Offset p1, Offset p2, Offset p3) {
    final oneMinusT = 1 - t;

    return Offset(
      oneMinusT * oneMinusT * oneMinusT * p0.dx +
          3 * oneMinusT * oneMinusT * t * p1.dx +
          3 * oneMinusT * t * t * p2.dx +
          t * t * t * p3.dx,
      oneMinusT * oneMinusT * oneMinusT * p0.dy +
          3 * oneMinusT * oneMinusT * t * p1.dy +
          3 * oneMinusT * t * t * p2.dy +
          t * t * t * p3.dy,
    );
  }

  @override
  bool shouldRepaint(covariant _JourneyConnectorPainter oldDelegate) {
    return oldDelegate.startX != startX ||
        oldDelegate.endX != endX ||
        oldDelegate.isCompleted != isCompleted;
  }
}

class _LevelMapBackground extends StatelessWidget {
  const _LevelMapBackground();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFEADCF8),
                    Color(0xFFF8F1F8),
                    Color(0xFFF8EEDB),
                  ],
                  stops: [0, 0.48, 1],
                ),
              ),
            ),
            Positioned(
              left: -70,
              top: constraints.maxHeight * 0.08,
              child: const _BackgroundGlow(size: 220, color: Color(0xFFD9C1F6)),
            ),
            Positioned(
              right: -85,
              top: constraints.maxHeight * 0.27,
              child: const _BackgroundGlow(size: 250, color: Color(0xFFFFD8B2)),
            ),
            Positioned(
              left: constraints.maxWidth * 0.18,
              bottom: constraints.maxHeight * 0.18,
              child: const _BackgroundGlow(size: 190, color: Color(0xFFF6C3D6)),
            ),
            Positioned(
              right: -45,
              bottom: -35,
              child: const _BackgroundGlow(size: 210, color: Color(0xFFD9C1F6)),
            ),
            const CustomPaint(painter: _FestiveSpeckPainter()),
          ],
        );
      },
    );
  }
}

class _BackgroundGlow extends StatelessWidget {
  const _BackgroundGlow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: 0.36),
              color.withValues(alpha: 0.14),
              color.withValues(alpha: 0),
            ],
            stops: const [0, 0.52, 1],
          ),
        ),
      ),
    );
  }
}

class _FestiveSpeckPainter extends CustomPainter {
  const _FestiveSpeckPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const specks = <Offset>[
      Offset(0.08, 0.10),
      Offset(0.24, 0.16),
      Offset(0.72, 0.11),
      Offset(0.91, 0.19),
      Offset(0.14, 0.27),
      Offset(0.82, 0.32),
      Offset(0.32, 0.38),
      Offset(0.94, 0.44),
      Offset(0.07, 0.49),
      Offset(0.61, 0.53),
      Offset(0.20, 0.61),
      Offset(0.87, 0.66),
      Offset(0.42, 0.71),
      Offset(0.10, 0.79),
      Offset(0.70, 0.82),
      Offset(0.93, 0.89),
      Offset(0.28, 0.93),
      Offset(0.56, 0.96),
    ];
    const colors = <Color>[
      Color(0xFFB98BDC),
      Color(0xFFE5A43A),
      Color(0xFFE596B5),
    ];

    for (var index = 0; index < specks.length; index++) {
      final speck = specks[index];
      final paint = Paint()
        ..color = colors[index % colors.length].withValues(
          alpha: index.isEven ? 0.24 : 0.17,
        )
        ..isAntiAlias = true;

      canvas.drawCircle(
        Offset(speck.dx * size.width, speck.dy * size.height),
        index % 4 == 0 ? 2.4 : 1.6,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

class _CircularButton extends StatelessWidget {
  const _CircularButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: AppColors.deepPurple.withValues(alpha: 0.15),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: AppSizes.iconButtonSize,
          height: AppSizes.iconButtonSize,
          child: Icon(icon, color: AppColors.primary),
        ),
      ),
    );
  }
}

enum _LevelState { completed, current, unlocked, locked }

class _MapLevel {
  const _MapLevel({
    required this.number,
    required this.difficulty,
    required this.stars,
    required this.state,
  });

  final int number;
  final String difficulty;
  final int stars;
  final _LevelState state;
}
