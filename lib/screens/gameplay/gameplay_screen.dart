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
import '../../models/rangoli_fill_region.dart';
import '../../models/rangoli_level.dart';
import '../../state/progress_controller.dart';
import '../../widgets/game_button.dart';
import '../../widgets/level_complete_dialog.dart';

class GameplayScreen extends StatefulWidget {
  const GameplayScreen({
    super.key,
    required this.levelNumber,
    this.gridSize,
    this.referenceAsset,
  });

  final int levelNumber;

  final int? gridSize;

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
      onLevelCompleted: _onRangoliReadyToSubmit,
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

  bool get _canSubmit => _isFullyComplete && !_completionHandled;

  void _onRangoliReadyToSubmit() {
    if (!mounted || _completionHandled) {
      return;
    }

    setState(() {});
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

  Future<void> _submitLevel() async {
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

    final celebrationStarted = _game.showSubmissionCelebration();

    final minimumCelebrationTime = celebrationStarted
        ? Future<void>.delayed(const Duration(milliseconds: 700))
        : Future<void>.value();

    await Future.wait<void>([
      progressController.completeLevel(
        levelId: completion.levelId,
        stars: completion.stars,
        coinsEarned: completion.coinsEarned,
      ),
      minimumCelebrationTime,
    ]);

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

    navigator.pop();

    Future.microtask(() {
      if (!mounted) {
        return;
      }

      final nextLevel = LevelRepository.instance.nextLevel(_level.id);

      if (nextLevel == null) {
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
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _GameplayBackground(),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                _buildStatusMetrics(),
                const SizedBox(height: AppSizes.spaceSM),
                _buildReferenceAndTools(),
                const SizedBox(height: AppSizes.spaceXS),
                _buildGameplayStatus(),
                const SizedBox(height: AppSizes.spaceXS),
                Expanded(child: _buildBoardSection()),
                _buildBottomControls(),
              ],
            ),
          ),
        ],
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
                  _level.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusMetrics() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLG),
      child: Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 2,
        children: [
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
    );
  }

  Widget _buildReferenceAndTools() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLG),
      child: Container(
        height: 116,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusLG),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.10)),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepPurple.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            _buildReferenceSquare(),
            const SizedBox(width: AppSizes.spaceSM),
            Expanded(child: _buildToolSelector()),
          ],
        ),
      ),
    );
  }

  Widget _buildReferenceSquare() {
    return Container(
      width: 96,
      height: 96,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _referenceSurfaceColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusMD),
      ),
      child: _referenceAsset == null
          ? Icon(
              Icons.auto_awesome_rounded,
              color: _referenceInkColor,
              size: 34,
            )
          : Padding(
              padding: const EdgeInsets.all(10),
              child: Image.asset(
                _referenceAsset!,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.auto_awesome_rounded,
                    color: _referenceInkColor,
                    size: 34,
                  );
                },
              ),
            ),
    );
  }

  Widget _buildToolSelector() {
    final colors = _coloringController.availableColorValues;

    return Container(
      height: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(AppSizes.radiusMD),
      ),
      child: colors.isEmpty
          ? Center(child: _buildBottlePreview())
          : Row(
              children: [
                _buildBottlePreview(),
                const SizedBox(width: 10),
                Expanded(child: _buildReferencePalette(colors)),
              ],
            ),
    );
  }

  Widget _buildBottlePreview() {
    final bottleColor = _currentBottleColor;

    return SizedBox(
      width: 48,
      height: 84,
      child: Center(
        child: ColorFiltered(
          colorFilter: ColorFilter.mode(bottleColor, BlendMode.modulate),
          child: Image.asset(
            'assets/images/ui/rangoli_bottle.png',
            width: 40,
            height: 80,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            errorBuilder: (context, error, stackTrace) {
              return Icon(Icons.colorize_rounded, color: bottleColor, size: 42);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildReferencePalette(List<int> colors) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isColoringPhase ? 'CHOOSE COLOR' : 'REFERENCE COLORS',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 7),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            for (final value in colors)
              _ColorPelletButton(
                color: Color(value),
                selected: _coloringController.selectedColorValue == value,
                enabled: _isColoringPhase && !_completionHandled,
                onTap: () => _selectColor(value),
              ),
          ],
        ),
      ],
    );
  }

  Color get _referenceSurfaceColor {
    switch (_level.materialStyle) {
      case RangoliMaterialStyle.riceFlour:
        return const Color(0xFF5A392B);

      case RangoliMaterialStyle.ricePaste:
        return const Color(0xFF624438);

      case RangoliMaterialStyle.coloredPowder:
        return const Color(0xFF5B4638);

      case RangoliMaterialStyle.flowerPetals:
        return const Color(0xFF493E35);

      case RangoliMaterialStyle.whiteOnGeru:
        return const Color(0xFF9A4432);
    }
  }

  Color get _referenceInkColor {
    switch (_level.materialStyle) {
      case RangoliMaterialStyle.riceFlour:
      case RangoliMaterialStyle.ricePaste:
      case RangoliMaterialStyle.whiteOnGeru:
        return const Color(0xFFF8F4EC);

      case RangoliMaterialStyle.coloredPowder:
        return AppColors.gold;

      case RangoliMaterialStyle.flowerPetals:
        return AppColors.gold;
    }
  }

  Color get _currentBottleColor {
    final selected = _coloringController.selectedColorValue;

    if (selected != null) {
      return Color(selected);
    }

    final colors = _coloringController.availableColorValues;

    if (colors.isNotEmpty) {
      return Color(colors.first);
    }

    switch (_level.materialStyle) {
      case RangoliMaterialStyle.riceFlour:
      case RangoliMaterialStyle.ricePaste:
      case RangoliMaterialStyle.whiteOnGeru:
        return const Color(0xFFF8F4EC);

      case RangoliMaterialStyle.coloredPowder:
        return AppColors.gold;

      case RangoliMaterialStyle.flowerPetals:
        return AppColors.gold;
    }
  }

  String get _gameplayStatusText {
    final drawing = _levelController.drawingController;

    if (_isFullyComplete) {
      return 'Rangoli ready. Tap Submit when you are happy.';
    }

    if (_isColoringPhase) {
      final remaining = _coloringController.remainingRequiredRegionCount;

      final selectedColor = _coloringController.selectedColorValue;

      if (selectedColor == null) {
        return 'Choose a color to begin filling the Rangoli.';
      }

      if (remaining == 1) {
        return 'Color the final region to finish the Rangoli.';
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

        if (_drawingComplete) {
          return 'Drawing complete. Review it, then Submit.';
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

  Widget _buildBottomControls() {
    if (_isFullyComplete) {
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
                label: 'SUBMIT',
                icon: Icons.check_rounded,
                style: GameButtonStyle.secondary,
                isEnabled: _canSubmit,
                onPressed: () {
                  _submitLevel();
                },
                height: 50,
              ),
            ),
          ],
        ),
      );
    }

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

