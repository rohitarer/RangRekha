import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/level_repository.dart';
import '../../game/controllers/coloring_controller.dart';
import '../../game/controllers/level_controller.dart';
import '../../game/rangoli_game.dart';
import '../../game/systems/path_validation_system.dart';
import '../../models/rangoli_level.dart';
import '../../state/progress_controller.dart';
import '../../widgets/game_button.dart';
import '../../widgets/level_complete_dialog.dart';
import '../../widgets/reference_card.dart';

class GameplayScreen extends StatefulWidget {
  const GameplayScreen({
    super.key,
    required this.levelNumber,
    this.gridSize,
    this.referenceAsset,
  });

  final int levelNumber;

  /// Legacy compatibility parameter.
  ///
  /// Actual board dimensions come from [RangoliLevel].
  final int? gridSize;

  /// Optional fallback reference image.
  final String? referenceAsset;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen>
    with WidgetsBindingObserver {
  late final RangoliLevel _level;

  late final LevelController _levelController;

  late final ColoringController _coloringController;

  late final RangoliGame _game;

  bool _completionHandled = false;

  int _hintToken = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _level = LevelRepository.instance.requireLevel(widget.levelNumber);

    _levelController = LevelController(level: _level)
      ..addListener(_onGameplayStateChanged);

    _coloringController = ColoringController(level: _level)
      ..addListener(_onGameplayStateChanged);

    _game = RangoliGame(
      level: _level,
      levelController: _levelController,
      coloringController: _coloringController,
      onLevelCompleted: _completeLevel,
    );

    assert(
      widget.gridSize == null || widget.gridSize == _level.gridRows,
      'Legacy gridSize does not match repository level data.',
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _hintToken++;

    _levelController
      ..removeListener(_onGameplayStateChanged)
      ..dispose();

    _coloringController
      ..removeListener(_onGameplayStateChanged)
      ..dispose();

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        _game.resumeGameplay();

      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _game.pauseGameplay();
    }
  }

  String? get _referenceAsset => _level.referenceAsset ?? widget.referenceAsset;

  bool get _drawingComplete =>
      _levelController.drawingController.isLevelComplete;

  bool get _hasColoring => _level.requiresColoring;

  bool get _isColoringPhase =>
      _drawingComplete && _hasColoring && !_coloringController.isComplete;

  bool get _isFullyComplete {
    if (!_drawingComplete) {
      return false;
    }

    if (!_hasColoring) {
      return true;
    }

    return _coloringController.isComplete;
  }

  void _onGameplayStateChanged() {
    if (!mounted) {
      return;
    }

    setState(() {});
  }

  void _goBack() {
    _game.cancelCurrentStroke();

    Navigator.of(context).pop();
  }

  void _restartLevel() {
    _hintToken++;

    _game.clearHint();

    _game.restartLevel();

    if (!mounted) {
      return;
    }

    setState(() {
      _completionHandled = false;
    });
  }

