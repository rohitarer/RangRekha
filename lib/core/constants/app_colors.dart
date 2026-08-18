import 'package:flutter/material.dart';

/// Centralized color palette for RangRekha.
///
/// Keep all production colors here so the entire app
/// maintains a consistent visual identity.
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // Brand Colors
  // ---------------------------------------------------------------------------

  /// Main RangRekha brand color.
  static const Color primary = Color(0xFF4A2B8C);

  /// Darker purple used for headers, gradients and dark surfaces.
  static const Color deepPurple = Color(0xFF2B0B63);

  /// Secondary energetic brand color.
  static const Color magenta = Color(0xFFD94C8E);

  /// Rewards, stars, coins and important highlights.
  static const Color gold = Color(0xFFF6B73C);

  /// Celebration, active states and warm highlights.
  static const Color coral = Color(0xFFF06A4D);

  /// Secondary accent for progress and decorative UI.
  static const Color teal = Color(0xFF20C7C9);

  // ---------------------------------------------------------------------------
  // Background & Surface Colors
  // ---------------------------------------------------------------------------

  /// Main warm background used across the app.
  static const Color background = Color(0xFFFFF7E8);

  /// Cards, dialogs and elevated surfaces.
  static const Color surface = Color(0xFFFFFDFC);

  /// Slightly tinted surface for secondary cards.
  static const Color surfaceSoft = Color(0xFFFFF4E3);

  // ---------------------------------------------------------------------------
  // Text Colors
  // ---------------------------------------------------------------------------

  /// Main dark text color.
  static const Color textPrimary = Color(0xFF2B2238);

  /// Secondary / less prominent text.
  static const Color textSecondary = Color(0xFF776D82);

  /// Text displayed on dark surfaces.
  static const Color textOnDark = Color(0xFFFFFFFF);

  /// Text displayed on gold/light accent surfaces.
  static const Color textOnGold = Color(0xFF3A2600);

  // ---------------------------------------------------------------------------
  // Game State Colors
  // ---------------------------------------------------------------------------

  /// Successfully completed paths / levels.
  static const Color success = Color(0xFF41B883);

  /// Warnings and attention states.
  static const Color warning = gold;

  /// Invalid drawing/path feedback.
  static const Color error = Color(0xFFD94A4A);

  /// Locked level state.
  static const Color locked = Color(0xFFB8AFBD);

  /// Disabled controls.
  static const Color disabled = Color(0xFFD8D1DA);

  // ---------------------------------------------------------------------------
  // Rangoli Board
  // ---------------------------------------------------------------------------

  /// Default dot color.
  static const Color rangoliDot = Color(0xFF5B4680);

  /// Inactive/light dots.
  static const Color rangoliDotInactive = Color(0xFFC9BFD6);

  /// Active / selected dot.
  static const Color rangoliDotActive = gold;

  /// Default player drawing stroke.
  static const Color drawingStroke = primary;

  /// Correct path glow.
  static const Color correctPath = teal;

  /// Incorrect path feedback.
  static const Color incorrectPath = error;

  // ---------------------------------------------------------------------------
  // Common UI
  // ---------------------------------------------------------------------------

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Colors.transparent;

  static const Color divider = Color(0xFFE8DFE8);

  // ---------------------------------------------------------------------------
  // Gradients
  // ---------------------------------------------------------------------------

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [
      deepPurple,
      primary,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient playButtonGradient = LinearGradient(
    colors: [
      primary,
      magenta,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient rewardGradient = LinearGradient(
    colors: [
      gold,
      coral,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient celebrationGradient = LinearGradient(
    colors: [
      magenta,
      coral,
      gold,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient splashGradient = LinearGradient(
    colors: [
      deepPurple,
      primary,
      Color(0xFF6A36A8),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}