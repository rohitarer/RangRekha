import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_sizes.dart';

enum GameButtonStyle {
  primary,
  hero,
  secondary,
  outline,
  danger,
}

class GameButton extends StatefulWidget {
  const GameButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = GameButtonStyle.primary,
    this.isLoading = false,
    this.isEnabled = true,
    this.expand = true,
    this.height = 54,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final GameButtonStyle style;
  final bool isLoading;
  final bool isEnabled;
  final bool expand;
  final double height;

  @override
  State<GameButton> createState() =>
      _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _pressed = false;

  bool get _canPress =>
      widget.isEnabled &&
      !widget.isLoading &&
      widget.onPressed != null;

  bool get _isHero =>
      widget.style == GameButtonStyle.hero;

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

  void _handleTap() {
    if (!_canPress) {
      return;
    }

    widget.onPressed?.call();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final button = AnimatedScale(
      scale: _pressed
          ? (_isHero ? 0.965 : 0.97)
          : 1.0,
      duration: const Duration(
        milliseconds: 100,
      ),
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: _canPress ? 1.0 : 0.55,
        duration: const Duration(
          milliseconds: 160,
        ),
        child: _buildButtonSurface(
          context,
        ),
      ),
    );

    if (widget.expand) {
      return SizedBox(
        width: double.infinity,
        height: widget.height,
        child: button,
      );
    }

    return SizedBox(
      height: widget.height,
      child: button,
    );
  }

  Widget _buildButtonSurface(
    BuildContext context,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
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
          ? _handleTap
          : null,
      child: AnimatedContainer(
        duration: const Duration(
          milliseconds: 120,
        ),
        decoration: BoxDecoration(
          color: _gradient == null
              ? _backgroundColor
              : null,
          gradient: _gradient,
          borderRadius: BorderRadius.circular(
            _isHero
                ? AppSizes.radiusXL
                : AppSizes.radiusLG,
          ),
          border: Border.all(
            color: _borderColor,
            width: _isHero
                ? 2
                : widget.style ==
                        GameButtonStyle.outline
                    ? 1.5
                    : 1,
          ),
          boxShadow: _buildShadow(),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            _isHero
                ? AppSizes.radiusXL
                : AppSizes.radiusLG,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_isHero) ...[
                Positioned(
                  top: -38,
                  right: -12,
                  child: Container(
                    width: 105,
                    height: 105,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.white.withValues(
                        alpha: 0.08,
                      ),
                    ),
                  ),
                ),

                Positioned(
                  bottom: -50,
                  left: -20,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.gold.withValues(
                        alpha: 0.09,
                      ),
                    ),
                  ),
                ),

                Positioned(
                  left: 18,
                  right: 18,
                  top: 1,
                  child: Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.transparent,
                          AppColors.white.withValues(
                            alpha: 0.42,
                          ),
                          AppColors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ],

              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: _isHero
                      ? AppSizes.spaceLG
                      : AppSizes.spaceMD,
                ),
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(
                      milliseconds: 180,
                    ),
                    child: widget.isLoading
                        ? SizedBox(
                            key: const ValueKey(
                              'loading',
                            ),
                            width: 24,
                            height: 24,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor:
                                  AlwaysStoppedAnimation<
                                      Color>(
                                _foregroundColor,
                              ),
                            ),
                          )
                        : _ButtonContent(
                            key: const ValueKey(
                              'content',
                            ),
                            label: widget.label,
                            icon: widget.icon,
                            foregroundColor:
                                _foregroundColor,
                            hero: _isHero,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Gradient? get _gradient {
    switch (widget.style) {
      case GameButtonStyle.hero:
        return AppColors.playButtonGradient;

      case GameButtonStyle.primary:
        return AppColors.primaryGradient;

      case GameButtonStyle.secondary:
        return AppColors.rewardGradient;

      case GameButtonStyle.outline:
      case GameButtonStyle.danger:
        return null;
    }
  }

  Color get _backgroundColor {
    switch (widget.style) {
      case GameButtonStyle.primary:
      case GameButtonStyle.hero:
        return AppColors.primary;

      case GameButtonStyle.secondary:
        return AppColors.gold;

      case GameButtonStyle.outline:
        return AppColors.surface;

      case GameButtonStyle.danger:
        return AppColors.coral;
    }
  }

  Color get _foregroundColor {
    switch (widget.style) {
      case GameButtonStyle.primary:
      case GameButtonStyle.hero:
        return AppColors.white;

      case GameButtonStyle.secondary:
        return AppColors.white;

      case GameButtonStyle.outline:
        return AppColors.primary;

      case GameButtonStyle.danger:
        return AppColors.white;
    }
  }

  Color get _borderColor {
    switch (widget.style) {
      case GameButtonStyle.hero:
        return AppColors.gold.withValues(
          alpha: 0.70,
        );

      case GameButtonStyle.primary:
        return AppColors.primary.withValues(
          alpha: 0.75,
        );

      case GameButtonStyle.secondary:
        return AppColors.gold.withValues(
          alpha: 0.80,
        );

      case GameButtonStyle.outline:
        return AppColors.primary.withValues(
          alpha: 0.35,
        );

      case GameButtonStyle.danger:
        return AppColors.coral;
    }
  }

  List<BoxShadow> _buildShadow() {
    if (!_canPress ||
        widget.style ==
            GameButtonStyle.outline) {
      return const [];
    }

    if (_isHero) {
      return [
        BoxShadow(
          color: AppColors.primary.withValues(
            alpha: _pressed
                ? 0.20
                : 0.38,
          ),
          blurRadius: _pressed
              ? 12
              : 24,
          spreadRadius: _pressed
              ? 0
              : 1,
          offset: Offset(
            0,
            _pressed ? 4 : 9,
          ),
        ),
        BoxShadow(
          color: AppColors.magenta.withValues(
            alpha: _pressed
                ? 0.10
                : 0.22,
          ),
          blurRadius: _pressed
              ? 16
              : 30,
          spreadRadius: 1,
        ),
      ];
    }

    final shadowColor =
        switch (widget.style) {
      GameButtonStyle.primary =>
        AppColors.deepPurple,
      GameButtonStyle.hero =>
        AppColors.primary,
      GameButtonStyle.secondary =>
        AppColors.gold,
      GameButtonStyle.danger =>
        AppColors.coral,
      GameButtonStyle.outline =>
        AppColors.transparent,
    };

    return [
      BoxShadow(
        color: shadowColor.withValues(
          alpha: _pressed
              ? 0.10
              : 0.20,
        ),
        blurRadius: _pressed
            ? 5
            : 12,
        offset: Offset(
          0,
          _pressed ? 2 : 5,
        ),
      ),
    ];
  }
}

class _ButtonContent
    extends StatelessWidget {
  const _ButtonContent({
    super.key,
    required this.label,
    required this.icon,
    required this.foregroundColor,
    required this.hero,
  });

  final String label;
  final IconData? icon;
  final Color foregroundColor;
  final bool hero;

  @override
  Widget build(
    BuildContext context,
  ) {
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: hero
          ? Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              )
          : Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.35,
              ),
    );

    if (icon == null) {
      return text;
    }

    if (hero) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(
                alpha: 0.16,
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.white.withValues(
                  alpha: 0.18,
                ),
              ),
            ),
            child: Icon(
              icon,
              size: 30,
              color: foregroundColor,
            ),
          ),

          const SizedBox(
            width: 12,
          ),

          text,
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment:
          MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 21,
          color: foregroundColor,
        ),

        const SizedBox(
          width: 8,
        ),

        Flexible(
          child: text,
        ),
      ],
    );
  }
}