  Future<void> _completeLevel() async {
    if (_completionHandled ||
        !mounted ||
        !_levelController.isLevelComplete ||
        !_isFullyComplete) {
      return;
    }

    setState(() {
      _completionHandled = true;
    });

    final progressController = context.read<ProgressController>();

    final wasAlreadyCompleted = progressController.isLevelCompleted(_level.id);

    final completion = _levelController.completeLevel(
      isFirstCompletion: !wasAlreadyCompleted,
    );

    if (completion == null) {
      if (mounted) {
        setState(() {
          _completionHandled = false;
        });
      }

      return;
    }

    await progressController.completeLevel(
      levelId: completion.levelId,
      stars: completion.stars,
      coinsEarned: completion.coinsEarned,
    );

    if (!mounted) {
      return;
    }

    /// Let the Flame celebration show before opening
    /// the completion dialog.
    await Future<void>.delayed(const Duration(milliseconds: 650));

    if (!mounted) {
      return;
    }

    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Level complete',
      barrierColor: AppColors.deepPurple.withValues(alpha: 0.55),
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return LevelCompleteDialog(
          levelNumber: _level.id,
          referenceAsset: _referenceAsset,
          stars: completion.stars,
          coinsEarned: completion.coinsEarned,
          score: completion.score,
          mistakes: completion.mistakes,
          hintsUsed: completion.hintsUsed,
          onNext: _goToNextLevel,
          onReplay: _replayFromDialog,
          onHome: _goHomeFromDialog,
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        );

        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  void _goToNextLevel() {
    final navigator = Navigator.of(context);

    /// Close completion dialog.
    navigator.pop();

    Future.microtask(() {
      if (!mounted) {
        return;
      }

      final nextLevel = LevelRepository.instance.nextLevel(_level.id);

      if (nextLevel == null) {
        /// Final campaign level.
        /// Return to the campaign map.
        navigator.pop();

        return;
      }

      navigator.pushReplacement(
        PageRouteBuilder<void>(
          pageBuilder: (context, animation, secondaryAnimation) {
            return GameplayScreen(levelNumber: nextLevel.id);
          },
          transitionDuration: const Duration(milliseconds: 400),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final fade = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOut,
            );

            final slide =
                Tween<Offset>(
                  begin: const Offset(0.08, 0),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                );

            return FadeTransition(
              opacity: fade,
              child: SlideTransition(position: slide, child: child),
            );
          },
        ),
      );
    });
  }

  void _replayFromDialog() {
    Navigator.of(context).pop();

    Future.microtask(() {
      if (!mounted) {
        return;
      }

      _restartLevel();
    });
  }

  void _goHomeFromDialog() {
    final navigator = Navigator.of(context);

    navigator.pop();

    Future.microtask(() {
      if (!mounted) {
        return;
      }

      navigator.popUntil((route) => route.isFirst);
    });
  }

  void _showHint() {
    if (_completionHandled ||
        _drawingComplete ||
        !_levelController.canUseHint) {
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.spaceLG),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lightbulb_rounded,
                    size: 36,
                    color: AppColors.gold,
                  ),
                ),

                const SizedBox(height: AppSizes.spaceMD),

                Text(
                  'Need a Hint?',
                  style: Theme.of(bottomSheetContext).textTheme.headlineSmall
                      ?.copyWith(
                        color: AppColors.deepPurple,
                        fontWeight: FontWeight.w700,
                      ),
                ),

                const SizedBox(height: AppSizes.spaceXS),

                Text(
                  'Reveal one unfinished path from '
                  '${_level.name}. Using a hint will '
                  'reduce your final score.',
                  textAlign: TextAlign.center,
                  style: Theme.of(bottomSheetContext).textTheme.bodyMedium
                      ?.copyWith(color: AppColors.textSecondary),
                ),

                const SizedBox(height: AppSizes.spaceSM),

                Text(
                  'Rewarded ads will be connected to '
                  'this action later.',
                  textAlign: TextAlign.center,
                  style: Theme.of(bottomSheetContext).textTheme.bodySmall
                      ?.copyWith(color: AppColors.textSecondary),
                ),

                const SizedBox(height: AppSizes.spaceLG),

                GameButton(
                  label: 'SHOW HINT',
                  icon: Icons.visibility_rounded,
                  style: GameButtonStyle.secondary,
                  onPressed: () {
                    Navigator.of(bottomSheetContext).pop();

                    _revealHint();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _revealHint() {
    if (_completionHandled ||
        _drawingComplete ||
        !_levelController.canUseHint) {
      return;
    }

    final revealed = _game.revealNextHint();

    if (!revealed) {
      return;
    }

    final token = ++_hintToken;

    if (mounted) {
      setState(() {});
    }

    /// Keep the hint visible briefly.
    Future<void>.delayed(const Duration(seconds: 3), () {
      if (!mounted || token != _hintToken) {
        return;
      }

      _game.clearHint();

      setState(() {});
    });
  }

  void _selectColor(int colorValue) {
    if (_completionHandled || !_isColoringPhase) {
      return;
    }

    _coloringController.selectColor(colorValue);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),

            _buildProgress(),

            const SizedBox(height: AppSizes.spaceSM),

            _buildReferenceCard(),

            const SizedBox(height: AppSizes.spaceSM),

            _buildGameplayStatus(),

            const SizedBox(height: AppSizes.spaceXS),

            Expanded(child: _buildBoardSection()),

            if (_isColoringPhase) _buildColorPalette(),

            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.spaceMD,
        AppSizes.spaceXS,
        AppSizes.spaceMD,
        AppSizes.spaceXS,
      ),
      child: Row(
        children: [
          _CircleButton(icon: Icons.arrow_back_rounded, onTap: _goBack),

          const SizedBox(width: AppSizes.spaceMD),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Level ${_level.id}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.deepPurple,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${_level.difficultyLabel} • ${_level.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          if (!_drawingComplete)
            _CircleButton(
              icon: Icons.lightbulb_rounded,
              color: AppColors.gold,
              onTap: _showHint,
            )
          else if (_isColoringPhase)
            _CircleButton(
              icon: Icons.palette_rounded,
              color: AppColors.magenta,
              onTap: () {},
            )
          else
            _CircleButton(
              icon: Icons.check_rounded,
              color: AppColors.teal,
              onTap: () {},
            ),
        ],
      ),
    );
  }

  double get _overallProgress {
    final totalPaths = _levelController.totalPathCount;

    final completedPaths = _levelController.completedPathCount;

    final totalFillRegions = _level.requiredFillRegionCount;

    final completedFillRegions = _coloringController.requiredCorrectRegionCount;

    final totalTasks = totalPaths + totalFillRegions;

    if (totalTasks <= 0) {
      return 1.0;
    }

    return ((completedPaths + completedFillRegions) / totalTasks).clamp(
      0.0,
      1.0,
    );
  }

  Widget _buildProgress() {
    final progress = _overallProgress;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLG),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: AppSizes.progressBarHeight,
                    backgroundColor: AppColors.divider,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _isColoringPhase ? AppColors.magenta : AppColors.teal,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: AppSizes.spaceSM),

              if (_isColoringPhase)
                Text(
                  '${_coloringController.requiredCorrectRegionCount}'
                  '/${_level.requiredFillRegionCount}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.magenta,
                    fontWeight: FontWeight.w700,
                  ),
                )
              else
                Text(
                  '${_levelController.completedPathCount}'
                  '/${_levelController.totalPathCount}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 5),

          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 2,
            children: [
              _StatusMetric(
                icon: Icons.star_rounded,
                iconColor: AppColors.gold,
                text: '${_levelController.estimatedStars}/3',
              ),

              _StatusMetric(
                icon: Icons.speed_rounded,
                iconColor: AppColors.primary,
                text: 'Score ${_levelController.estimatedScore}',
              ),

              if (_levelController.mistakes > 0)
                _StatusMetric(
                  icon: Icons.close_rounded,
                  iconColor: AppColors.coral,
                  text:
                      '${_levelController.mistakes} '
                      '${_levelController.mistakes == 1 ? 'mistake' : 'mistakes'}',
                  textColor: AppColors.coral,
                ),

              if (_coloringController.mistakeCount > 0)
                _StatusMetric(
                  icon: Icons.palette_outlined,
                  iconColor: AppColors.coral,
                  text:
                      '${_coloringController.mistakeCount} '
                      '${_coloringController.mistakeCount == 1 ? 'color mistake' : 'color mistakes'}',
                  textColor: AppColors.coral,
                ),

              if (_levelController.hintsUsed > 0)
                _StatusMetric(
                  icon: Icons.lightbulb_rounded,
                  iconColor: AppColors.gold,
                  text:
                      '${_levelController.hintsUsed} '
                      '${_levelController.hintsUsed == 1 ? 'hint' : 'hints'}',
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReferenceCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLG),
      child: ReferenceCard(level: _level, referenceAsset: _referenceAsset),
    );
  }

  String get _gameplayStatusText {
    final drawing = _levelController.drawingController;

    if (_isFullyComplete) {
      return 'Rangoli complete!';
    }

    if (_isColoringPhase) {
      final remaining = _coloringController.remainingRequiredRegionCount;

      final selectedColor = _coloringController.selectedColorValue;

      if (selectedColor == null) {
        return 'Choose a color to begin filling the Rangoli.';
      }

      if (remaining == 1) {
        return 'Color the final region to complete the Rangoli.';
      }

      return 'Choose a color, then tap a region to fill it.';
    }

    if (drawing.isDrawing) {
      final count = drawing.currentDotIds.length;

      if (count <= 1) {
        return 'Follow the reference and continue the pattern';
      }

      return '$count dots connected';
    }

    final result = drawing.lastValidationResult;

    if (result?.geometryChecked == true && result?.geometryValid == false) {
      return 'Stay closer to the Rangoli line.';
    }

    switch (drawing.lastValidationStatus) {
      case PathValidationStatus.valid:
        if (_drawingComplete && _hasColoring) {
          return 'Drawing complete. Now add the Rangoli colors.';
        }

        return 'Beautiful! Path completed.';

      case PathValidationStatus.alreadyCompleted:
        return 'That path is already complete.';

      case PathValidationStatus.incomplete:
        return 'Complete the full path in one stroke.';

      case PathValidationStatus.invalid:
        return 'That stroke does not match the reference.';

      case null:
        return 'Start near a dot and recreate the reference.';
    }
  }

  Color get _gameplayStatusColor {
    final drawing = _levelController.drawingController;

    if (_isFullyComplete) {
      return AppColors.teal;
    }

    if (_isColoringPhase) {
      return AppColors.magenta;
    }

    if (drawing.lastValidationStatus == PathValidationStatus.valid) {
      return AppColors.teal;
    }

    if (drawing.lastValidationStatus == PathValidationStatus.invalid ||
        drawing.lastValidationStatus == PathValidationStatus.alreadyCompleted) {
      return AppColors.coral;
    }

    return AppColors.textSecondary;
  }

  Widget _buildGameplayStatus() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLG),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        child: Text(
          _gameplayStatusText,
          key: ValueKey<String>(_gameplayStatusText),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: _gameplayStatusColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildBoardSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth - (AppSizes.spaceLG * 2);

        final availableHeight = constraints.maxHeight - AppSizes.spaceMD;

        final boardSize = math.max(
          0.0,
          math.min(
            math.min(availableWidth, availableHeight),
            AppSizes.maxBoardWidth,
          ),
        );

        if (boardSize <= 0) {
          return const SizedBox.shrink();
        }

        return Center(
          child: SizedBox(
            width: boardSize,
            height: boardSize,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSizes.radiusXL),
              child: GameWidget<RangoliGame>(
                key: ValueKey<int>(_level.id),
                game: _game,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildColorPalette() {
    final colors = _coloringController.availableColorValues;

    if (colors.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(
        AppSizes.spaceLG,
        AppSizes.spaceXS,
        AppSizes.spaceLG,
        AppSizes.spaceXS,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spaceMD,
        vertical: AppSizes.spaceSM,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLG),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.10)),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.magenta.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.palette_rounded,
              color: AppColors.magenta,
              size: 20,
            ),
          ),

          const SizedBox(width: AppSizes.spaceSM),

          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final colorValue in colors) ...[
                    _ColorSwatchButton(
                      color: Color(colorValue),
                      selected:
                          _coloringController.selectedColorValue == colorValue,
                      onTap: () => _selectColor(colorValue),
                    ),
                    const SizedBox(width: 9),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(width: AppSizes.spaceXS),

          Text(
            '${_coloringController.remainingRequiredRegionCount} left',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    if (_isColoringPhase) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.spaceLG,
          AppSizes.spaceSM,
          AppSizes.spaceLG,
          AppSizes.spaceLG,
        ),
        child: Row(
          children: [
            Expanded(
              child: GameButton(
                label: 'RESTART',
                icon: Icons.refresh_rounded,
                style: GameButtonStyle.outline,
                isEnabled: !_completionHandled,
                onPressed: _restartLevel,
                height: 50,
              ),
            ),

            const SizedBox(width: AppSizes.spaceSM),

            Expanded(
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.magenta.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppSizes.radiusLG),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.touch_app_rounded,
                      size: 20,
                      color: AppColors.magenta,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'TAP TO FILL',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.magenta,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.spaceLG,
        AppSizes.spaceSM,
        AppSizes.spaceLG,
        AppSizes.spaceLG,
      ),
      child: Row(
        children: [
          Expanded(
            child: GameButton(
              label: 'RESTART',
              icon: Icons.refresh_rounded,
              style: GameButtonStyle.outline,
              isEnabled: !_completionHandled,
              onPressed: _restartLevel,
              height: 50,
            ),
          ),

          const SizedBox(width: AppSizes.spaceSM),

          Expanded(
            child: GameButton(
              label: _levelController.hintsUsed > 0
                  ? 'HINT (${_levelController.hintsUsed})'
                  : 'HINT',
              icon: Icons.lightbulb_rounded,
              style: GameButtonStyle.secondary,
              isEnabled:
                  !_completionHandled &&
                  !_drawingComplete &&
                  _levelController.canUseHint,
              onPressed: _showHint,
              height: 50,
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorSwatchButton extends StatelessWidget {
  const _ColorSwatchButton({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;

  final bool selected;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: selected ? 'Selected Rangoli color' : 'Select Rangoli color',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: selected ? 42 : 38,
            height: selected ? 42 : 38,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface,
              border: Border.all(
                color: selected ? AppColors.deepPurple : AppColors.divider,
                width: selected ? 3 : 1,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.30),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 20,
                    )
                  : const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusMetric extends StatelessWidget {
  const _StatusMetric({
    required this.icon,
    required this.iconColor,
    required this.text,
    this.textColor,
  });

  final IconData icon;

  final Color iconColor;

  final String text;

  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: iconColor),

        const SizedBox(width: 3),

        Text(
          text,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: textColor ?? AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.color = AppColors.primary,
  });

  final IconData icon;

  final VoidCallback onTap;

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      elevation: 2,
      shadowColor: AppColors.deepPurple.withValues(alpha: 0.15),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: AppSizes.iconButtonSize,
          height: AppSizes.iconButtonSize,
          child: Icon(icon, color: color),
        ),
      ),
    );
  }
}
