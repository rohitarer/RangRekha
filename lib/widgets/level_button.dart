import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_sizes.dart';
import 'star_rating.dart';

enum LevelButtonState {
  completed,
  current,
  unlocked,
  locked,
}

/// Reusable level-map node for RangRekha.
///
/// Visual language:
/// - completed: warm reward/orange gradient
/// - current: prominent PLAY gradient
/// - unlocked: ivory/white with purple border
/// - locked: muted grey
class LevelButton extends StatefulWidget {
  const LevelButton({
    super.key,
    required this.levelNumber,
    required this.state,
    required this.onPressed,
    this.stars = 0,
    this.size = 72,
    this.showStars = true,
  });

  final int levelNumber;
  final LevelButtonState state;
  final int stars;
  final VoidCallback? onPressed;
  final double size;
  final bool showStars;

  bool get isLocked =>
      state == LevelButtonState.locked;

  bool get isCompleted =>
      state == LevelButtonState.completed;

  bool get isCurrent =>
      state == LevelButtonState.current;

  @override
  State<LevelButton> createState() =>
      _LevelButtonState();
}

class _LevelButtonState extends State<LevelButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  bool _pressed = false;

  bool get _canPress =>
      !widget.isLocked &&
      widget.onPressed != null;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 1200,
      ),
    );

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.07,
    ).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    if (widget.isCurrent) {
      _pulseController.repeat(
        reverse: true,
      );
    }
  }

  @override
  void didUpdateWidget(
    covariant LevelButton oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (!oldWidget.isCurrent &&
        widget.isCurrent) {
      _pulseController.repeat(
        reverse: true,
      );
    } else if (oldWidget.isCurrent &&
        !widget.isCurrent) {
      _pulseController
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();

    super.dispose();
  }

  void _setPressed(
    bool value,
  ) {
    if (!_canPress) {
      value = false;
    }

    if (_pressed == value) {
      return;
    }

    setState(() {
      _pressed = value;
    });
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Semantics(
      button: true,
      enabled: _canPress,
      label: _semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTapDown: _canPress
            ? (_) {
                _setPressed(true);
              }
            : null,
        onTapUp: _canPress
            ? (_) {
                _setPressed(false);
              }
            : null,
        onTapCancel: _canPress
            ? () {
                _setPressed(false);
              }
            : null,
        onTap: _canPress
            ? widget.onPressed
            : null,
        child: AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (
            context,
            child,
          ) {
            final pulseScale =
                widget.isCurrent
                    ? _pulseAnimation.value
                    : 1.0;

            final pressScale =
                _pressed
                    ? 0.94
                    : 1.0;

            return Transform.scale(
              scale:
                  pulseScale *
                  pressScale,
              child: child,
            );
          },
          child: SizedBox(
            width: widget.size + 20,
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                _buildNode(),

                if (widget.showStars &&
                    !widget.isLocked) ...[
                  const SizedBox(
                    height: 5,
                  ),
                  StarRating(
                    stars:
                        widget.stars,
                    maxStars: 3,
                    size:
                        AppSizes.starSizeSmall,
                    spacing: 1,
                    animate: false,
                    showEmptyStars: true,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNode() {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        AnimatedContainer(
          duration: const Duration(
            milliseconds: 200,
          ),
          width: widget.size,
          height: widget.size,
          decoration: _nodeDecoration,
          child: Center(
            child: _nodeContent,
          ),
        ),

        if (widget.isCompleted)
          Positioned(
            right: 1,
            top: 1,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: AppColors.teal,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.white,
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 14,
                color: AppColors.white,
              ),
            ),
          ),
      ],
    );
  }

  BoxDecoration get _nodeDecoration {
    switch (widget.state) {
      case LevelButtonState.completed:
        return BoxDecoration(
          gradient:
              AppColors.rewardGradient,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.white,
            width: 4,
          ),
          boxShadow: [
            BoxShadow(
              color:
                  AppColors.gold
                      .withValues(
                alpha:
                    _pressed
                        ? 0.20
                        : 0.38,
              ),
              blurRadius:
                  _pressed
                      ? 8
                      : 16,
              offset: const Offset(
                0,
                6,
              ),
            ),
          ],
        );

      case LevelButtonState.current:
        return BoxDecoration(
          gradient:
              AppColors.playButtonGradient,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.gold,
            width: 4,
          ),
          boxShadow: [
            BoxShadow(
              color:
                  AppColors.primary
                      .withValues(
                alpha: 0.35,
              ),
              blurRadius: 22,
              spreadRadius: 2,
            ),
          ],
        );

      case LevelButtonState.unlocked:
        return BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.primary,
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color:
                  AppColors.primary
                      .withValues(
                alpha: 0.14,
              ),
              blurRadius: 14,
              offset: const Offset(
                0,
                5,
              ),
            ),
          ],
        );

      case LevelButtonState.locked:
        return BoxDecoration(
          color: AppColors.disabled,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.white,
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color:
                  AppColors.deepPurple
                      .withValues(
                alpha: 0.08,
              ),
              blurRadius: 10,
              offset: const Offset(
                0,
                4,
              ),
            ),
          ],
        );
    }
  }

  Widget get _nodeContent {
    if (widget.isLocked) {
      return const Icon(
        Icons.lock_rounded,
        color:
            AppColors.textSecondary,
        size: 26,
      );
    }

    final textColor =
        widget.state ==
                LevelButtonState.unlocked
            ? AppColors.primary
            : AppColors.white;

    return Text(
      '${widget.levelNumber}',
      style: TextStyle(
        color: textColor,
        fontSize:
            widget.size * 0.27,
        fontWeight:
            FontWeight.w800,
      ),
    );
  }

  String get _semanticLabel {
    switch (widget.state) {
      case LevelButtonState.completed:
        return 'Level ${widget.levelNumber}, completed, '
            '${widget.stars.clamp(0, 3)} stars';

      case LevelButtonState.current:
        return 'Level ${widget.levelNumber}, current level';

      case LevelButtonState.unlocked:
        return 'Level ${widget.levelNumber}, unlocked';

      case LevelButtonState.locked:
        return 'Level ${widget.levelNumber}, locked';
    }
  }
}