class _GameplayBackground extends StatelessWidget {
  const _GameplayBackground();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0.0, 0.38, 0.72, 1.0],
          colors: [
            Color(0xFFE7D9FA),
            Color(0xFFF3E7F7),
            AppColors.background,
            Color(0xFFFFEBCB),
          ],
        ),
      ),
      child: CustomPaint(painter: _GameplayBackgroundPainter()),
    );
  }
}

class _GameplayBackgroundPainter extends CustomPainter {
  const _GameplayBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    _drawGlow(
      canvas,
      center: Offset(size.width * 0.08, size.height * 0.14),
      radius: size.width * 0.48,
      color: AppColors.primary,
      opacity: 0.14,
    );
    _drawGlow(
      canvas,
      center: Offset(size.width * 0.96, size.height * 0.54),
      radius: size.width * 0.42,
      color: AppColors.magenta,
      opacity: 0.08,
    );
    _drawGlow(
      canvas,
      center: Offset(size.width * 0.18, size.height * 0.94),
      radius: size.width * 0.38,
      color: AppColors.gold,
      opacity: 0.12,
    );

    final motifPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.055)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..isAntiAlias = true;

    _drawRangoliMotif(
      canvas,
      Offset(size.width * 0.03, size.height * 0.40),
      54,
      motifPaint,
    );
    _drawRangoliMotif(
      canvas,
      Offset(size.width * 0.97, size.height * 0.78),
      72,
      motifPaint,
    );

    final dotPaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.24)
      ..isAntiAlias = true;

    for (final position in const <Offset>[
      Offset(0.10, 0.20),
      Offset(0.90, 0.26),
      Offset(0.08, 0.67),
      Offset(0.87, 0.91),
    ]) {
      canvas.drawCircle(
        Offset(position.dx * size.width, position.dy * size.height),
        2.4,
        dotPaint,
      );
    }
  }

  void _drawGlow(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
    required double opacity,
  }) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: opacity),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, paint);
  }

  void _drawRangoliMotif(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    for (var index = 0; index < 8; index++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate((math.pi * 2 * index) / 8);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, -radius * 0.44),
          width: radius * 0.30,
          height: radius * 0.78,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _GameplayBackgroundPainter oldDelegate) => false;
}

class _ColorPelletButton extends StatelessWidget {
  const _ColorPelletButton({
    required this.color,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final Color color;

  final bool selected;

  final bool enabled;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: selected ? 'Selected Rangoli color' : 'Rangoli color',
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: selected ? 30 : 27,
          height: selected ? 30 : 27,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surface,
            border: Border.all(
              color: selected ? AppColors.deepPurple : AppColors.divider,
              width: selected ? 2.5 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.25),
                      blurRadius: 6,
                    ),
                  ]
                : null,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: enabled ? color : color.withValues(alpha: 0.78),
              shape: BoxShape.circle,
            ),
            child: selected
                ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                : null,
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
  const _CircleButton({required this.icon, required this.onTap});

  final IconData icon;

  final VoidCallback onTap;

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
          child: Icon(icon, color: AppColors.primary),
        ),
      ),
    );
  }
}
