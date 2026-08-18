import 'package:flutter/foundation.dart';

import '../../models/rangoli_fill_region.dart';
import '../../models/rangoli_level.dart';

/// Result returned when the player tries to color a region.
enum ColoringFillResult {
  /// Region accepted the selected color and it matches the target.
  correct,

  /// Region accepted the selected color but it does not match the target.
  incorrect,

  /// The region was already filled with its correct color.
  alreadyCorrect,

  /// No palette color is currently selected.
  noColorSelected,

  /// Region ID does not exist in the current level.
  regionNotFound,

  /// The level has no interactive coloring phase.
  coloringUnavailable,

  /// The region cannot yet be filled because an authored fill order
  /// is being enforced.
  lockedByFillOrder,
}

/// Runtime controller for the Rangoli coloring phase.
///
/// This controller does NOT own permanent level data.
///
/// Canonical information such as:
/// - fill-region geometry
/// - correct target colors
/// - material style
/// - available palette
///
/// belongs to [RangoliLevel].
///
/// This controller only tracks player state such as:
/// - selected color
/// - which regions have been filled
/// - colors currently placed in regions
/// - correct / incorrect regions
/// - coloring mistakes
///
/// Typical flow:
///
/// ```text
/// drawing completed
///       ↓
/// ColoringController starts
///       ↓
/// player selects palette color
///       ↓
/// player taps fill region
///       ↓
/// fillRegion(regionId)
///       ↓
/// board redraws region
///       ↓
/// all required regions correct
///       ↓
/// coloring complete
/// ```
class ColoringController extends ChangeNotifier {
  ColoringController({
    required RangoliLevel level,
    this.enforceFillOrder = false,
  }) : _level = level {
    _selectInitialColor();
  }

  RangoliLevel _level;

  /// When true, authored [RangoliFillRegion.fillOrder] values are enforced.
  ///
  /// Default is false because most Rangoli coloring should allow the player
  /// to choose their own order.
  ///
  /// We can selectively enable guided coloring later for tutorial levels.
  final bool enforceFillOrder;

  /// regionId -> currently applied ARGB color.
  final Map<int, int> _filledColorValues = <int, int>{};

  int? _selectedColorValue;

  int _mistakeCount = 0;
  int _fillAttemptCount = 0;

  // ---------------------------------------------------------------------------
  // LEVEL
  // ---------------------------------------------------------------------------

  RangoliLevel get level => _level;

