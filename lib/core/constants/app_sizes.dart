import 'package:flutter/material.dart';

/// Central spacing, sizing and radius system for RangRekha.
///
/// Avoid random hardcoded dimensions across screens.
/// Reuse values from here for consistent UI.
abstract final class AppSizes {
  // ---------------------------------------------------------------------------
  // Spacing
  // ---------------------------------------------------------------------------

  static const double spaceXXS = 4;
  static const double spaceXS = 8;
  static const double spaceSM = 12;
  static const double spaceMD = 16;
  static const double spaceLG = 24;
  static const double spaceXL = 32;
  static const double spaceXXL = 48;
  static const double spaceXXXL = 64;

  // ---------------------------------------------------------------------------
  // Padding
  // ---------------------------------------------------------------------------

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: 20,
    vertical: 16,
  );

  static const EdgeInsets cardPadding = EdgeInsets.all(16);

  static const EdgeInsets largeCardPadding = EdgeInsets.all(24);

  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(
    horizontal: 24,
    vertical: 16,
  );

  // ---------------------------------------------------------------------------
  // Border Radius
  // ---------------------------------------------------------------------------

  static const double radiusXS = 8;
  static const double radiusSM = 12;
  static const double radiusMD = 16;
  static const double radiusLG = 22;
  static const double radiusXL = 28;
  static const double radiusXXL = 36;

  static const BorderRadius cardRadius = BorderRadius.all(
    Radius.circular(radiusLG),
  );

  static const BorderRadius buttonRadius = BorderRadius.all(
    Radius.circular(radiusXL),
  );

  static const BorderRadius dialogRadius = BorderRadius.all(
    Radius.circular(radiusXL),
  );

  // ---------------------------------------------------------------------------
  // Buttons
  // ---------------------------------------------------------------------------

  static const double primaryButtonHeight = 58;
  static const double secondaryButtonHeight = 52;

  static const double playButtonHeight = 68;
  static const double playButtonMinWidth = 220;

  static const double iconButtonSize = 48;

  // ---------------------------------------------------------------------------
  // Icons
  // ---------------------------------------------------------------------------

  static const double iconXS = 16;
  static const double iconSM = 20;
  static const double iconMD = 24;
  static const double iconLG = 32;
  static const double iconXL = 40;
  static const double iconXXL = 56;

  // ---------------------------------------------------------------------------
  // Branding
  // ---------------------------------------------------------------------------

  static const double splashLogoSize = 180;
  static const double homeLogoSize = 130;
  static const double compactLogoSize = 48;

  // ---------------------------------------------------------------------------
  // Level Map
  // ---------------------------------------------------------------------------

  static const double levelNodeSize = 64;
  static const double currentLevelNodeSize = 72;

  static const double levelNodeSpacing = 28;

  static const double starSizeSmall = 16;
  static const double starSize = 22;
  static const double starSizeLarge = 36;

  // ---------------------------------------------------------------------------
  // Gameplay Board
  // ---------------------------------------------------------------------------

  /// Maximum width of the Rangoli drawing board on tablets/large screens.
  static const double maxBoardWidth = 600;

  static const double boardPadding = 20;

  static const double dotRadiusSmall = 3.5;
  static const double dotRadius = 5;
  static const double dotRadiusLarge = 7;

  /// Distance from which the player's finger can snap to a valid point.
  static const double defaultSnapRadius = 28;

  /// Default rendered Rangoli stroke width.
  static const double drawingStrokeWidth = 5;

  /// Slightly wider invisible interaction area around a path.
  static const double pathTouchTolerance = 20;

  // ---------------------------------------------------------------------------
  // Gameplay UI
  // ---------------------------------------------------------------------------

  static const double referencePreviewHeight = 120;
  static const double progressBarHeight = 8;

  static const double gameplayTopBarHeight = 56;

  // ---------------------------------------------------------------------------
  // Cards
  // ---------------------------------------------------------------------------

  static const double cardElevation = 3;
  static const double dialogElevation = 8;

  // ---------------------------------------------------------------------------
  // Animation Durations
  // ---------------------------------------------------------------------------

  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);

  static const Duration splashDuration = Duration(milliseconds: 2200);

  static const Duration buttonPressDuration = Duration(milliseconds: 100);

  static const Duration levelUnlockDuration = Duration(milliseconds: 600);

  static const Duration celebrationDuration = Duration(milliseconds: 1200);

  // ---------------------------------------------------------------------------
  // Responsive Breakpoints
  // ---------------------------------------------------------------------------

  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
}