  /// Replaces the active level and resets all coloring progress.
  ///
  /// Useful when the same GameplayScreen/Game instance advances to the
  /// next campaign level.
  void setLevel(RangoliLevel level) {
    if (identical(_level, level)) {
      return;
    }

    _level = level;

    _filledColorValues.clear();
    _selectedColorValue = null;
    _mistakeCount = 0;
    _fillAttemptCount = 0;

    _selectInitialColor();

    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // COLORING AVAILABILITY
  // ---------------------------------------------------------------------------

  /// Whether this level has any fill regions at all.
  bool get hasColoring => _level.hasColoring;

  /// Whether coloring is required for level completion.
  bool get requiresColoring => _level.requiresColoring;

  /// Available palette for the current level.
  List<int> get availableColorValues => _level.effectiveColorValues;

  /// Material treatment used by the finished Rangoli.
  RangoliMaterialStyle get materialStyle => _level.materialStyle;

  // ---------------------------------------------------------------------------
  // COLOR SELECTION
  // ---------------------------------------------------------------------------

  /// Currently selected ARGB color.
  int? get selectedColorValue => _selectedColorValue;

  bool get hasSelectedColor => _selectedColorValue != null;

  /// Selects one of the colors available for the current level.
  ///
  /// Returns false when [colorValue] is not part of the effective palette.
  bool selectColor(int colorValue) {
    if (!availableColorValues.contains(colorValue)) {
      return false;
    }

    if (_selectedColorValue == colorValue) {
      return true;
    }

    _selectedColorValue = colorValue;
    notifyListeners();

    return true;
  }

  /// Clears the selected palette color.
  void clearSelectedColor() {
    if (_selectedColorValue == null) {
      return;
    }

    _selectedColorValue = null;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // REGION STATE
  // ---------------------------------------------------------------------------

  /// Read-only snapshot of all player-applied colors.
  Map<int, int> get filledColorValues {
    return Map<int, int>.unmodifiable(_filledColorValues);
  }

  /// Returns the player's currently applied color for [regionId].
  ///
  /// Returns null when the region has not yet been filled.
  int? colorForRegion(int regionId) {
    return _filledColorValues[regionId];
  }

  bool isRegionFilled(int regionId) {
    return _filledColorValues.containsKey(regionId);
  }

  /// Whether a region currently contains its authored target color.
  bool isRegionCorrect(int regionId) {
    final region = _level.fillRegionById(regionId);

    if (region == null) {
      return false;
    }

    return _filledColorValues[regionId] == region.targetColorValue;
  }

  /// Whether a region currently contains a wrong color.
  bool isRegionIncorrect(int regionId) {
    if (!isRegionFilled(regionId)) {
      return false;
    }

    return !isRegionCorrect(regionId);
  }

  // ---------------------------------------------------------------------------
  // FILLING
  // ---------------------------------------------------------------------------

  /// Applies the currently selected color to one fill region.
  ColoringFillResult fillRegion(int regionId) {
    if (!hasColoring) {
      return ColoringFillResult.coloringUnavailable;
    }

    final region = _level.fillRegionById(regionId);

    if (region == null) {
      return ColoringFillResult.regionNotFound;
    }

    final selectedColor = _selectedColorValue;

    if (selectedColor == null) {
      return ColoringFillResult.noColorSelected;
    }

    if (isRegionCorrect(regionId)) {
      return ColoringFillResult.alreadyCorrect;
    }

    if (!_canFillRegion(region)) {
      return ColoringFillResult.lockedByFillOrder;
    }

    _fillAttemptCount++;

    _filledColorValues[regionId] = selectedColor;

    final isCorrect = selectedColor == region.targetColorValue;

    if (!isCorrect) {
      _mistakeCount++;
    }

    notifyListeners();

    return isCorrect
        ? ColoringFillResult.correct
        : ColoringFillResult.incorrect;
  }

  /// Applies a specific color without requiring palette selection first.
  ///
  /// Primarily useful for:
  /// - automated tests
  /// - tutorial helpers
  /// - replay/restoration
  /// - future saved coloring progress
  ///
  /// Normal gameplay should generally use [selectColor] followed by
  /// [fillRegion].
  ColoringFillResult fillRegionWithColor({
    required int regionId,
    required int colorValue,
  }) {
    if (!availableColorValues.contains(colorValue)) {
      return ColoringFillResult.noColorSelected;
    }

    final previousSelectedColor = _selectedColorValue;

    _selectedColorValue = colorValue;

    final result = fillRegion(regionId);

    _selectedColorValue = previousSelectedColor;

    return result;
  }

  /// Removes the player's color from one region.
  ///
  /// Useful for:
  /// - an eraser tool
  /// - undo
  /// - development/testing
  bool clearRegion(int regionId) {
    if (!_filledColorValues.containsKey(regionId)) {
      return false;
    }

    _filledColorValues.remove(regionId);
    notifyListeners();

    return true;
  }

  /// Removes every player-applied color and resets coloring statistics.
  void resetColoring() {
    if (_filledColorValues.isEmpty &&
        _mistakeCount == 0 &&
        _fillAttemptCount == 0) {
      return;
    }

    _filledColorValues.clear();
    _mistakeCount = 0;
    _fillAttemptCount = 0;

    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // COMPLETION
  // ---------------------------------------------------------------------------

  int get filledRegionCount => _filledColorValues.length;

  int get correctRegionCount {
    var count = 0;

    for (final region in _level.fillRegions) {
      if (isRegionCorrect(region.id)) {
        count++;
      }
    }

    return count;
  }

  int get requiredCorrectRegionCount {
    var count = 0;

    for (final region in _level.fillRegions) {
      if (!region.isRequired) {
        continue;
      }

      if (isRegionCorrect(region.id)) {
        count++;
      }
    }

    return count;
  }

  int get remainingRequiredRegionCount {
    final remaining =
        _level.requiredFillRegionCount - requiredCorrectRegionCount;

    return remaining < 0 ? 0 : remaining;
  }

  /// Coloring completion progress from 0.0 to 1.0.
  double get completionProgress {
    final requiredCount = _level.requiredFillRegionCount;

    if (requiredCount == 0) {
      return 1.0;
    }

    return (requiredCorrectRegionCount / requiredCount).clamp(0.0, 1.0);
  }

  /// Whether every required region contains its correct target color.
  ///
  /// Levels without required coloring return true so legacy drawing-only
  /// levels remain completable.
  bool get isComplete {
    if (!_level.requiresColoring) {
      return true;
    }

    for (final region in _level.fillRegions) {
      if (!region.isRequired) {
        continue;
      }

      if (!isRegionCorrect(region.id)) {
        return false;
      }
    }

    return true;
  }

  // ---------------------------------------------------------------------------
  // STATISTICS
  // ---------------------------------------------------------------------------

  int get mistakeCount => _mistakeCount;

  int get fillAttemptCount => _fillAttemptCount;

  bool get hasMistakes => _mistakeCount > 0;

  /// Percentage of coloring attempts that used the correct color.
  ///
  /// Returns 1.0 before the player makes the first attempt.
  double get accuracy {
    if (_fillAttemptCount == 0) {
      return 1.0;
    }

    final correctAttempts = _fillAttemptCount - _mistakeCount;

    return (correctAttempts / _fillAttemptCount).clamp(0.0, 1.0);
  }

  // ---------------------------------------------------------------------------
  // FILL ORDER
  // ---------------------------------------------------------------------------

  /// Whether [regionId] is currently eligible to receive color.
  ///
  /// When [enforceFillOrder] is false every valid region is immediately
  /// available.
  bool canFillRegion(int regionId) {
    final region = _level.fillRegionById(regionId);

    if (region == null) {
      return false;
    }

    return _canFillRegion(region);
  }

  int? get nextRequiredFillOrder {
    if (!enforceFillOrder) {
      return null;
    }

    final unfinishedOrders = <int>[];

    for (final region in _level.fillRegions) {
      if (!region.isRequired) {
        continue;
      }

      if (region.fillOrder <= 0) {
        continue;
      }

      if (!isRegionCorrect(region.id)) {
        unfinishedOrders.add(region.fillOrder);
      }
    }

    if (unfinishedOrders.isEmpty) {
      return null;
    }

    unfinishedOrders.sort();

    return unfinishedOrders.first;
  }

  // ---------------------------------------------------------------------------
  // TARGET INFORMATION
  // ---------------------------------------------------------------------------

  /// Correct authored color for a region.
  ///
  /// Primarily intended for:
  /// - reference renderer
  /// - hint system
  /// - tests
  ///
  /// Gameplay UI should avoid exposing this directly unless a hint is used.
  int? targetColorForRegion(int regionId) {
    return _level.fillRegionById(regionId)?.targetColorValue;
  }

  /// Required regions that have not yet been correctly colored.
  List<RangoliFillRegion> get remainingRequiredRegions {
    return List<RangoliFillRegion>.unmodifiable(
      _level.fillRegions.where(
        (region) => region.isRequired && !isRegionCorrect(region.id),
      ),
    );
  }

  /// Returns one unresolved required region.
  ///
  /// This will later be useful for the hint system.
  RangoliFillRegion? get suggestedHintRegion {
    for (final region in _level.fillRegions) {
      if (!region.isRequired) {
        continue;
      }

      if (!isRegionCorrect(region.id)) {
        return region;
      }
    }

    return null;
  }

  // ---------------------------------------------------------------------------
  // PRIVATE
  // ---------------------------------------------------------------------------

  void _selectInitialColor() {
    final palette = availableColorValues;

    if (palette.isEmpty) {
      _selectedColorValue = null;
      return;
    }

    _selectedColorValue = palette.first;
  }

  bool _canFillRegion(RangoliFillRegion region) {
    if (!enforceFillOrder) {
      return true;
    }

    if (region.fillOrder <= 0) {
      return true;
    }

    for (final otherRegion in _level.fillRegions) {
      if (!otherRegion.isRequired) {
        continue;
      }

      if (otherRegion.fillOrder <= 0) {
        continue;
      }

      if (otherRegion.fillOrder >= region.fillOrder) {
        continue;
      }

      if (!isRegionCorrect(otherRegion.id)) {
        return false;
      }
    }

    return true;
  }
}
